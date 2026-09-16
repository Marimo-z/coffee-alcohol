import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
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
      _recipe.add(
        _RecipeRow(
          name: line.name,
          amount: line.amountLabel ?? '',
          ingredientId: line.ingredientId,
          isBase: line.isBase,
        ),
      );
    }
    for (final step in detail.steps) {
      _steps.add(_StepRow(step));
    }
    setState(() => _loading = false);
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
          CaSelectOption(value: cat.id, label: cat.name),
      ],
    );
    if (picked == null) return;
    setState(() => _categoryId = picked.value);
  }

  Future<void> _pickGrind() async {
    final picked = await showCaSelectSheet<String>(
      context: context,
      title: '研磨度',
      value: _grind,
      options: [for (final item in _grinds) CaSelectOption(value: item, label: item)],
    );
    if (picked == null) return;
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
    if (picked == null) return;
    setState(() {
      row.ingredientId = picked.value;
      if (picked.value != null) {
        final match = items.where((e) => e.id == picked.value);
        if (match.isNotEmpty && row.name.text.trim().isEmpty) {
          row.name.text = match.first.name;
        }
      }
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
                    amountLabel: row.amount.text,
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
          const CaSectionTitle('板块'),
          SegmentedButton<DrinkDomain>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: DrinkDomain.coffee, label: Text('咖啡')),
              ButtonSegment(value: DrinkDomain.alcohol, label: Text('酒')),
            ],
            selected: {_domain},
            onSelectionChanged: (value) {
              setState(() {
                _domain = value.first;
                _categoryId = null;
                _grind = _domain == DrinkDomain.coffee ? _grind : null;
              });
            },
          ),
          const SizedBox(height: 24),
          const CaSectionTitle('分类'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(_categoryId == null ? '选择分类' : '已选分类'),
            subtitle: _CategoryName(id: _categoryId, domain: _domain),
            trailing: const Icon(CaIcons.caretRight),
            onTap: _pickCategory,
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 24),
          const CaSectionTitle('图片'),
          AspectRatio(
            aspectRatio: 1,
            child: Material(
              color: scheme.surfaceContainerHighest,
              child: InkWell(
                onTap: _pickImage,
                child: _pendingImagePath != null
                    ? Image.file(
                        File(_pendingImagePath!),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      )
                    : CaMediaHero(
                        path: _imageAsset,
                        fallbackName: _nameZh.text.trim().isEmpty
                            ? '图'
                            : _nameZh.text.trim(),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '从相册或文件选一张。',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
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
          const SizedBox(height: 24),
          const CaSectionTitle('风味标签'),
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
          Row(
            children: [
              const Expanded(child: CaSectionTitle('配方')),
              TextButton.icon(
                onPressed: () => setState(() => _recipe.add(_RecipeRow())),
                icon: const Icon(CaIcons.plus),
                label: const Text('一行'),
              ),
            ],
          ),
          for (var i = 0; i < _recipe.length; i++)
            _recipeCard(context, _recipe[i], i),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(child: CaSectionTitle('步骤')),
              TextButton.icon(
                onPressed: () => setState(() => _steps.add(_StepRow())),
                icon: const Icon(CaIcons.plus),
                label: const Text('一步'),
              ),
            ],
          ),
          for (var i = 0; i < _steps.length; i++) ...[
            TextField(
              controller: _steps[i].body,
              decoration: InputDecoration(
                labelText: '第 ${i + 1} 步',
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _steps.removeAt(i).dispose();
                    });
                  },
                  icon: const Icon(CaIcons.trash),
                ),
              ),
              minLines: 1,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
          ],
          if (_domain == DrinkDomain.coffee) ...[
            const SizedBox(height: 8),
            const CaSectionTitle('研磨度'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_grind ?? '可选'),
              trailing: const Icon(CaIcons.caretRight),
              onTap: _pickGrind,
            ),
          ] else ...[
            const SizedBox(height: 8),
            TextField(
              controller: _abv,
              decoration: const InputDecoration(
                labelText: '酒精度 % vol（选填）',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: row.name,
                    decoration: const InputDecoration(labelText: '原料名'),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _recipe.removeAt(index).dispose();
                    });
                  },
                  icon: const Icon(CaIcons.trash),
                ),
              ],
            ),
            TextField(
              controller: row.amount,
              decoration: const InputDecoration(labelText: '用量（如 30 ml、1 片）'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_domain == DrinkDomain.coffee ? '主咖啡豆' : '主基酒'),
              value: row.isBase,
              onChanged: (value) {
                setState(() {
                  for (final item in _recipe) {
                    item.isBase = false;
                  }
                  row.isBase = value;
                });
              },
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _pickIngredient(row),
                child: Text(row.ingredientId == null ? '关联吧台原料（选填）' : '已关联吧台'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryName extends ConsumerWidget {
  const _CategoryName({required this.domain, this.id});

  final String? id;
  final DrinkDomain domain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (id == null) {
      return const Text('还没选');
    }
    return FutureBuilder(
      future: ref.read(catalogRepositoryProvider).listCategories(domain),
      builder: (context, snap) {
        var label = '…';
        final list = snap.data;
        if (list != null) {
          for (final cat in list) {
            if (cat.id == id) {
              label = cat.name;
              break;
            }
          }
        }
        return Text(label);
      },
    );
  }
}
