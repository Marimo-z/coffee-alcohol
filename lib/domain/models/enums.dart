/// 领域枚举：板块、外观、容量单位。
enum DrinkDomain { coffee, alcohol }

enum ThemePref { light, dark, followTime }

enum DomainPref { coffee, alcohol, followTime }

enum VolumeUnit { ml, oz }

enum IngredientKind { spirit, bean }

/// 菜单价格货币，存储 ISO 代码。
enum PriceCurrency {
  cny,
  usd,
  eur,
  gbp,
  jpy,
  hkd,
  twd,
  krw,
  sgd,
  aud,
  cad,
  chf,
  thb,
}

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

extension PriceCurrencyX on PriceCurrency {
  String get storage => name;

  String get symbol => switch (this) {
    PriceCurrency.cny => '¥',
    PriceCurrency.usd => '\$',
    PriceCurrency.eur => '€',
    PriceCurrency.gbp => '£',
    PriceCurrency.jpy => '¥',
    PriceCurrency.hkd => 'HK\$',
    PriceCurrency.twd => 'NT\$',
    PriceCurrency.krw => '₩',
    PriceCurrency.sgd => 'S\$',
    PriceCurrency.aud => 'A\$',
    PriceCurrency.cad => 'C\$',
    PriceCurrency.chf => 'CHF',
    PriceCurrency.thb => '฿',
  };

  String get label => switch (this) {
    PriceCurrency.cny => '人民币',
    PriceCurrency.usd => '美元',
    PriceCurrency.eur => '欧元',
    PriceCurrency.gbp => '英镑',
    PriceCurrency.jpy => '日元',
    PriceCurrency.hkd => '港元',
    PriceCurrency.twd => '新台币',
    PriceCurrency.krw => '韩元',
    PriceCurrency.sgd => '新加坡元',
    PriceCurrency.aud => '澳元',
    PriceCurrency.cad => '加元',
    PriceCurrency.chf => '瑞士法郎',
    PriceCurrency.thb => '泰铢',
  };

  String get menuLabel => '$symbol  $label';

  static PriceCurrency fromStorage(String? value) {
    for (final item in PriceCurrency.values) {
      if (item.storage == value) return item;
    }
    return PriceCurrency.cny;
  }
}
