import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';
import 'router.dart';
import 'theme/ca_theme.dart';

class CaApp extends ConsumerWidget {
  const CaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(resolvedThemeModeProvider);
    return MaterialApp.router(
      title: '日咖夜酒',
      debugShowCheckedModeBanner: false,
      theme: caLightTheme(),
      darkTheme: caDarkTheme(),
      themeMode: mode,
      routerConfig: caRouter,
    );
  }
}
