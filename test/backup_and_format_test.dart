import 'package:ca_app/core/format.dart';
import 'package:ca_app/data/backup/backup_service.dart';
import 'package:ca_app/domain/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ml 转 oz 保留一位', () {
    expect(formatAmount(30, null, VolumeUnit.oz), '1.0 oz');
    expect(formatAmount(30, null, VolumeUnit.ml), '30 ml');
    expect(formatAmount(null, '1 片', VolumeUnit.ml), '1 片');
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
      ),
      favorites: [(drinkId: 'drink_negroni', createdAt: 1)],
      menuItems: [(drinkId: 'drink_americano', sortOrder: 0, createdAt: 2)],
      drinkViews: [(drinkId: 'drink_americano', viewedAt: 3)],
    );
    final parsed = backupFromJson(backupToJson(payload));
    expect(parsed.settings.themeMode, ThemePref.dark);
    expect(parsed.settings.atlasColumns, 1);
    expect(parsed.favorites.single.drinkId, 'drink_negroni');
    expect(parsed.menuItems.single.drinkId, 'drink_americano');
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

  test('白天锁定酒板块时副句不叫菜单总称', () {
    final greet = greeting(isNight: false, domain: DrinkDomain.alcohol);
    expect(greet.subtitle, '白日酒');
  });
}
