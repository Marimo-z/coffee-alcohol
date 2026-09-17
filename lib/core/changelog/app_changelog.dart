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
      version: '1.0.0',
      date: '2026-09-17',
      title: '日咖夜酒正式版',
      highlights: [
        '白天翻咖啡手册，夜晚翻酒吧酒单；外观和板块是两套独立开关',
        '底栏：图鉴、吧台、菜单、收藏、主页；菜单同一页含咖单与酒单',
        '纸色开屏盖住首帧再进入，避免进 App 闪一下',
        '咖啡分类为浓缩、奶咖、手冲、冰咖；吧台含名豆；特调咖啡豆用量用克',
        '酒单为 IBA 公开名册；可自建特调、分类、基酒和咖啡豆',
        '档案可导出 zip，自制图片会一起带走；检查更新只访问 GitHub Releases',
      ],
    ),
  ];

  static AppReleaseNote get latest => releases.first;
}
