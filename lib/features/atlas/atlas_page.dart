import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

enum _AtlasMode { auto, coffee, alcohol }

final atlasDrinksProvider = StreamProvider.autoDispose<List<DrinkSummary>>((
  ref,
) {
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(catalogRepositoryProvider).watchDrinks(domain);
});

// 图鉴：时钟跟随时间，咖啡杯明亮咖啡，酒杯暗色酒；款数在列表末尾。
class AtlasPage extends ConsumerWidget {
  const AtlasPage({super.key});

  _AtlasMode _modeOf(AppSettings? settings) {
    return switch (settings?.themeMode) {
      ThemePref.light => _AtlasMode.coffee,
      ThemePref.dark => _AtlasMode.alcohol,
      _ => _AtlasMode.auto,
    };
  }

  Future<void> _applyMode(WidgetRef ref, _AtlasMode mode) async {
    final current = ref.read(settingsControllerProvider).value;
    if (current == null) return;
    final next = switch (mode) {
      _AtlasMode.auto => current.copyWith(
        themeMode: ThemePref.followTime,
        domainMode: DomainPref.followTime,
      ),
      _AtlasMode.coffee => current.copyWith(
        themeMode: ThemePref.light,
        domainMode: DomainPref.coffee,
      ),
      _AtlasMode.alcohol => current.copyWith(
        themeMode: ThemePref.dark,
        domainMode: DomainPref.alcohol,
      ),
    };
    if (next.themeMode == current.themeMode &&
        next.domainMode == current.domainMode) {
      return;
    }
    await ref.read(settingsControllerProvider.notifier).saveSettings(next);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider).value;
    final drinks = ref.watch(atlasDrinksProvider);
    final columns = settings?.atlasColumns ?? 2;
    final mode = _modeOf(settings);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: SegmentedButton<_AtlasMode>(
          showSelectedIcon: false,
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          segments: [
            ButtonSegment(
              value: _AtlasMode.auto,
              icon: Icon(
                mode == _AtlasMode.auto ? CaIcons.clockFill : CaIcons.clock,
              ),
              tooltip: '跟随时间',
            ),
            ButtonSegment(
              value: _AtlasMode.coffee,
              icon: Icon(
                mode == _AtlasMode.coffee ? CaIcons.coffeeFill : CaIcons.coffee,
              ),
              tooltip: '咖啡手册',
            ),
            ButtonSegment(
              value: _AtlasMode.alcohol,
              icon: Icon(
                mode == _AtlasMode.alcohol ? CaIcons.wineFill : CaIcons.wine,
              ),
              tooltip: '酒吧酒单',
            ),
          ],
          selected: {mode},
          emptySelectionAllowed: false,
          onSelectionChanged: (value) => _applyMode(ref, value.first),
        ),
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
        skipLoadingOnReload: true,
        skipLoadingOnRefresh: true,
        loading: () => CaSkeletonGrid(columns: columns),
        error: (_, _) => CaEmpty(
          icon: CaIcons.warning,
          title: '图鉴打不开',
          message: '本地库可能出了点问题。',
          actionLabel: '重试',
          onAction: () => ref.invalidate(atlasDrinksProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const CaEmpty(
              illustrationAsset: 'assets/illustrations/empty_atlas.svg',
              title: '这一格还空着',
              message: '换个板块再翻翻。',
            );
          }
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: caAtlasCardAspect(
                      MediaQuery.sizeOf(context).width,
                      columns,
                    ),
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => CaDrinkCard(
                      drink: items[index],
                      showTags: columns == 1,
                    ),
                    childCount: items.length,
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  child: Text(
                    '${items.length} 款',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
