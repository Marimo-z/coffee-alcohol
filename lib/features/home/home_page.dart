import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/ca_icons.dart';

// 主页：外观、备份与关于入口。
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(CaIcons.cocktail),
                    title: const Text('特调'),
                    trailing: const Icon(CaIcons.caretRight),
                    onTap: () => context.push('/me/custom'),
                  ),
                  ListTile(
                    leading: const Icon(CaIcons.palette),
                    title: const Text('外观与格式'),
                    trailing: const Icon(CaIcons.caretRight),
                    onTap: () => context.push('/me/appearance'),
                  ),
                  ListTile(
                    leading: const Icon(CaIcons.export),
                    title: const Text('档案与备份'),
                    trailing: const Icon(CaIcons.caretRight),
                    onTap: () => context.push('/me/backup'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(CaIcons.info),
                title: const Text('关于与版本'),
                trailing: const Icon(CaIcons.caretRight),
                onTap: () => context.push('/me/about'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
