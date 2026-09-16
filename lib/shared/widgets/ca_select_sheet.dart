import 'package:flutter/material.dart';

import '../../app/theme/ca_icons.dart';

/// 底部选择器的一项。
class CaSelectOption<T> {
  const CaSelectOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final T value;
  final String label;
  final String? subtitle;
}

/// 点选结果；滑掉取消时整次调用返回 null。
class CaSelectPick<T> {
  const CaSelectPick(this.value) : actionId = null;
  const CaSelectPick.action(this.actionId) : value = null;

  final T? value;
  final String? actionId;

  bool get isAction => actionId != null;
}

/// 选择器底部动作，例如「新增分类」。
class CaSelectSheetAction {
  const CaSelectSheetAction({
    required this.id,
    required this.label,
    this.icon,
  });

  final String id;
  final String label;
  final IconData? icon;
}

/// 从底部弹出选项列表，选项再多也不撑高当前页。
Future<CaSelectPick<T>?> showCaSelectSheet<T>({
  required BuildContext context,
  required String title,
  required List<CaSelectOption<T>> options,
  T? value,
  List<CaSelectSheetAction> actions = const [],
}) {
  return showModalBottomSheet<CaSelectPick<T>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final text = Theme.of(ctx).textTheme;
      final maxH = MediaQuery.sizeOf(ctx).height * 0.72;
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: Material(
            color: scheme.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: scheme.outline,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                    child: Row(
                      children: [
                        Expanded(child: Text(title, style: text.titleMedium)),
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.pop(ctx),
                          icon: Icon(
                            CaIcons.close,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: scheme.outline),
                  Flexible(
                    child: options.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              actions.isEmpty ? '暂无可选项' : '还没有选项，可在下方新增。',
                              style: text.bodyMedium,
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: options.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              indent: 16,
                              endIndent: 16,
                              color: scheme.outline.withValues(alpha: 0.55),
                            ),
                            itemBuilder: (context, index) {
                              final opt = options[index];
                              final isOn = opt.value == value;
                              return ListTile(
                                title: Text(
                                  opt.label,
                                  style: text.bodyLarge?.copyWith(
                                    fontWeight: isOn
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                                subtitle: opt.subtitle == null
                                    ? null
                                    : Text(
                                        opt.subtitle!,
                                        style: text.bodyMedium?.copyWith(
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ),
                                trailing: isOn
                                    ? Icon(CaIcons.check, color: scheme.primary)
                                    : null,
                                onTap: () => Navigator.pop(
                                  ctx,
                                  CaSelectPick<T>(opt.value),
                                ),
                              );
                            },
                          ),
                  ),
                  if (actions.isNotEmpty) ...[
                    Divider(height: 1, color: scheme.outline),
                    for (final action in actions)
                      ListTile(
                        leading: Icon(
                          action.icon ?? CaIcons.plus,
                          color: scheme.primary,
                        ),
                        title: Text(action.label),
                        onTap: () => Navigator.pop(
                          ctx,
                          CaSelectPick<T>.action(action.id),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// 多选底部列表；完成才提交，滑掉取消。
Future<List<T>?> showCaMultiSelectSheet<T>({
  required BuildContext context,
  required String title,
  required List<CaSelectOption<T>> options,
  required Iterable<T> selected,
}) {
  return showModalBottomSheet<List<T>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      final text = Theme.of(ctx).textTheme;
      final maxH = MediaQuery.sizeOf(ctx).height * 0.72;
      final picked = {...selected};
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: Material(
            color: scheme.surface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.outline),
            ),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxH),
              child: StatefulBuilder(
                builder: (context, setModal) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: scheme.outline,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(title, style: text.titleMedium),
                            ),
                            IconButton(
                              tooltip: '关闭',
                              onPressed: () => Navigator.pop(ctx),
                              icon: Icon(
                                CaIcons.close,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(height: 1, color: scheme.outline),
                      Flexible(
                        child: options.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text('暂无可选项', style: text.bodyMedium),
                              )
                            : ListView.separated(
                                shrinkWrap: true,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 6,
                                ),
                                itemCount: options.length,
                                separatorBuilder: (_, _) => Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: scheme.outline.withValues(alpha: 0.55),
                                ),
                                itemBuilder: (context, index) {
                                  final opt = options[index];
                                  final isOn = picked.contains(opt.value);
                                  return ListTile(
                                    title: Text(
                                      opt.label,
                                      style: text.bodyLarge?.copyWith(
                                        fontWeight: isOn
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                    subtitle: opt.subtitle == null
                                        ? null
                                        : Text(
                                            opt.subtitle!,
                                            style: text.bodyMedium?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                          ),
                                    trailing: isOn
                                        ? Icon(
                                            CaIcons.check,
                                            color: scheme.primary,
                                          )
                                        : null,
                                    onTap: () {
                                      setModal(() {
                                        if (isOn) {
                                          picked.remove(opt.value);
                                        } else {
                                          picked.add(opt.value);
                                        }
                                      });
                                    },
                                  );
                                },
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: FilledButton(
                          onPressed: () => Navigator.pop(ctx, picked.toList()),
                          child: const Text('完成'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// 设置行：点开底部选择器。
class CaSelectTile<T> extends StatelessWidget {
  const CaSelectTile({
    super.key,
    required this.title,
    required this.options,
    required this.value,
    required this.onSelected,
    this.contentPadding,
  });

  final String title;
  final List<CaSelectOption<T>> options;
  final T value;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry? contentPadding;

  String get _shown {
    for (final opt in options) {
      if (opt.value == value) return opt.label;
    }
    return '';
  }

  Future<void> _open(BuildContext context) async {
    final pick = await showCaSelectSheet<T>(
      context: context,
      title: title,
      options: options,
      value: value,
    );
    if (pick == null || pick.isAction) return;
    final selected = pick.value;
    if (selected is T) onSelected(selected);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: contentPadding,
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_shown, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 4),
          Icon(CaIcons.caretDown, color: scheme.onSurfaceVariant),
        ],
      ),
      onTap: () => _open(context),
    );
  }
}
