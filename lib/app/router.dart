import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../app/app_shell.dart';
import '../features/atlas/atlas_page.dart';
import '../features/bar/bar_page.dart';
import '../features/bar/ingredient_form_page.dart';
import '../features/category/category_form_page.dart';
import '../features/category/category_page.dart';
import '../features/drink/drink_detail_page.dart';
import '../features/favorites/favorites_page.dart';
import '../features/home/home_page.dart';
import '../features/menu/menu_page.dart';
import '../features/search/search_page.dart';
import '../features/settings/appearance_page.dart';
import '../features/settings/backup_page.dart';
import '../features/settings/changelog_page.dart';
import '../features/settings/privacy_policy_page.dart';
import '../features/settings/tip_support_page.dart';
import '../features/custom/custom_drink_form_page.dart';
import '../features/custom/custom_drinks_page.dart';

final _rootKey = GlobalKey<NavigatorState>();

final caRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/atlas',
  routes: [
    GoRoute(path: '/today', redirect: (_, _) => '/atlas'),
    GoRoute(path: '/me', redirect: (_, _) => '/home'),
    GoRoute(path: '/me/favorites', redirect: (_, _) => '/favorites'),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/atlas',
              builder: (context, state) => const AtlasPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/bar',
              builder: (context, state) => const BarPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/menu',
              builder: (context, state) => const MenuPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const FavoritesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/home',
              builder: (context, state) => const HomePage(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/search',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const SearchPage(),
    ),
    GoRoute(
      path: '/categories',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const CategoryPage(),
    ),
    GoRoute(
      path: '/categories/new',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const CategoryFormPage(),
    ),
    GoRoute(
      path: '/categories/:id/edit',
      parentNavigatorKey: _rootKey,
      builder: (context, state) =>
          CategoryFormPage(categoryId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/bar/new',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const IngredientFormPage(),
    ),
    GoRoute(
      path: '/ingredients/:id/edit',
      parentNavigatorKey: _rootKey,
      builder: (context, state) =>
          IngredientFormPage(ingredientId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/ingredients/:id',
      parentNavigatorKey: _rootKey,
      builder: (context, state) =>
          IngredientPage(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/drinks/:id',
      parentNavigatorKey: _rootKey,
      builder: (context, state) =>
          DrinkDetailPage(id: state.pathParameters['id']!),
    ),
    GoRoute(
      path: '/me/custom',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const CustomDrinksPage(),
    ),
    GoRoute(
      path: '/me/custom/new',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const CustomDrinkFormPage(),
    ),
    GoRoute(
      path: '/me/custom/:id/edit',
      parentNavigatorKey: _rootKey,
      builder: (context, state) =>
          CustomDrinkFormPage(drinkId: state.pathParameters['id']),
    ),
    GoRoute(
      path: '/me/appearance',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const AppearancePage(),
    ),
    GoRoute(
      path: '/me/backup',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const BackupPage(),
    ),
    GoRoute(
      path: '/me/changelog',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const ChangelogPage(),
    ),
    GoRoute(
      path: '/me/privacy',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const PrivacyPolicyPage(),
    ),
    GoRoute(
      path: '/me/tip',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const TipSupportPage(),
    ),
  ],
);
