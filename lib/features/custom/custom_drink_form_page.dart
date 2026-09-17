import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../core/format.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_select_sheet.dart';
import '../../shared/widgets/ca_widgets.dart';

const _grinds = ['极细', '中细', '中', '中粗', '粗'];

class _RecipeRow {
  _RecipeRow({
    String name = '',
    String amount = '',
    this.ingredientId,
    this.isBase = false,
  }) : name = TextEditingController(text: name),
       amount = TextEditingController(text: amount);

  final TextEditingController name;
  final TextEditingController amount;
  String? ingredientId;
  bool isBase;

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class _StepRow {
  _StepRow([String text = '']) : body = TextEditingController(text: text);

  final TextEditingController body;

  void dispose() => body.dispose();
}

// 新建或编辑用户特调，覆盖完整配方字段。
class CustomDrinkFormPage extends ConsumerStatefulWidget {
  const CustomDrinkFormPage({super.key, this.drinkId});

  final String? drinkId;

  @override
  ConsumerState<CustomDrinkFormPage> createState() =>
      _CustomDrinkFormPageState();
}

class _CustomDrinkFormPageState extends ConsumerState<CustomDrinkFormPage> {
  final _nameZh = TextEditingController();
  final _nameEn = TextEditingController();
  final _summary = TextEditingController();
  final _intro = TextEditingController();
  final _tagInput = TextEditingController();
  final _abv = TextEditingController();
  DrinkDomain _domain = DrinkDomain.coffee;
  String? _categoryId;
  String? _categoryName;
  var _categoryIsUser = false;
  String? _imageAsset;
  String? _pendingImagePath;
  String? _grind;
  final _tags = <String>[];
  final _recipe = <_RecipeRow>[];
  final _steps = <_StepRow>[];
  var _loading = true;
  var _saving = false;

  bool get _isEdit => widget.drinkId != null;

