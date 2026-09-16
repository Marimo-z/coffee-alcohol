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

final categoryDrinksProvider = FutureProvider.autoDispose
    .family<List<DrinkSummary>, String>((ref, id) {
      ref.watch(userListsChangedProvider);
      final domain = ref.watch(resolvedDomainProvider);
      return ref
          .watch(catalogRepositoryProvider)
          .listDrinks(domain, categoryId: id);
    });

// 分类浏览。
class CategoryPage extends ConsumerWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = ref.watch(categoryListProvider);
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
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  leading: SizedBox(
                    width: 56,
                    height: 56,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CaMediaHero(
                        path: item.coverAsset,
                        fallbackName: item.name,
                      ),
                    ),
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
                      builder: (_) => CategoryDrinksPage(category: item),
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
