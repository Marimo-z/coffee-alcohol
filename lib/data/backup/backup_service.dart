import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flutter/painting.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/constants.dart';
import '../../core/media/ca_media_store.dart';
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
    final cats = await (_db.select(
      _db.categories,
    )..where((t) => t.source.equals(CaConstants.sourceUser))).get();
    final ings = await (_db.select(
      _db.ingredients,
    )..where((t) => t.source.equals(CaConstants.sourceUser))).get();
    final drinks = await (_db.select(
      _db.drinks,
    )..where((t) => t.source.equals(CaConstants.sourceUser))).get();
    final backupDrinks = <BackupUserDrink>[];
    for (final row in drinks) {
      final recipe =
          await (_db.select(_db.drinkIngredients)
                ..where((t) => t.drinkId.equals(row.id))
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();
      final steps =
          await (_db.select(_db.drinkSteps)
                ..where((t) => t.drinkId.equals(row.id))
                ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
              .get();
      backupDrinks.add(
        BackupUserDrink(
          id: row.id,
          domain: row.domain,
          categoryId: row.categoryId,
          nameZh: row.nameZh,
          nameEn: row.nameEn,
          summary: row.summary,
          intro: row.intro,
          abvPercent: row.abvPercent,
          imageAsset: row.imageAsset,
          flavorTags: decodeStringList(row.flavorTags),
          grind: row.grind,
          recipe: [
            for (final line in recipe)
              RecipeLine(
                ingredientId: line.ingredientId,
                name: line.name,
                amountMl: line.amountMl,
                amountLabel: line.amountLabel,
                isBase: line.isBase == 1,
                sortOrder: line.sortOrder,
              ),
          ],
          steps: [for (final step in steps) step.body],
        ),
      );
    }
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
      categories: [
        for (final row in cats)
          BackupUserCategory(
            id: row.id,
            domain: row.domain,
            name: row.name,
            sortOrder: row.sortOrder,
            coverAsset: row.coverAsset,
          ),
      ],
      ingredients: [
        for (final row in ings)
          BackupUserIngredient(
            id: row.id,
            kind: row.kind,
            name: row.name,
            origin: row.origin,
            summary: row.summary,
            body: row.body,
            flavorTags: decodeStringList(row.flavorTags),
            methods: decodeStringList(row.methods),
            imageAsset: row.imageAsset,
          ),
      ],
      drinks: backupDrinks,
    );
  }

  @override
  Future<List<int>> exportZipBytes() async {
    final payload = await export();
    final jsonBytes = utf8.encode(prettyBackup(payload));
    final archive = Archive();
    archive.addFile(ArchiveFile('data.json', jsonBytes.length, jsonBytes));
    final mediaRoot = Directory(await CaMediaStore.rootPath());
    if (await mediaRoot.exists()) {
      await for (final entity in mediaRoot.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is! File) continue;
        final name = p.basename(entity.path).toLowerCase();
        if (!_isImageName(name)) continue;
        final rel = p
            .relative(entity.path, from: mediaRoot.parent.path)
            .replaceAll('\\', '/');
        final bytes = await entity.readAsBytes();
        archive.addFile(ArchiveFile(rel, bytes.length, bytes));
      }
    }
    return ZipEncoder().encode(archive);
  }

  @override
  Future<BackupImportResult> importZipBytes(List<int> bytes) async {
    Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException('不是有效的 zip 备份');
    }
    ArchiveFile? jsonFile;
    for (final file in archive) {
      if (file.isFile && file.name.replaceAll('\\', '/') == 'data.json') {
        jsonFile = file;
        break;
      }
    }
    if (jsonFile == null) {
      throw const FormatException('zip 里没有 data.json');
    }
    final raw = utf8.decode(jsonFile.content);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('data.json 格式无效');
    }
    final payload = backupFromJson(decoded);
    final mediaRoot = Directory(await CaMediaStore.rootPath());
    await mediaRoot.create(recursive: true);
    for (final file in archive) {
      if (!file.isFile) continue;
      final name = file.name.replaceAll('\\', '/');
      if (name == 'data.json' || name.contains('..')) continue;
      if (!name.startsWith('media/')) continue;
      if (!_isImageName(p.basename(name).toLowerCase())) continue;
      final dest = File(p.join(mediaRoot.parent.path, name));
      await dest.parent.create(recursive: true);
      await dest.writeAsBytes(file.content, flush: true);
    }
    return importPayload(payload);
  }

  @override
  Future<BackupImportResult> importPayload(BackupPayload payload) async {
    var ignored = 0;
    await _db.transaction(() async {
      for (final cat in payload.categories) {
        if (!_isUserId(cat.id, CaConstants.userCategoryIdPrefix)) continue;
        await _db
            .into(_db.categories)
            .insertOnConflictUpdate(
              CategoriesCompanion(
                id: Value(cat.id),
                domain: Value(cat.domain),
                name: Value(cat.name),
                sortOrder: Value(cat.sortOrder),
                coverAsset: Value(cat.coverAsset),
                seedVersion: const Value(0),
                source: const Value(CaConstants.sourceUser),
              ),
            );
      }
      for (final ing in payload.ingredients) {
        if (!_isUserId(ing.id, CaConstants.userIngredientIdPrefix)) continue;
        await _db
            .into(_db.ingredients)
            .insertOnConflictUpdate(
              IngredientsCompanion(
                id: Value(ing.id),
                kind: Value(ing.kind),
                name: Value(ing.name),
                origin: Value(ing.origin),
                summary: Value(ing.summary),
                body: Value(ing.body),
                flavorTags: Value(encodeStringList(ing.flavorTags)),
                methods: Value(encodeStringList(ing.methods)),
                imageAsset: Value(ing.imageAsset),
                seedVersion: const Value(0),
                source: const Value(CaConstants.sourceUser),
              ),
            );
      }
      for (final drink in payload.drinks) {
        if (!_isUserId(drink.id, CaConstants.userDrinkIdPrefix)) continue;
        await _db
            .into(_db.drinks)
            .insertOnConflictUpdate(
              DrinksCompanion(
                id: Value(drink.id),
                domain: Value(drink.domain),
                categoryId: Value(drink.categoryId),
                nameZh: Value(drink.nameZh),
                nameEn: Value(drink.nameEn),
                summary: Value(drink.summary),
                intro: Value(drink.intro),
                abvPercent: Value(drink.abvPercent),
                featured: const Value(0),
                imageAsset: Value(drink.imageAsset),
                tips: const Value(null),
                flavorTags: Value(encodeStringList(drink.flavorTags)),
                grind: Value(drink.grind),
                retired: const Value(0),
                seedVersion: const Value(0),
                source: const Value(CaConstants.sourceUser),
              ),
            );
        await (_db.delete(
          _db.drinkIngredients,
        )..where((t) => t.drinkId.equals(drink.id))).go();
        await (_db.delete(
          _db.drinkSteps,
        )..where((t) => t.drinkId.equals(drink.id))).go();
        await (_db.delete(
          _db.flavorNotes,
        )..where((t) => t.drinkId.equals(drink.id))).go();
        for (var i = 0; i < drink.recipe.length; i++) {
          final line = drink.recipe[i];
          await _db
              .into(_db.drinkIngredients)
              .insert(
                DrinkIngredientsCompanion.insert(
                  drinkId: drink.id,
                  ingredientId: Value(line.ingredientId),
                  name: line.name,
                  amountMl: Value(line.amountMl),
                  amountLabel: Value(line.amountLabel),
                  sortOrder: i,
                  isBase: Value(line.isBase ? 1 : 0),
                ),
              );
        }
        for (var i = 0; i < drink.steps.length; i++) {
          await _db
              .into(_db.drinkSteps)
              .insert(
                DrinkStepsCompanion.insert(
                  drinkId: drink.id,
                  sortOrder: i + 1,
                  body: drink.steps[i],
                ),
              );
        }
      }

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
    await _db.rebuildFts();
    return BackupImportResult(ignoredCount: ignored);
  }

  @override
  Future<int> clearCache() async {
    var count = 0;
    imageCache.clear();
    imageCache.clearLiveImages();
    final temp = await getTemporaryDirectory();
    if (await temp.exists()) {
      await for (final entity in temp.list(recursive: true, followLinks: false)) {
        if (entity is! File) continue;
        final name = p.basename(entity.path).toLowerCase();
        if (name.startsWith('ca-backup') || name.endsWith('.zip')) {
          try {
            await entity.delete();
            count++;
          } on FileSystemException {
            // 占用中则跳过。
          }
        }
      }
    }
    return count;
  }
}

bool _isImageName(String name) {
  return name.endsWith('.jpg') ||
      name.endsWith('.jpeg') ||
      name.endsWith('.png') ||
      name.endsWith('.webp');
}

bool _isUserId(String id, String prefix) => id.startsWith(prefix);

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
    'categories': [
      for (final item in payload.categories)
        {
          'id': item.id,
          'domain': item.domain,
          'name': item.name,
          'sortOrder': item.sortOrder,
          if (item.coverAsset != null) 'coverAsset': item.coverAsset,
        },
    ],
    'ingredients': [
      for (final item in payload.ingredients)
        {
          'id': item.id,
          'kind': item.kind,
          'name': item.name,
          if (item.origin != null) 'origin': item.origin,
          'summary': item.summary,
          'body': item.body,
          'flavorTags': item.flavorTags,
          'methods': item.methods,
          if (item.imageAsset != null) 'imageAsset': item.imageAsset,
        },
    ],
    'drinks': [
      for (final item in payload.drinks)
        {
          'id': item.id,
          'domain': item.domain,
          'categoryId': item.categoryId,
          'nameZh': item.nameZh,
          if (item.nameEn != null) 'nameEn': item.nameEn,
          'summary': item.summary,
          'intro': item.intro,
          if (item.abvPercent != null) 'abvPercent': item.abvPercent,
          if (item.imageAsset != null) 'imageAsset': item.imageAsset,
          'flavorTags': item.flavorTags,
          if (item.grind != null) 'grind': item.grind,
          'recipe': [
            for (final line in item.recipe)
              {
                if (line.ingredientId != null) 'ingredientId': line.ingredientId,
                'name': line.name,
                if (line.amountMl != null) 'amountMl': line.amountMl,
                if (line.amountLabel != null) 'amountLabel': line.amountLabel,
                'isBase': line.isBase,
              },
          ],
          'steps': item.steps,
        },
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
    categories: [
      for (final item
          in (json['categories'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        BackupUserCategory(
          id: item['id'] as String,
          domain: item['domain'] as String,
          name: item['name'] as String,
          sortOrder: item['sortOrder'] as int? ?? 0,
          coverAsset: item['coverAsset'] as String?,
        ),
    ],
    ingredients: [
      for (final item
          in (json['ingredients'] as List? ?? const [])
              .cast<Map<String, dynamic>>())
        BackupUserIngredient(
          id: item['id'] as String,
          kind: item['kind'] as String,
          name: item['name'] as String,
          origin: item['origin'] as String?,
          summary: item['summary'] as String? ?? '',
          body: item['body'] as String? ?? '',
          flavorTags: _asStringList(item['flavorTags']),
          methods: _asStringList(item['methods']),
          imageAsset: item['imageAsset'] as String?,
        ),
    ],
    drinks: [
      for (final item
          in (json['drinks'] as List? ?? const []).cast<Map<String, dynamic>>())
        BackupUserDrink(
          id: item['id'] as String,
          domain: item['domain'] as String,
          categoryId: item['categoryId'] as String,
          nameZh: item['nameZh'] as String,
          nameEn: item['nameEn'] as String?,
          summary: item['summary'] as String? ?? '',
          intro: item['intro'] as String? ?? '',
          abvPercent: (item['abvPercent'] as num?)?.toDouble(),
          imageAsset: item['imageAsset'] as String?,
          flavorTags: _asStringList(item['flavorTags']),
          grind: item['grind'] as String?,
          recipe: [
            for (final line
                in (item['recipe'] as List? ?? const [])
                    .cast<Map<String, dynamic>>())
              RecipeLine(
                ingredientId: line['ingredientId'] as String?,
                name: line['name'] as String,
                amountMl: (line['amountMl'] as num?)?.toDouble(),
                amountLabel: line['amountLabel'] as String?,
                isBase: line['isBase'] as bool? ?? false,
              ),
          ],
          steps: _asStringList(item['steps']),
        ),
    ],
  );
}

List<String> _asStringList(Object? value) {
  if (value is List) return value.map((e) => e.toString()).toList();
  return const [];
}

String prettyBackup(BackupPayload payload) =>
    const JsonEncoder.withIndent('  ').convert(backupToJson(payload));
