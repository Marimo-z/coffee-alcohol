import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'providers.dart';
import '../data/catalog_repository.dart';
import '../data/db/app_database.dart';
import '../data/notifications/android_notifications.dart';
import '../data/seed/seed_importer.dart';
import '../core/media/ca_media_store.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CaMediaStore.ensureReady();
  final db = AppDatabase();
  await SeedImporter(db).importIfNeeded();
  final settings = await DriftSettingsRepository(db).load();
  if (settings.notifyDomainSwitch) {
    await AndroidDayNightNotifications(FlutterLocalNotificationsPlugin()).sync(
      settings,
      requestPermission: false,
    );
  }
  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const CaApp(),
    ),
  );
}
