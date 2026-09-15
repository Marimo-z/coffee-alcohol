# 日咖夜酒（C&A）

完全离线的 Android 饮品图鉴：**白天翻咖啡，夜晚翻酒单**。

应用 ID：`dev.ca.ca_app`。文档见 **[docs/README.md](docs/README.md)**。

## 运行

需要本机 Flutter SDK（开发时使用 Flutter 3.47 / Dart 3.13）：

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

首次在仓库根目录创建工程时请保留 `docs/`。

## 已实现（M0–M3 + 部分 P1）

- 四 Tab：今日 / 图鉴 / 菜单 / 我的
- Drift + 种子图鉴（美式、内格罗尼等）
- 收藏、上架咖单/酒单、拖拽排序
- 外观与板块两套独立开关、时段、ml/oz
- 本地备份导入导出
- 详情风味雷达；时段本地通知（默认关）
