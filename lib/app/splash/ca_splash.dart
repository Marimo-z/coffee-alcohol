import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../core/constants.dart';
import '../../core/media/ca_media_store.dart';
import '../../data/catalog_repository.dart';
import '../../data/db/app_database.dart';
import '../../data/notifications/android_notifications.dart';
import '../../data/seed/seed_importer.dart';
import '../../domain/models/models.dart';
import '../../domain/time_of_day_policy.dart';

/// 开屏固定纸色，不跟随明暗主题。
abstract final class CaSplash {
  static const background = Color(0xFFF7F1E8);
  static const foreground = Color(0xFF2C1810);
  static const minDuration = Duration(milliseconds: 1000);
  static const fadeDuration = Duration(milliseconds: 400);

  /// 种子、通知与首屏图准备好后再交给主界面。
  static Future<(AppDatabase, AppSettings)> prepare(BuildContext context) async {
    final started = DateTime.now();
    await CaMediaStore.ensureReady();
    final db = AppDatabase();
    await SeedImporter(db).importIfNeeded();
    final settings = await DriftSettingsRepository(db).load();
    if (settings.notifyDomainSwitch) {
      await AndroidDayNightNotifications(FlutterLocalNotificationsPlugin())
          .sync(settings, requestPermission: false);
    }
    if (context.mounted) {
      await _precache(context, db, settings);
    }
    final remain = minDuration - DateTime.now().difference(started);
    if (remain > Duration.zero) {
      await Future<void>.delayed(remain);
    }
    return (db, settings);
  }

  static Future<void> _precache(
    BuildContext context,
    AppDatabase db,
    AppSettings settings,
  ) async {
    const illustrations = [
      'assets/illustrations/empty_atlas.svg',
      'assets/illustrations/empty_menu.svg',
      'assets/illustrations/empty_favorites.svg',
      'assets/illustrations/empty_search.svg',
    ];
    for (final asset in illustrations) {
      await rootBundle.load(asset);
    }
    final catalog = DriftCatalogRepository(db);
    final drinks = await catalog.watchDrinks(_bootDomain(settings)).first;
    var count = 0;
    for (final drink in drinks) {
      final path = drink.imageAsset;
      if (path == null || !path.startsWith('assets/')) continue;
      if (!context.mounted) return;
      await precacheImage(AssetImage(path), context);
      count += 1;
      if (count >= 12) break;
    }
  }

  static DrinkDomain _bootDomain(AppSettings settings) {
    final night = isNight(
      DateTime.now(),
      minutesToTime(settings.dayStartMinutes),
      minutesToTime(settings.nightStartMinutes),
    );
    return switch (settings.domainMode) {
      DomainPref.coffee => DrinkDomain.coffee,
      DomainPref.alcohol => DrinkDomain.alcohol,
      DomainPref.followTime => night ? DrinkDomain.alcohol : DrinkDomain.coffee,
    };
  }
}

/// 盖在主界面上的开屏层，淡出时底下已是正确主题。
class CaSplashLayer extends StatelessWidget {
  const CaSplashLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: CaSplash.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: ColoredBox(
        color: CaSplash.background,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                CaConstants.appName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Noto Serif SC',
                  fontSize: 32,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 6,
                  color: CaSplash.foreground,
                ),
              ),
              const SizedBox(height: 16),
              ColoredBox(
                color: CaSplash.foreground.withValues(alpha: 0.22),
                child: const SizedBox(width: 28, height: 1),
              ),
              const SizedBox(height: 16),
              Text(
                CaConstants.appEnglish,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Noto Sans SC',
                  fontSize: 12,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 2.4,
                  color: CaSplash.foreground.withValues(alpha: 0.52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
