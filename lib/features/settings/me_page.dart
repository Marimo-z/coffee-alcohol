import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../core/constants.dart';

// 我的：外观、收藏、备份、关于。
class MePage extends StatelessWidget {
  const MePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text('日咖夜酒 · 本地图鉴', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.palette),
                  title: const Text('外观与格式'),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => context.push('/me/appearance'),
                ),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.heart),
                  title: const Text('收藏'),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => context.push('/me/favorites'),
                ),
                ListTile(
                  leading: const Icon(PhosphorIconsRegular.export),
                  title: const Text('档案与备份'),
                  trailing: const Icon(PhosphorIconsRegular.caretRight),
                  onTap: () => context.push('/me/backup'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(PhosphorIconsRegular.info),
              title: const Text('关于与版本'),
              subtitle: const Text(CaConstants.appShort),
              trailing: const Icon(PhosphorIconsRegular.caretRight),
              onTap: () => context.push('/me/about'),
            ),
          ),
        ],
      ),
    );
  }
}
