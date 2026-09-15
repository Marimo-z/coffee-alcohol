import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';

class CaDrinkCard extends StatelessWidget {
  const CaDrinkCard({super.key, required this.drink, this.compact = false, this.wide = false});

  final DrinkSummary drink;
  final bool compact;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (wide) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/drinks/${drink.id}'),
          child: SizedBox(
            height: 112,
            child: Row(
              children: [
                SizedBox(width: 112, child: CaDrinkHero(drink: drink)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          drink.listTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          drink.listSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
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
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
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
        child: ClipRRect(borderRadius: BorderRadius.circular(8), child: CaDrinkHero(drink: drink)),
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
    final asset = drink.imageAsset;
    final Widget child;
    if (asset == null || asset.isEmpty) {
      child = CaInitialHero(name: drink.listTitle);
    } else {
      child = Image.asset(
        asset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => CaInitialHero(name: drink.listTitle),
      );
    }
    if (aspect == null) return child;
    return AspectRatio(aspectRatio: aspect!, child: child);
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
          style: Theme.of(context).textTheme.displaySmall?.copyWith(color: scheme.primary),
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

class CaEmpty extends StatelessWidget {
  const CaEmpty({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.icon,
    this.illustrationAsset,
  });

  final IconData? icon;
  final String? illustrationAsset;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final asset = illustrationAsset;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (asset != null)
              SvgPicture.asset(
                asset,
                width: 96,
                height: 96,
                colorFilter: ColorFilter.mode(scheme.primary, BlendMode.srcIn),
              )
            else if (icon != null)
              Icon(icon, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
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
    if (columns == 1) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: 6,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, _) => const CaSkeletonBox(height: 112),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.72,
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
  const CaStatusScaffold({super.key, required this.asyncValue, required this.builder, this.title});

  final AsyncValue<dynamic> asyncValue;
  final Widget Function(BuildContext context) builder;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      loading: () => const CaSkeletonList(),
      error: (error, _) => const CaEmpty(icon: CaIcons.warning, message: '读库失败，请重试'),
      data: (_) => builder(context),
    );
  }
}
