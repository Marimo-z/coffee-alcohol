import '../models/models.dart';

/// 图鉴与吧台只读查询。
abstract class CatalogRepository {
  Future<List<DrinkSummary>> listDrinks(
    DrinkDomain domain, {
    String? categoryId,
  });

  Stream<List<DrinkSummary>> watchDrinks(
    DrinkDomain domain, {
    String? categoryId,
  });

  Future<List<DrinkSummary>> featured(DrinkDomain domain);

  Future<List<DrinkSummary>> recentViews();

  Stream<List<DrinkSummary>> watchRecentViews();

  Stream<DrinkDetail?> watchDrinkDetail(String id);

  Future<List<CategoryItem>> listCategories(DrinkDomain domain);

  Stream<List<CategoryItem>> watchCategories(DrinkDomain domain);

  Future<List<IngredientItem>> listIngredients(IngredientKind kind);

  Stream<List<IngredientItem>> watchIngredients(IngredientKind kind);

  Future<IngredientItem?> ingredientById(String id);

  Stream<IngredientItem?> watchIngredientById(String id);

  Future<List<DrinkSummary>> drinksUsingIngredient(String ingredientId);

  Future<DrinkDetail?> drinkDetail(String id);

  /// 关键词走名称 FTS；[minAbv] 为开区间（>），[maxAbv] 为闭区间（<=）。
  Future<List<DrinkSummary>> search({
    required DrinkDomain domain,
    String query = '',
    String? ingredientId,
    List<String> flavorTags = const [],
    double? minAbv,
    double? maxAbv,
  });

  Future<List<String>> allFlavorTags(DrinkDomain domain);

  Future<void> recordView(String drinkId);
}

/// 用户自建特调。
abstract class UserCatalogRepository {
  Stream<List<DrinkSummary>> watchUserDrinks(DrinkDomain domain);

  Future<String> saveUserDrink(UserDrinkDraft draft);

  Future<void> deleteUserDrink(String id);

  Future<String> saveUserCategory(UserCategoryDraft draft);

  Future<void> deleteUserCategory(String id);

  Future<String> saveUserIngredient(UserIngredientDraft draft);

  Future<void> deleteUserIngredient(String id);
}

/// 收藏与菜单（咖单 / 酒单）。
abstract class UserListRepository {
  Future<List<DrinkSummary>> favorites({DrinkDomain? domain});

  Stream<List<DrinkSummary>> watchFavorites({DrinkDomain? domain});

  Future<List<DrinkSummary>> menu(DrinkDomain domain);

  Stream<List<DrinkSummary>> watchMenu(DrinkDomain domain);

  Stream<int> watchChanges();

  Future<void> toggleFavorite(String drinkId);

  Future<void> toggleMenu(String drinkId, {String? price});

  Future<void> reorderMenu(DrinkDomain domain, List<String> drinkIds);
}

/// 外观、板块、时段等设置。
abstract class SettingsRepository {
  Future<AppSettings> load();

  Future<void> save(AppSettings settings);
}

/// 本地 zip 备份：用户档案 + 自制图鉴与图片。
abstract class BackupRepository {
  Future<BackupPayload> export();

  Future<List<int>> exportZipBytes();

  Future<BackupImportResult> importPayload(BackupPayload payload);

  Future<BackupImportResult> importZipBytes(List<int> bytes);

  Future<int> clearCache();
}
