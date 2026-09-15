import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final _homeRecentProvider = StreamProvider.autoDispose<List<DrinkSummary>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchRecentViews();
});

// 主页：问候、最近看过、图鉴列数与设置入口。
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final night = ref.watch(isNightProvider);
    final domain = ref.watch(resolvedDomainProvider);
    final now = ref.watch(nowProvider).value ?? DateTime.now();
    final greet = greeting(isNight: night, domain: domain);
    final settings = ref.watch(settingsControllerProvider);
    final recent = ref.watch(_homeRecentProvider);
    final scheme = Theme.of(context).colorScheme;
    final columns = settings.value?.atlasColumns ?? 2;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('日咖夜酒', style: Theme.of(context).textTheme.labelSmall),
                const SizedBox(height: 8),
                Text(greet.title, style: Theme.of(context).textTheme.displaySmall),
                const SizedBox(height: 8),
                Text(
                  '${greet.subtitle}  ·  ${twoDigits(now.hour)}:${twoDigits(now.minute)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          sliver: SliverToBoxAdapter(child: CaSectionTitle('最近看过')),
        ),
        recent.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(height: 120, child: CaSkeletonBox()),
            ),
          ),
          error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          data: (items) {
            if (items.isEmpty) {
              return const SliverToBoxAdapter(
                child: CaEmpty(
                  illustrationAsset: 'assets/illustrations/empty_recent.svg',
                  icon: CaIcons.emptyRecent,
                  message: '还没有看过任何一杯。去图鉴逛逛。',
                ),
              );
            }
            return SliverToBoxAdapter(
              child: SizedBox(
                height: 120,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final drink = items[index];
                    return SizedBox(
                      width: 88,
                      child: InkWell(
                        onTap: () => context.push('/drinks/${drink.id}'),
                        child: Column(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CaDrinkHero(drink: drink),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(drink.listTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CaSectionTitle('图鉴列数'),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('一列')),
                    ButtonSegment(value: 2, label: Text('两列')),
                  ],
                  selected: {columns},
                  onSelectionChanged: (value) {
                    final current = settings.value;
                    if (current == null) return;
                    ref.read(settingsControllerProvider.notifier).saveSettings(
                      current.copyWith(atlasColumns: value.first),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(CaIcons.palette),
                        title: const Text('外观与格式'),
                        trailing: const Icon(CaIcons.caretRight),
                        onTap: () => context.push('/me/appearance'),
                      ),
                      ListTile(
                        leading: const Icon(CaIcons.export),
                        title: const Text('档案与备份'),
                        trailing: const Icon(CaIcons.caretRight),
                        onTap: () => context.push('/me/backup'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(CaIcons.info),
                    title: const Text('关于与版本'),
                    trailing: const Icon(CaIcons.caretRight),
                    onTap: () => context.push('/me/about'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
        ),
      ),
    );
  }
}
