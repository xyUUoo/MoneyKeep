import 'package:flutter/services.dart';

import 'database.dart';

/// 支付捕获（M5-5）：金额 + 商户 + 账户 + 来源包名 + 收支方向 + 转账备注
class PayCapture {
  const PayCapture({
    required this.amountCents,
    required this.merchant,
    required this.pkg,
    required this.time,
    this.account = '',
    this.flow = 'OUTFLOW',
    this.remark = '',
  });

  final int amountCents;
  final String merchant;
  final String pkg;
  final int time;
  final String account;
  final String flow;
  final String remark;

  factory PayCapture.fromMap(Map<dynamic, dynamic>? m) {
    if (m == null) {
      throw const FormatException('null capture');
    }
    return PayCapture(
      amountCents: (m['amountCents'] as num?)?.toInt() ?? 0,
      merchant: (m['merchant'] as String?) ?? '',
      pkg: (m['pkg'] as String?) ?? '',
      time: (m['time'] as num?)?.toInt() ?? 0,
      account: (m['account'] as String?) ?? '',
      flow: (m['flow'] as String?) ?? 'OUTFLOW',
      remark: (m['remark'] as String?) ?? '',
    );
  }

  /// 是否含有效金额（>0 且 < 100 万元）
  bool get valid => amountCents > 0 && amountCents < 100000000;
}

/// 支付捕获桥：Android 通知监听服务 ↔ Flutter
class PayCaptureService {
  PayCaptureService._();

  static const _method = MethodChannel('moneykeep/pay_capture');
  static const _events = EventChannel('moneykeep/pay_events');

