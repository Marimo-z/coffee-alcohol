import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_colors.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final drinkDetailProvider = FutureProvider.autoDispose.family<DrinkDetail?, String>((ref, id) async {
  ref.watch(userListsTickProvider);
  final repo = ref.watch(catalogRepositoryProvider);
  await repo.recordView(id);
  return repo.drinkDetail(id);
});

// 饮品详情：介绍、风味、配方、步骤。
class DrinkDetailPage extends ConsumerWidget {
  const DrinkDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(drinkDetailProvider(id));
    final unit = ref.watch(settingsControllerProvider).value?.volumeUnit ?? VolumeUnit.ml;
    final scheme = Theme.of(context).colorScheme;
    final extras = context.caColors;

    return async.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: const CaEmpty(icon: PhosphorIconsRegular.warningCircle, message: '打不开这杯'),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const CaEmpty(icon: PhosphorIconsRegular.coffee, message: '图鉴里没有这杯'),
          );
        }
        final drink = detail.summary;
        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 280,
                actions: [
                  IconButton(
                    onPressed: () async {
                      await ref.read(userListRepositoryProvider).toggleFavorite(drink.id);
                      bumpUserLists(ref);
                    },
                    icon: Icon(
                      drink.isFavorite ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart,
                      color: drink.isFavorite ? scheme.secondary : null,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CaDrinkHero(drink: drink),
                      DecoratedBox(decoration: BoxDecoration(color: extras.heroScrim)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
                sliver: SliverList.list(
                  children: [
                    if (drink.domain == DrinkDomain.alcohol && drink.nameEn != null) ...[
                      Text(drink.nameZh, style: Theme.of(context).textTheme.labelSmall),
                      Text(drink.nameEn!, style: Theme.of(context).textTheme.displaySmall),
                    ] else ...[
                      if (drink.nameEn != null)
                        Text(drink.nameEn!, style: Theme.of(context).textTheme.labelSmall),
                      Text(drink.nameZh, style: Theme.of(context).textTheme.displaySmall),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (drink.isIba) const Chip(label: Text('IBA')),
                        Chip(label: Text(detail.categoryName)),
                        Chip(label: Text(formatAbv(drink.abvPercent))),
                        if (detail.baseIngredientName != null) Chip(label: Text(detail.baseIngredientName!)),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const CaSectionTitle('介绍'),
                    Text(detail.intro, style: Theme.of(context).textTheme.bodyLarge),
                    const SizedBox(height: 32),
                    const CaSectionTitle('风味'),
                    Wrap(
                      spacing: 8,
                      children: [for (final tag in drink.flavorTags) Chip(label: Text(tag))],
                    ),
                    if (detail.flavorRadar.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 240,
                        child: RadarChart(
                          RadarChartData(
                            dataSets: [
                              RadarDataSet(
                                dataEntries: [
                                  for (final note in detail.flavorRadar) RadarEntry(value: note.value.toDouble()),
                                ],
                                fillColor: extras.radarFill,
                                borderColor: scheme.primary,
                                borderWidth: 2,
                                entryRadius: 2,
                              ),
                            ],
                            radarBackgroundColor: scheme.surface.withValues(alpha: 0),
                            radarBorderData: BorderSide(color: scheme.outline.withValues(alpha: 0.15)),
                            tickBorderData: BorderSide(color: scheme.outline.withValues(alpha: 0.15)),
                            gridBorderData: BorderSide(color: scheme.outline.withValues(alpha: 0.15)),
                            ticksTextStyle: TextStyle(color: scheme.surface.withValues(alpha: 0), fontSize: 0),
                            tickCount: 5,
                            titleTextStyle: Theme.of(context).textTheme.labelSmall,
                            getTitle: (index, _) => RadarChartTitle(text: detail.flavorRadar[index].label),
                          ),
                          duration: const Duration(milliseconds: 300),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    const CaSectionTitle('配方'),
                    for (final line in detail.recipe)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text(line.name, style: Theme.of(context).textTheme.bodyMedium)),
                            Text(
                              formatAmount(line.amountMl, line.amountLabel, unit),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 32),
                    const CaSectionTitle('步骤'),
                    for (var i = 0; i < detail.steps.length; i++) ...[
                      Text(
                        twoDigits(i + 1),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          color: scheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(detail.steps[i], style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
                      const SizedBox(height: 24),
                    ],
                    if (detail.tips != null) ...[
                      const CaSectionTitle('技巧'),
                      Text(detail.tips!, style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(userListRepositoryProvider).toggleFavorite(drink.id);
                        bumpUserLists(ref);
                      },
                      icon: Icon(drink.isFavorite ? PhosphorIconsFill.heart : PhosphorIconsRegular.heart),
                      label: Text(drink.isFavorite ? '已收藏' : '收藏'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        await ref.read(userListRepositoryProvider).toggleMenu(drink.id);
                        bumpUserLists(ref);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(drink.onMenu ? '已从${drink.domain.sheetName}下架' : '已加入${drink.domain.sheetName}')),
                          );
                        }
                      },
                      child: Text(drink.onMenu ? '从${drink.domain.sheetName}下架' : '上架${drink.domain.sheetName}'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
