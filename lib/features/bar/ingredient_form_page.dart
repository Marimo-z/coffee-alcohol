import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

// 用户基酒 / 咖啡豆：名称、产地、介绍、风味、做法与图。
class IngredientFormPage extends ConsumerStatefulWidget {
  const IngredientFormPage({super.key, this.ingredientId});

  final String? ingredientId;

  @override
  ConsumerState<IngredientFormPage> createState() => _IngredientFormPageState();
}

class _IngredientFormPageState extends ConsumerState<IngredientFormPage> {
  final _name = TextEditingController();
  final _origin = TextEditingController();
  final _summary = TextEditingController();
  final _body = TextEditingController();
  final _tagInput = TextEditingController();
  final _methodInput = TextEditingController();
  IngredientKind _kind = IngredientKind.bean;
  String? _imageAsset;
  String? _pendingImagePath;
  final _tags = <String>[];
  final _methods = <String>[];
  var _loading = true;
  var _saving = false;

  bool get _isEdit => widget.ingredientId != null;

  @override
  void initState() {
    super.initState();
    _kind = ref.read(resolvedDomainProvider) == DrinkDomain.coffee
        ? IngredientKind.bean
        : IngredientKind.spirit;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final id = widget.ingredientId;
    if (id == null) {
      setState(() => _loading = false);
      return;
    }
    final item = await ref.read(catalogRepositoryProvider).ingredientById(id);
    if (item != null && item.isUser) {
      _name.text = item.name;
      _origin.text = item.origin ?? '';
      _summary.text = item.summary;
      _body.text = item.body;
      _kind = item.kind;
      _imageAsset = item.imageAsset;
      _tags
        ..clear()
        ..addAll(item.flavorTags);
      _methods
        ..clear()
        ..addAll(item.methods);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
    _origin.dispose();
    _summary.dispose();
    _body.dispose();
    _tagInput.dispose();
    _methodInput.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    final path = file?.path;
    if (path == null || path.isEmpty) return;
    setState(() => _pendingImagePath = path);
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请填写名称')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(userCatalogRepositoryProvider)
          .saveUserIngredient(
            UserIngredientDraft(
              id: widget.ingredientId,
              kind: _kind,
              name: _name.text,
              origin: _origin.text,
              summary: _summary.text,
              body: _body.text,
              imageAsset: _imageAsset,
              pendingImagePath: _pendingImagePath,
              flavorTags: List.of(_tags),
              methods: List.of(_methods),
            ),
          );
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final id = widget.ingredientId;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这支原料？'),
        content: const Text('仍被特调引用时不会删掉。'),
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
    try {
      await ref.read(userCatalogRepositoryProvider).deleteUserIngredient(id);
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: CaSkeletonList());
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? '编辑原料' : '新增原料'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: '删除',
              onPressed: _saving ? null : _delete,
              icon: const Icon(CaIcons.trash),
            ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: const Text('保存'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
        children: [
          const CaSectionTitle('类型'),
          SegmentedButton<IngredientKind>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: IngredientKind.bean, label: Text('咖啡豆')),
              ButtonSegment(value: IngredientKind.spirit, label: Text('基酒')),
            ],
            selected: {_kind},
            onSelectionChanged: _isEdit
                ? null
                : (value) => setState(() => _kind = value.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: '名称'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _origin,
            decoration: const InputDecoration(labelText: '产地（选填）'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _summary,
            decoration: const InputDecoration(labelText: '一句话'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _body,
            decoration: const InputDecoration(labelText: '介绍'),
            minLines: 3,
            maxLines: 8,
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
                    ? Image.file(File(_pendingImagePath!), fit: BoxFit.cover)
                    : CaMediaHero(
                        path: _imageAsset,
                        fallbackName: _name.text.trim().isEmpty
                            ? '料'
                            : _name.text.trim(),
                      ),
              ),
            ),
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
            onSubmitted: (value) {
              final text = value.trim();
              if (text.isEmpty || _tags.contains(text)) return;
              setState(() {
                _tags.add(text);
                _tagInput.clear();
              });
            },
          ),
          const SizedBox(height: 24),
          const CaSectionTitle('常用做法'),
          for (var i = 0; i < _methods.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_methods[i]),
              trailing: IconButton(
                onPressed: () => setState(() => _methods.removeAt(i)),
                icon: const Icon(CaIcons.trash),
              ),
            ),
          TextField(
            controller: _methodInput,
            decoration: const InputDecoration(
              labelText: '添加做法',
              hintText: '回车加入',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (value) {
              final text = value.trim();
              if (text.isEmpty) return;
              setState(() {
                _methods.add(text);
                _methodInput.clear();
              });
            },
          ),
        ],
      ),
    );
  }
}
