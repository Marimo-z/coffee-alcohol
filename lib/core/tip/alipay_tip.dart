import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants.dart';

/// 跳转支付宝个人收款；UID 未填时不开放。
abstract final class AlipayTip {
  static const presetAmounts = <String>['6.6', '16.6', '66'];

  static bool get isConfigured => CaConstants.alipayPayeeUid.startsWith('2088');

  static Uri buildUri({required String amount}) {
    final biz = jsonEncode({
      's': 'money',
      'u': CaConstants.alipayPayeeUid,
      'a': amount,
      'm': CaConstants.alipayTipMemo,
    });
    return Uri.parse(
      'alipays://platformapi/startapp'
      '?appId=20000123'
      '&actionType=scan'
      '&biz_data=${Uri.encodeComponent(biz)}',
    );
  }

  static String? normalizeAmount(String raw) {
    final t = raw.trim().replaceAll('￥', '').replaceAll('¥', '');
    final n = double.tryParse(t);
    if (n == null || n <= 0 || n > 5000) return null;
    if (n == n.roundToDouble()) return n.toInt().toString();
    return n.toStringAsFixed(2);
  }

  static Future<bool> open({required String amount}) {
    final uri = buildUri(amount: amount);
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> openAlipayTip(BuildContext context, {required String amount}) async {
  try {
    final ok = await AlipayTip.open(amount: amount);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('打不开支付宝，请确认已安装')));
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('打不开支付宝，请确认已安装')));
    }
  }
}
