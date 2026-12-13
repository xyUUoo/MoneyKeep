import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 在线更新检查服务（对齐羽谷方案：局域网 / 内网穿透，update.json + APK 下载）
///
/// 用法：
/// - [savedHost] / [saveHost]：更新服务地址持久化（shared_preferences）
/// - [currentVersion]：当前版本信息（package_info_plus）
/// - [fetchUpdateInfo]：请求 {host}/update.json（4 秒超时），返回服务端版本信息
/// - [hasUpdate]：服务端 versionCode > 本地 versionCode
class UpdateChecker {
  static const _prefKey = 'update_host';
  static const _timeout = Duration(seconds: 4);

  Future<String?> savedHost() async {
    final prefs = await SharedPreferences.getInstance();
    final host = prefs.getString(_prefKey)?.trim() ?? '';
    return host.isEmpty ? null : _normalize(host);
  }

  Future<void> saveHost(String host) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, _normalize(host));
  }

  /// 归一化：去首尾空白与末尾斜杠
  String _normalize(String host) =>
      host.trim().replaceAll(RegExp(r'/+$'), '');

  /// 当前 App 版本（pubspec version 的 buildNumber 即 versionCode）
  Future<(String versionName, int versionCode)> currentVersion() async {
    final info = await PackageInfo.fromPlatform();
    final code = int.tryParse(info.buildNumber) ?? 0;
    return (info.version, code);
  }

  /// 请求更新服务，解析版本清单；失败/超时返回 null
  Future<UpdateInfo?> fetchUpdateInfo(String host) async {
    final uri = Uri.parse('$host/update.json');
    try {
      final resp = await http.get(uri).timeout(_timeout);
      if (resp.statusCode != 200) {
        return null;
      }
      final j = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      return UpdateInfo(
        versionCode: (j['versionCode'] as num?)?.toInt() ?? 0,
        versionName: (j['versionName'] as String?) ?? '?',
        note: (j['note'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  /// 是否有可用更新
  bool hasUpdate(UpdateInfo remote, int localCode) =>
      remote.versionCode > localCode;
}

class UpdateInfo {
  const UpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.note,
  });

  final int versionCode;
  final String versionName;
  final String note;
}
