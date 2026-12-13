import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  // 全局异常兜底：渲染错误不再红屏，展示友好提示
  ErrorWidget.builder = (details) => _FriendlyErrorPage(message: details.exceptionAsString());
  // 记录未捕获异常（不弹崩溃框，仅打印，便于排查）
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('MoneyKeep FlutterError: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('MoneyKeep platform error: $error\n$stack');
    return true;
  };
  runApp(const ProviderScope(child: MoneyKeepApp()));
}

/// 渲染错误兜底页：图标 + 简短说明 + 错误摘要（可复制），避免红屏
class _FriendlyErrorPage extends StatelessWidget {
  const _FriendlyErrorPage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                '页面渲染出了点问题',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '数据没有丢失，可以重启应用继续使用。',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Text(
                  message,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
