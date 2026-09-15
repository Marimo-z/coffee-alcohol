/// 领域枚举：板块、外观、容量单位。
enum DrinkDomain { coffee, alcohol }

enum ThemePref { light, dark, followTime }

enum DomainPref { coffee, alcohol, followTime }

enum VolumeUnit { ml, oz }

enum IngredientKind { spirit, bean }

extension DrinkDomainX on DrinkDomain {
  String get storage => name;

  String get label => this == DrinkDomain.coffee ? '咖啡' : '酒';

  /// 菜单里按板块分开的那一份。
  String get sheetName => this == DrinkDomain.coffee ? '咖单' : '酒单';

  String get emptySheetMessage =>
      this == DrinkDomain.coffee ? '咖单还是空的。去图鉴上架。' : '今夜还没有酒。去图鉴上架。';

  static DrinkDomain fromStorage(String value) =>
      value == 'alcohol' ? DrinkDomain.alcohol : DrinkDomain.coffee;
}

extension ThemePrefX on ThemePref {
  String get storage => switch (this) {
    ThemePref.light => 'light',
    ThemePref.dark => 'dark',
    ThemePref.followTime => 'followTime',
  };

  static ThemePref fromStorage(String value) => switch (value) {
    'light' => ThemePref.light,
    'dark' => ThemePref.dark,
    _ => ThemePref.followTime,
  };
}

extension DomainPrefX on DomainPref {
  String get storage => switch (this) {
    DomainPref.coffee => 'coffee',
    DomainPref.alcohol => 'alcohol',
    DomainPref.followTime => 'followTime',
  };

  static DomainPref fromStorage(String value) => switch (value) {
    'coffee' => DomainPref.coffee,
    'alcohol' => DomainPref.alcohol,
    _ => DomainPref.followTime,
  };
}

extension VolumeUnitX on VolumeUnit {
  String get storage => name;

  static VolumeUnit fromStorage(String value) =>
      value == 'oz' ? VolumeUnit.oz : VolumeUnit.ml;
}
