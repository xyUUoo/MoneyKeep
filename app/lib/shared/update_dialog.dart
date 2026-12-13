import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/update_checker.dart';

/// 发现新版本弹窗：确认后打开 {host}/moneykeep.apk 交给系统浏览器下载安装
Future<void> showUpdateDialog(
  BuildContext context, {
  required UpdateInfo remote,
  required String currentName,
  required String host,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Text('发现新版本'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '当前 $currentName → 新版本 ${remote.versionName}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          if (remote.note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(remote.note),
          ],
          const SizedBox(height: 10),
          Text('下载后从通知栏点安装即可升级。', style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('暂不'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('立即更新'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  if (!context.mounted) return;

  final url = '$host/moneykeep.apk';
  final launched = await launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  );
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(launched
            ? '已开始下载，完成后从通知栏点安装'
            : '打开下载失败，请手动访问 $url'),
      ),
    );
  }
}

/// 静默检查更新：未配置地址或检查失败都直接返回，不发提示
Future<void> silentCheckUpdate(WidgetRef ref, BuildContext context) async {
  final checker = UpdateChecker();
  final host = await checker.savedHost();
  if (host == null) return;

  final current = await checker.currentVersion();
  final remote = await checker.fetchUpdateInfo(host);
  if (remote == null) return;
  if (!checker.hasUpdate(remote, current.$2)) return;
  if (!context.mounted) return;

  await showUpdateDialog(
    context,
    remote: remote,
    currentName: current.$1,
    host: host,
  );
}
