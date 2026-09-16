import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final userDrinksProvider = StreamProvider.autoDispose<List<DrinkSummary>>((ref) {
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(userCatalogRepositoryProvider).watchUserDrinks(domain);
});

// 当前板块下的用户特调列表。
class CustomDrinksPage extends ConsumerWidget {
  const CustomDrinksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domain = ref.watch(resolvedDomainProvider);
    final async = ref.watch(userDrinksProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(domain == DrinkDomain.coffee ? '咖啡特调' : '酒特调'),
        actions: [
          IconButton(
            tooltip: '新建',
            onPressed: () => context.push('/me/custom/new'),
            icon: const Icon(CaIcons.plus),
          ),
        ],
      ),
      body: async.when(
        loading: () => const CaSkeletonList(),
        error: (_, _) => const CaEmpty(
          icon: CaIcons.warning,
          title: '特调读不出来',
          message: '试试再进一次。',
        ),
        data: (items) {
          if (items.isEmpty) {
            return CaEmpty(
              illustrationAsset: 'assets/illustrations/empty_atlas.svg',
              title: '还没有特调',
              message: domain == DrinkDomain.coffee
                  ? '记下自己的咖啡配方。'
                  : '记下自己的酒谱。',
              actionLabel: '新建',
              onAction: () => context.push('/me/custom/new'),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 32),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final drink = items[index];
              return CaDrinkTile(
                drink: drink,
                trailing: IconButton(
                  tooltip: '编辑',
                  onPressed: () => context.push('/me/custom/${drink.id}/edit'),
                  icon: const Icon(CaIcons.pencil),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
