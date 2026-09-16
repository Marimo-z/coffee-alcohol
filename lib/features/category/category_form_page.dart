import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/theme/ca_icons.dart';
import '../../domain/models/models.dart';
import '../../shared/widgets/ca_widgets.dart';

// 用户分类：名称与封面。
class CategoryFormPage extends ConsumerStatefulWidget {
  const CategoryFormPage({super.key, this.categoryId});

  final String? categoryId;

  @override
  ConsumerState<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends ConsumerState<CategoryFormPage> {
  final _name = TextEditingController();
  String? _coverAsset;
  String? _pendingImagePath;
  DrinkDomain _domain = DrinkDomain.coffee;
  var _loading = true;
  var _saving = false;

  bool get _isEdit => widget.categoryId != null;

  @override
  void initState() {
    super.initState();
    _domain = ref.read(resolvedDomainProvider);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final id = widget.categoryId;
    if (id == null) {
      setState(() => _loading = false);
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
      final other = _domain == DrinkDomain.coffee
          ? DrinkDomain.alcohol
          : DrinkDomain.coffee;
      final more = await ref
          .read(catalogRepositoryProvider)
          .listCategories(other);
      for (final cat in more) {
        if (cat.id == id) {
          found = cat;
          _domain = other;
          break;
        }
      }
    }
    if (found != null && found.isUser) {
      _name.text = found.name;
      _coverAsset = found.coverAsset;
      _domain = found.domain;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _name.dispose();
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
      ).showSnackBar(const SnackBar(content: Text('请填写分类名')));
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(userCatalogRepositoryProvider)
          .saveUserCategory(
            UserCategoryDraft(
              id: widget.categoryId,
              domain: _domain,
              name: _name.text,
              coverAsset: _coverAsset,
              pendingImagePath: _pendingImagePath,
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
    final id = widget.categoryId;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这个分类？'),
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
      await ref.read(userCatalogRepositoryProvider).deleteUserCategory(id);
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
        title: Text(_isEdit ? '编辑分类' : '新增分类'),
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
          const CaSectionTitle('板块'),
          SegmentedButton<DrinkDomain>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: DrinkDomain.coffee, label: Text('咖啡')),
              ButtonSegment(value: DrinkDomain.alcohol, label: Text('酒')),
            ],
            selected: {_domain},
            onSelectionChanged: _isEdit
                ? null
                : (value) => setState(() => _domain = value.first),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: '名称'),
          ),
          const SizedBox(height: 24),
          const CaSectionTitle('封面'),
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Material(
              color: scheme.surfaceContainerHighest,
              child: InkWell(
                onTap: _pickImage,
                child: _pendingImagePath != null
                    ? Image.file(File(_pendingImagePath!), fit: BoxFit.cover)
                    : CaMediaHero(
                        path: _coverAsset,
                        fallbackName: _name.text.trim().isEmpty
                            ? '类'
                            : _name.text.trim(),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
