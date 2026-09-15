import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../app/providers.dart';
import '../../domain/models/enums.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final menuTabProvider = StateProvider.autoDispose<DrinkDomain>((ref) => ref.watch(resolvedDomainProvider));

final menuListProvider = FutureProvider.autoDispose<List<DrinkSummary>>((ref) {
  ref.watch(userListsTickProvider);
  final domain = ref.watch(menuTabProvider);
  return ref.watch(userListRepositoryProvider).menu(domain);
});

// 菜单：咖单与酒单两份上架列表，可拖拽排序。
class MenuPage extends ConsumerWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(menuTabProvider);
    final list = ref.watch(menuListProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('菜单')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<DrinkDomain>(
              segments: const [
                ButtonSegment(value: DrinkDomain.coffee, label: Text('咖单')),
                ButtonSegment(value: DrinkDomain.alcohol, label: Text('酒单')),
              ],
              selected: {tab},
              onSelectionChanged: (value) => ref.read(menuTabProvider.notifier).state = value.first,
            ),
          ),
          Expanded(
            child: list.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const CaEmpty(icon: PhosphorIconsRegular.warningCircle, message: '菜单读不出来'),
              data: (items) {
                if (items.isEmpty) {
                  return CaEmpty(
                    icon: PhosphorIconsRegular.notebook,
                    message: tab.emptySheetMessage,
                    actionLabel: '去图鉴',
                    onAction: () => GoRouter.of(context).go('/atlas'),
                  );
                }
                final abvItems = items.where((e) => e.abvPercent != null).toList();
                return Column(
                  children: [
                    if (tab == DrinkDomain.alcohol && abvItems.length >= 3)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: SizedBox(
                        height: 140,
                        child: BarChart(
                          BarChartData(
                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final i = value.toInt();
                                    if (i < 0 || i >= abvItems.length) return const SizedBox.shrink();
                                    return Text(abvItems[i].nameZh, style: Theme.of(context).textTheme.labelSmall);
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
                                      width: 16,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      ),
                    Expanded(
                      child: ReorderableListView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: items.length,
                        onReorder: (oldIndex, newIndex) async {
                          final next = [...items];
                          if (newIndex > oldIndex) newIndex--;
                          final item = next.removeAt(oldIndex);
                          next.insert(newIndex, item);
                          await ref.read(userListRepositoryProvider).reorderMenu(tab, next.map((e) => e.id).toList());
                          bumpUserLists(ref);
                        },
                        itemBuilder: (context, index) {
                          final drink = items[index];
                          return ListTile(
                            key: ValueKey(drink.id),
                            leading: const Icon(PhosphorIconsRegular.dotsSixVertical),
                            title: Text(drink.listTitle),
                            subtitle: Text(drink.listSubtitle),
                            trailing: TextButton(
                              onPressed: () async {
                                await ref.read(userListRepositoryProvider).toggleMenu(drink.id);
                                bumpUserLists(ref);
                              },
                              child: const Text('下架'),
                            ),
                            onTap: () => context.push('/drinks/${drink.id}'),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
