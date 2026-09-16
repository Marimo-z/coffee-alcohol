import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_colors.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final drinkDetailProvider = StreamProvider.autoDispose
    .family<DrinkDetail?, String>((ref, id) {
      final repo = ref.watch(catalogRepositoryProvider);
      unawaited(repo.recordView(id));
      return repo.watchDrinkDetail(id);
    });

// 饮品详情：介绍、风味、配方、步骤。
class DrinkDetailPage extends ConsumerWidget {
  const DrinkDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(drinkDetailProvider(id));
    final unit =
        ref.watch(settingsControllerProvider).value?.volumeUnit ??
        VolumeUnit.ml;
    final scheme = Theme.of(context).colorScheme;
    final extras = context.caColors;

    return async.when(
      loading: () => const Scaffold(body: CaSkeletonList()),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: const CaEmpty(
          icon: CaIcons.warning,
          title: '打不开这杯',
          message: '试试再进一次。',
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const CaEmpty(
              icon: CaIcons.coffee,
              title: '图鉴里没有这杯',
              message: '也许它已经撤下了。',
            ),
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
                  if (drink.isUser)
                    IconButton(
                      tooltip: '编辑',
                      onPressed: () =>
                          context.push('/me/custom/${drink.id}/edit'),
                      icon: const Icon(CaIcons.pencil),
                    ),
                  IconButton(
                    onPressed: () async {
                      await ref
                          .read(userListRepositoryProvider)
                          .toggleFavorite(drink.id);
                    },
                    icon: Icon(
                      drink.isFavorite ? CaIcons.heartFill : CaIcons.heart,
                      color: drink.isFavorite ? scheme.secondary : null,
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CaDrinkHero(drink: drink),
                      DecoratedBox(
                        decoration: BoxDecoration(color: extras.heroScrim),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
                sliver: SliverList.list(
                  children: [
                    if (drink.hasEnglishName) ...[
                      Text(
                        drink.nameZh,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        drink.nameEn!,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    ] else
                      Text(
                        drink.nameZh,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        if (drink.isIba) const CaTag('IBA'),
                        if (drink.isUser) const CaTag('特调'),
                        CaTag(detail.categoryName),
                        if (drink.domain == DrinkDomain.alcohol)
                          CaTag(formatAbv(drink.abvPercent)),
                        if (drink.domain == DrinkDomain.coffee &&
                            drink.grind != null)
                          CaTag(formatGrind(drink.grind!)),
                        if (detail.baseIngredientName != null)
                          CaTag(detail.baseIngredientName!),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const CaSectionTitle('介绍'),
                    Text(
                      detail.intro,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '风味',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              for (final tag in drink.flavorTags) CaTag(tag),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (detail.flavorRadar.isNotEmpty) ...[
                      const SizedBox(height: 40),
                      SizedBox(
                        height: 240,
                        child: RadarChart(
                          RadarChartData(
                            dataSets: [
                              RadarDataSet(
                                dataEntries: [
                                  for (final note in detail.flavorRadar)
                                    RadarEntry(value: note.value.toDouble()),
                                ],
                                fillColor: extras.radarFill,
                                borderColor: scheme.primary,
                                borderWidth: 2,
                                entryRadius: 2,
                              ),
                            ],
                            radarBackgroundColor: scheme.surface.withValues(
                              alpha: 0,
                            ),
                            radarBorderData: BorderSide(
                              color: scheme.outline.withValues(alpha: 0.15),
                            ),
                            tickBorderData: BorderSide(
                              color: scheme.outline.withValues(alpha: 0.15),
                            ),
                            gridBorderData: BorderSide(
                              color: scheme.outline.withValues(alpha: 0.15),
                            ),
                            ticksTextStyle: TextStyle(
                              color: scheme.surface.withValues(alpha: 0),
                              fontSize: 0,
                            ),
                            tickCount: 5,
                            titleTextStyle: Theme.of(
                              context,
                            ).textTheme.labelSmall,
                            getTitle: (index, _) => RadarChartTitle(
                              text: detail.flavorRadar[index].label,
                            ),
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
                            Expanded(
                              child: Text(
                                line.name,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              formatAmount(
                                line.amountMl,
                                line.amountLabel,
                                unit,
                              ),
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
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
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: scheme.primary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        detail.steps[i],
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(height: 1.6),
                      ),
                      const SizedBox(height: 24),
                    ],
                    if (detail.tips != null) ...[
                      const CaSectionTitle('技巧'),
                      Text(
                        detail.tips!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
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
                        await ref
                            .read(userListRepositoryProvider)
                            .toggleFavorite(drink.id);
                      },
                      icon: Icon(
                        drink.isFavorite ? CaIcons.heartFill : CaIcons.heart,
                      ),
                      label: Text(drink.isFavorite ? '已收藏' : '收藏'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () async {
                        if (drink.onMenu) {
                          await ref
                              .read(userListRepositoryProvider)
                              .toggleMenu(drink.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('已从${drink.domain.sheetName}下架'),
                              ),
                            );
                          }
                          return;
                        }
                        final price = await showDialog<String>(
                          context: context,
                          builder: (context) => _MenuPriceDialog(
                            sheetName: drink.domain.sheetName,
                            currency:
                                ref
                                    .read(settingsControllerProvider)
                                    .value
                                    ?.priceCurrency ??
                                PriceCurrency.cny,
                          ),
                        );
                        if (price == null) return;
                        await ref
                            .read(userListRepositoryProvider)
                            .toggleMenu(drink.id, price: price);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('已加入${drink.domain.sheetName}'),
                            ),
                          );
                        }
                      },
                      child: Text(
                        drink.onMenu
                            ? '从${drink.domain.sheetName}下架'
                            : '上架${drink.domain.sheetName}',
                      ),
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

class _MenuPriceDialog extends StatefulWidget {
  const _MenuPriceDialog({required this.sheetName, required this.currency});

  final String sheetName;
  final PriceCurrency currency;

  @override
  State<_MenuPriceDialog> createState() => _MenuPriceDialogState();
}

class _MenuPriceDialogState extends State<_MenuPriceDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('上架${widget.sheetName}'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          TextInputFormatter.withFunction((oldValue, newValue) {
            return isMenuPriceInput(newValue.text) ? newValue : oldValue;
          }),
        ],
        decoration: InputDecoration(
          labelText: '价格（选填）',
          hintText: '请输入价格',
          prefixText: '${widget.currency.symbol} ',
          counterText: '',
        ),
        onSubmitted: (value) =>
            Navigator.of(context).pop(normalizeMenuPrice(value) ?? ''),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            context,
          ).pop(normalizeMenuPrice(_controller.text) ?? ''),
          child: const Text('上架'),
        ),
      ],
    );
  }
}
