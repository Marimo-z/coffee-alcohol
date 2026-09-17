import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../core/media/ca_media_store.dart';
import '../../domain/models/models.dart';

/// 图鉴卡片宽高比：正方形图 + 名称区；一列再加一行风味标签。
double caAtlasCardAspect(double pageWidth, int columns) {
  final inner = pageWidth - 32;
  final cellW = columns <= 1 ? inner : (inner - 16) / 2;
  final textBlock = columns <= 1 ? 102.0 : 70.0;
  return cellW / (cellW + textBlock);
}

class CaDrinkCard extends StatelessWidget {
  const CaDrinkCard({super.key, required this.drink, this.showTags = false});

  final DrinkSummary drink;
  final bool showTags;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tags = drink.flavorTags.take(4).toList();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/drinks/${drink.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: CaDrinkHero(drink: drink)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    drink.listTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    drink.listSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  if (showTags && tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [for (final tag in tags) CaTag(tag)],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CaDrinkTile extends StatelessWidget {
  const CaDrinkTile({super.key, required this.drink, this.trailing});

  final DrinkSummary drink;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      leading: SizedBox(
        width: 56,
        height: 56,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CaDrinkHero(drink: drink),
        ),
      ),
      title: Text(drink.listTitle),
      subtitle: Text(
        drink.listSubtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: trailing,
      onTap: () => context.push('/drinks/${drink.id}'),
    );
  }
}

class CaDrinkHero extends StatelessWidget {
  const CaDrinkHero({super.key, required this.drink, this.aspect});

  final DrinkSummary drink;
  final double? aspect;

  @override
  Widget build(BuildContext context) {
    final child = CaMediaHero(
      path: drink.imageAsset,
      fallbackName: drink.listTitle,
    );
    if (aspect == null) return child;
    return AspectRatio(aspectRatio: aspect!, child: child);
  }
}

/// 种子走 Asset，用户图走本地文件。
class CaMediaHero extends StatelessWidget {
  const CaMediaHero({super.key, required this.fallbackName, this.path});

  final String? path;
  final String fallbackName;

  @override
  Widget build(BuildContext context) {
    final asset = path;
    if (asset == null || asset.isEmpty) {
      return CaInitialHero(name: fallbackName);
    }
    if (CaMediaStore.isAssetPath(asset)) {
      return Image.asset(
        asset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => CaInitialHero(name: fallbackName),
      );
    }
    try {
      final file = CaMediaStore.fileOf(asset);
      if (!file.existsSync()) {
        return CaInitialHero(name: fallbackName);
      }
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => CaInitialHero(name: fallbackName),
      );
    } on StateError {
      return CaInitialHero(name: fallbackName);
    }
  }
}

class CaInitialHero extends StatelessWidget {
  const CaInitialHero({super.key, required this.name, this.aspect});

  final String name;
  final double? aspect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final child = ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Text(
          name.characters.first,
          style: Theme.of(
            context,
          ).textTheme.displaySmall?.copyWith(color: scheme.primary),
        ),
      ),
    );
    if (aspect == null) return child;
    return AspectRatio(aspectRatio: aspect!, child: child);
  }
}

class CaSectionTitle extends StatelessWidget {
  const CaSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

// 风味标签：同一底色，靠文字区分。
class CaTag extends StatelessWidget {
  const CaTag(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}

// 空态：线稿插画、衬线标题、一句人话。
class CaEmpty extends StatelessWidget {
  const CaEmpty({
    super.key,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.illustrationAsset,
  });

  final IconData? icon;
  final String? illustrationAsset;
  final String? title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final asset = illustrationAsset;
    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (asset != null)
                SvgPicture.asset(
                  asset,
                  width: 168,
                  height: 168,
                  theme: SvgTheme(currentColor: scheme.primary),
                )
              else if (icon != null)
                Icon(icon, size: 64, color: scheme.primary),
              const SizedBox(height: 20),
              Container(width: 28, height: 1, color: scheme.outline),
              const SizedBox(height: 20),
              if (title != null) ...[
                Text(
                  title!,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall,
                ),
                const SizedBox(height: 10),
              ],
              Text(
                message,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.65,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 28),
                Align(
                  child: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(160, 48),
                    ),
                    onPressed: onAction,
                    child: Text(actionLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class CaSkeletonBox extends StatelessWidget {
  const CaSkeletonBox({super.key, this.height, this.width, this.radius = 12});

  final double? height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class CaSkeletonGrid extends StatelessWidget {
  const CaSkeletonGrid({super.key, this.columns = 2});

  final int columns;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: caAtlasCardAspect(width, columns),
      ),
      itemCount: 6,
      itemBuilder: (_, _) => const CaSkeletonBox(),
    );
  }
}

class CaSkeletonList extends StatelessWidget {
  const CaSkeletonList({super.key, this.count = 8});

  final int count;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: count,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, _) => const CaSkeletonBox(height: 72),
    );
  }
}

class CaStatusScaffold extends StatelessWidget {
  const CaStatusScaffold({
    super.key,
    required this.asyncValue,
    required this.builder,
    this.title,
  });

  final AsyncValue<dynamic> asyncValue;
  final Widget Function(BuildContext context) builder;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      loading: () => const CaSkeletonList(),
      error: (error, _) =>
          const CaEmpty(icon: CaIcons.warning, title: '读库失败', message: '请重试。'),
      data: (_) => builder(context),
    );
  }
}

/// 序号与正文同一行高，首行对齐。
class CaNumberedLine extends StatelessWidget {
  const CaNumberedLine({super.key, required this.index, required this.body});

  final int index;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            twoDigits(index),
            style: style?.copyWith(
              color: scheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(body, style: style)),
      ],
    );
  }
}
