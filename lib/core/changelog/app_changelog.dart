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
      version: '1.0.1',
      date: '2026-12-10',
      title: '源码开源，更新通道合一',
      highlights: [
        '项目开源：检查更新与安装包都走同一个公开仓库',
        '官网与 Releases 集中在 coffee-alcohol',
        '建议从官网重装本版，旧包会连不上已下线的分发仓',
      ],
    ),
    AppReleaseNote(
      version: '1.0.0',
      date: '2026-09-17',
      title: '日咖夜酒来了',
      highlights: [
        '白天翻咖啡，夜晚翻酒单',
        '图鉴、吧台、菜单、收藏、主页，都在底栏',
        '外观和咖啡/酒可以分开选',
        '收藏、排出今晚的单，也可以记下自己的特调',
        '不用登录，备份也在这台手机里完成',
      ],
    ),
  ];

  static AppReleaseNote get latest => releases.first;
}
