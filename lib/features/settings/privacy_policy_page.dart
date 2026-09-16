import 'package:flutter/material.dart';

import '../../core/privacy/privacy_policy.dart';

// 本地隐私政策全文。
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text(PrivacyPolicy.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(PrivacyPolicy.summary, style: text.bodyLarge),
            ),
          ),
          const SizedBox(height: 16),
          for (final section in PrivacyPolicy.sections) ...[
            Text(section.heading, style: text.titleMedium),
            const SizedBox(height: 8),
            Text(
              section.body,
              style: text.bodyLarge?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}
