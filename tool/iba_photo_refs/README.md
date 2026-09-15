# IBA 参考图（仅本地手绘）

从 [IBA All Cocktails](https://iba-world.com/cocktails/all-cocktails/) 把每杯的官网照片拉到本目录的 `images/`，**文件名与 App 一致**：`drink_iba_{slug}.jpg`（即 `drink.id`），方便对照手绘。

这些照片**不要**拷进 `assets/images/drinks/`，也**不要**提交到 git。App 里用的必须是你自己画的图。

## 用法

在项目根目录：

```bash
python tool/iba_photo_refs/download.py
```

完成后看 `images/`，例如 `drink_iba_alexander.jpg`、`drink_iba_negroni.jpg`。对照表在 `manifest.json`。

已存在的文件会跳过，可重复运行补缺。
