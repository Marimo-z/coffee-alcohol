/// 面向用户的版本说明，最新在前。
class AppReleaseNote {
  const AppReleaseNote({
    required this.version,
    required this.date,
    required this.title,
    required this.highlights,
  });

  final String version;
  final String date;
  final String title;
  final List<String> highlights;
}

abstract final class AppChangelog {
  static const releases = <AppReleaseNote>[
    AppReleaseNote(
      version: '0.1.0',
      date: '2026-09-16',
      title: '日咖夜酒开箱',
      highlights: [
        '白天翻咖啡，夜晚翻酒单；外观和板块分开开关',
        '图鉴、菜单、收藏都在本地，不用账号',
        '可以记下自己的特调，也能加分类、基酒和咖啡豆',
        '档案可导出成 zip，自制图片会一起带走',
      ],
    ),
  ];

  static AppReleaseNote get latest => releases.first;
}
