import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_select_sheet.dart';
import '../../shared/widgets/ca_widgets.dart';

enum SearchAbvFilter { any, upTo15, upTo30, over30 }

class SearchQuery {
  const SearchQuery({
    this.text = '',
    this.ingredientId,
    this.tags = const [],
    this.abv = SearchAbvFilter.any,
  });

  final String text;
  final String? ingredientId;
  final List<String> tags;
  final SearchAbvFilter abv;

  bool get isIdle =>
      text.trim().isEmpty &&
      ingredientId == null &&
      tags.isEmpty &&
      abv == SearchAbvFilter.any;

  SearchQuery copyWith({
    String? text,
    String? ingredientId,
    bool clearIngredient = false,
    List<String>? tags,
    SearchAbvFilter? abv,
  }) {
    return SearchQuery(
      text: text ?? this.text,
      ingredientId: clearIngredient
          ? null
          : (ingredientId ?? this.ingredientId),
      tags: tags ?? this.tags,
      abv: abv ?? this.abv,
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
        minAbv: q.abv == SearchAbvFilter.over30 ? 30 : null,
        maxAbv: switch (q.abv) {
          SearchAbvFilter.upTo15 => 15,
          SearchAbvFilter.upTo30 => 30,
          _ => null,
        },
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

// 检索：关键词只搜名称；基酒、风味、酒精度分开筛。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final TextEditingController _controller;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _setQuery(SearchQuery query) {
    ref.read(searchQueryProvider.notifier).state = query;
  }

  SearchQuery get _query => ref.read(searchQueryProvider);

  @override
  Widget build(BuildContext context) {
    final domain = ref.watch(resolvedDomainProvider);
    final results = ref.watch(searchResultProvider);
    final ingredients = ref.watch(searchIngredientsProvider).value ?? const [];
    final tags = ref.watch(searchTagsProvider).value ?? const [];
    final query = ref.watch(searchQueryProvider);
    String? ingredientName;
    for (final item in ingredients) {
      if (item.id == query.ingredientId) {
        ingredientName = item.name;
        break;
      }
    }
    final ingredientLabel = domain == DrinkDomain.coffee ? '咖啡豆' : '基酒';
    final hasChips =
        ingredientName != null ||
        query.tags.isNotEmpty ||
        query.abv != SearchAbvFilter.any;

    return Scaffold(
      appBar: AppBar(title: const Text('检索')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _controller,
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(CaIcons.search),
                hintText: '搜中文名或英文名',
              ),
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 250), () {
                  _setQuery(_query.copyWith(text: value));
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FilterEntry(
                  label: ingredientLabel,
                  active: query.ingredientId != null,
                  onTap: () => _pickIngredient(ingredientLabel, ingredients),
                ),
                _FilterEntry(
                  label: query.tags.isEmpty ? '风味' : '风味 ${query.tags.length}',
                  active: query.tags.isNotEmpty,
                  onTap: () => _pickTags(tags),
                ),
                if (domain == DrinkDomain.alcohol)
                  _FilterEntry(
                    label: query.abv == SearchAbvFilter.any
                        ? '酒精度'
                        : query.abv.label,
                    active: query.abv != SearchAbvFilter.any,
                    onTap: _pickAbv,
                  ),
              ],
            ),
          ),
          if (hasChips)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (ingredientName != null)
                    InputChip(
                      label: Text(ingredientName),
                      visualDensity: VisualDensity.compact,
                      deleteIcon: const Icon(CaIcons.close, size: 16),
                      onDeleted: () =>
                          _setQuery(_query.copyWith(clearIngredient: true)),
                    ),
                  for (final tag in query.tags)
                    InputChip(
                      label: Text(tag),
                      visualDensity: VisualDensity.compact,
                      deleteIcon: const Icon(CaIcons.close, size: 16),
                      onDeleted: () {
                        final next = [..._query.tags]..remove(tag);
                        _setQuery(_query.copyWith(tags: next));
                      },
                    ),
                  if (query.abv != SearchAbvFilter.any)
                    InputChip(
                      label: Text(query.abv.label),
                      visualDensity: VisualDensity.compact,
                      deleteIcon: const Icon(CaIcons.close, size: 16),
                      onDeleted: () =>
                          _setQuery(_query.copyWith(abv: SearchAbvFilter.any)),
                    ),
                ],
              ),
            ),
          Expanded(
            child: query.isIdle
                ? const CaEmpty(
                    icon: CaIcons.search,
                    title: '搜一杯',
                    message: '搜名字，或按基酒、风味筛。',
                  )
                : results.when(
                    skipLoadingOnReload: true,
                    skipLoadingOnRefresh: true,
                    loading: () => const CaSkeletonList(),
                    error: (_, _) => const CaEmpty(
                      icon: CaIcons.warning,
                      title: '检索失败',
                      message: '试试再搜一次。',
                    ),
                    data: (items) {
                      if (items.isEmpty) {
                        return CaEmpty(
                          illustrationAsset:
                              'assets/illustrations/empty_search.svg',
                          title: '没有对上',
                          message: '试试少选一个风味，或换个名字。',
                          actionLabel: '清除筛选',
                          onAction: () {
                            _debounce?.cancel();
                            _controller.clear();
                            _setQuery(const SearchQuery());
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

  Future<void> _pickIngredient(
    String title,
    List<IngredientItem> ingredients,
  ) async {
    final pick = await showCaSelectSheet<String?>(
      context: context,
      title: title,
      value: _query.ingredientId,
      options: [
        const CaSelectOption(value: null, label: '不限'),
        for (final item in ingredients)
          CaSelectOption(value: item.id, label: item.name),
      ],
    );
    if (!mounted || pick == null || pick.isAction) return;
    _setQuery(
      _query.copyWith(
        ingredientId: pick.value,
        clearIngredient: pick.value == null,
      ),
    );
  }

  Future<void> _pickTags(List<String> tags) async {
    final pick = await showCaMultiSelectSheet<String>(
      context: context,
      title: '风味',
      selected: _query.tags,
      options: [for (final tag in tags) CaSelectOption(value: tag, label: tag)],
    );
    if (!mounted || pick == null) return;
    _setQuery(_query.copyWith(tags: pick));
  }

  Future<void> _pickAbv() async {
    final pick = await showCaSelectSheet<SearchAbvFilter>(
      context: context,
      title: '酒精度',
      value: _query.abv,
      options: [
        for (final item in SearchAbvFilter.values)
          CaSelectOption(
            value: item,
            label: item == SearchAbvFilter.any ? '不限' : item.label,
          ),
      ],
    );
    if (!mounted || pick == null || pick.isAction || pick.value == null) return;
    _setQuery(_query.copyWith(abv: pick.value!));
  }
}

class _FilterEntry extends StatelessWidget {
  const _FilterEntry({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      showCheckmark: false,
      visualDensity: VisualDensity.compact,
      selected: active,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 4),
          const Icon(CaIcons.caretDown, size: 14),
        ],
      ),
      onSelected: (_) => onTap(),
    );
  }
}

extension on SearchAbvFilter {
  String get label => switch (this) {
    SearchAbvFilter.any => '酒精度',
    SearchAbvFilter.upTo15 => '≤15%',
    SearchAbvFilter.upTo30 => '≤30%',
    SearchAbvFilter.over30 => '>30%',
  };
}
