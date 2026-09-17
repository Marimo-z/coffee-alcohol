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
        titleSpacing: 16,
        title: Align(
          alignment: Alignment.centerLeft,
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
        actions: [
          IconButton(
            tooltip: '新增',
            onPressed: () => context.push('/bar/new'),
            icon: const Icon(CaIcons.plus),
          ),
        ],
      ),
      body: _barBody(items),
    );
  }

  Widget _barBody(AsyncValue<List<IngredientItem>> items) {
    return items.when(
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = list[index];
            return Card(
              child: ListTile(
                leading: Icon(
                  item.kind == IngredientKind.bean
                      ? CaIcons.bean
                      : CaIcons.bottle,
                  color: Theme.of(context).colorScheme.primary,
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
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            children: [
              _IngredientMasthead(ingredient: ingredient),
              if (ingredient.flavorTags.isNotEmpty) ...[
                const SizedBox(height: 20),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final tag in ingredient.flavorTags) CaTag(tag),
                  ],
                ),
              ],
              const SizedBox(height: 32),
              const CaSectionTitle('介绍'),
              Text(
                ingredient.body,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.7),
              ),
              if (ingredient.methods.isNotEmpty) ...[
                const SizedBox(height: 32),
                const CaSectionTitle('常用做法'),
                _IngredientMethods(methods: ingredient.methods),
              ],
              const SizedBox(height: 32),
              const CaSectionTitle('用它调制'),
              _IngredientDrinks(drinks: drinks),
            ],
          );
        },
      ),
    );
  }
}

/// 产地行 + 衬线大标题 + 一句风味。
class _IngredientMasthead extends StatelessWidget {
  const _IngredientMasthead({required this.ingredient});

  final IngredientItem ingredient;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final origin = ingredient.origin?.trim();
    final kicker = [
      ingredient.kind == IngredientKind.bean ? '咖啡豆' : '基酒',
      if (ingredient.isUser) '自制',
      if (origin != null && origin.isNotEmpty) origin,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              ingredient.kind == IngredientKind.bean ? CaIcons.bean : CaIcons.bottle,
              size: 18,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                kicker,
                style: text.labelSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(ingredient.name, style: text.displaySmall),
        if (ingredient.summary.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            ingredient.summary,
            style: text.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }
}

/// 短做法横排成目录，长句仍可折行。
class _IngredientMethods extends StatelessWidget {
  const _IngredientMethods({required this.methods});

  final List<String> methods;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final maxW = MediaQuery.sizeOf(context).width - 32;
    final indexStyle = text.labelSmall?.copyWith(
      color: scheme.primary,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Wrap(
      spacing: 24,
      runSpacing: 16,
      children: [
        for (var i = 0; i < methods.length; i++)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(twoDigits(i + 1), style: indexStyle),
                const SizedBox(width: 8),
                Flexible(child: Text(methods[i], style: text.titleMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

class _IngredientDrinks extends StatelessWidget {
  const _IngredientDrinks({required this.drinks});

  final AsyncValue<List<DrinkSummary>> drinks;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return drinks.when(
      loading: () => const Column(
        children: [
          CaSkeletonBox(height: 72),
          SizedBox(height: 12),
          CaSkeletonBox(height: 72),
        ],
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (list) {
        if (list.isEmpty) {
          return Text(
            '还没有用它做的饮品。',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < list.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              Card(child: CaDrinkTile(drink: list[i])),
            ],
          ],
        );
      },
    );
  }
}
