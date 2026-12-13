import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 待录入账单（截图队列，v1.0.22）
///
/// 支付自动记账=「截图队列」模式时，原生无障碍服务在支付成功后静默保存
/// 「截图 + 金额/商户/账户」到 documents/capture_queue/（每笔 time_amountCents.json + .png），
/// 用户打开 App 后在「待录入账单」里逐笔确认录入或忽略。
class PendingCapture {
  const PendingCapture({
    required this.prefix,
    required this.amountCents,
    required this.merchant,
    required this.account,
    required this.pkg,
    required this.time,
    required this.shot,
    required this.jsonPath,
  });

  final String prefix;
  final int amountCents;
  final String merchant;
  final String account;
  final String pkg;
  final int time;
  final bool shot;
  final String jsonPath;

  String get pngPath => jsonPath.replaceAll('.json', '.png');
  DateTime get timeAt => DateTime.fromMillisecondsSinceEpoch(time);
}

class PendingCaptureService {
  static Future<Directory> _dir() async {
    final docs = await getApplicationDocumentsDirectory();
    return Directory('${docs.path}/capture_queue');
  }

  /// 列出全部待录入（时间倒序）
  static Future<List<PendingCapture>> list() async {
    final d = await _dir();
    if (!await d.exists()) return [];
    final entries = await d.list().toList();
    final jsons = entries
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path)); // 前缀含时间戳，字典序即时间倒序
    final out = <PendingCapture>[];
    for (final f in jsons) {
      try {
        final map = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
        out.add(PendingCapture(
          prefix: f.uri.pathSegments.last.replaceAll('.json', ''),
          amountCents: (map['amountCents'] as num?)?.toInt() ?? 0,
          merchant: (map['merchant'] as String?) ?? '',
          account: (map['account'] as String?) ?? '',
          pkg: (map['pkg'] as String?) ?? '',
          time: (map['time'] as num?)?.toInt() ?? 0,
          shot: (map['shot'] as bool?) ?? false,
          jsonPath: f.path,
        ));
      } catch (_) {
        // 坏文件忽略
      }
    }
    return out;
  }

  /// 删除一笔（录入或忽略后清理 json + 截图）
  static Future<void> remove(String prefix) async {
    final d = await _dir();
    final json = File('${d.path}/$prefix.json');
    final png = File('${d.path}/$prefix.png');
    if (await json.exists()) await json.delete();
    if (await png.exists()) await png.delete();
  }
}
