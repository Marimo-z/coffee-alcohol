import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';

class BackupPage extends ConsumerWidget {
  const BackupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('档案与备份')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(
            'zip 含设置、收藏、菜单、最近看过，以及自制分类、原料、特调和图片。种子图鉴仍在 App 内。',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(CaIcons.export),
                  title: const Text('导出备份'),
                  subtitle: const Text('打包 zip，一次带走'),
                  onTap: () => _export(context, ref),
                ),
                ListTile(
                  leading: const Icon(CaIcons.download),
                  title: const Text('导入备份'),
                  subtitle: const Text('选择 zip，覆盖本机用户档案'),
                  onTap: () => _import(context, ref),
                ),
                ListTile(
                  leading: const Icon(CaIcons.broom),
                  title: const Text('清除缓存'),
                  subtitle: const Text('临时 zip 与图片缓存，不动自制图和数据库'),
                  onTap: () => _clearCache(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '旧的 .json 备份不再作为导入入口。',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    try {
      final bytes = await ref.read(backupRepositoryProvider).exportZipBytes();
      final stamp = DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '');
      await FilePicker.saveFile(
        dialogTitle: '导出日咖夜酒备份',
        fileName: 'ca-backup-$stamp.zip',
        bytes: Uint8List.fromList(bytes),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('覆盖本机档案？'),
        content: const Text(
          '导入会替换设置、收藏、菜单和最近看过，并写入备份里的自制图鉴与图片。种子图鉴不会被改掉。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('覆盖导入'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final imported = await ref
          .read(backupRepositoryProvider)
          .importZipBytes(bytes);
      final settings = await ref.read(settingsRepositoryProvider).load();
      await ref.read(settingsControllerProvider.notifier).saveSettings(settings);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            imported.ignoredCount == 0
                ? '已导入'
                : '已导入，忽略了 ${imported.ignoredCount} 条失效条目',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    final count = await ref.read(backupRepositoryProvider).clearCache();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(count == 0 ? '没有可清的缓存' : '已清掉 $count 个临时文件')),
    );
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
