import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../data/backup/backup_service.dart';
import '../data/catalog_repository.dart';
import '../data/user_catalog_repository.dart';
import '../data/db/app_database.dart';
import '../data/notifications/android_notifications.dart';
import '../domain/models/models.dart';
import '../domain/repositories/repositories.dart';
import '../domain/time_of_day_policy.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw StateError('AppDatabase 需在 bootstrap 中 override');
});

/// 开屏已读出的设置，避免主界面首帧还在 AsyncLoading 时落到默认浅色。
final bootSettingsProvider = Provider<AppSettings?>((ref) => null);

AppSettings? _effectiveSettings(Ref ref) {
  return ref.watch(settingsControllerProvider).value ?? ref.watch(bootSettingsProvider);
}

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return DriftCatalogRepository(ref.watch(appDatabaseProvider));
});

final userCatalogRepositoryProvider = Provider<UserCatalogRepository>((ref) {
  return DriftUserCatalogRepository(ref.watch(appDatabaseProvider));
});

final userListRepositoryProvider = Provider<UserListRepository>((ref) {
  return DriftUserListRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(catalogRepositoryProvider),
  );
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return DriftSettingsRepository(ref.watch(appDatabaseProvider));
});

final backupRepositoryProvider = Provider<BackupRepository>((ref) {
  return DriftBackupRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(settingsRepositoryProvider),
  );
});

final notificationsProvider = Provider<AndroidDayNightNotifications>((ref) {
  return AndroidDayNightNotifications(FlutterLocalNotificationsPlugin());
});

final clockProvider = Provider<AppClock>((ref) => const AppClock());

/// 每分钟刷新一次，用于跟随时间。
final nowProvider = StreamProvider<DateTime>((ref) {
  final clock = ref.watch(clockProvider);
  return Stream<DateTime>.multi((controller) {
    controller.add(clock.now());
    final timer = Timer.periodic(const Duration(minutes: 1), (_) {
      controller.add(clock.now());
    });
    ref.onDispose(timer.cancel);
  });
});

class SettingsController extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final boot = ref.read(bootSettingsProvider);
    if (boot != null) return boot;
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> saveSettings(AppSettings settings) async {
    await ref.read(settingsRepositoryProvider).save(settings);
    await ref.read(notificationsProvider).sync(settings);
    state = AsyncData(settings);
  }
}

final settingsControllerProvider = AsyncNotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

final isNightProvider = Provider<bool>((ref) {
  final settings = _effectiveSettings(ref);
  final now = ref.watch(nowProvider).value ?? ref.watch(clockProvider).now();
  if (settings == null) return false;
  return isNight(
    now,
    minutesToTime(settings.dayStartMinutes),
    minutesToTime(settings.nightStartMinutes),
  );
});

final resolvedThemeModeProvider = Provider<ThemeMode>((ref) {
  final settings = _effectiveSettings(ref);
  final night = ref.watch(isNightProvider);
  if (settings == null) return ThemeMode.light;
  return switch (settings.themeMode) {
    ThemePref.light => ThemeMode.light,
    ThemePref.dark => ThemeMode.dark,
    ThemePref.followTime => night ? ThemeMode.dark : ThemeMode.light,
  };
});

final resolvedDomainProvider = Provider<DrinkDomain>((ref) {
  final settings = _effectiveSettings(ref);
  final night = ref.watch(isNightProvider);
  if (settings == null) return DrinkDomain.coffee;
  return switch (settings.domainMode) {
    DomainPref.coffee => DrinkDomain.coffee,
    DomainPref.alcohol => DrinkDomain.alcohol,
    DomainPref.followTime => night ? DrinkDomain.alcohol : DrinkDomain.coffee,
  };
});

final userListsChangedProvider = StreamProvider<int>((ref) {
  return ref.watch(userListRepositoryProvider).watchChanges();
});
