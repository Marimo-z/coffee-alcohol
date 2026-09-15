import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'providers.dart';
import '../data/db/app_database.dart';
import '../data/seed/seed_importer.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase();
  await SeedImporter(db).importIfNeeded();
  runApp(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const CaApp(),
    ),
  );
}
