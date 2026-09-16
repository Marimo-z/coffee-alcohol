import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/ca_icons.dart';
import '../../core/constants.dart';
import 'tip_support_card.dart';

// 介绍、隐私入口与打赏。
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('关于')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(CaConstants.appName, style: text.displaySmall),
          const SizedBox(height: 8),
          Text(
            '${CaConstants.appShort} · Coffee & Alcohol',
            style: text.labelSmall,
          ),
          const SizedBox(height: 16),
          Text(
            '完全离线的饮品图鉴。白天翻咖啡，夜晚翻酒单。没有账号。检查更新才会访问 GitHub。',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 16),
          Text(
            '酒单与 IBA 官网名册对应：英文名、分类、用量可对照官网。介绍与步骤改写成中文。配图是本地静物示意图，不是官网实拍。',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(CaIcons.shield),
              title: const Text('隐私政策'),
              subtitle: const Text('不收集数据 · 备份自负'),
              trailing: const Icon(CaIcons.caretRight),
              onTap: () => context.push('/me/privacy'),
            ),
          ),
          const SizedBox(height: 16),
          const TipSupportCard(),
          const SizedBox(height: 24),
          Text(
            '版本 ${CaConstants.appVersion}',
            style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
