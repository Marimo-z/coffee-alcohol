import 'package:ca_app/core/format.dart';
import 'package:ca_app/core/update/app_update_checker.dart';
import 'package:ca_app/data/backup/backup_service.dart';
import 'package:ca_app/domain/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ml 转 oz 保留一位', () {
    expect(formatAmount(30, null, VolumeUnit.oz), '1.0 oz');
    expect(formatAmount(30, null, VolumeUnit.ml), '30 ml');
    expect(formatAmount(null, '1 片', VolumeUnit.ml), '1 片');
  });

  test('特调咖啡豆用量补 g', () {
    expect(normalizeBeanAmount('18'), '18 g');
    expect(normalizeBeanAmount('18.5'), '18.5 g');
    expect(normalizeBeanAmount('18 g'), '18 g');
    expect(normalizeBeanAmount(''), '');
    expect(beanAmountForEditor('18 g'), '18');
    expect(beanAmountForEditor('18克'), '18');
  });

  test('备份 JSON 往返', () {
    final payload = BackupPayload(
      exportedAt: DateTime.parse('2026-09-15T12:00:00.000'),
      settings: const AppSettings(
        themeMode: ThemePref.dark,
        domainMode: DomainPref.coffee,
        dayStartMinutes: 420,
        nightStartMinutes: 1080,
        volumeUnit: VolumeUnit.oz,
        notifyDomainSwitch: false,
        atlasColumns: 1,
        priceCurrency: PriceCurrency.usd,
      ),
      favorites: [(drinkId: 'drink_negroni', createdAt: 1)],
      menuItems: [
        (drinkId: 'drink_americano', sortOrder: 0, createdAt: 2, price: '28'),
      ],
    );
    final parsed = backupFromJson(backupToJson(payload));
    expect(parsed.settings.themeMode, ThemePref.dark);
    expect(parsed.settings.atlasColumns, 1);
    expect(parsed.settings.priceCurrency, PriceCurrency.usd);
    expect(parsed.favorites.single.drinkId, 'drink_negroni');
    expect(parsed.menuItems.single.drinkId, 'drink_americano');
    expect(parsed.menuItems.single.price, '28');
  });

  test('备份可带上用户特调', () {
    final payload = BackupPayload(
      exportedAt: DateTime.parse('2026-09-16T12:00:00.000'),
      settings: const AppSettings(
        themeMode: ThemePref.light,
        domainMode: DomainPref.coffee,
        dayStartMinutes: 420,
        nightStartMinutes: 1080,
        volumeUnit: VolumeUnit.ml,
        notifyDomainSwitch: false,
      ),
      favorites: const [],
      menuItems: const [],
      drinks: const [
        BackupUserDrink(
          id: 'drink_user_1',
          domain: 'coffee',
          categoryId: 'cat_user_1',
          nameZh: '自己的手冲',
          summary: '周末',
          intro: '慢一点。',
          flavorTags: ['花香'],
          recipe: [RecipeLine(name: '热水', amountLabel: '250 ml', isBase: false)],
          steps: ['闷蒸'],
        ),
      ],
    );
    final parsed = backupFromJson(backupToJson(payload));
    expect(parsed.drinks.single.nameZh, '自己的手冲');
    expect(parsed.drinks.single.recipe.single.name, '热水');
  });

  test('语义化版本比较', () {
    expect(AppUpdateChecker.isRemoteNewer('1.0.0', '1.0.1'), isTrue);
    expect(AppUpdateChecker.isRemoteNewer('1.0.0', '1.0.0'), isFalse);
    expect(AppUpdateChecker.normalizeVersion('v1.2.0+4'), '1.2.0');
  });

  test('过高备份版本被拒绝', () {
    expect(
      () => backupFromJson({
        'format': 'ca-backup',
        'formatVersion': 99,
        'exportedAt': '2026-09-15T12:00:00.000',
        'settings': {
          'themeMode': 'light',
          'domainMode': 'coffee',
          'dayStartMinutes': 420,
          'nightStartMinutes': 1080,
          'volumeUnit': 'ml',
          'notifyDomainSwitch': false,
          'atlasColumns': 2,
        },
      }),
      throwsFormatException,
    );
  });

  test('菜单按板块分成咖单与酒单', () {
    expect(DrinkDomain.coffee.sheetName, '咖单');
    expect(DrinkDomain.alcohol.sheetName, '酒单');
  });

  test('咖啡与酒都用英文主标题、中文副标题', () {
    const coffee = DrinkSummary(
      id: 'drink_espresso',
      domain: DrinkDomain.coffee,
      categoryId: 'cat_espresso',
      nameZh: '浓缩咖啡',
      nameEn: 'Espresso',
      summary: '短而浓',
      featured: false,
      flavorTags: [],
    );
    const cocktail = DrinkSummary(
      id: 'drink_iba_negroni',
      domain: DrinkDomain.alcohol,
      categoryId: 'cat_unforgettables',
      nameZh: '内格罗尼',
      nameEn: 'Negroni',
      summary: '苦而均衡',
      featured: false,
      flavorTags: [],
    );
    expect(coffee.listTitle, 'Espresso');
    expect(coffee.listSubtitle, '浓缩咖啡');
    expect(cocktail.listTitle, 'Negroni');
    expect(cocktail.listSubtitle, '内格罗尼');
  });

  test('上架价格只允许数字且最多两位小数', () {
    expect(isMenuPriceInput(''), isTrue);
    expect(isMenuPriceInput('28'), isTrue);
    expect(isMenuPriceInput('28.'), isTrue);
    expect(isMenuPriceInput('28.5'), isTrue);
    expect(isMenuPriceInput('28.50'), isTrue);
    expect(isMenuPriceInput('28.501'), isFalse);
    expect(isMenuPriceInput('12.3.4'), isFalse);
    expect(isMenuPriceInput('-1'), isFalse);
    expect(isMenuPriceInput('abc'), isFalse);
    expect(normalizeMenuPrice('28.'), '28');
    expect(normalizeMenuPrice(' 28.50 '), '28.50');
    expect(normalizeMenuPrice(''), isNull);
    expect(normalizeMenuPrice('abc'), isNull);
    expect(formatMenuPrice('28', PriceCurrency.cny), '¥28');
    expect(formatMenuPrice('28', PriceCurrency.usd), r'$28');
  });
}
