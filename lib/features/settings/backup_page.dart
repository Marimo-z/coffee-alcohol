import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../app/providers.dart';
import '../../data/backup/backup_service.dart';

class BackupPage extends ConsumerWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('档案与备份')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '备份含设置、收藏、菜单、最近看过；图鉴正文在 App 内，不必导出。',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _export(context, ref),
            icon: const Icon(PhosphorIconsRegular.export),
            label: const Text('导出备份'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _import(context, ref),
            icon: const Icon(PhosphorIconsRegular.downloadSimple),
            label: const Text('导入备份'),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final payload = await ref.read(backupRepositoryProvider).export();
    final name = 'ca-backup-${DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '')}.json';
    await FilePicker.saveFile(
      dialogTitle: '导出日咖夜酒备份',
      fileName: name,
      bytes: Uint8List.fromList(utf8.encode(prettyBackup(payload))),
    );
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['json']);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final payload = backupFromJson(json);
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('覆盖本机档案？'),
          content: const Text('导入会替换当前设置、收藏、菜单和最近看过。图鉴不会被改掉。'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('覆盖导入')),
          ],
        ),
      );
      if (ok != true) return;
      final imported = await ref.read(backupRepositoryProvider).importPayload(payload);
      await ref.read(settingsControllerProvider.notifier).saveSettings(payload.settings);
      bumpUserLists(ref);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(imported.ignoredCount == 0 ? '已导入' : '已导入，忽略了 ${imported.ignoredCount} 条失效条目')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('日咖夜酒', style: Theme.of(context).textTheme.displaySmall),
          const SizedBox(height: 8),
          Text('C&A · Coffee & Alcohol', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 16),
          Text(
            '完全离线的饮品图鉴。白天翻咖啡，夜晚翻酒单。没有账号，也不上网。',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          const ListTile(title: Text('版本'), subtitle: Text('0.1.0')),
          const SizedBox(height: 8),
          Text(
            '酒单 102 款与 IBA 官网名册一一对应：英文名、分类、用量可对照官网。介绍与步骤改写成中文。配图是本地静物示意图，不是官网实拍。',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
