import 'package:flutter/material.dart';

import '../../core/changelog/app_changelog.dart';
import '../../shared/widgets/ca_widgets.dart';

// 本地更新说明列表。
class ChangelogPage extends StatelessWidget {
  const ChangelogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('更新说明')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        itemCount: AppChangelog.releases.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final note = AppChangelog.releases[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('v${note.version}', style: text.titleMedium),
                      if (index == 0) ...[
                        const SizedBox(width: 8),
                        const CaTag('最新'),
                      ],
                      const Spacer(),
                      Text(
                        note.date,
                        style: text.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(note.title, style: text.bodyLarge),
                  const SizedBox(height: 12),
                  for (final line in note.highlights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('· $line', style: text.bodyLarge),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
