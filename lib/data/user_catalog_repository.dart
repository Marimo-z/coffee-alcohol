import 'dart:io';

import 'package:drift/drift.dart';

import '../core/constants.dart';
import '../core/media/ca_media_store.dart';
import '../core/stream_combine.dart';
import '../domain/models/models.dart';
import '../domain/repositories/repositories.dart';
import 'db/app_database.dart';

class DriftUserCatalogRepository implements UserCatalogRepository {
  DriftUserCatalogRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<DrinkSummary>> watchUserDrinks(DrinkDomain domain) {
    final query = _db.select(_db.drinks)
      ..where(
        (t) =>
            t.source.equals(CaConstants.sourceUser) &
            t.retired.equals(0) &
            t.domain.equals(domain.storage),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.id),
      ]);
    return combineLatest3(
      query.watch(),
      _db.select(_db.favorites).watch(),
      _db.select(_db.menuItems).watch(),
      (rows, favs, menu) {
        final favIds = {for (final row in favs) row.drinkId};
        final menuByDrink = {for (final row in menu) row.drinkId: row};
        return [
          for (final row in rows)
            drinkToSummary(
              row,
              isFavorite: favIds.contains(row.id),
              onMenu: menuByDrink.containsKey(row.id),
              menuPrice: menuByDrink[row.id]?.price,
            ),
        ];
      },
    );
  }

  @override
  Future<String> saveUserDrink(UserDrinkDraft draft) async {
    final nameZh = draft.nameZh.trim();
    if (nameZh.isEmpty) {
      throw StateError('请填写中文名');
    }
    if (draft.categoryId.trim().isEmpty) {
      throw StateError('请选择分类');
    }
    final existingId = draft.id;
    if (existingId != null) {
      await _assertUserDrink(existingId);
    }
    final id =
        existingId ??
        '${CaConstants.userDrinkIdPrefix}${DateTime.now().microsecondsSinceEpoch}';
    var imageAsset = draft.imageAsset;
    final pending = draft.pendingImagePath;
    if (pending != null && pending.isNotEmpty) {
      final imported = await CaMediaStore.importImage(
        source: File(pending),
        kind: CaMediaStore.drinks,
        id: id,
      );
      if (imageAsset != imported) {
        await CaMediaStore.deleteIfLocal(imageAsset);
      }
      imageAsset = imported;
    }

    await _db.transaction(() async {
      await _db
          .into(_db.drinks)
          .insertOnConflictUpdate(
            DrinksCompanion(
              id: Value(id),
              domain: Value(draft.domain.storage),
              categoryId: Value(draft.categoryId),
              nameZh: Value(nameZh),
              nameEn: Value(_emptyToNull(draft.nameEn)),
              summary: Value(draft.summary.trim()),
              intro: Value(draft.intro.trim()),
              abvPercent: Value(
                draft.domain == DrinkDomain.alcohol ? draft.abvPercent : null,
              ),
              featured: const Value(0),
              imageAsset: Value(imageAsset),
              tips: const Value(null),
              flavorTags: Value(encodeStringList(draft.flavorTags)),
              grind: Value(
                draft.domain == DrinkDomain.coffee
                    ? _emptyToNull(draft.grind)
                    : null,
              ),
              retired: const Value(0),
              seedVersion: const Value(0),
              source: const Value(CaConstants.sourceUser),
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

      for (var i = 0; i < draft.recipe.length; i++) {
        final line = draft.recipe[i];
        final lineName = line.name.trim();
        if (lineName.isEmpty) continue;
        await _db
            .into(_db.drinkIngredients)
            .insert(
              DrinkIngredientsCompanion.insert(
                drinkId: id,
                ingredientId: Value(line.ingredientId),
                name: lineName,
                amountMl: Value(line.amountMl),
                amountLabel: Value(_emptyToNull(line.amountLabel)),
                sortOrder: i,
                isBase: Value(line.isBase ? 1 : 0),
              ),
            );
      }
      for (var i = 0; i < draft.steps.length; i++) {
        final body = draft.steps[i].trim();
        if (body.isEmpty) continue;
        await _db
            .into(_db.drinkSteps)
            .insert(
              DrinkStepsCompanion.insert(
                drinkId: id,
                sortOrder: i + 1,
                body: body,
              ),
            );
      }
    });
    await _db.rebuildFts();
    return id;
  }

  @override
  Future<void> deleteUserDrink(String id) async {
    final row = await _assertUserDrink(id);
    await _db.transaction(() async {
      await (_db.delete(
        _db.favorites,
      )..where((t) => t.drinkId.equals(id))).go();
      await (_db.delete(
        _db.menuItems,
      )..where((t) => t.drinkId.equals(id))).go();
      await (_db.delete(
        _db.drinkViews,
      )..where((t) => t.drinkId.equals(id))).go();
      await (_db.delete(
        _db.drinkIngredients,
      )..where((t) => t.drinkId.equals(id))).go();
      await (_db.delete(
        _db.drinkSteps,
      )..where((t) => t.drinkId.equals(id))).go();
      await (_db.delete(
        _db.flavorNotes,
      )..where((t) => t.drinkId.equals(id))).go();
      await (_db.delete(_db.drinks)..where((t) => t.id.equals(id))).go();
    });
    await CaMediaStore.deleteIfLocal(row.imageAsset);
    await _db.rebuildFts();
  }

  @override
  Future<String> saveUserCategory(UserCategoryDraft draft) async {
    final name = draft.name.trim();
    if (name.isEmpty) throw StateError('请填写分类名');
    final existingId = draft.id;
    if (existingId != null) await _assertUserCategory(existingId);
    final id =
        existingId ??
        '${CaConstants.userCategoryIdPrefix}${DateTime.now().microsecondsSinceEpoch}';
    var cover = draft.coverAsset;
    final pending = draft.pendingImagePath;
    if (pending != null && pending.isNotEmpty) {
      final imported = await CaMediaStore.importImage(
        source: File(pending),
        kind: CaMediaStore.categories,
        id: id,
      );
      if (cover != imported) await CaMediaStore.deleteIfLocal(cover);
      cover = imported;
    }
    final maxOrder = await (_db.select(
      _db.categories,
    )..where((t) => t.domain.equals(draft.domain.storage))).get().then(
      (rows) => rows.isEmpty
          ? -1
          : rows.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b),
    );
    final existing = existingId == null
        ? null
        : await (_db.select(
            _db.categories,
          )..where((t) => t.id.equals(existingId))).getSingleOrNull();
    await _db
        .into(_db.categories)
        .insertOnConflictUpdate(
          CategoriesCompanion(
            id: Value(id),
            domain: Value(draft.domain.storage),
            name: Value(name),
            sortOrder: Value(existing?.sortOrder ?? (maxOrder + 1)),
            coverAsset: Value(cover),
            seedVersion: const Value(0),
            source: const Value(CaConstants.sourceUser),
          ),
        );
    return id;
  }

  @override
  Future<void> deleteUserCategory(String id) async {
    final row = await _assertUserCategory(id);
    final used = await (_db.select(
      _db.drinks,
    )..where((t) => t.categoryId.equals(id) & t.retired.equals(0))).get();
    if (used.isNotEmpty) {
      throw StateError('还有 ${used.length} 款饮品在用这个分类');
    }
    await (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();
    await CaMediaStore.deleteIfLocal(row.coverAsset);
  }

  @override
  Future<void> reorderCategories(DrinkDomain domain, List<String> ids) async {
    await _db.transaction(() async {
      for (var i = 0; i < ids.length; i++) {
        await (_db.update(_db.categories)
              ..where(
                (t) =>
                    t.id.equals(ids[i]) &
                    t.domain.equals(domain.storage),
              ))
            .write(CategoriesCompanion(sortOrder: Value(i)));
      }
    });
  }

  @override
  Future<String> saveUserIngredient(UserIngredientDraft draft) async {
    final name = draft.name.trim();
    if (name.isEmpty) throw StateError('请填写名称');
    final existingId = draft.id;
    if (existingId != null) await _assertUserIngredient(existingId);
    final id =
        existingId ??
        '${CaConstants.userIngredientIdPrefix}${DateTime.now().microsecondsSinceEpoch}';
    var image = draft.imageAsset;
    final pending = draft.pendingImagePath;
    if (pending != null && pending.isNotEmpty) {
      final imported = await CaMediaStore.importImage(
        source: File(pending),
        kind: CaMediaStore.ingredients,
        id: id,
      );
      if (image != imported) await CaMediaStore.deleteIfLocal(image);
      image = imported;
    }
    await _db
        .into(_db.ingredients)
        .insertOnConflictUpdate(
          IngredientsCompanion(
            id: Value(id),
            kind: Value(draft.kind.name),
            name: Value(name),
            origin: Value(_emptyToNull(draft.origin)),
            summary: Value(draft.summary.trim()),
            body: Value(draft.body.trim()),
            flavorTags: Value(encodeStringList(draft.flavorTags)),
            methods: Value(encodeStringList(draft.methods)),
            imageAsset: Value(image),
            seedVersion: const Value(0),
            source: const Value(CaConstants.sourceUser),
          ),
        );
    return id;
  }

  @override
  Future<void> deleteUserIngredient(String id) async {
    final row = await _assertUserIngredient(id);
    final used = await (_db.select(
      _db.drinkIngredients,
    )..where((t) => t.ingredientId.equals(id))).get();
    if (used.isNotEmpty) {
      throw StateError('还有特调在用这支原料');
    }
    await (_db.delete(_db.ingredients)..where((t) => t.id.equals(id))).go();
    await CaMediaStore.deleteIfLocal(row.imageAsset);
  }

  Future<Drink> _assertUserDrink(String id) async {
    final row = await (_db.select(
      _db.drinks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.source != CaConstants.sourceUser) {
      throw StateError('只能改自己的特调');
    }
    return row;
  }

  Future<Category> _assertUserCategory(String id) async {
    final row = await (_db.select(
      _db.categories,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.source != CaConstants.sourceUser) {
      throw StateError('种子分类不能改');
    }
    return row;
  }

  Future<Ingredient> _assertUserIngredient(String id) async {
    final row = await (_db.select(
      _db.ingredients,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null || row.source != CaConstants.sourceUser) {
      throw StateError('种子原料不能改');
    }
    return row;
  }
}

String? _emptyToNull(String? value) {
  final text = value?.trim() ?? '';
  return text.isEmpty ? null : text;
}
