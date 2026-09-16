import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final barKindProvider = StateProvider.autoDispose<IngredientKind>((ref) {
  final domain = ref.watch(resolvedDomainProvider);
  return domain == DrinkDomain.coffee ? IngredientKind.bean : IngredientKind.spirit;
});

final barListProvider = FutureProvider.autoDispose<List<IngredientItem>>((ref) {
  final kind = ref.watch(barKindProvider);
  return ref.watch(catalogRepositoryProvider).listIngredients(kind);
});

final ingredientProvider = FutureProvider.autoDispose.family<IngredientItem?, String>((ref, id) {
  return ref.watch(catalogRepositoryProvider).ingredientById(id);
});

final ingredientDrinksProvider = FutureProvider.autoDispose.family<List<DrinkSummary>, String>((ref, id) {
  ref.watch(userListsChangedProvider);
  return ref.watch(catalogRepositoryProvider).drinksUsingIngredient(id);
});

// 吧台：基酒 / 咖啡豆。
class BarPage extends ConsumerWidget {
  const BarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = ref.watch(barKindProvider);
    final items = ref.watch(barListProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('吧台')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<IngredientKind>(
              segments: const [
                ButtonSegment(value: IngredientKind.spirit, label: Text('基酒')),
                ButtonSegment(value: IngredientKind.bean, label: Text('咖啡豆')),
              ],
              selected: {kind},
              onSelectionChanged: (value) {
                ref.read(barKindProvider.notifier).state = value.first;
              },
            ),
          ),
          Expanded(
            child: items.when(
              loading: () => const CaSkeletonList(),
              error: (_, _) => const CaEmpty(
                icon: CaIcons.warning,
                title: '吧台加载失败',
                message: '试试再进一次。',
              ),
              data: (list) {
                if (list.isEmpty) {
                  return const CaEmpty(
                    illustrationAsset: 'assets/illustrations/empty_atlas.svg',
                    title: '吧台还空着',
                    message: '换基酒或咖啡豆再看看。',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = list[index];
                    return Card(
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                          [
                            item.origin,
                            item.summary,
                          ].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
                        ),
                        onTap: () => context.push('/ingredients/${item.id}'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class IngredientPage extends ConsumerWidget {
  const IngredientPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final item = ref.watch(ingredientProvider(id));
    final drinks = ref.watch(ingredientDrinksProvider(id));
    return Scaffold(
      appBar: AppBar(title: item.maybeWhen(data: (v) => Text(v?.name ?? '原料'), orElse: () => const Text('原料'))),
      body: item.when(
        loading: () => const CaSkeletonList(),
        error: (_, _) => const CaEmpty(
          icon: CaIcons.warning,
          title: '找不到这支原料',
          message: '也许它已经从吧台撤下了。',
        ),
        data: (ingredient) {
          if (ingredient == null) {
            return const CaEmpty(
              icon: CaIcons.coffee,
              title: '原料不存在',
              message: '换一支再看看。',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                '${ingredient.kind == IngredientKind.bean ? '咖啡豆' : '基酒'}${ingredient.origin == null ? '' : ' · ${ingredient.origin}'}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const SizedBox(height: 16),
              const CaSectionTitle('介绍'),
              Text(ingredient.body, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 24),
              const CaSectionTitle('风味'),
              Wrap(
                spacing: 8,
                children: [for (final tag in ingredient.flavorTags) Chip(label: Text(tag))],
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('常用做法'),
              for (final method in ingredient.methods) ListTile(dense: true, title: Text(method)),
              const SizedBox(height: 16),
              const CaSectionTitle('用它调制'),
              drinks.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const SizedBox.shrink(),
                data: (list) {
                  if (list.isEmpty) {
                    return Text(
                      '还没有用它做的饮品。',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children: [for (final drink in list) CaDrinkTile(drink: drink)],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
