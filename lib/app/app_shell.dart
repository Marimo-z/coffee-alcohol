import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/theme/ca_icons.dart';

/// 五 Tab：图鉴 / 吧台 / 菜单 / 收藏 / 主页。
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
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
        destinations: const [
          NavigationDestination(
            icon: Icon(CaIcons.atlas),
            selectedIcon: Icon(CaIcons.atlasFill),
            label: '图鉴',
          ),
          NavigationDestination(
            icon: Icon(CaIcons.bar),
            selectedIcon: Icon(CaIcons.barFill),
            label: '吧台',
          ),
          NavigationDestination(
            icon: Icon(CaIcons.menu),
            selectedIcon: Icon(CaIcons.menuFill),
            label: '菜单',
          ),
          NavigationDestination(
            icon: Icon(CaIcons.favorites),
            selectedIcon: Icon(CaIcons.favoritesFill),
            label: '收藏',
          ),
          NavigationDestination(
            icon: Icon(CaIcons.home),
            selectedIcon: Icon(CaIcons.homeFill),
            label: '主页',
          ),
        ],
      ),
    );
  }
}
