import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// M5-7 自定义背景照片（主界面背景）。
/// 图片复制到 app 私有目录，路径存 SharedPreferences。
class BackgroundService {
  static const _key = 'background_image_path';

  /// 当前背景图路径（无则 null）
  static Future<String?> current() async {
    final sp = await SharedPreferences.getInstance();
    final p = sp.getString(_key);
    if (p == null || p.isEmpty) {
      return null;
    }
    if (!File(p).existsSync()) {
      await sp.remove(_key);
      return null;
    }
    return p;
  }

  /// 保存新背景（bytes → 私有目录，删旧图）
  static Future<String> save(List<int> bytes) async {
    final sp = await SharedPreferences.getInstance();
    final old = sp.getString(_key);

    final dir = await getApplicationDocumentsDirectory();
    final bgDir = Directory('${dir.path}${Platform.pathSeparator}backgrounds');
    if (!bgDir.existsSync()) {
      bgDir.createSync(recursive: true);
    }
    final ts = DateTime.now().millisecondsSinceEpoch;
    final path = '${bgDir.path}${Platform.pathSeparator}bg_$ts.png';
    await File(path).writeAsBytes(bytes);

    // 清理旧背景
    if (old != null && old.isNotEmpty && old != path) {
      try {
        final f = File(old);
        if (f.existsSync()) {
          f.deleteSync();
        }
      } catch (_) {}
    }
    await sp.setString(_key, path);
    return path;
  }

  /// 清除背景
  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    final old = sp.getString(_key);
    if (old != null && old.isNotEmpty) {
      try {
        final f = File(old);
        if (f.existsSync()) {
          f.deleteSync();
        }
      } catch (_) {}
    }
    await sp.remove(_key);
  }
}
