import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/ca_icons.dart';
import '../../core/tip/alipay_tip.dart';

/// 关于页打赏；未配置支付宝 UID 时只留文案。
class TipSupportCard extends StatefulWidget {
  const TipSupportCard({super.key});

  @override
  State<TipSupportCard> createState() => _TipSupportCardState();
}

class _TipSupportCardState extends State<TipSupportCard> {
  String _amount = AlipayTip.presetAmounts.first;

  Future<void> _pickCustom() async {
    final controller = TextEditingController(
      text: AlipayTip.presetAmounts.contains(_amount) ? '' : _amount,
    );
    final raw = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('自定义金额'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          decoration: const InputDecoration(
            labelText: '金额（元）',
            hintText: '请输入金额',
            prefixText: '¥ ',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('确定'),
          ),
        ],
      ),
    );
    if (raw == null) return;
    final normalized = AlipayTip.normalizeAmount(raw);
    if (normalized == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('请输入 0～5000 之间的有效金额')));
      }
      return;
    }
    setState(() => _amount = normalized);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isCustom = !AlipayTip.presetAmounts.contains(_amount);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(CaIcons.heart, color: scheme.secondary),
                const SizedBox(width: 8),
                Text('打赏支持', style: text.titleMedium),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              AlipayTip.isConfigured
                  ? '如果愿意支持开发，可跳转支付宝。不经过自有服务器。'
                  : '感谢你使用日咖夜酒。支付宝打赏稍后开通。',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (AlipayTip.isConfigured) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < AlipayTip.presetAmounts.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: _AmountChip(
                        label: '¥${AlipayTip.presetAmounts[i]}',
                        selected: _amount == AlipayTip.presetAmounts[i],
                        onTap: () => setState(
                          () => _amount = AlipayTip.presetAmounts[i],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    child: _AmountChip(
                      label: isCustom ? '¥$_amount' : '自定义',
                      selected: isCustom,
                      onTap: _pickCustom,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => openAlipayTip(context, amount: _amount),
                  child: Text('支付宝打赏  ¥$_amount'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AmountChip extends StatelessWidget {
  const _AmountChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer
          : scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
