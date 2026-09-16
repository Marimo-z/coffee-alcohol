import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/ca_icons.dart';
import '../../core/changelog/app_changelog.dart';
import '../../core/constants.dart';
import '../../core/update/app_update_checker.dart';
import '../../shared/widgets/ca_widgets.dart';

// 主页：特调、外观、档案、版本与关于。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            const CaSectionTitle('特调'),
            Card(
              child: ListTile(
                leading: const Icon(CaIcons.cocktail),
                title: const Text('特调'),
                subtitle: const Text('记下自己的咖啡和酒'),
                trailing: const Icon(CaIcons.caretRight),
                onTap: () => context.push('/me/custom'),
              ),
            ),
            const SizedBox(height: 16),
            const CaSectionTitle('外观'),
            Card(
              child: ListTile(
                leading: const Icon(CaIcons.palette),
                title: const Text('外观与格式'),
                trailing: const Icon(CaIcons.caretRight),
                onTap: () => context.push('/me/appearance'),
              ),
            ),
            const SizedBox(height: 16),
            const CaSectionTitle('档案'),
            Card(
              child: ListTile(
                leading: const Icon(CaIcons.export),
                title: const Text('档案与备份'),
                trailing: const Icon(CaIcons.caretRight),
                onTap: () => context.push('/me/backup'),
              ),
            ),
            const SizedBox(height: 16),
            const CaSectionTitle('版本'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(CaIcons.arrowClockwise),
                    title: const Text('检查更新'),
                    subtitle: const Text('从 GitHub 查询最新安装包'),
                    onTap: () => _checkUpdate(context),
                  ),
                  ListTile(
                    leading: const Icon(CaIcons.megaphone),
                    title: const Text('更新说明'),
                    subtitle: Text(
                      'v${AppChangelog.latest.version} · ${AppChangelog.latest.title}',
                    ),
                    trailing: const Icon(CaIcons.caretRight),
                    onTap: () => context.push('/me/changelog'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const CaSectionTitle('关于'),
            Card(
              child: ListTile(
                leading: const Icon(CaIcons.info),
                title: const Text('关于'),
                trailing: const Icon(CaIcons.caretRight),
                onTap: () => context.push('/me/about'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _checkUpdate(BuildContext context) async {
    if (!AppUpdateChecker.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('还没配置 GitHub 仓库，填好 owner/repo 后再查')),
      );
      return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        content: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
            SizedBox(width: 16),
            Expanded(child: Text('正在检查 GitHub 最新版本…')),
          ],
        ),
      ),
    );
    try {
      final remote = await AppUpdateChecker.fetchLatest();
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      final hasUpdate = AppUpdateChecker.isRemoteNewer(
        CaConstants.appVersion,
        remote.version,
      );
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(hasUpdate ? '发现新版本' : '已经是最新版'),
          content: Text(
            hasUpdate
                ? '当前 v${CaConstants.appVersion}，GitHub v${remote.version}。下载安装不会覆盖你的本地档案。'
                : '当前已是 v${CaConstants.appVersion}。',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/me/changelog');
              },
              child: const Text('更新说明'),
            ),
            if (hasUpdate) ...[
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _openUrl(remote.htmlUrl);
                },
                child: const Text('打开发布页'),
              ),
              if (remote.apkDownloadUrl != null)
                FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _openUrl(remote.apkDownloadUrl!);
                  },
                  child: const Text('下载 APK'),
                ),
            ] else
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('好'),
              ),
          ],
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
