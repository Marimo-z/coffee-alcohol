import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

import '../../domain/models/models.dart';

class CaDrinkCard extends StatelessWidget {
  const CaDrinkCard({super.key, required this.drink, this.compact = false});

  final DrinkSummary drink;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/drinks/${drink.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CaDrinkHero(drink: drink),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(drink.listTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(drink.listSubtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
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
      leading: SizedBox(width: 56, height: 56, child: ClipRRect(borderRadius: BorderRadius.circular(8), child: CaDrinkHero(drink: drink))),
      title: Text(drink.listTitle),
      subtitle: Text(drink.listSubtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: scheme.onSurfaceVariant)),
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
  const CaEmpty({super.key, required this.message, this.actionLabel, this.onAction, required this.icon});

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 72, color: scheme.primary),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5)),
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

class CaStatusScaffold extends StatelessWidget {
  const CaStatusScaffold({super.key, required this.asyncValue, required this.builder, this.title});

  final AsyncValue<dynamic> asyncValue;
  final Widget Function(BuildContext context) builder;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return asyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => const CaEmpty(icon: PhosphorIconsRegular.warningCircle, message: '读库失败，请重试'),
      data: (_) => builder(context),
    );
  }
}
