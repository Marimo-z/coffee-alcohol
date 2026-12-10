# 日咖夜酒（C&A）文档索引

本地离线 Android 饮品图鉴。先读本页，再按序号进入详细规格。

**当前阶段**：1.0.1；源码与分发合一开源；底栏为图鉴 / 吧台 / 菜单 / 收藏 / 主页；鸡尾酒图鉴为 IBA 公开名册。

## 文档

| 文档 | 内容 |
|------|------|
| [项目状态.md](./项目状态.md) | 阶段、里程碑、风险 |
| [待办清单.md](./待办清单.md) | 实现阶段任务（文档期不开发） |
| [01-产品需求.md](./01-产品需求.md) | 目标、用户故事、功能与非功能、明确不做 |
| [02-信息架构与页面.md](./02-信息架构与页面.md) | 5 Tab、全页面、详情排版 |
| [03-设计系统.md](./03-设计系统.md) | 双主题、字体、图标、素材、动效 |
| [04-技术架构与数据.md](./04-技术架构与数据.md) | 分层、Drift、种子、备份、时段算法 |
| [05-开发规范与路线图.md](./05-开发规范与路线图.md) | 注释、目录、权限、里程碑 |
| [brainstorm-日咖夜酒.md](./brainstorm-日咖夜酒.md) | 方案取舍记录 |
| [seed/schema.json](./seed/schema.json) | 种子 JSON Schema |
| [seed/catalog.example.json](./seed/catalog.example.json) | 1 杯咖啡 + 1 杯鸡尾酒示例 |

## 已安装的 Agent Skills

安装位置：项目根目录 `.agents/skills/`。

### 官方 Flutter（`flutter/agent-plugins`）

实现阶段按任务选用，不要在文档阶段调用脚手架去写业务代码：

- `flutter-apply-architecture-best-practices`
- `flutter-setup-declarative-routing`（go_router）
- `flutter-build-responsive-layout`
- `flutter-fix-layout-issues`
- `flutter-implement-json-serialization`
- `flutter-add-widget-test` / `flutter-add-integration-test` / `flutter-add-widget-preview`
- `flutter-setup-localization`（首期仅中文，暂不必启用）
- `flutter-use-http-package`：**本项目禁止业务联网**（检查更新除外，用 dart:io HttpClient），不要按该 skill 接入 HTTP

### 官方 Dart（`dart-lang/skills`）

- 单测、静态分析、修复运行时错误、包冲突、pattern matching、primary constructors、文档注释等

### UI 设计：`ui-ux-pro-max`（本机已有，未再拷贝进仓库）

路径：`C:\Users\26844\.claude\skills\ui-ux-pro-max`

做页面或改视觉时：

```bash
python scripts/search.py "lifestyle coffee cocktail editorial dual theme" --design-system -f markdown -p "C&A 日咖夜酒"
python scripts/search.py "layout theming list detail" --stack flutter
```

**注意**：该 skill 可能推荐落地页结构、手写体（Caveat）或 Inter。本产品以 [03-设计系统.md](./03-设计系统.md) 为准：中文衬线 + 双人格色板，不采用 Caveat / 紫渐变 / 通用 SaaS 风。

### Cursor 官方 Flutter 插件（可选）

文档不强制安装。开发时建议在 Cursor Marketplace 添加 **Dart and Flutter** 插件，以启用 Dart MCP 与官方 rules。也可把 [flutter/rules](https://github.com/flutter/rules) 的 `.mdc` 放进 `.cursor/rules/`。

### 明确不安装

`SpeakQuery/flutter-ai-ui-skill`：安装量与维护情况不足以作为本项目设计依据。
