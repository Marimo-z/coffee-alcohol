import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final favoritesFilterProvider = StateProvider.autoDispose<DrinkDomain?>(
  (ref) => null,
);

final favoritesListProvider = StreamProvider.autoDispose<List<DrinkSummary>>((
  ref,
) {
  return ref.watch(userListRepositoryProvider).watchFavorites();
});

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(favoritesFilterProvider);
    final list = ref.watch(favoritesListProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SegmentedButton<DrinkDomain?>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: null, label: Text('All')),
                  ButtonSegment(
                    value: DrinkDomain.coffee,
                    label: Text('Coffee'),
                  ),
                  ButtonSegment(
                    value: DrinkDomain.alcohol,
                    label: Text('Alcohol'),
                  ),
                ],
                selected: {filter},
                onSelectionChanged: (value) =>
                    ref.read(favoritesFilterProvider.notifier).state =
                        value.first,
                emptySelectionAllowed: false,
              ),
            ),
            Expanded(
              child: list.when(
                skipLoadingOnReload: true,
                skipLoadingOnRefresh: true,
                loading: () => const CaSkeletonList(),
                error: (_, _) => const CaEmpty(
                  icon: CaIcons.warning,
                  title: '收藏加载失败',
                  message: '试试再进一次。',
                ),
                data: (items) {
                  final shown = filter == null
                      ? items
                      : items.where((e) => e.domain == filter).toList();
                  if (shown.isEmpty) {
                    return CaEmpty(
                      illustrationAsset:
                          'assets/illustrations/empty_favorites.svg',
                      title: filter == null ? '还没有心头好' : '这一类还空着',
                      message: filter == null
                          ? '去图鉴里点一颗心，它们会出现在这里。'
                          : '换个筛选，或去图鉴收藏一杯。',
                      actionLabel: '去图鉴',
                      onAction: () => GoRouter.of(context).go('/atlas'),
                    );
                  }
                  return ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) =>
                        CaDrinkTile(drink: shown[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
