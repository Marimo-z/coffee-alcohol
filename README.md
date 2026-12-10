# 日咖夜酒（C&A）

完全离线的 Android 饮品图鉴：**白天翻咖啡，夜晚翻酒单**。

应用 ID：`dev.ca.ca_app`。版本 **1.0.1**。文档见 **[docs/README.md](docs/README.md)**。

官网与安装包：<https://ca.marimo.top/>  
源码与 Releases：<https://github.com/Marimo-z/coffee-alcohol>

## 运行

需要本机 Flutter SDK（开发时使用 Flutter 3.47 / Dart 3.13）：

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## 打包

```bash
flutter build apk --release
copy build\app\outputs\flutter-apk\app-release.apk dist\ca-1.0.1.apk
```

安装包在 **`dist/`**。`build/` 里是编译中间文件，不用管。

## 已实现

- 五 Tab：图鉴 / 吧台 / 菜单 / 收藏 / 主页
- Drift + 种子图鉴（咖啡分类与 IBA 公开酒单）
- 收藏、上架咖单/酒单、拖拽排序
- 外观与板块两套独立开关、时段、ml/oz（咖啡豆用量为 g）
- 本地 zip 备份（含自制图）
- 详情风味雷达；时段本地通知（默认关）
- 纸色开屏，资源就绪后再进入主界面
