import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../domain/time_of_day_policy.dart';
import '../../shared/widgets/ca_select_sheet.dart';
import '../../shared/widgets/ca_widgets.dart';

// 外观与格式：两套开关分开，时段与读写项收进卡片。
class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(settingsControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('外观与格式')),
      body: async.when(
        loading: () => const CaSkeletonList(),
        error: (_, _) => const CaEmpty(
          icon: CaIcons.warning,
          title: '设置读不出来',
          message: '试试再进一次。',
        ),
        data: (settings) {
          final text = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              const CaSectionTitle('外观'),
              _segments<ThemePref>(
                selected: {settings.themeMode},
                segments: const [
                  ButtonSegment(value: ThemePref.light, label: Text('明亮')),
                  ButtonSegment(value: ThemePref.dark, label: Text('暗色')),
                  ButtonSegment(
                    value: ThemePref.followTime,
                    label: Text('跟随时间'),
                  ),
                ],
                onChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(themeMode: value));
                },
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('板块'),
              _segments<DomainPref>(
                selected: {settings.domainMode},
                segments: const [
                  ButtonSegment(value: DomainPref.coffee, label: Text('咖啡')),
                  ButtonSegment(value: DomainPref.alcohol, label: Text('酒')),
                  ButtonSegment(
                    value: DomainPref.followTime,
                    label: Text('跟随时间'),
                  ),
                ],
                onChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(domainMode: value));
                },
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('时段'),
              _GroupCard(
                children: [
                  ListTile(
                    title: const Text('白天开始'),
                    trailing: Text(
                      _fmt(settings.dayStartMinutes),
                      style: text.bodyMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    onTap: () => _pickStart(
                      context: context,
                      ref: ref,
                      currentMinutes: settings.dayStartMinutes,
                      otherMinutes: settings.nightStartMinutes,
                      copy: (minutes) =>
                          settings.copyWith(dayStartMinutes: minutes),
                    ),
                  ),
                  ListTile(
                    title: const Text('夜晚开始'),
                    trailing: Text(
                      _fmt(settings.nightStartMinutes),
                      style: text.bodyMedium?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    onTap: () => _pickStart(
                      context: context,
                      ref: ref,
                      currentMinutes: settings.nightStartMinutes,
                      otherMinutes: settings.dayStartMinutes,
                      copy: (minutes) =>
                          settings.copyWith(nightStartMinutes: minutes),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('图鉴'),
              _segments<int>(
                selected: {settings.atlasColumns},
                segments: const [
                  ButtonSegment(value: 1, label: Text('1列')),
                  ButtonSegment(value: 2, label: Text('2列')),
                ],
                onChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(atlasColumns: value));
                },
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('格式'),
              _segments<VolumeUnit>(
                selected: {settings.volumeUnit},
                segments: const [
                  ButtonSegment(value: VolumeUnit.ml, label: Text('ml')),
                  ButtonSegment(value: VolumeUnit.oz, label: Text('oz')),
                ],
                onChanged: (value) {
                  ref
                      .read(settingsControllerProvider.notifier)
                      .saveSettings(settings.copyWith(volumeUnit: value));
                },
              ),
              const SizedBox(height: 12),
              _GroupCard(
                children: [
                  CaSelectTile<PriceCurrency>(
                    title: '价格单位',
                    value: settings.priceCurrency,
                    options: [
                      for (final item in PriceCurrency.values)
                        CaSelectOption(value: item, label: item.menuLabel),
                    ],
                    onSelected: (value) {
                      ref
                          .read(settingsControllerProvider.notifier)
                          .saveSettings(
                            settings.copyWith(priceCurrency: value),
                          );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const CaSectionTitle('提醒'),
              _GroupCard(
                children: [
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
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _pickStart({
    required BuildContext context,
    required WidgetRef ref,
    required int currentMinutes,
    required int otherMinutes,
    required AppSettings Function(int minutes) copy,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: minutesToTime(currentMinutes),
    );
    if (picked == null) return;
    final minutes = timeToMinutes(picked);
    if (minutes == otherMinutes) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('白天与夜晚开始时刻不能相同')));
      }
      return;
    }
    await ref
        .read(settingsControllerProvider.notifier)
        .saveSettings(copy(minutes));
  }

  String _fmt(int minutes) {
    final t = minutesToTime(minutes);
    return '${twoDigits(t.hour)}:${twoDigits(t.minute)}';
  }
}

Widget _segments<T>({
  required Set<T> selected,
  required List<ButtonSegment<T>> segments,
  required ValueChanged<T> onChanged,
}) {
  return SizedBox(
    width: double.infinity,
    child: SegmentedButton<T>(
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      segments: segments,
      selected: selected,
      emptySelectionAllowed: false,
      onSelectionChanged: (value) => onChanged(value.first),
    ),
  );
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
