import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

final categoryListProvider = StreamProvider.autoDispose<List<CategoryItem>>((
  ref,
) {
  final domain = ref.watch(resolvedDomainProvider);
  return ref.watch(catalogRepositoryProvider).watchCategories(domain);
});

final categoryDrinksProvider = StreamProvider.autoDispose
    .family<List<DrinkSummary>, String>((ref, id) {
      final domain = ref.watch(resolvedDomainProvider);
      return ref
          .watch(catalogRepositoryProvider)
          .watchDrinks(domain, categoryId: id);
    });

// 分类浏览；左侧手柄长按拖动改顺序。
class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoryListProvider);
    final domain = ref.watch(resolvedDomainProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('分类'),
        actions: [
          IconButton(
            tooltip: '新增分类',
            onPressed: () => context.push('/categories/new'),
            icon: const Icon(CaIcons.plus),
          ),
        ],
      ),
      body: cats.when(
        loading: () => const CaSkeletonList(),
        error: (_, _) => const CaEmpty(
          icon: CaIcons.warning,
          title: '分类加载失败',
          message: '试试再进一次。',
        ),
        data: (items) {
          if (items.isEmpty) {
            return const CaEmpty(
              illustrationAsset: 'assets/illustrations/empty_atlas.svg',
              title: '还没有分类',
              message: '图鉴里这一板块暂时空着。',
            );
          }
          return ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            buildDefaultDragHandles: false,
            onReorderItem: (oldIndex, newIndex) {
              final next = [...items];
              final item = next.removeAt(oldIndex);
              next.insert(newIndex, item);
              ref
                  .read(userCatalogRepositoryProvider)
                  .reorderCategories(
                    domain,
                    next.map((e) => e.id).toList(),
                  );
            },
            itemBuilder: (context, index) {
              final item = items[index];
              return Padding(
                key: ValueKey(item.id),
                padding: EdgeInsets.only(
                  bottom: index == items.length - 1 ? 0 : 12,
                ),
                child: ReorderableDelayedDragStartListener(
                  index: index,
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        CaIcons.dragHandle,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      title: Text(item.name),
                      subtitle: Text(
                        item.isUser
                            ? '${item.drinkCount} 款 · 自制'
                            : '${item.drinkCount} 款',
                      ),
                      trailing: item.isUser
                          ? IconButton(
                              tooltip: '编辑',
                              onPressed: () =>
                                  context.push('/categories/${item.id}/edit'),
                              icon: const Icon(CaIcons.pencil),
                            )
                          : const Icon(CaIcons.caretRight),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              CategoryDrinksPage(category: item),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CategoryDrinksPage extends ConsumerWidget {
  const CategoryDrinksPage({super.key, required this.category});

  final CategoryItem category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drinks = ref.watch(categoryDrinksProvider(category.id));
    return Scaffold(
      appBar: AppBar(title: Text(category.name)),
      body: drinks.when(
        loading: () => const CaSkeletonList(),
        error: (_, _) => const CaEmpty(
          icon: CaIcons.warning,
          title: '加载失败',
          message: '试试再进一次。',
        ),
        data: (items) {
          if (items.isEmpty) {
            return const CaEmpty(
              illustrationAsset: 'assets/illustrations/empty_atlas.svg',
              title: '这一类还空着',
              message: '去图鉴里看看别的。',
            );
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) => CaDrinkTile(
              drink: items[index],
              trailing: IconButton(
                onPressed: () => context.push('/drinks/${items[index].id}'),
                icon: const Icon(CaIcons.caretRight),
              ),
            ),
          );
        },
      ),
    );
  }
}
