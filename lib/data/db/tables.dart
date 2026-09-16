import 'package:drift/drift.dart';

class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get domain => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer()();
  TextColumn get coverAsset => text().nullable()();
  IntColumn get seedVersion => integer()();
  /// 数据来源：seed 种子，user 用户自建。
  TextColumn get source => text().withDefault(const Constant('seed'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Ingredients extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get name => text()();
  TextColumn get origin => text().nullable()();
  TextColumn get summary => text()();
  TextColumn get body => text()();
  TextColumn get flavorTags => text().withDefault(const Constant('[]'))();
  TextColumn get methods => text().withDefault(const Constant('[]'))();
  TextColumn get imageAsset => text().nullable()();
  IntColumn get seedVersion => integer()();
  /// 数据来源：seed 种子，user 用户自建。
  TextColumn get source => text().withDefault(const Constant('seed'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Drinks extends Table {
  TextColumn get id => text()();
  TextColumn get domain => text()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get nameZh => text()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get summary => text()();
  TextColumn get intro => text()();
  RealColumn get abvPercent => real().nullable()();
  IntColumn get featured => integer().withDefault(const Constant(0))();
  TextColumn get imageAsset => text().nullable()();
  TextColumn get tips => text().nullable()();
  TextColumn get flavorTags => text().withDefault(const Constant('[]'))();

  /// 咖啡研磨度，酒为空。
  TextColumn get grind => text().nullable()();
  IntColumn get retired => integer().withDefault(const Constant(0))();
  IntColumn get seedVersion => integer()();
  /// 数据来源：seed 种子，user 用户自建。
  TextColumn get source => text().withDefault(const Constant('seed'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class DrinkIngredients extends Table {
  TextColumn get drinkId => text().references(Drinks, #id)();
  TextColumn get ingredientId => text().nullable()();
  TextColumn get name => text()();
  RealColumn get amountMl => real().nullable()();
  TextColumn get amountLabel => text().nullable()();
  IntColumn get sortOrder => integer()();
  IntColumn get isBase => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {drinkId, sortOrder};
}

class DrinkSteps extends Table {
  TextColumn get drinkId => text().references(Drinks, #id)();
  IntColumn get sortOrder => integer()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {drinkId, sortOrder};
}

class FlavorNotes extends Table {
  TextColumn get drinkId => text().references(Drinks, #id)();
  TextColumn get axis => text()();
  TextColumn get label => text()();
  IntColumn get value => integer()();
  IntColumn get sortOrder => integer()();

  @override
  Set<Column<Object>> get primaryKey => {drinkId, axis};
}

class Favorites extends Table {
  TextColumn get drinkId => text().references(Drinks, #id)();
  IntColumn get createdAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {drinkId};
}

class MenuItems extends Table {
  TextColumn get drinkId => text().references(Drinks, #id)();
  TextColumn get domain => text()();
  IntColumn get sortOrder => integer()();
  IntColumn get createdAt => integer()();
  TextColumn get price => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {drinkId};
}

class DrinkViews extends Table {
  TextColumn get drinkId => text().references(Drinks, #id)();
  IntColumn get viewedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {drinkId};
}

class AppSettingsRows extends Table {
  IntColumn get id => integer()();
  TextColumn get themeMode => text()();
  TextColumn get domainMode => text()();
  IntColumn get dayStartMinutes => integer()();
  IntColumn get nightStartMinutes => integer()();
  TextColumn get volumeUnit => text()();
  IntColumn get notifyDomainSwitch => integer()();
  IntColumn get atlasColumns => integer().withDefault(const Constant(2))();
  TextColumn get priceCurrency => text().withDefault(const Constant('cny'))();

  @override
  String get tableName => 'app_settings';

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SeedMeta extends Table {
  IntColumn get id => integer()();
  IntColumn get catalogVersion => integer()();
  IntColumn get importedAt => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
