import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/constants.dart';
import '../../domain/models/models.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// 本地 SQLite：图鉴种子 + 用户收藏/菜单/设置。
@DriftDatabase(
  tables: [
    Categories,
    Ingredients,
    Drinks,
    DrinkIngredients,
    DrinkSteps,
    FlavorNotes,
    Favorites,
    MenuItems,
    AppSettingsRows,
    SeedMeta,
  ],
  include: {'drinks_fts.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'ca_app'));

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('''
CREATE VIRTUAL TABLE IF NOT EXISTS drinks_fts USING fts5(
  drink_id UNINDEXED,
  name_zh,
  name_en,
  summary,
  intro,
  flavor_tags,
  tokenize='trigram'
);
''');
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await customStatement(
          'ALTER TABLE app_settings ADD COLUMN atlas_columns INTEGER NOT NULL DEFAULT 2',
        );
      }
      if (from < 3) {
        await customStatement('ALTER TABLE menu_items ADD COLUMN price TEXT');
      }
      if (from < 4) {
        await customStatement(
          "ALTER TABLE app_settings ADD COLUMN price_currency TEXT NOT NULL DEFAULT 'cny'",
        );
      }
      if (from < 5) {
        await customStatement('ALTER TABLE drinks ADD COLUMN grind TEXT');
      }
      if (from < 6) {
        await customStatement(
          "ALTER TABLE drinks ADD COLUMN source TEXT NOT NULL DEFAULT 'seed'",
        );
        await customStatement(
          "ALTER TABLE categories ADD COLUMN source TEXT NOT NULL DEFAULT 'seed'",
        );
        await customStatement(
          "ALTER TABLE ingredients ADD COLUMN source TEXT NOT NULL DEFAULT 'seed'",
        );
      }
      if (from < 7) {
        await customStatement('DROP TABLE IF EXISTS drink_views');
      }
    },
  );

  Future<void> ensureDefaults() async {
    final settings = await (select(
      appSettingsRows,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    if (settings == null) {
      await into(appSettingsRows).insert(
        AppSettingsRowsCompanion.insert(
          id: const Value(1),
          themeMode: ThemePref.followTime.storage,
          domainMode: DomainPref.followTime.storage,
          dayStartMinutes: CaConstants.defaultDayStartMinutes,
          nightStartMinutes: CaConstants.defaultNightStartMinutes,
          volumeUnit: VolumeUnit.ml.storage,
          notifyDomainSwitch: 0,
          atlasColumns: const Value(2),
          priceCurrency: const Value('cny'),
        ),
      );
    }
  }

  Future<int> currentCatalogVersion() async {
    final row = await (select(
      seedMeta,
    )..where((t) => t.id.equals(1))).getSingleOrNull();
    return row?.catalogVersion ?? 0;
  }

  Future<void> rebuildFts() async {
    await customStatement('DELETE FROM drinks_fts');
    final rows = await (select(
      drinks,
    )..where((t) => t.retired.equals(0))).get();
    for (final row in rows) {
      await customStatement(
        'INSERT INTO drinks_fts(drink_id, name_zh, name_en, summary, intro, flavor_tags) VALUES (?, ?, ?, ?, ?, ?)',
        [
          row.id,
          row.nameZh,
          row.nameEn ?? '',
          row.summary,
          row.intro,
          row.flavorTags,
        ],
      );
    }
  }

  Future<List<Drink>> searchDrinks({
    required String domain,
    String query = '',
    String? ingredientId,
    List<String> flavorTags = const [],
    double? minAbv,
    double? maxAbv,
  }) async {
    final like = '%${query.trim()}%';
    final hasQuery = query.trim().isNotEmpty;
    var sql = '''
SELECT d.* FROM drinks d
WHERE d.retired = 0 AND d.domain = ?
''';
    final args = <Variable<Object>>[Variable.withString(domain)];
    if (hasQuery) {
      // 关键词只搜中英文名；简介与风味不参与。不足三字 trigram 匹配不到，名称再补 LIKE。
      sql += '''
AND (
  d.id IN (SELECT drink_id FROM drinks_fts WHERE drinks_fts MATCH ?)
  OR d.name_zh LIKE ? OR IFNULL(d.name_en,'') LIKE ?
)
''';
      args.addAll([
        Variable.withString(_ftsNameMatch(query)),
        Variable.withString(like),
        Variable.withString(like),
      ]);
    }
    if (ingredientId != null) {
      sql +=
          'AND EXISTS (SELECT 1 FROM drink_ingredients di WHERE di.drink_id = d.id AND di.ingredient_id = ?) ';
      args.add(Variable.withString(ingredientId));
    }
    if (maxAbv != null) {
      sql += 'AND IFNULL(d.abv_percent, 0) <= ? ';
      args.add(Variable.withReal(maxAbv));
    }
    if (minAbv != null) {
      sql += 'AND d.abv_percent > ? ';
      args.add(Variable.withReal(minAbv));
    }
    if (flavorTags.isNotEmpty) {
      sql += 'AND (';
      sql += List.filled(
        flavorTags.length,
        'd.flavor_tags LIKE ?',
      ).join(' OR ');
      sql += ') ';
      for (final tag in flavorTags) {
        args.add(Variable.withString('%"$tag"%'));
      }
    }
    sql += 'ORDER BY d.name_zh';
    final rows = await customSelect(
      sql,
      variables: args,
      readsFrom: {drinks},
    ).get();
    return rows.map((row) => drinks.map(row.data)).toList();
  }
}

String _ftsNameMatch(String raw) {
  final q = raw.trim().replaceAll('"', '""');
  return '{name_zh name_en} : "$q"';
}

List<String> decodeStringList(String raw) {
  if (raw.isEmpty) return const [];
  final decoded = jsonDecode(raw);
  if (decoded is List) {
    return decoded.map((e) => e.toString()).toList();
  }
  return const [];
}

String encodeStringList(List<String> values) => jsonEncode(values);

DrinkSummary drinkToSummary(
  Drink row, {
  bool isFavorite = false,
  bool onMenu = false,
  String? menuPrice,
}) {
  return DrinkSummary(
    id: row.id,
    domain: DrinkDomainX.fromStorage(row.domain),
    categoryId: row.categoryId,
    nameZh: row.nameZh,
    nameEn: row.nameEn,
    summary: row.summary,
    abvPercent: row.abvPercent,
    featured: row.featured == 1,
    imageAsset: row.imageAsset,
    flavorTags: decodeStringList(row.flavorTags),
    grind: row.grind,
    isUser: row.source == CaConstants.sourceUser,
    isFavorite: isFavorite,
    onMenu: onMenu,
    menuPrice: menuPrice,
  );
}
