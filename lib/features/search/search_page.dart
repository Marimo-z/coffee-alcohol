import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

class SearchQuery {
  const SearchQuery({
    this.text = '',
    this.ingredientId,
    this.tags = const [],
    this.minAbv,
    this.maxAbv,
  });

  final String text;
  final String? ingredientId;
  final List<String> tags;
  final double? minAbv;
  final double? maxAbv;

  SearchQuery copyWith({
    String? text,
    String? ingredientId,
    bool clearIngredient = false,
    List<String>? tags,
    double? minAbv,
    double? maxAbv,
    bool clearAbv = false,
  }) {
    return SearchQuery(
      text: text ?? this.text,
      ingredientId: clearIngredient
          ? null
          : (ingredientId ?? this.ingredientId),
      tags: tags ?? this.tags,
      minAbv: clearAbv ? null : (minAbv ?? this.minAbv),
      maxAbv: clearAbv ? null : (maxAbv ?? this.maxAbv),
    );
  }
}

final searchQueryProvider = StateProvider.autoDispose<SearchQuery>(
  (ref) => const SearchQuery(),
);

final searchResultProvider = FutureProvider.autoDispose<List<DrinkSummary>>((
  ref,
) {
  ref.watch(userListsChangedProvider);
  final domain = ref.watch(resolvedDomainProvider);
  final q = ref.watch(searchQueryProvider);
  return ref
      .watch(catalogRepositoryProvider)
      .search(
        domain: domain,
        query: q.text,
        ingredientId: q.ingredientId,
        flavorTags: q.tags,
        minAbv: q.minAbv,
        maxAbv: q.maxAbv,
      );
});

final searchIngredientsProvider =
    FutureProvider.autoDispose<List<IngredientItem>>((ref) {
      final domain = ref.watch(resolvedDomainProvider);
      final kind = domain == DrinkDomain.coffee
          ? IngredientKind.bean
          : IngredientKind.spirit;
      return ref.watch(catalogRepositoryProvider).listIngredients(kind);
    });

final searchTagsProvider = FutureProvider.autoDispose<List<String>>((ref) {
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(catalogRepositoryProvider).allFlavorTags(domain);
});

// 检索：名称、风味、基酒/豆、酒精度。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final domain = ref.watch(resolvedDomainProvider);
    final results = ref.watch(searchResultProvider);
    final ingredients = ref.watch(searchIngredientsProvider).value ?? const [];
    final tags = ref.watch(searchTagsProvider).value ?? const [];
    final query = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('检索')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(CaIcons.search),
                hintText: '搜名字、简介、风味',
              ),
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).state = query.copyWith(
                  text: value,
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final item in ingredients)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(item.name),
                      selected: query.ingredientId == item.id,
                      onSelected: (selected) {
                        ref.read(searchQueryProvider.notifier).state = query
                            .copyWith(
                              ingredientId: item.id,
                              clearIngredient: !selected,
                            );
                      },
                    ),
                  ),
                for (final tag in tags)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(tag),
                      selected: query.tags.contains(tag),
                      onSelected: (selected) {
                        final next = [...query.tags];
                        if (selected) {
                          next.add(tag);
                        } else {
                          next.remove(tag);
                        }
                        ref.read(searchQueryProvider.notifier).state = query
                            .copyWith(tags: next);
                      },
                    ),
                  ),
                if (domain == DrinkDomain.alcohol)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('ABV ≤ 30'),
                      selected: query.maxAbv == 30,
                      onSelected: (selected) {
                        ref.read(searchQueryProvider.notifier).state = query
                            .copyWith(maxAbv: 30, clearAbv: !selected);
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: results.when(
              loading: () => const CaSkeletonList(),
              error: (_, _) => const CaEmpty(
                icon: CaIcons.warning,
                title: '检索失败',
                message: '试试再搜一次。',
              ),
              data: (items) {
                if (items.isEmpty) {
                  return CaEmpty(
                    illustrationAsset: 'assets/illustrations/empty_search.svg',
                    title: '没有对上',
                    message: '试试少选一个风味，或换个名字。',
                    actionLabel: '清除筛选',
                    onAction: () {
                      _controller.clear();
                      ref.read(searchQueryProvider.notifier).state =
                          const SearchQuery();
                    },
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
    );
  }
}
