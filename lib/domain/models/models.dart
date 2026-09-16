import '../models/enums.dart';

export 'enums.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.domain,
    required this.name,
    required this.sortOrder,
    this.coverAsset,
    this.drinkCount = 0,
    this.isUser = false,
  });

  final String id;
  final DrinkDomain domain;
  final String name;
  final int sortOrder;
  final String? coverAsset;
  final int drinkCount;
  final bool isUser;
}

class IngredientItem {
  const IngredientItem({
    required this.id,
    required this.kind,
    required this.name,
    required this.summary,
    required this.body,
    required this.flavorTags,
    required this.methods,
    this.origin,
    this.imageAsset,
    this.isUser = false,
  });

  final String id;
  final IngredientKind kind;
  final String name;
  final String? origin;
  final String summary;
  final String body;
  final List<String> flavorTags;
  final List<String> methods;
  final String? imageAsset;
  final bool isUser;
}

class RecipeLine {
  const RecipeLine({
    required this.name,
    required this.isBase,
    this.ingredientId,
    this.amountMl,
    this.amountLabel,
    this.sortOrder = 0,
  });

  final String? ingredientId;
  final String name;
  final double? amountMl;
  final String? amountLabel;
  final bool isBase;
  final int sortOrder;
}

class FlavorRadarPoint {
  const FlavorRadarPoint({
    required this.axis,
    required this.label,
    required this.value,
  });

  final String axis;
  final String label;
  final int value;
}

class DrinkSummary {
  const DrinkSummary({
    required this.id,
    required this.domain,
    required this.categoryId,
    required this.nameZh,
    required this.summary,
    required this.featured,
    required this.flavorTags,
    this.nameEn,
    this.abvPercent,
    this.imageAsset,
    this.grind,
    this.isUser = false,
    this.isFavorite = false,
    this.onMenu = false,
    this.menuPrice,
  });

  final String id;
  final DrinkDomain domain;
  final String categoryId;
  final String nameZh;
  final String? nameEn;
  final String summary;
  final double? abvPercent;
  final bool featured;
  final String? imageAsset;
  final List<String> flavorTags;

  /// 咖啡研磨度，酒为空。
  final String? grind;

  /// 用户自建特调。
  final bool isUser;
  final bool isFavorite;
  final bool onMenu;
  final String? menuPrice;

  bool get hasEnglishName {
    final en = nameEn;
    return en != null && en.isNotEmpty;
  }

  DrinkSummary copyWith({
    bool? isFavorite,
    bool? onMenu,
    String? menuPrice,
    bool clearMenuPrice = false,
  }) {
    return DrinkSummary(
      id: id,
      domain: domain,
      categoryId: categoryId,
      nameZh: nameZh,
      nameEn: nameEn,
      summary: summary,
      abvPercent: abvPercent,
      featured: featured,
      imageAsset: imageAsset,
      flavorTags: flavorTags,
      grind: grind,
      isUser: isUser,
      isFavorite: isFavorite ?? this.isFavorite,
      onMenu: onMenu ?? this.onMenu,
      menuPrice: clearMenuPrice ? null : (menuPrice ?? this.menuPrice),
    );
  }

  /// 有英文名时用英文作主标题，咖啡与酒同一套。
  String get listTitle {
    final en = nameEn;
    if (en != null && en.isNotEmpty) return en;
    return nameZh;
  }

  /// 鸡尾酒是否来自 IBA 名册。
  bool get isIba => id.startsWith('drink_iba_');

  /// 有英文名时副标题用中文名。
  String get listSubtitle {
    final en = nameEn;
    if (en != null && en.isNotEmpty) return nameZh;
    return summary;
  }
}

/// 用户自建特调的完整配方草稿。
class UserDrinkDraft {
  const UserDrinkDraft({
    this.id,
    required this.domain,
    required this.categoryId,
    required this.nameZh,
    required this.summary,
    required this.intro,
    this.nameEn,
    this.imageAsset,
    this.pendingImagePath,
    this.flavorTags = const [],
    this.recipe = const [],
    this.steps = const [],
    this.grind,
    this.abvPercent,
  });

  final String? id;
  final DrinkDomain domain;
  final String categoryId;
  final String nameZh;
  final String? nameEn;
  final String summary;
  final String intro;
  final String? imageAsset;
  final String? pendingImagePath;
  final List<String> flavorTags;
  final List<RecipeLine> recipe;
  final List<String> steps;
  final String? grind;
  final double? abvPercent;
}

class UserCategoryDraft {
  const UserCategoryDraft({
    this.id,
    required this.domain,
    required this.name,
    this.coverAsset,
    this.pendingImagePath,
  });

