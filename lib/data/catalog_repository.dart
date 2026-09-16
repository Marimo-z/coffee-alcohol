import 'package:drift/drift.dart';

import '../../core/constants.dart';
import '../../core/format.dart';
import '../../core/stream_combine.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/repositories.dart';
import 'db/app_database.dart';

class DriftCatalogRepository implements CatalogRepository {
  DriftCatalogRepository(this._db);

  final AppDatabase _db;

  Future<List<DrinkSummary>> _mapDrinks(List<Drink> rows) async {
    final favs = await _db.select(_db.favorites).get();
    final menu = await _db.select(_db.menuItems).get();
    return _summariesFrom(rows, favs, menu);
  }

  List<DrinkSummary> _summariesFrom(
    List<Drink> rows,
    List<Favorite> favs,
    List<MenuItem> menu,
  ) {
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
  }

  @override
  Future<List<DrinkSummary>> listDrinks(
    DrinkDomain domain, {
    String? categoryId,
  }) async {
    final query = _db.select(_db.drinks)
      ..where((t) => t.retired.equals(0) & t.domain.equals(domain.storage));
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.nameEn),
      (t) => OrderingTerm.asc(t.nameZh),
    ]);
    return _mapDrinks(await query.get());
  }

  @override
  Stream<List<DrinkSummary>> watchDrinks(
    DrinkDomain domain, {
    String? categoryId,
  }) {
    final query = _db.select(_db.drinks)
      ..where((t) => t.retired.equals(0) & t.domain.equals(domain.storage));
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    query.orderBy([
      (t) => OrderingTerm.asc(t.nameEn),
      (t) => OrderingTerm.asc(t.nameZh),
    ]);
    return combineLatest3(
      query.watch(),
      _db.select(_db.favorites).watch(),
      _db.select(_db.menuItems).watch(),
      _summariesFrom,
    );
  }

  @override
  Future<List<DrinkSummary>> featured(DrinkDomain domain) async {
    final query = _db.select(_db.drinks)
      ..where(
        (t) =>
            t.retired.equals(0) &
            t.domain.equals(domain.storage) &
            t.featured.equals(1),
      )
      ..limit(8);
    return _mapDrinks(await query.get());
  }

  @override
  Future<List<DrinkSummary>> recentViews() async {
    final views = await (_db.select(
      _db.drinkViews,
    )..orderBy([(t) => OrderingTerm.desc(t.viewedAt)])).get();
    if (views.isEmpty) return const [];
    final ids = views.map((e) => e.drinkId).toList();
    final drinks = await (_db.select(
      _db.drinks,
    )..where((t) => t.id.isIn(ids) & t.retired.equals(0))).get();
    final byId = {for (final d in drinks) d.id: d};
    final ordered = [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
    return _mapDrinks(ordered);
  }

  @override
  Stream<List<DrinkSummary>> watchRecentViews() {
    return combineLatest4(
      (_db.select(
        _db.drinkViews,
      )..orderBy([(t) => OrderingTerm.desc(t.viewedAt)])).watch(),
      (_db.select(_db.drinks)..where((t) => t.retired.equals(0))).watch(),
      _db.select(_db.favorites).watch(),
      _db.select(_db.menuItems).watch(),
      (views, drinks, favs, menu) {
        final byId = {for (final drink in drinks) drink.id: drink};
        final ordered = [
          for (final view in views)
            if (byId[view.drinkId] != null) byId[view.drinkId]!,
        ];
        return _summariesFrom(ordered, favs, menu);
      },
    );
  }

  @override
  Future<List<CategoryItem>> listCategories(DrinkDomain domain) async {
    final cats =
        await (_db.select(_db.categories)
              ..where((t) => t.domain.equals(domain.storage))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final drinks = await (_db.select(
      _db.drinks,
    )..where((t) => t.retired.equals(0))).get();
    return _mapCategories(domain, cats, drinks);
  }

  List<CategoryItem> _mapCategories(
    DrinkDomain domain,
    List<Category> cats,
    List<Drink> drinks,
  ) {
    final counts = <String, int>{};
    for (final drink in drinks) {
      if (drink.retired != 0 || drink.domain != domain.storage) continue;
      counts[drink.categoryId] = (counts[drink.categoryId] ?? 0) + 1;
    }
    return [
      for (final cat in cats)
        CategoryItem(
          id: cat.id,
          domain: domain,
          name: cat.name,
          sortOrder: cat.sortOrder,
          coverAsset: cat.coverAsset,
          drinkCount: counts[cat.id] ?? 0,
          isUser: cat.source == CaConstants.sourceUser,
        ),
    ];
  }

  @override
  Stream<List<CategoryItem>> watchCategories(DrinkDomain domain) {
    return combineLatest2(
      (_db.select(_db.categories)
            ..where((t) => t.domain.equals(domain.storage))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch(),
      (_db.select(_db.drinks)..where((t) => t.retired.equals(0))).watch(),
      (cats, drinks) => _mapCategories(domain, cats, drinks),
    );
  }

  @override
  Future<List<IngredientItem>> listIngredients(IngredientKind kind) async {
    final rows = await (_db.select(
      _db.ingredients,
    )..where((t) => t.kind.equals(kind.name))).get();
    rows.sort((a, b) => a.name.compareTo(b.name));
    return rows.map(_mapIngredient).toList();
  }

  @override
  Stream<List<IngredientItem>> watchIngredients(IngredientKind kind) {
    return (_db.select(_db.ingredients)
          ..where((t) => t.kind.equals(kind.name)))
        .watch()
        .map((rows) {
          final copy = [...rows]..sort((a, b) => a.name.compareTo(b.name));
          return copy.map(_mapIngredient).toList();
        });
  }

  @override
  Future<IngredientItem?> ingredientById(String id) async {
    final row = await (_db.select(
      _db.ingredients,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _mapIngredient(row);
  }

  @override
  Stream<IngredientItem?> watchIngredientById(String id) {
    return (_db.select(_db.ingredients)..where((t) => t.id.equals(id)))
        .watch()
        .map((rows) => rows.isEmpty ? null : _mapIngredient(rows.first));
  }

  IngredientItem _mapIngredient(Ingredient row) {
    return IngredientItem(
      id: row.id,
      kind: row.kind == 'bean' ? IngredientKind.bean : IngredientKind.spirit,
      name: row.name,
      origin: row.origin,
      summary: row.summary,
      body: row.body,
      flavorTags: decodeStringList(row.flavorTags),
      methods: decodeStringList(row.methods),
      imageAsset: row.imageAsset,
      isUser: row.source == CaConstants.sourceUser,
    );
  }

  @override
  Future<List<DrinkSummary>> drinksUsingIngredient(String ingredientId) async {
    final links = await (_db.select(
      _db.drinkIngredients,
    )..where((t) => t.ingredientId.equals(ingredientId))).get();
    final ids = links.map((e) => e.drinkId).toSet().toList();
    if (ids.isEmpty) return const [];
    final rows = await (_db.select(
      _db.drinks,
    )..where((t) => t.id.isIn(ids) & t.retired.equals(0))).get();
    return _mapDrinks(rows);
  }

  @override
  Future<DrinkDetail?> drinkDetail(String id) async {
    final row = await (_db.select(
      _db.drinks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    final cat = await (_db.select(
      _db.categories,
    )..where((t) => t.id.equals(row.categoryId))).getSingleOrNull();
    final recipeRows =
        await (_db.select(_db.drinkIngredients)
              ..where((t) => t.drinkId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final steps =
        await (_db.select(_db.drinkSteps)
              ..where((t) => t.drinkId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final notes =
        await (_db.select(_db.flavorNotes)
              ..where((t) => t.drinkId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final mapped = await _mapDrinks([row]);
    String? base;
    for (final line in recipeRows) {
      if (line.isBase == 1) {
        base = line.name;
        break;
      }
    }
    return DrinkDetail(
      summary: mapped.first,
      intro: row.intro,
      categoryName: cat?.name ?? '',
      recipe: [
        for (final line in recipeRows)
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
      flavorRadar: [
        for (final note in notes)
          FlavorRadarPoint(
            axis: note.axis,
            label: note.label,
            value: note.value,
          ),
      ],
      tips: row.tips,
      baseIngredientName: base,
    );
  }

  @override
  Stream<DrinkDetail?> watchDrinkDetail(String id) {
    return combineLatest3(
      (_db.select(_db.drinks)..where((t) => t.id.equals(id))).watch(),
      _db.select(_db.favorites).watch(),
      _db.select(_db.menuItems).watch(),
      (drinks, favs, menu) => (drinks, favs, menu),
    ).asyncMap((_) => drinkDetail(id));
  }

  @override
  Future<List<DrinkSummary>> search({
    required DrinkDomain domain,
    String query = '',
    String? ingredientId,
    List<String> flavorTags = const [],
    double? minAbv,
    double? maxAbv,
  }) async {
    if (query.trim().isEmpty &&
        ingredientId == null &&
        flavorTags.isEmpty &&
        minAbv == null &&
        maxAbv == null) {
      return const [];
    }
    final rows = await _db.searchDrinks(
      domain: domain.storage,
      query: query,
      ingredientId: ingredientId,
      flavorTags: flavorTags,
      minAbv: minAbv,
      maxAbv: maxAbv,
    );
    return _mapDrinks(rows);
  }

  @override
  Future<List<String>> allFlavorTags(DrinkDomain domain) async {
    final rows =
        await (_db.select(_db.drinks)..where(
              (t) => t.retired.equals(0) & t.domain.equals(domain.storage),
            ))
            .get();
    final tags = <String>{};
    for (final row in rows) {
      tags.addAll(decodeStringList(row.flavorTags));
    }
    final list = tags.toList()..sort();
    return list;
  }

  @override
  Future<void> recordView(String drinkId) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db
        .into(_db.drinkViews)
        .insertOnConflictUpdate(
          DrinkViewsCompanion(drinkId: Value(drinkId), viewedAt: Value(now)),
        );
    final all = await (_db.select(
      _db.drinkViews,
    )..orderBy([(t) => OrderingTerm.desc(t.viewedAt)])).get();
    if (all.length > CaConstants.maxRecentViews) {
      final extra = all.skip(CaConstants.maxRecentViews);
      for (final row in extra) {
        await (_db.delete(
          _db.drinkViews,
        )..where((t) => t.drinkId.equals(row.drinkId))).go();
      }
    }
  }
}

class DriftUserListRepository implements UserListRepository {
  DriftUserListRepository(this._db, this._catalog);

  final AppDatabase _db;
  final CatalogRepository _catalog;

  @override
  Future<List<DrinkSummary>> favorites({DrinkDomain? domain}) async {
    final rows = await (_db.select(
      _db.favorites,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    final result = <DrinkSummary>[];
    for (final row in rows) {
      final detail = await _catalog.drinkDetail(row.drinkId);
      if (detail == null) continue;
      if (domain != null && detail.summary.domain != domain) continue;
      result.add(detail.summary.copyWith(isFavorite: true));
    }
    return result;
  }

  @override
  Stream<List<DrinkSummary>> watchFavorites({DrinkDomain? domain}) {
    return combineLatest3(
      (_db.select(
        _db.favorites,
      )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch(),
      (_db.select(_db.drinks)..where((t) => t.retired.equals(0))).watch(),
      _db.select(_db.menuItems).watch(),
      (favs, drinks, menu) {
        final byId = {for (final drink in drinks) drink.id: drink};
        final menuByDrink = {for (final item in menu) item.drinkId: item};
        final summaries = <DrinkSummary>[];
        for (final fav in favs) {
          final drink = byId[fav.drinkId];
          if (drink == null) continue;
          if (domain != null &&
              DrinkDomainX.fromStorage(drink.domain) != domain)
            continue;
          final listed = menuByDrink[drink.id];
          summaries.add(
            drinkToSummary(
              drink,
              isFavorite: true,
              onMenu: listed != null,
              menuPrice: listed?.price,
            ),
          );
        }
        return summaries;
      },
    );
  }

  @override
  Future<List<DrinkSummary>> menu(DrinkDomain domain) async {
    final rows =
        await (_db.select(_db.menuItems)
              ..where((t) => t.domain.equals(domain.storage))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    final result = <DrinkSummary>[];
    for (final row in rows) {
      final detail = await _catalog.drinkDetail(row.drinkId);
      if (detail == null) continue;
      result.add(detail.summary.copyWith(onMenu: true));
    }
    return result;
  }

  @override
  Stream<List<DrinkSummary>> watchMenu(DrinkDomain domain) {
    return combineLatest3(
      (_db.select(_db.menuItems)
            ..where((t) => t.domain.equals(domain.storage))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch(),
      (_db.select(_db.drinks)..where((t) => t.retired.equals(0))).watch(),
      _db.select(_db.favorites).watch(),
      (items, drinks, favs) {
        final byId = {for (final drink in drinks) drink.id: drink};
        final favIds = {for (final fav in favs) fav.drinkId};
        return [
          for (final item in items)
            if (byId[item.drinkId] != null)
              drinkToSummary(
                byId[item.drinkId]!,
                isFavorite: favIds.contains(item.drinkId),
                onMenu: true,
                menuPrice: item.price,
              ),
        ];
      },
    );
  }

  @override
  Stream<int> watchChanges() {
    var tick = 0;
    return combineLatest2(
      _db.select(_db.favorites).watch(),
      _db.select(_db.menuItems).watch(),
      (_, _) => ++tick,
    );
  }

  @override
  Future<void> toggleFavorite(String drinkId) async {
    final existing = await (_db.select(
      _db.favorites,
    )..where((t) => t.drinkId.equals(drinkId))).getSingleOrNull();
    if (existing == null) {
      await _db
          .into(_db.favorites)
          .insert(
            FavoritesCompanion.insert(
              drinkId: drinkId,
              createdAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
    } else {
      await (_db.delete(
        _db.favorites,
      )..where((t) => t.drinkId.equals(drinkId))).go();
    }
  }

  @override
  Future<void> toggleMenu(String drinkId, {String? price}) async {
    final existing = await (_db.select(
      _db.menuItems,
    )..where((t) => t.drinkId.equals(drinkId))).getSingleOrNull();
    if (existing != null) {
      await (_db.delete(
        _db.menuItems,
      )..where((t) => t.drinkId.equals(drinkId))).go();
      return;
    }
    final drink = await (_db.select(
      _db.drinks,
    )..where((t) => t.id.equals(drinkId))).getSingle();
    final maxOrder =
        await (_db.select(
          _db.menuItems,
        )..where((t) => t.domain.equals(drink.domain))).get().then(
          (rows) => rows.isEmpty
              ? -1
              : rows.map((e) => e.sortOrder).reduce((a, b) => a > b ? a : b),
        );
    final trimmed = normalizeMenuPrice(price);
    await _db
        .into(_db.menuItems)
        .insert(
          MenuItemsCompanion.insert(
            drinkId: drinkId,
            domain: drink.domain,
            sortOrder: maxOrder + 1,
            createdAt: DateTime.now().millisecondsSinceEpoch,
            price: Value(trimmed),
          ),
        );
  }

  @override
  Future<void> reorderMenu(DrinkDomain domain, List<String> drinkIds) async {
    await _db.transaction(() async {
      for (var i = 0; i < drinkIds.length; i++) {
        await (_db.update(_db.menuItems)
              ..where((t) => t.drinkId.equals(drinkIds[i])))
            .write(MenuItemsCompanion(sortOrder: Value(i)));
      }
    });
  }
}

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<AppSettings> load() async {
    await _db.ensureDefaults();
    final row = await (_db.select(
      _db.appSettingsRows,
    )..where((t) => t.id.equals(1))).getSingle();
    return AppSettings(
      themeMode: ThemePrefX.fromStorage(row.themeMode),
      domainMode: DomainPrefX.fromStorage(row.domainMode),
      dayStartMinutes: row.dayStartMinutes,
      nightStartMinutes: row.nightStartMinutes,
      volumeUnit: VolumeUnitX.fromStorage(row.volumeUnit),
      notifyDomainSwitch: row.notifyDomainSwitch == 1,
      atlasColumns: AppSettings.normalizeColumns(row.atlasColumns),
      priceCurrency: PriceCurrencyX.fromStorage(row.priceCurrency),
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _db
        .into(_db.appSettingsRows)
        .insertOnConflictUpdate(
          AppSettingsRowsCompanion(
            id: const Value(1),
            themeMode: Value(settings.themeMode.storage),
            domainMode: Value(settings.domainMode.storage),
            dayStartMinutes: Value(settings.dayStartMinutes),
            nightStartMinutes: Value(settings.nightStartMinutes),
            volumeUnit: Value(settings.volumeUnit.storage),
            notifyDomainSwitch: Value(settings.notifyDomainSwitch ? 1 : 0),
            atlasColumns: Value(
              AppSettings.normalizeColumns(settings.atlasColumns),
            ),
            priceCurrency: Value(settings.priceCurrency.storage),
          ),
        );
  }
}
