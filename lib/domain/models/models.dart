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
  });

  final String id;
  final DrinkDomain domain;
  final String name;
  final int sortOrder;
  final String? coverAsset;
  final int drinkCount;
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
    this.isFavorite = false,
    this.onMenu = false,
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
  final bool isFavorite;
  final bool onMenu;

  DrinkSummary copyWith({bool? isFavorite, bool? onMenu}) {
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
      isFavorite: isFavorite ?? this.isFavorite,
      onMenu: onMenu ?? this.onMenu,
    );
  }

  /// 酒单条目：用英文名作主标题。
  String get listTitle {
    final en = nameEn;
    if (domain == DrinkDomain.alcohol && en != null && en.isNotEmpty) {
      return en;
    }
    return nameZh;
  }

  /// 鸡尾酒是否来自 IBA 名册。
  bool get isIba => id.startsWith('drink_iba_');

  /// 酒类副标题用中文名。
  String get listSubtitle {
    final en = nameEn;
    if (domain == DrinkDomain.alcohol && en != null && en.isNotEmpty) {
      return nameZh;
    }
    return summary;
  }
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
  });

  final ThemePref themeMode;
  final DomainPref domainMode;
  final int dayStartMinutes;
  final int nightStartMinutes;
  final VolumeUnit volumeUnit;
  final bool notifyDomainSwitch;
  final int atlasColumns;

  static int normalizeColumns(int? value) => value == 1 ? 1 : 2;

  AppSettings copyWith({
    ThemePref? themeMode,
    DomainPref? domainMode,
    int? dayStartMinutes,
    int? nightStartMinutes,
    VolumeUnit? volumeUnit,
    bool? notifyDomainSwitch,
    int? atlasColumns,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      domainMode: domainMode ?? this.domainMode,
      dayStartMinutes: dayStartMinutes ?? this.dayStartMinutes,
      nightStartMinutes: nightStartMinutes ?? this.nightStartMinutes,
      volumeUnit: volumeUnit ?? this.volumeUnit,
      notifyDomainSwitch: notifyDomainSwitch ?? this.notifyDomainSwitch,
      atlasColumns: atlasColumns ?? this.atlasColumns,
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
  });

  final DateTime exportedAt;
  final AppSettings settings;
  final List<({String drinkId, int createdAt})> favorites;
  final List<({String drinkId, int sortOrder, int createdAt})> menuItems;
  final List<({String drinkId, int viewedAt})> drinkViews;
}

class BackupImportResult {
  const BackupImportResult({required this.ignoredCount});

  final int ignoredCount;
}