  /// 通知使用权是否已开启（设置页引导用）
  static Future<bool> isNotificationAccessEnabled() async {
    try {
      final r = await _method.invokeMethod<bool>('isNotificationAccessEnabled');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 跳转系统「通知使用权」设置页
  static Future<void> openNotificationSettings() async {
    try {
      await _method.invokeMethod<void>('openNotificationSettings');
    } catch (_) {
      // 跳转失败不影响（非 Android 平台忽略）
    }
  }

  /// 无障碍服务是否已开启（M5-8 辅助通道）
  static Future<bool> isAccessibilityEnabled() async {
    try {
      final r = await _method.invokeMethod<bool>('isAccessibilityEnabled');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 跳转系统「无障碍」设置页（M5-8）
  static Future<void> openAccessibilitySettings() async {
    try {
      await _method.invokeMethod<void>('openAccessibilitySettings');
    } catch (_) {
      // 跳转失败不影响
    }
  }

  /// 读取识别诊断日志（M5-9）
  static Future<List<Map<String, dynamic>>> getCaptureLog() async {
    try {
      final r = await _method.invokeMethod<List<dynamic>>('getCaptureLog');
      return (r ?? const []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return const [];
    }
  }

  /// 清空识别诊断日志（M5-9）
  static Future<void> clearCaptureLog() async {
    try {
      await _method.invokeMethod<void>('clearCaptureLog');
    } catch (_) {
      // 忽略
    }
  }

  /// 一键导出识别日志：设备/权限/日志拼文本走系统分享（M5-11）
  static Future<bool> shareLog() async {
    try {
      return await _method.invokeMethod<bool>('shareLog') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 通知权限开关（M5-10 权限自检）
  static Future<bool> areNotificationsEnabled() async {
    try {
      return await _method.invokeMethod<bool>('areNotificationsEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 电池优化豁免（无限制）状态（M5-10 权限自检）
  static Future<bool> isBatteryOptimizationExempted() async {
    try {
      return await _method.invokeMethod<bool>('isBatteryOptimizationExempted') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 跳转系统「电池优化」设置（M5-10）
  static Future<void> openBatteryOptimizationSettings() async {
    try {
      await _method.invokeMethod<void>('openBatteryOptimizationSettings');
    } catch (_) {}
  }

  /// 跳转本应用详情页（自启动/后台弹出界面等小米私有权限入口）（M5-10）
  static Future<void> openAppDetails() async {
    try {
      await _method.invokeMethod<void>('openAppDetails');
    } catch (_) {}
  }

  /// 悬浮窗权限是否已授予（v1.0.22 快速记账）
  static Future<bool> canDrawOverlays() async {
    try {
      final r = await _method.invokeMethod<bool>('canDrawOverlays');
      return r ?? false;
    } catch (_) {
      return false;
    }
  }

  /// 跳转悬浮窗权限设置页（v1.0.22）
  static Future<void> openOverlaySettings() async {
    try {
      await _method.invokeMethod<void>('openOverlaySettings');
    } catch (_) {}
  }

  /// 悬浮窗快速记账开关（v1.0.22，原生 SharedPreferences）
  static Future<bool> isQuickCaptureEnabled() async {
    try {
      final r = await _method.invokeMethod<bool>('isQuickCaptureEnabled');
      return r ?? true;
    } catch (_) {
      return true;
    }
  }

  static Future<void> setQuickCaptureEnabled(bool v) async {
    try {
      await _method.invokeMethod<void>('setQuickCaptureEnabled', {'enabled': v});
    } catch (_) {}
  }

  /// 实时支付捕获事件流
  static Stream<PayCapture> captureStream() {
    return _events
        .receiveBroadcastStream()
        .map((e) => PayCapture.fromMap(e as Map<dynamic, dynamic>))
        .where((c) => c.valid);
  }

  /// 启动时兜底读取（Flutter 运行前捕获的，暂存在原生侧）
  static Future<PayCapture?> getInitialCapture() async {
    try {
      final r = await _method.invokeMethod<Map<dynamic, dynamic>>('getInitialCapture');
      if (r == null) {
        return null;
      }
      final c = PayCapture.fromMap(r);
      return c.valid ? c : null;
    } catch (_) {
      return null;
    }
  }
}

/// 商户关键词归一化（小写、去空格/emoji/常见符号；不落商户原文，隐私）
String normalizeKeyword(String s) {
  final noEmoji = s.replaceAll(
      RegExp(r'[\u{1F000}-\u{1FAFF}\u2600-\u27BF\uFE0F\u200D]', unicode: true),
      '');
  return noEmoji
      .toLowerCase()
      .replaceAll(
          RegExp(r'[\s\-_·,，。:：()（）\[\]【】"/\\*#@!！?？]'), '')
      .trim();
}

/// 三层分类推荐（大纲 §3.4，命中即停）：
/// 1. 用户自定义规则 → 2. 内置规则 → 3. 习惯学习（最高频）→ null（调用方落兜底分类）
Future<int?> recommendCategoryId(AppDatabase db, String merchant) async {
  final nk = normalizeKeyword(merchant);
  if (nk.isEmpty) {
    return null;
  }
  final rules = await db.allPayRules();
  PayRule? match(Iterable<PayRule> src) {
    final sorted = src.where((r) => nk.contains(normalizeKeyword(r.keyword))).toList()
      ..sort((a, b) => b.keyword.length.compareTo(a.keyword.length));
    return sorted.isEmpty ? null : sorted.first;
  }

  final user = match(rules.where((r) => r.source == 'user' && r.enabled == 1));
  if (user != null) {
    return user.categoryId;
  }
  final staticRule = match(rules.where((r) => r.source == 'static' && r.enabled == 1));
  if (staticRule != null) {
    return staticRule.categoryId;
  }
  final learned = rules
      .where((r) =>
          r.source == 'learned' &&
          r.enabled == 1 &&
          nk.contains(normalizeKeyword(r.keyword)))
      .toList()
    ..sort((a, b) => b.hitCount.compareTo(a.hitCount));
  if (learned.isNotEmpty) {
    return learned.first.categoryId;
  }
  return null;
}
