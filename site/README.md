# 日咖夜酒宣传站（静态页）

本目录是官网源码。线上托管在公开分发仓（与 APK Releases 同仓）：

**https://ca.marimo.top/**

公开仓：https://github.com/Marimo-z/coffee-alcohol-releases

应用仓库保持私有。安装包和 GitHub Pages 官网放在上述公开仓。

## 本地预览

```bash
npx --yes serve site
```

## 更新线上官网

改完本仓库 `site/` 后同步到公开仓：

```powershell
# 在项目根目录执行
$deploy = "$env:TEMP\coffee-alcohol-releases-web"
Remove-Item $deploy -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $deploy | Out-Null
Copy-Item -Recurse -Force site\* $deploy\
New-Item -ItemType File -Force -Path "$deploy\.nojekyll" | Out-Null
Push-Location $deploy
git init -b main
git add -A
git commit -m "deploy: update site"
git remote add origin https://github.com/Marimo-z/coffee-alcohol-releases.git
git push -u origin main --force
Pop-Location
```

注意：`git push --force` 只会更新分支上的网页文件，**不会删除已有 Releases / Tag**。务必带上 `CNAME`，否则 GitHub Pages 会清掉自定义域名。

## 绑定域名

当前域名：`ca.marimo.top`（已写入 `site/CNAME`）。

若需更换：

1. 改 `site/CNAME` 为一行新域名
2. 同步到公开仓
3. DNS：`CNAME` → 主机记录 `ca`，记录值 `marimo-z.github.io`
4. Pages 设置里确认 Custom domain，并勾选 **Enforce HTTPS**

## 可改配置

编辑 `site/main.js` 顶部 `config`：

- `owner` / `repo`：默认 `Marimo-z/coffee-alcohol-releases`
- `apkUrl`：可选直链
- `githubHome`：开发者主页

顶栏可切换明暗主题，色板对齐应用内咖啡手册 / 酒吧酒单。
