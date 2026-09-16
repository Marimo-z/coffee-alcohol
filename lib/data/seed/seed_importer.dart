import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import '../../core/constants.dart';
import '../db/app_database.dart';

/// 首次启动或种子版本升高时 UPSERT 图鉴，不碰收藏/菜单。
class SeedImporter {
  SeedImporter(this._db);

  final AppDatabase _db;

  Future<void> importIfNeeded() async {
    await _db.ensureDefaults();
    final raw = await rootBundle.loadString('assets/seed/catalog.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final version = json['version'] as int;
    final current = await _db.currentCatalogVersion();
    if (current >= version) return;

    final categories = (json['categories'] as List)
        .cast<Map<String, dynamic>>();
    final ingredients = (json['ingredients'] as List)
        .cast<Map<String, dynamic>>();
    final drinks = (json['drinks'] as List).cast<Map<String, dynamic>>();
    final now = DateTime.now().millisecondsSinceEpoch;

    await _db.transaction(() async {
      final incomingDrinkIds = drinks.map((e) => e['id'] as String).toSet();
      final incomingCatIds = categories.map((e) => e['id'] as String).toSet();
      final incomingIngIds = ingredients.map((e) => e['id'] as String).toSet();
      final existingCats = {
        for (final row in await _db.select(_db.categories).get()) row.id: row,
      };

      for (final item in categories) {
        final id = item['id'] as String;
        final existing = existingCats[id];
        await _db
            .into(_db.categories)
            .insertOnConflictUpdate(
              CategoriesCompanion(
                id: Value(id),
                domain: Value(item['domain'] as String),
                name: Value(item['name'] as String),
                sortOrder: Value(
                  existing?.sortOrder ?? item['sortOrder'] as int,
                ),
                coverAsset: Value(item['coverAsset'] as String?),
                seedVersion: Value(version),
                source: const Value(CaConstants.sourceSeed),
              ),
            );
      }
      for (final item in ingredients) {
        await _db
            .into(_db.ingredients)
            .insertOnConflictUpdate(
              IngredientsCompanion(
                id: Value(item['id'] as String),
                kind: Value(item['kind'] as String),
                name: Value(item['name'] as String),
                origin: Value(item['origin'] as String?),
                summary: Value(item['summary'] as String),
                body: Value(item['body'] as String),
                flavorTags: Value(
                  encodeStringList(_asStringList(item['flavorTags'])),
                ),
                methods: Value(
                  encodeStringList(_asStringList(item['methods'])),
                ),
                imageAsset: Value(item['imageAsset'] as String?),
                seedVersion: Value(version),
                source: const Value(CaConstants.sourceSeed),
              ),
            );
      }
      for (final item in drinks) {
        final id = item['id'] as String;
        await _db
            .into(_db.drinks)
            .insertOnConflictUpdate(
              DrinksCompanion(
                id: Value(id),
                domain: Value(item['domain'] as String),
                categoryId: Value(item['categoryId'] as String),
                nameZh: Value(item['nameZh'] as String),
                nameEn: Value(item['nameEn'] as String?),
                summary: Value(item['summary'] as String),
                intro: Value(item['intro'] as String),
                abvPercent: Value((item['abvPercent'] as num?)?.toDouble()),
                featured: Value((item['featured'] as bool? ?? false) ? 1 : 0),
                imageAsset: Value(item['imageAsset'] as String?),
                tips: Value(item['tips'] as String?),
                flavorTags: Value(
                  encodeStringList(_asStringList(item['flavorTags'])),
                ),
                grind: Value(item['grind'] as String?),
                retired: const Value(0),
                seedVersion: Value(version),
                source: const Value(CaConstants.sourceSeed),
              ),
            );
        await (_db.delete(
          _db.drinkIngredients,
        )..where((t) => t.drinkId.equals(id))).go();
        await (_db.delete(
          _db.drinkSteps,
        )..where((t) => t.drinkId.equals(id))).go();
        await (_db.delete(
          _db.flavorNotes,
        )..where((t) => t.drinkId.equals(id))).go();

        final recipe = (item['recipe'] as List).cast<Map<String, dynamic>>();
        for (var i = 0; i < recipe.length; i++) {
          final line = recipe[i];
          await _db
              .into(_db.drinkIngredients)
              .insert(
                DrinkIngredientsCompanion.insert(
                  drinkId: id,
                  ingredientId: Value(line['ingredientId'] as String?),
                  name: line['name'] as String,
                  amountMl: Value((line['amountMl'] as num?)?.toDouble()),
                  amountLabel: Value(line['amountLabel'] as String?),
                  sortOrder: i,
                  isBase: Value((line['isBase'] as bool? ?? false) ? 1 : 0),
                ),
              );
        }
        final steps = (item['steps'] as List).cast<String>();
        for (var i = 0; i < steps.length; i++) {
          await _db
              .into(_db.drinkSteps)
              .insert(
                DrinkStepsCompanion.insert(
                  drinkId: id,
                  sortOrder: i + 1,
                  body: steps[i],
                ),
              );
        }
        final radar = (item['flavorRadar'] as List? ?? const [])
            .cast<Map<String, dynamic>>();
        for (var i = 0; i < radar.length; i++) {
          final note = radar[i];
          await _db
              .into(_db.flavorNotes)
              .insert(
                FlavorNotesCompanion.insert(
                  drinkId: id,
                  axis: note['axis'] as String,
                  label: note['label'] as String,
                  value: note['value'] as int,
                  sortOrder: i,
                ),
              );
        }
      }

      final existingDrinks = await _db.select(_db.drinks).get();
      for (final row in existingDrinks) {
        if (row.source == CaConstants.sourceUser) continue;
        if (incomingDrinkIds.contains(row.id)) continue;
        final favored = await (_db.select(
          _db.favorites,
        )..where((t) => t.drinkId.equals(row.id))).getSingleOrNull();
        final listed = await (_db.select(
          _db.menuItems,
        )..where((t) => t.drinkId.equals(row.id))).getSingleOrNull();
        if (favored != null || listed != null) {
          await (_db.update(_db.drinks)..where((t) => t.id.equals(row.id)))
              .write(const DrinksCompanion(retired: Value(1)));
        } else {
          await (_db.delete(
            _db.drinkIngredients,
          )..where((t) => t.drinkId.equals(row.id))).go();
          await (_db.delete(
            _db.drinkSteps,
          )..where((t) => t.drinkId.equals(row.id))).go();
          await (_db.delete(
            _db.flavorNotes,
          )..where((t) => t.drinkId.equals(row.id))).go();
          await (_db.delete(
            _db.drinks,
          )..where((t) => t.id.equals(row.id))).go();
        }
      }

      final remainingDrinks = await _db.select(_db.drinks).get();
      final usedCatIds = {for (final row in remainingDrinks) row.categoryId};
      final leftoverCats = await _db.select(_db.categories).get();
      for (final row in leftoverCats) {
        if (row.source == CaConstants.sourceUser) continue;
        if (incomingCatIds.contains(row.id)) continue;
        if (usedCatIds.contains(row.id)) continue;
        await (_db.delete(
          _db.categories,
        )..where((t) => t.id.equals(row.id))).go();
      }
      final usedIngIds = {
        for (final line in await _db.select(_db.drinkIngredients).get())
          if (line.ingredientId != null) line.ingredientId!,
      };
      final leftoverIngs = await _db.select(_db.ingredients).get();
      for (final row in leftoverIngs) {
        if (row.source == CaConstants.sourceUser) continue;
        if (incomingIngIds.contains(row.id)) continue;
        if (usedIngIds.contains(row.id)) continue;
        await (_db.delete(
          _db.ingredients,
        )..where((t) => t.id.equals(row.id))).go();
      }

      await _db
          .into(_db.seedMeta)
          .insertOnConflictUpdate(
            SeedMetaCompanion(
              id: const Value(1),
              catalogVersion: Value(version),
              importedAt: Value(now),
            ),
          );
    });

    await _db.rebuildFts();
  }
}

List<String> _asStringList(Object? value) {
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return const [];
}
