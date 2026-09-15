import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../app/providers.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final _todayFeaturedProvider = FutureProvider.autoDispose<List<DrinkSummary>>((ref) {
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(catalogRepositoryProvider).featured(domain);
});

final _todayMenuProvider = FutureProvider.autoDispose<List<DrinkSummary>>((ref) {
  ref.watch(userListsTickProvider);
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(userListRepositoryProvider).menu(domain);
});

final _todayRecentProvider = FutureProvider.autoDispose<List<DrinkSummary>>((ref) {
  ref.watch(userListsTickProvider);
  return ref.watch(catalogRepositoryProvider).recentViews();
});

// 今日：时段问候、精选、当前板块菜单预览、最近看过。
class TodayPage extends ConsumerWidget {
  const TodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final night = ref.watch(isNightProvider);
    final domain = ref.watch(resolvedDomainProvider);
    final now = ref.watch(nowProvider).value ?? DateTime.now();
    final greet = greeting(isNight: night, domain: domain);
    final featured = ref.watch(_todayFeaturedProvider);
    final menu = ref.watch(_todayMenuProvider);
    final recent = ref.watch(_todayRecentProvider);
    final scheme = Theme.of(context).colorScheme;

    return CustomScrollView(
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
                const SizedBox(height: 20),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => context.push('/search'),
                  child: const InputDecorator(
                    decoration: InputDecoration(
                      prefixIcon: Icon(PhosphorIconsRegular.magnifyingGlass),
                      hintText: '搜咖啡、风味、配方…',
                    ),
                    child: SizedBox(height: 20),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _EntryCard(
                        icon: PhosphorIconsRegular.squaresFour,
                        label: '分类',
                        onTap: () => context.push('/categories'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EntryCard(
                        icon: domain.name == 'coffee' ? PhosphorIconsRegular.coffee : PhosphorIconsRegular.wine,
                        label: '吧台',
                        onTap: () => context.push('/bar'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          sliver: SliverToBoxAdapter(child: CaSectionTitle('今日精选')),
        ),
        featured.when(
          loading: () => const SliverToBoxAdapter(child: LinearProgressIndicator()),
          error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          data: (items) => SliverToBoxAdapter(
            child: SizedBox(
              height: 220,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  return SizedBox(width: 160, child: CaDrinkCard(drink: items[index], compact: true));
                },
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(child: CaSectionTitle('我的${domain.sheetName}')),
                TextButton(onPressed: () => context.go('/menu'), child: const Text('查看全部')),
              ],
            ),
          ),
        ),
        menu.when(
          loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
          error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          data: (items) {
            if (items.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(PhosphorIconsDuotone.notebook, size: 48, color: scheme.primary),
                          const SizedBox(height: 8),
                          Text(domain.emptySheetMessage),
                          TextButton(onPressed: () => context.go('/atlas'), child: const Text('去图鉴')),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }
            return SliverList.builder(
              itemCount: items.take(3).length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: CaDrinkTile(drink: items[index]),
              ),
            );
          },
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          sliver: SliverToBoxAdapter(child: CaSectionTitle('最近看过')),
        ),
        recent.when(
          loading: () => const SliverToBoxAdapter(child: SizedBox.shrink()),
          error: (_, _) => const SliverToBoxAdapter(child: SizedBox.shrink()),
          data: (items) {
            if (items.isEmpty) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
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
                            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(12), child: CaInitialHero(name: drink.nameZh))),
                            const SizedBox(height: 6),
                            Text(drink.nameZh, maxLines: 1, overflow: TextOverflow.ellipsis),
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
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 8),
              Text(label, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}