  @override
  void initState() {
    super.initState();
    _domain = ref.read(resolvedDomainProvider);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final id = widget.drinkId;
    if (id == null) {
      setState(() => _loading = false);
      return;
    }
    final detail = await ref.read(catalogRepositoryProvider).drinkDetail(id);
    if (!mounted) return;
    if (detail == null || !detail.summary.isUser) {
      setState(() => _loading = false);
      return;
    }
    final drink = detail.summary;
    _nameZh.text = drink.nameZh;
    _nameEn.text = drink.nameEn ?? '';
    _summary.text = drink.summary;
    _intro.text = detail.intro;
    _domain = drink.domain;
    _categoryId = drink.categoryId;
    _imageAsset = drink.imageAsset;
    _grind = drink.grind;
    if (drink.abvPercent != null) {
      final abv = drink.abvPercent!;
      _abv.text = abv == abv.roundToDouble()
          ? '${abv.toInt()}'
          : abv.toString();
    }
    _tags
      ..clear()
      ..addAll(drink.flavorTags);
    for (final line in detail.recipe) {
      final grams = drink.domain == DrinkDomain.coffee &&
          (line.isBase || line.ingredientId != null);
      _recipe.add(
        _RecipeRow(
          name: line.name,
          amount: grams
              ? beanAmountForEditor(line.amountLabel ?? '')
              : (line.amountLabel ?? ''),
          ingredientId: line.ingredientId,
          isBase: line.isBase,
        ),
      );
    }
    for (final step in detail.steps) {
      _steps.add(_StepRow(step));
    }
    await _syncCategoryMeta();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _syncCategoryMeta() async {
    final id = _categoryId;
    if (id == null) {
      _categoryName = null;
      _categoryIsUser = false;
      return;
    }
    final cats = await ref
        .read(catalogRepositoryProvider)
        .listCategories(_domain);
    CategoryItem? found;
    for (final cat in cats) {
      if (cat.id == id) {
        found = cat;
        break;
      }
    }
    if (found == null) {
      _categoryId = null;
      _categoryName = null;
      _categoryIsUser = false;
      return;
    }
    _categoryName = found.name;
    _categoryIsUser = found.isUser;
  }

  @override
  void dispose() {
    _nameZh.dispose();
    _nameEn.dispose();
    _summary.dispose();
    _intro.dispose();
    _tagInput.dispose();
    _abv.dispose();
    for (final row in _recipe) {
      row.dispose();
    }
    for (final row in _steps) {
      row.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return;
    final path = file.path;
    if (path == null || path.isEmpty) return;
    setState(() => _pendingImagePath = path);
  }

  Future<void> _pickCategory() async {
    final cats = await ref
        .read(catalogRepositoryProvider)
        .listCategories(_domain);
    if (!mounted) return;
    final picked = await showCaSelectSheet<String>(
      context: context,
      title: '分类',
      value: _categoryId,
      options: [
        for (final cat in cats)
          CaSelectOption(
            value: cat.id,
            label: cat.name,
            subtitle: cat.isUser ? '自制' : null,
          ),
      ],
      actions: const [
        CaSelectSheetAction(
          id: 'manage',
          label: '管理分类',
          icon: CaIcons.category,
        ),
      ],
    );
    if (!mounted || picked == null) return;
    if (picked.isAction) {
      if (picked.actionId == 'manage') {
        await _manageCategories();
      }
      return;
    }
    final id = picked.value;
    if (id == null) return;
    CategoryItem? match;
    for (final cat in cats) {
      if (cat.id == id) {
        match = cat;
        break;
      }
    }
    setState(() {
      _categoryId = id;
      _categoryName = match?.name;
      _categoryIsUser = match?.isUser ?? false;
    });
  }

  Future<void> _manageCategories() async {
    await context.push('/categories');
    if (!mounted) return;
    await _syncCategoryMeta();
    if (mounted) setState(() {});
  }

  Future<void> _pickGrind() async {
    final picked = await showCaSelectSheet<String>(
      context: context,
      title: '研磨度',
      value: _grind,
      options: [
        for (final item in _grinds) CaSelectOption(value: item, label: item),
      ],
    );
    if (picked == null || picked.isAction) return;
    setState(() => _grind = picked.value);
  }

  Future<void> _pickIngredient(_RecipeRow row) async {
    final kind = _domain == DrinkDomain.coffee
        ? IngredientKind.bean
        : IngredientKind.spirit;
    final items = await ref
        .read(catalogRepositoryProvider)
        .listIngredients(kind);
    if (!mounted) return;
    final picked = await showCaSelectSheet<String?>(
      context: context,
      title: _domain == DrinkDomain.coffee ? '咖啡豆' : '基酒',
      value: row.ingredientId,
      options: [
        const CaSelectOption(value: null, label: '纯文本，不关联吧台'),
        for (final item in items)
          CaSelectOption(value: item.id, label: item.name),
      ],
    );
    if (picked == null || picked.isAction) return;
    setState(() {
      row.ingredientId = picked.value;
      if (picked.value != null) {
        final match = items.where((e) => e.id == picked.value);
        if (match.isNotEmpty && row.name.text.trim().isEmpty) {
          row.name.text = match.first.name;
        }
      }
      _syncBeanAmountField(row);
    });
  }

  void _addTag() {
    final text = _tagInput.text.trim();
    if (text.isEmpty || _tags.contains(text)) return;
    setState(() {
      _tags.add(text);
      _tagInput.clear();
    });
  }

  Future<void> _save() async {
    final name = _nameZh.text.trim();
    if (name.isEmpty) {
      _toast('请填写中文名');
      return;
    }
    if (_categoryId == null) {
      _toast('请选择分类');
      return;
    }
    double? abv;
    if (_domain == DrinkDomain.alcohol && _abv.text.trim().isNotEmpty) {
      abv = double.tryParse(_abv.text.trim());
      if (abv == null) {
        _toast('酒精度请填数字');
        return;
      }
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(userCatalogRepositoryProvider)
          .saveUserDrink(
            UserDrinkDraft(
              id: widget.drinkId,
              domain: _domain,
              categoryId: _categoryId!,
              nameZh: name,
              nameEn: _nameEn.text,
              summary: _summary.text,
              intro: _intro.text,
              imageAsset: _imageAsset,
              pendingImagePath: _pendingImagePath,
              flavorTags: List.of(_tags),
              recipe: [
                for (final row in _recipe)
                  RecipeLine(
                    name: row.name.text,
                    amountLabel: _usesGrams(row)
                        ? normalizeBeanAmount(row.amount.text)
                        : row.amount.text,
                    ingredientId: row.ingredientId,
                    isBase: row.isBase,
                  ),
              ],
              steps: [for (final row in _steps) row.body.text],
              grind: _grind,
              abvPercent: abv,
            ),
          );
      if (!mounted) return;
      context.pop();
    } catch (error) {
      if (!mounted) return;
      _toast('$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final id = widget.drinkId;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这杯特调？'),
        content: const Text('收藏和菜单里的记录也会一起清掉。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(userCatalogRepositoryProvider).deleteUserDrink(id);
    if (!mounted) return;
    context.go('/me/custom');
  }

  void _toast(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  bool _usesGrams(_RecipeRow row) =>
      _domain == DrinkDomain.coffee &&
      (row.isBase || row.ingredientId != null);

  void _syncBeanAmountField(_RecipeRow row) {
    if (!_usesGrams(row)) return;
    row.amount.text = beanAmountForEditor(
      row.amount.text.replaceFirst(RegExp(r'\s*ml$', caseSensitive: false), ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: CaSkeletonList());
    }
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? '编辑特调' : '新建特调'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: '删除',
              onPressed: _saving ? null : _delete,
              icon: const Icon(CaIcons.trash),
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          const CaSectionTitle('这杯是'),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<DrinkDomain>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: DrinkDomain.coffee,
                        label: Text('咖啡'),
                      ),
                      ButtonSegment(
                        value: DrinkDomain.alcohol,
                        label: Text('酒'),
                      ),
                    ],
                    selected: {_domain},
                    onSelectionChanged: (value) {
                      setState(() {
                        _domain = value.first;
                        _categoryId = null;
                        _categoryName = null;
                        _categoryIsUser = false;
                        _grind = _domain == DrinkDomain.coffee ? _grind : null;
                      });
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(_categoryName ?? '选择分类'),
                    subtitle: _categoryId == null
                        ? null
                        : Text(_categoryIsUser ? '自制' : '图鉴'),
                    leading: const Icon(CaIcons.category),
                    trailing: const Icon(CaIcons.caretRight),
                    onTap: _pickCategory,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const CaSectionTitle('样子'),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Material(
                    color: scheme.surfaceContainerHighest,
                    child: InkWell(
                      onTap: _pickImage,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_pendingImagePath != null)
                            Image.file(
                              File(_pendingImagePath!),
                              fit: BoxFit.cover,
                            )
                          else
                            CaMediaHero(
                              path: _imageAsset,
                              fallbackName: _nameZh.text.trim().isEmpty
                                  ? '图'
                                  : _nameZh.text.trim(),
                            ),
                          Positioned(
                            right: 12,
                            bottom: 12,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.surface.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      CaIcons.camera,
                                      size: 16,
                                      color: scheme.onSurface,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '换图',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameZh,
                        decoration: const InputDecoration(labelText: '中文名'),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameEn,
                        decoration: const InputDecoration(labelText: '英文名（选填）'),
                        textInputAction: TextInputAction.next,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const CaSectionTitle('介绍'),
          TextField(
            controller: _summary,
            decoration: const InputDecoration(labelText: '一句话'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _intro,
            decoration: const InputDecoration(labelText: '介绍'),
            minLines: 3,
            maxLines: 8,
          ),
          const SizedBox(height: 20),
          const CaSectionTitle('风味标签'),
          if (_tags.isNotEmpty) ...[
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final tag in _tags)
                  InputChip(
                    label: Text(tag),
                    onDeleted: () => setState(() => _tags.remove(tag)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          TextField(
            controller: _tagInput,
            decoration: const InputDecoration(
              labelText: '添加标签',
              hintText: '回车加入',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _addTag(),
          ),
          const SizedBox(height: 24),
          const CaSectionTitle('配方'),
          for (var i = 0; i < _recipe.length; i++)
            _recipeCard(context, _recipe[i], i),
          _AddBlockButton(
            label: '添加一行',
            onTap: () => setState(() => _recipe.add(_RecipeRow())),
          ),
          const SizedBox(height: 24),
          const CaSectionTitle('步骤'),
          for (var i = 0; i < _steps.length; i++) _stepCard(context, i),
          _AddBlockButton(
            label: '添加一步',
            onTap: () => setState(() => _steps.add(_StepRow())),
          ),
          if (_domain == DrinkDomain.coffee) ...[
            const SizedBox(height: 24),
            const CaSectionTitle('研磨度'),
            Card(
              child: ListTile(
                title: Text(_grind ?? '可选'),
                trailing: const Icon(CaIcons.caretRight),
                onTap: _pickGrind,
              ),
            ),
          ] else ...[
            const SizedBox(height: 24),
            const CaSectionTitle('酒精度'),
            TextField(
              controller: _abv,
              decoration: const InputDecoration(labelText: '% vol（选填）'),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _recipeCard(BuildContext context, _RecipeRow row, int index) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 10),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _IndexBadge(index + 1),
                const SizedBox(width: 10),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: row.name,
                    decoration: const InputDecoration(
                      labelText: '原料',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: row.amount,
                    decoration: InputDecoration(
                      labelText: '用量',
                      hintText: _usesGrams(row) ? '18' : '30 ml',
                      suffixText: _usesGrams(row) ? 'g' : null,
                      isDense: true,
                    ),
                    keyboardType: _usesGrams(row)
                        ? const TextInputType.numberWithOptions(decimal: true)
                        : TextInputType.text,
                    inputFormatters: [
                      if (_usesGrams(row))
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: '删除这行',
                  onPressed: () {
                    setState(() {
                      _recipe.removeAt(index).dispose();
                    });
                  },
                  icon: Icon(CaIcons.trash, color: scheme.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const SizedBox(width: 38),
                FilterChip(
                  showCheckmark: false,
                  selected: row.isBase,
                  label: Text(_domain == DrinkDomain.coffee ? '主豆' : '主基酒'),
                  onSelected: (value) {
                    setState(() {
                      for (final item in _recipe) {
                        item.isBase = false;
                      }
                      row.isBase = value;
                      _syncBeanAmountField(row);
                    });
                  },
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _pickIngredient(row),
                  child: Text(
                    row.ingredientId == null ? '关联吧台' : '已关联吧台',
                    style: text.labelLarge,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepCard(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: _IndexBadge(index + 1),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _steps[index].body,
                decoration: const InputDecoration(
                  hintText: '这一步做什么',
                  isDense: true,
                ),
                minLines: 2,
                maxLines: 6,
              ),
            ),
            IconButton(
              tooltip: '删除这步',
              onPressed: () {
                setState(() {
                  _steps.removeAt(index).dispose();
                });
              },
              icon: Icon(CaIcons.trash, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndexBadge extends StatelessWidget {
  const _IndexBadge(this.index);

  final int index;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 28,
      height: 28,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            '$index',
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: scheme.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}

class _AddBlockButton extends StatelessWidget {
  const _AddBlockButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(CaIcons.plus, size: 18, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
