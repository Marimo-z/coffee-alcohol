import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../app/providers.dart';
import '../domain/models/enums.dart';

/// 四 Tab 壳，切换时保留各栈。
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final night = ref.watch(isNightProvider);
    final domain = ref.watch(resolvedDomainProvider);
    final todayIcon = night || domain == DrinkDomain.alcohol
        ? PhosphorIconsRegular.moon
        : PhosphorIconsRegular.sun;
    final todaySelected = night || domain == DrinkDomain.alcohol
        ? PhosphorIconsFill.moon
        : PhosphorIconsFill.sun;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: Icon(todayIcon),
            selectedIcon: Icon(todaySelected),
            label: '今日',
          ),
          const NavigationDestination(
            icon: Icon(PhosphorIconsRegular.bookOpen),
            selectedIcon: Icon(PhosphorIconsFill.bookOpen),
            label: '图鉴',
          ),
          const NavigationDestination(
            icon: Icon(PhosphorIconsRegular.notebook),
            selectedIcon: Icon(PhosphorIconsFill.notebook),
            label: '菜单',
          ),
          const NavigationDestination(
            icon: Icon(PhosphorIconsRegular.user),
            selectedIcon: Icon(PhosphorIconsFill.user),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
