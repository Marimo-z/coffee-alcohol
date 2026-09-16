import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../domain/time_of_day_policy.dart';
import '../../shared/widgets/ca_widgets.dart';

final favoritesFilterProvider = StateProvider.autoDispose<DrinkDomain?>(
  (ref) => null,
);

final favoritesListProvider = StreamProvider.autoDispose<List<DrinkSummary>>((
  ref,
) {
  final filter = ref.watch(favoritesFilterProvider);
  return ref.watch(userListRepositoryProvider).watchFavorites(domain: filter);
});

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(favoritesFilterProvider);
    final list = ref.watch(favoritesListProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SegmentedButton<DrinkDomain?>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: null, label: Text('All')),
                  ButtonSegment(
                    value: DrinkDomain.coffee,
                    label: Text('Coffee'),
                  ),
                  ButtonSegment(
                    value: DrinkDomain.alcohol,
                    label: Text('Alcohol'),
                  ),
                ],
                selected: {filter},
                onSelectionChanged: (value) =>
                    ref.read(favoritesFilterProvider.notifier).state =
                        value.first,
                emptySelectionAllowed: false,
              ),
            ),
            Expanded(
              child: list.when(
                loading: () => const CaSkeletonList(),
                error: (_, _) =>
                    const CaEmpty(icon: CaIcons.warning, message: '收藏加载失败'),
                data: (items) {
                  if (items.isEmpty) {
                    return CaEmpty(
                      illustrationAsset:
                          'assets/illustrations/empty_favorites.svg',
                      icon: CaIcons.emptyFavorites,
                      message: '还没有收藏。去图鉴里点一颗心。',
                      actionLabel: '去图鉴',
                      onAction: () => GoRouter.of(context).go('/atlas'),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) =>
                        CaDrinkTile(drink: items[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsControllerProvider);
    final night = ref.watch(isNightProvider);
    final domain = ref.watch(resolvedDomainProvider);
    final themeMode = ref.watch(resolvedThemeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('外观与格式')),
      body: async.when(
        loading: () => const CaSkeletonList(),
        error: (_, _) =>
            const CaEmpty(icon: CaIcons.warning, message: '设置读不出来'),
        data: (settings) {
          final banner =
              '现在是${night ? '夜晚' : '白天'} · ${domain.label}板块 · ${themeMode == ThemeMode.dark ? '暗色' : '明亮'}外观';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(banner),
                ),
              ),
              const SizedBox(height: 16),
              const CaSectionTitle('外观'),
              SegmentedButton<ThemePref>(
                segments: const [
                  ButtonSegment(value: ThemePref.light, label: Text('明亮')),
                  ButtonSegment(value: ThemePref.dark, label: Text('暗色')),
                  ButtonSegment(
                    value: ThemePref.followTime,
                    label: Text('跟随时间'),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(themeMode: value.first));
                },
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('板块'),
              SegmentedButton<DomainPref>(
                segments: const [
                  ButtonSegment(value: DomainPref.coffee, label: Text('咖啡')),
                  ButtonSegment(value: DomainPref.alcohol, label: Text('酒')),
                  ButtonSegment(
                    value: DomainPref.followTime,
                    label: Text('跟随时间'),
                  ),
                ],
                selected: {settings.domainMode},
                onSelectionChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(domainMode: value.first));
                },
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('时段'),
              ListTile(
                title: const Text('白天开始'),
                trailing: Text(_fmt(settings.dayStartMinutes)),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: minutesToTime(settings.dayStartMinutes),
                  );
                  if (picked == null) return;
                  final minutes = timeToMinutes(picked);
                  if (minutes == settings.nightStartMinutes) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('白天与夜晚开始时刻不能相同')),
                      );
                    }
                    return;
                  }
                  await ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(
                        settings.copyWith(dayStartMinutes: minutes),
                      );
                },
              ),
              ListTile(
                title: const Text('夜晚开始'),
                trailing: Text(_fmt(settings.nightStartMinutes)),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: minutesToTime(settings.nightStartMinutes),
                  );
                  if (picked == null) return;
                  final minutes = timeToMinutes(picked);
                  if (minutes == settings.dayStartMinutes) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('白天与夜晚开始时刻不能相同')),
                      );
                    }
                    return;
                  }
                  await ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(
                        settings.copyWith(nightStartMinutes: minutes),
                      );
                },
              ),
              Text(
                '从夜晚开始到白天开始算夜晚，其余为白天。',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('格式'),
              SegmentedButton<VolumeUnit>(
                segments: const [
                  ButtonSegment(value: VolumeUnit.ml, label: Text('ml')),
                  ButtonSegment(value: VolumeUnit.oz, label: Text('oz')),
                ],
                selected: {settings.volumeUnit},
                onSelectionChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(volumeUnit: value.first));
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('价格单位'),
                trailing: DropdownButton<PriceCurrency>(
                  value: settings.priceCurrency,
                  isDense: true,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final item in PriceCurrency.values)
                      DropdownMenuItem(
                        value: item,
                        child: Text(item.menuLabel),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    ref
                        .read(settingsControllerProvider.notifier)
                        .saveSettings(settings.copyWith(priceCurrency: value));
                  },
                ),
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('提醒'),
              SwitchListTile(
                title: const Text('时段切换通知'),
                subtitle: const Text('默认关闭，仅本机提醒'),
                value: settings.notifyDomainSwitch,
                onChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(
                        settings.copyWith(notifyDomainSwitch: value),
                      );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  String _fmt(int minutes) {
    final t = minutesToTime(minutes);
    return '${twoDigits(t.hour)}:${twoDigits(t.minute)}';
  }
}
