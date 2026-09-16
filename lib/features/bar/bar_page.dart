import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final barKindProvider = StateProvider.autoDispose<IngredientKind>((ref) {
  final domain = ref.watch(resolvedDomainProvider);
  return domain == DrinkDomain.coffee
      ? IngredientKind.bean
      : IngredientKind.spirit;
});

final barListProvider = StreamProvider.autoDispose<List<IngredientItem>>((ref) {
  final kind = ref.watch(barKindProvider);
  return ref.watch(catalogRepositoryProvider).watchIngredients(kind);
});

final ingredientProvider = StreamProvider.autoDispose
    .family<IngredientItem?, String>((ref, id) {
      return ref.watch(catalogRepositoryProvider).watchIngredientById(id);
    });

final ingredientDrinksProvider = FutureProvider.autoDispose
    .family<List<DrinkSummary>, String>((ref, id) {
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
      appBar: AppBar(
        title: const Text('吧台'),
        actions: [
          IconButton(
            tooltip: '新增',
            onPressed: () => context.push('/bar/new'),
            icon: const Icon(CaIcons.plus),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: DefaultTextStyle.merge(
                style: Theme.of(context).textTheme.labelLarge,
                child: SegmentedButton<IngredientKind>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(
                      value: IngredientKind.spirit,
                      label: Text('基酒'),
                    ),
                    ButtonSegment(
                      value: IngredientKind.bean,
                      label: Text('咖啡豆'),
                    ),
                  ],
                  selected: {kind},
                  emptySelectionAllowed: false,
                  onSelectionChanged: (value) {
                    ref.read(barKindProvider.notifier).state = value.first;
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: items.when(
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
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CaMediaHero(
                        path: item.imageAsset,
                        fallbackName: item.name,
                      ),
                    ),
                  ),
                  title: Text(item.name),
                  subtitle: Text(
                    [
                      if (item.isUser) '自制',
                      item.origin,
                      item.summary,
                    ].whereType<String>().where((e) => e.isNotEmpty).join(' · '),
                  ),
                  trailing: item.isUser
                      ? IconButton(
                          tooltip: '编辑',
                          onPressed: () =>
                              context.push('/ingredients/${item.id}/edit'),
                          icon: const Icon(CaIcons.pencil),
                        )
                      : null,
                  onTap: () => context.push('/ingredients/${item.id}'),
                ),
              );
            },
          );
        },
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
      appBar: AppBar(
        title: item.maybeWhen(
          data: (v) => Text(v?.name ?? '原料'),
          orElse: () => const Text('原料'),
        ),
        actions: [
          item.maybeWhen(
            data: (v) => v != null && v.isUser
                ? IconButton(
                    tooltip: '编辑',
                    onPressed: () => context.push('/ingredients/${v.id}/edit'),
                    icon: const Icon(CaIcons.pencil),
                  )
                : const SizedBox.shrink(),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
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
              icon: CaIcons.bar,
              title: '原料不存在',
              message: '换一支再看看。',
            );
          }
          final scheme = Theme.of(context).colorScheme;
          final text = Theme.of(context).textTheme;
          final kindLabel = ingredient.kind == IngredientKind.bean
              ? '咖啡豆'
              : '基酒';
          final origin = ingredient.origin;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CaMediaHero(
                    path: ingredient.imageAsset,
                    fallbackName: ingredient.name,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  CaTag(kindLabel),
                  if (ingredient.isUser) const CaTag('自制'),
                  if (origin != null && origin.isNotEmpty) CaTag(origin),
                ],
              ),
              const SizedBox(height: 32),
              const CaSectionTitle('介绍'),
              Text(
                ingredient.body,
                style: text.bodyLarge?.copyWith(height: 1.7),
              ),
              if (ingredient.flavorTags.isNotEmpty) ...[
                const SizedBox(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text('风味', style: text.labelSmall),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final tag in ingredient.flavorTags) CaTag(tag),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
              if (ingredient.methods.isNotEmpty) ...[
                const SizedBox(height: 32),
                const CaSectionTitle('常用做法'),
                for (var i = 0; i < ingredient.methods.length; i++) ...[
                  if (i > 0) const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        twoDigits(i + 1),
                        style: text.labelSmall?.copyWith(
                          color: scheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ingredient.methods[i],
                          style: text.bodyMedium?.copyWith(height: 1.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
              const SizedBox(height: 32),
              const CaSectionTitle('用它调制'),
              drinks.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(),
                ),
                error: (_, _) => const SizedBox.shrink(),
                data: (list) {
                  if (list.isEmpty) {
                    return Text(
                      '还没有用它做的饮品。',
                      style: text.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < list.length; i++) ...[
                        if (i > 0) const SizedBox(height: 4),
                        CaDrinkTile(drink: list[i]),
                      ],
                    ],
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
