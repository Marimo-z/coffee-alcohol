import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../constants.dart';

class RemoteAppRelease {
  const RemoteAppRelease({
    required this.version,
    required this.tagName,
    required this.htmlUrl,
    this.name,
    this.body,
    this.apkDownloadUrl,
  });

  final String version;
  final String tagName;
  final String htmlUrl;
  final String? name;
  final String? body;
  final String? apkDownloadUrl;
}

/// 仅查询 GitHub Releases latest，不用 http 包。
abstract final class AppUpdateChecker {
  static const owner = CaConstants.githubOwner;
  static const repo = CaConstants.githubRepo;

  static bool get isConfigured => owner.isNotEmpty && repo.isNotEmpty;

  static String get releasesLatestPage =>
      'https://github.com/$owner/$repo/releases/latest';

  static Uri get _apiLatest =>
      Uri.parse('https://api.github.com/repos/$owner/$repo/releases/latest');

  static Future<RemoteAppRelease> fetchLatest({
    Duration timeout = const Duration(seconds: 12),
  }) async {
    if (!isConfigured) {
      throw StateError('还没配置 GitHub 仓库');
    }
    final client = HttpClient();
    try {
      client.connectionTimeout = timeout;
      final request = await client.getUrl(_apiLatest);
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, 'ca-app');
      final response = await request.close().timeout(timeout);
      final raw = await response.transform(utf8.decoder).join();
      if (response.statusCode != 200) {
        throw StateError('检查失败（${response.statusCode}）');
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      if (map['draft'] == true || map['prerelease'] == true) {
        throw StateError('暂无可用正式版');
      }
      final tag = (map['tag_name'] as String? ?? '').trim();
      final version = normalizeVersion(tag);
      if (version.isEmpty) {
        throw StateError('远端版本号无效');
      }
      final assets = map['assets'];
      String? apkUrl;
      if (assets is List) {
        for (final item in assets) {
          if (item is! Map) continue;
          final name = (item['name'] as String? ?? '').toLowerCase();
          if (name.endsWith('.apk')) {
            apkUrl = item['browser_download_url'] as String?;
            break;
          }
        }
      }
      final html = (map['html_url'] as String?)?.trim() ?? '';
      return RemoteAppRelease(
        version: version,
        tagName: tag,
        htmlUrl: html.isNotEmpty ? html : releasesLatestPage,
        name: map['name'] as String?,
        body: map['body'] as String?,
        apkDownloadUrl: apkUrl,
      );
    } on SocketException {
      throw StateError('网络不通，请检查网络后重试');
    } on TimeoutException {
      throw StateError('检查超时，请稍后再试');
    } on FormatException {
      throw StateError('远端数据异常');
    } finally {
      client.close(force: true);
    }
  }

  static String normalizeVersion(String raw) {
    var s = raw.trim();
    if (s.startsWith('v') || s.startsWith('V')) {
      s = s.substring(1).trim();
    }
    final plus = s.indexOf('+');
    if (plus >= 0) s = s.substring(0, plus);
    return s;
  }

  static int compareSemver(String a, String b) {
    List<int> parts(String v) {
      final core = normalizeVersion(v).split('-').first;
      return [for (final p in core.split('.')) int.tryParse(p) ?? 0];
    }

    final pa = parts(a);
    final pb = parts(b);
    final n = pa.length > pb.length ? pa.length : pb.length;
    for (var i = 0; i < n; i++) {
      final x = i < pa.length ? pa[i] : 0;
      final y = i < pb.length ? pb[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  static bool isRemoteNewer(String localVersion, String remoteVersion) =>
      compareSemver(remoteVersion, localVersion) > 0;
}
