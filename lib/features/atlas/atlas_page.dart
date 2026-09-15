import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final atlasDrinksProvider = StreamProvider.autoDispose<List<DrinkSummary>>((ref) {
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(catalogRepositoryProvider).watchDrinks(domain);
});

// 图鉴：当前板块饮品卡片流。
class AtlasPage extends ConsumerWidget {
  const AtlasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domain = ref.watch(resolvedDomainProvider);
    final drinks = ref.watch(atlasDrinksProvider);
    final columns = ref.watch(settingsControllerProvider).value?.atlasColumns ?? 2;
    return Scaffold(
      appBar: AppBar(
        title: const Text('图鉴'),
        actions: [
          IconButton(
            tooltip: '检索',
            onPressed: () => context.push('/search'),
            icon: const Icon(CaIcons.search),
          ),
          IconButton(
            tooltip: '分类',
            onPressed: () => context.push('/categories'),
            icon: const Icon(CaIcons.category),
          ),
          IconButton(
            tooltip: '吧台',
            onPressed: () => context.push('/bar'),
            icon: const Icon(CaIcons.bar),
          ),
        ],
      ),
      body: drinks.when(
        loading: () => CaSkeletonGrid(columns: columns),
        error: (_, _) => CaEmpty(
          icon: CaIcons.warning,
          message: '图鉴打不开',
          actionLabel: '重试',
          onAction: () => ref.invalidate(atlasDrinksProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const CaEmpty(icon: CaIcons.emptyAtlas, message: '这一板块还没有饮品');
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text('${domain.label} · ${items.length} 款', style: Theme.of(context).textTheme.bodyMedium),
                ),
              ),
              Expanded(
                child: columns == 1
                    ? ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) => CaDrinkCard(drink: items[index], wide: true),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) => CaDrinkCard(drink: items[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