  final String? id;
  final DrinkDomain domain;
  final String name;
  final String? coverAsset;
  final String? pendingImagePath;
}

class UserIngredientDraft {
  const UserIngredientDraft({
    this.id,
    required this.kind,
    required this.name,
    required this.summary,
    required this.body,
    this.origin,
    this.imageAsset,
    this.pendingImagePath,
    this.flavorTags = const [],
    this.methods = const [],
  });

  final String? id;
  final IngredientKind kind;
  final String name;
  final String? origin;
  final String summary;
  final String body;
  final String? imageAsset;
  final String? pendingImagePath;
  final List<String> flavorTags;
  final List<String> methods;
}

class DrinkDetail {
  const DrinkDetail({
    required this.summary,
    required this.intro,
    required this.categoryName,
    required this.recipe,
    required this.steps,
    required this.flavorRadar,
    this.tips,
    this.baseIngredientName,
  });

  final DrinkSummary summary;
  final String intro;
  final String categoryName;
  final List<RecipeLine> recipe;
  final List<String> steps;
  final List<FlavorRadarPoint> flavorRadar;
  final String? tips;
  final String? baseIngredientName;
}

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.domainMode,
    required this.dayStartMinutes,
    required this.nightStartMinutes,
    required this.volumeUnit,
    required this.notifyDomainSwitch,
    this.atlasColumns = 2,
    this.priceCurrency = PriceCurrency.cny,
  });

  final ThemePref themeMode;
  final DomainPref domainMode;
  final int dayStartMinutes;
  final int nightStartMinutes;
  final VolumeUnit volumeUnit;
  final bool notifyDomainSwitch;
  final int atlasColumns;
  final PriceCurrency priceCurrency;

  static int normalizeColumns(int? value) => value == 1 ? 1 : 2;

  AppSettings copyWith({
    ThemePref? themeMode,
    DomainPref? domainMode,
    int? dayStartMinutes,
    int? nightStartMinutes,
    VolumeUnit? volumeUnit,
    bool? notifyDomainSwitch,
    int? atlasColumns,
    PriceCurrency? priceCurrency,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      domainMode: domainMode ?? this.domainMode,
      dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
      nightStartMinutes: nightStartMinutes ?? this.nightStartMinutes,
      volumeUnit: volumeUnit ?? this.volumeUnit,
      notifyDomainSwitch: notifyDomainSwitch ?? this.notifyDomainSwitch,
      atlasColumns: atlasColumns ?? this.atlasColumns,
      priceCurrency: priceCurrency ?? this.priceCurrency,
    );
  }
}

class BackupPayload {
  const BackupPayload({
    required this.exportedAt,
    required this.settings,
    required this.favorites,
    required this.menuItems,
    required this.drinkViews,
    this.categories = const [],
    this.ingredients = const [],
    this.drinks = const [],
  });

  final DateTime exportedAt;
  final AppSettings settings;
  final List<({String drinkId, int createdAt})> favorites;
  final List<({String drinkId, int sortOrder, int createdAt, String? price})>
  menuItems;
  final List<({String drinkId, int viewedAt})> drinkViews;
  final List<BackupUserCategory> categories;
  final List<BackupUserIngredient> ingredients;
  final List<BackupUserDrink> drinks;
}

class BackupUserCategory {
  const BackupUserCategory({
    required this.id,
    required this.domain,
    required this.name,
    required this.sortOrder,
    this.coverAsset,
  });

  final String id;
  final String domain;
  final String name;
  final int sortOrder;
  final String? coverAsset;
}

class BackupUserIngredient {
  const BackupUserIngredient({
    required this.id,
    required this.kind,
    required this.name,
    required this.summary,
    required this.body,
    required this.flavorTags,
    required this.methods,
    this.origin,
    this.imageAsset,
  });

  final String id;
  final String kind;
  final String name;
  final String? origin;
  final String summary;
  final String body;
  final List<String> flavorTags;
  final List<String> methods;
  final String? imageAsset;
}

class BackupUserDrink {
  const BackupUserDrink({
    required this.id,
    required this.domain,
    required this.categoryId,
    required this.nameZh,
    required this.summary,
    required this.intro,
    required this.flavorTags,
    required this.recipe,
    required this.steps,
    this.nameEn,
    this.abvPercent,
    this.imageAsset,
    this.grind,
  });

  final String id;
  final String domain;
  final String categoryId;
  final String nameZh;
  final String? nameEn;
  final String summary;
  final String intro;
  final double? abvPercent;
  final String? imageAsset;
  final List<String> flavorTags;
  final String? grind;
  final List<RecipeLine> recipe;
  final List<String> steps;
}

class BackupImportResult {
  const BackupImportResult({required this.ignoredCount});

  final int ignoredCount;
}
