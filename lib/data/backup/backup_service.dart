import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/constants.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/repositories.dart';
import '../db/app_database.dart';

class DriftBackupRepository implements BackupRepository {
  DriftBackupRepository(this._db, this._settings);

  final AppDatabase _db;
  final SettingsRepository _settings;

  @override
  Future<BackupPayload> export() async {
    final settings = await _settings.load();
    final favorites = await _db.select(_db.favorites).get();
    final menu = await _db.select(_db.menuItems).get();
    final views = await _db.select(_db.drinkViews).get();
    return BackupPayload(
      exportedAt: DateTime.now(),
      settings: settings,
      favorites: [
        for (final row in favorites)
          (drinkId: row.drinkId, createdAt: row.createdAt),
      ],
      menuItems: [
        for (final row in menu)
          (
            drinkId: row.drinkId,
            sortOrder: row.sortOrder,
            createdAt: row.createdAt,
            price: row.price,
          ),
      ],
      drinkViews: [
        for (final row in views) (drinkId: row.drinkId, viewedAt: row.viewedAt),
      ],
    );
  }

  @override
  Future<BackupImportResult> importPayload(BackupPayload payload) async {
    var ignored = 0;
    await _db.transaction(() async {
      await _settings.save(payload.settings);
      await _db.delete(_db.favorites).go();
      await _db.delete(_db.menuItems).go();
      await _db.delete(_db.drinkViews).go();
      for (final item in payload.favorites) {
        final exists = await (_db.select(
          _db.drinks,
        )..where((t) => t.id.equals(item.drinkId))).getSingleOrNull();
        if (exists == null) {
          ignored++;
          continue;
        }
        await _db
            .into(_db.favorites)
            .insert(
              FavoritesCompanion.insert(
                drinkId: item.drinkId,
                createdAt: item.createdAt,
              ),
            );
      }
      for (final item in payload.menuItems) {
        final exists = await (_db.select(
          _db.drinks,
        )..where((t) => t.id.equals(item.drinkId))).getSingleOrNull();
        if (exists == null) {
          ignored++;
          continue;
        }
        await _db
            .into(_db.menuItems)
            .insert(
              MenuItemsCompanion.insert(
                drinkId: item.drinkId,
                domain: exists.domain,
                sortOrder: item.sortOrder,
                createdAt: item.createdAt,
                price: Value(item.price),
              ),
            );
      }
      for (final item in payload.drinkViews) {
        final exists = await (_db.select(
          _db.drinks,
        )..where((t) => t.id.equals(item.drinkId))).getSingleOrNull();
        if (exists == null) {
          ignored++;
          continue;
        }
        await _db
            .into(_db.drinkViews)
            .insert(
              DrinkViewsCompanion.insert(
                drinkId: item.drinkId,
                viewedAt: item.viewedAt,
              ),
            );
      }
    });
    return BackupImportResult(ignoredCount: ignored);
  }
}

Map<String, dynamic> backupToJson(BackupPayload payload) {
  return {
    'format': CaConstants.backupFormat,
    'formatVersion': CaConstants.backupFormatVersion,
    'exportedAt': payload.exportedAt.toIso8601String(),
    'settings': {
      'themeMode': payload.settings.themeMode.storage,
      'domainMode': payload.settings.domainMode.storage,
      'dayStartMinutes': payload.settings.dayStartMinutes,
      'nightStartMinutes': payload.settings.nightStartMinutes,
      'volumeUnit': payload.settings.volumeUnit.storage,
      'notifyDomainSwitch': payload.settings.notifyDomainSwitch,
      'atlasColumns': AppSettings.normalizeColumns(
        payload.settings.atlasColumns,
      ),
      'priceCurrency': payload.settings.priceCurrency.storage,
    },
    'favorites': [
      for (final item in payload.favorites)
        {'drinkId': item.drinkId, 'createdAt': item.createdAt},
    ],
    'menuItems': [
      for (final item in payload.menuItems)
        {
          'drinkId': item.drinkId,
          'sortOrder': item.sortOrder,
          'createdAt': item.createdAt,
          if (item.price != null) 'price': item.price,
        },
    ],
    'drinkViews': [
      for (final item in payload.drinkViews)
        {'drinkId': item.drinkId, 'viewedAt': item.viewedAt},
    ],
  };
}

BackupPayload backupFromJson(Map<String, dynamic> json) {
  if (json['format'] != CaConstants.backupFormat) {
    throw const FormatException('不是日咖夜酒备份文件');
  }
  final version = json['formatVersion'] as int? ?? 0;
  if (version > CaConstants.backupFormatVersion) {
    throw FormatException('备份版本 $version 高于当前应用');
  }
  final settings = json['settings'] as Map<String, dynamic>;
  return BackupPayload(
    exportedAt: DateTime.parse(json['exportedAt'] as String),
    settings: AppSettings(
      themeMode: ThemePrefX.fromStorage(settings['themeMode'] as String),
      domainMode: DomainPrefX.fromStorage(settings['domainMode'] as String),
      dayStartMinutes: settings['dayStartMinutes'] as int,
      nightStartMinutes: settings['nightStartMinutes'] as int,
      volumeUnit: VolumeUnitX.fromStorage(settings['volumeUnit'] as String),
      notifyDomainSwitch: settings['notifyDomainSwitch'] as bool? ?? false,
      atlasColumns: AppSettings.normalizeColumns(
        settings['atlasColumns'] as int?,
      ),
      priceCurrency: PriceCurrencyX.fromStorage(
        settings['priceCurrency'] as String?,
      ),
    ),
    favorites: [
      for (final item
          in (json['favorites'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        (
          drinkId: item['drinkId'] as String,
          createdAt: item['createdAt'] as int,
        ),
    ],
    menuItems: [
      for (final item
          in (json['menuItems'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        (
          drinkId: item['drinkId'] as String,
          sortOrder: item['sortOrder'] as int,
          createdAt: item['createdAt'] as int,
          price: item['price'] as String?,
        ),
    ],
    drinkViews: [
      for (final item
          in (json['drinkViews'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        (drinkId: item['drinkId'] as String, viewedAt: item['viewedAt'] as int),
    ],
  );
}

String prettyBackup(BackupPayload payload) =>
    const JsonEncoder.withIndent('  ').convert(backupToJson(payload));
