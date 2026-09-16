import 'package:flutter/material.dart';

import 'tip_support_card.dart';

// 主页打赏入口。
class TipSupportPage extends StatelessWidget {
  const TipSupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('打赏支持')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: const [TipSupportCard()],
      ),
    );
  }
}
