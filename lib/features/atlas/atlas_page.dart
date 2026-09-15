import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../app/providers.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final atlasDrinksProvider = FutureProvider.autoDispose<List<DrinkSummary>>((ref) {
  ref.watch(userListsTickProvider);
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(catalogRepositoryProvider).listDrinks(domain);
});

// 图鉴：当前板块饮品卡片流。
class AtlasPage extends ConsumerWidget {
  const AtlasPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domain = ref.watch(resolvedDomainProvider);
    final drinks = ref.watch(atlasDrinksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('图鉴'),
        actions: [
          IconButton(
            tooltip: '检索',
            onPressed: () => context.push('/search'),
            icon: const Icon(PhosphorIconsRegular.magnifyingGlass),
          ),
          IconButton(
            tooltip: '分类',
            onPressed: () => context.push('/categories'),
            icon: const Icon(PhosphorIconsRegular.squaresFour),
          ),
        ],
      ),
      body: drinks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => CaEmpty(
          icon: PhosphorIconsRegular.warningCircle,
          message: '图鉴打不开',
          actionLabel: '重试',
          onAction: () => ref.invalidate(atlasDrinksProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const CaEmpty(icon: PhosphorIconsRegular.bookOpen, message: '这一板块还没有饮品');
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
                child: GridView.builder(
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
