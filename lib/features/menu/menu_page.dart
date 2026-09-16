import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final coffeeMenuProvider = StreamProvider.autoDispose<List<DrinkSummary>>((
  ref,
) {
  return ref.watch(userListRepositoryProvider).watchMenu(DrinkDomain.coffee);
});

final alcoholMenuProvider = StreamProvider.autoDispose<List<DrinkSummary>>((
  ref,
) {
  return ref.watch(userListRepositoryProvider).watchMenu(DrinkDomain.alcohol);
});

// 菜单：同一页纸质排版，上段咖单、下段酒单，空分组不出现。
class MenuPage extends ConsumerWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coffee = ref.watch(coffeeMenuProvider);
    final alcohol = ref.watch(alcoholMenuProvider);
    if (coffee.isLoading || alcohol.isLoading) {
      return const Scaffold(body: SafeArea(child: CaSkeletonList()));
    }
    if (coffee.hasError || alcohol.hasError) {
      return const Scaffold(
        body: SafeArea(
          child: CaEmpty(icon: CaIcons.warning, message: '菜单读不出来'),
        ),
      );
    }
    final coffeeItems = coffee.value ?? const <DrinkSummary>[];
    final alcoholItems = alcohol.value ?? const <DrinkSummary>[];
    final currency =
        ref.watch(settingsControllerProvider).value?.priceCurrency ??
        PriceCurrency.cny;
    if (coffeeItems.isEmpty && alcoholItems.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: CaEmpty(
            illustrationAsset: 'assets/illustrations/empty_menu.svg',
            icon: CaIcons.emptyMenu,
            message: '菜单还是空白。去图鉴上架一杯。',
            actionLabel: '去图鉴',
            onAction: () => GoRouter.of(context).go('/atlas'),
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                child: Text(
                  '日咖夜酒',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
              ),
            ),
            if (coffeeItems.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: CaSectionTitle('咖单'),
                ),
              ),
              _menuSliver(
                context,
                ref,
                DrinkDomain.coffee,
                coffeeItems,
                currency,
              ),
            ],
            if (alcoholItems.isNotEmpty) ...[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 8),
                  child: CaSectionTitle('酒单'),
                ),
              ),
              if (alcoholItems.length >= 3)
                SliverToBoxAdapter(child: _AbvStrip(items: alcoholItems)),
              _menuSliver(
                context,
                ref,
                DrinkDomain.alcohol,
                alcoholItems,
                currency,
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      ),
    );
  }

  Widget _menuSliver(
    BuildContext context,
    WidgetRef ref,
    DrinkDomain domain,
    List<DrinkSummary> items,
    PriceCurrency currency,
  ) {
    return SliverReorderableList(
      itemCount: items.length,
      onReorderItem: (oldIndex, newIndex) async {
        final next = [...items];
        final item = next.removeAt(oldIndex);
        next.insert(newIndex, item);
        await ref
            .read(userListRepositoryProvider)
            .reorderMenu(domain, next.map((e) => e.id).toList());
      },
      itemBuilder: (context, index) {
        final drink = items[index];
        return ReorderableDelayedDragStartListener(
          key: ValueKey(drink.id),
          index: index,
          enabled: false,
          child: _MenuLine(index: index, drink: drink, currency: currency),
        );
      },
    );
  }
}

class _MenuLine extends StatelessWidget {
  const _MenuLine({
    required this.index,
    required this.drink,
    required this.currency,
  });

  final int index;
  final DrinkSummary drink;
  final PriceCurrency currency;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final price = drink.menuPrice?.trim();
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Icon(CaIcons.dragHandle, color: scheme.onSurfaceVariant),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () => context.push('/drinks/${drink.id}'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 14, 16, 14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _NameAndLeaders(
                          title: drink.listTitle,
                          subtitle: drink.hasEnglishName
                              ? drink.listSubtitle
                              : null,
                          color: scheme.outline,
                        ),
                      ),
                      if (price != null && price.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        Text(
                          formatMenuPrice(price, currency),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NameAndLeaders extends StatelessWidget {
  const _NameAndLeaders({
    required this.title,
    required this.color,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (constraints.maxWidth - 32).clamp(
                  0,
                  constraints.maxWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: _LeaderDots(color: color)),
          ],
        );
      },
    );
  }
}

class _LeaderDots extends StatelessWidget {
  const _LeaderDots({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, 12),
          painter: _DotsPainter(color),
        );
      },
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    const gap = 6.0;
    var x = 0.0;
    final y = size.height / 2;
    while (x < size.width) {
      canvas.drawCircle(Offset(x, y), 0.8, paint);
      x += gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DotsPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _AbvStrip extends StatelessWidget {
  const _AbvStrip({required this.items});

  final List<DrinkSummary> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final abvItems = items.where((e) => e.abvPercent != null).toList();
    if (abvItems.length < 3) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
      child: SizedBox(
        height: 120,
        child: BarChart(
          BarChartData(
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= abvItems.length)
                      return const SizedBox.shrink();
                    return SizedBox(
                      width: 48,
                      child: Text(
                        abvItems[i].listTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: const FlGridData(show: false),
            barGroups: [
              for (var i = 0; i < abvItems.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: abvItems[i].abvPercent!,
                      color: scheme.primary,
                      width: 12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
