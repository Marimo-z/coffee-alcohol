import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 用户图片落在应用文档 `media/` 下，库里只存相对路径。
abstract final class CaMediaStore {
  static String? _rootPath;

  static const drinks = 'drinks';
  static const ingredients = 'ingredients';
  static const categories = 'categories';

  static bool isAssetPath(String? path) =>
      path != null && path.startsWith('assets/');

  static Future<String> rootPath() async {
    final cached = _rootPath;
    if (cached != null) return cached;
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'media'));
    await dir.create(recursive: true);
    return _rootPath = dir.path;
  }

  static Future<void> ensureReady() async {
    await rootPath();
  }

  static File fileOf(String relative) {
    final root = _rootPath;
    if (root == null) {
      throw StateError('媒体目录尚未初始化');
    }
    return File(p.join(root, relative));
  }

  static Future<File?> resolve(String? relative) async {
    if (relative == null || relative.isEmpty || isAssetPath(relative)) {
      return null;
    }
    await rootPath();
    final file = fileOf(relative);
    return file.existsSync() ? file : null;
  }

  /// 拷贝相册或文件到 `media/kind/id.ext`，返回相对路径。
  static Future<String> importImage({
    required File source,
    required String kind,
    required String id,
  }) async {
    final root = await rootPath();
    var ext = p.extension(source.path).toLowerCase();
    if (ext == '.jpeg') ext = '.jpg';
    if (ext != '.jpg' && ext != '.png' && ext != '.webp') ext = '.jpg';
    final relative = '$kind/$id$ext';
    final dest = File(p.join(root, relative));
    await dest.parent.create(recursive: true);
    if (await dest.exists()) await dest.delete();
    await source.copy(dest.path);
    return relative;
  }

  static Future<void> deleteIfLocal(String? relative) async {
    final file = await resolve(relative);
    if (file == null) return;
    try {
      await file.delete();
    } on FileSystemException {
      // 文件已不在则忽略。
    }
  }
}
