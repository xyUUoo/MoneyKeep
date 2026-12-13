import 'package:flutter/material.dart';

import '../../data/pay_capture_service.dart';

/// M5-10 权限自检页：支付自动记账前置条件体检。
/// 系统能读到的（无障碍/通知使用权/通知权限/电池优化）显示实时状态；
/// 小米私有权限（自启动/后台弹出界面/纯净模式）无法读取，给出手动确认引导。
class PermissionCheckPage extends StatefulWidget {
  const PermissionCheckPage({super.key});

  @override
  State<PermissionCheckPage> createState() => _PermissionCheckPageState();
}

class _PermissionCheckPageState extends State<PermissionCheckPage> {
  bool _accessibility = false;
  bool _notifListener = false;
  bool _notifications = false;
  bool _batteryExempt = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _loading = true);
    final results = await Future.wait([
      PayCaptureService.isAccessibilityEnabled(),
      PayCaptureService.isNotificationAccessEnabled(),
      PayCaptureService.areNotificationsEnabled(),
      PayCaptureService.isBatteryOptimizationExempted(),
    ]);
    if (mounted) {
      setState(() {
        _accessibility = results[0];
        _notifListener = results[1];
        _notifications = results[2];
        _batteryExempt = results[3];
        _loading = false;
      });
    }
  }

  Widget _statusChip(bool ok, {String? okText, String? failText}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ok
            ? Colors.green.withValues(alpha: 0.15)
            : Colors.red.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        ok ? (okText ?? '已开启') : (failText ?? '未开启'),
        style: TextStyle(
          fontSize: 12,
          color: ok ? Colors.green.shade700 : Colors.red.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('权限自检'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: '重新检测', onPressed: _check),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _check,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Text(
                    '支付自动记账需要以下权限配合。\n系统能读到的自动检测；小米私有权限需手动确认。',
                    style: TextStyle(fontSize: 12, color: s.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),

                  // —— 系统可检测 ——
                  _sectionTitle('系统检测', s),
                  _card(s, children: [
                    _row(
                      s,
                      icon: Icons.accessibility_new,
                      title: '无障碍辅助通道',
                      subtitle: '读屏识别支付完成页',
                      chip: _statusChip(_accessibility),
                      onTap: _accessibility
                          ? null
                          : () => PayCaptureService.openAccessibilitySettings(),
                    ),
                    _row(
                      s,
                      icon: Icons.notifications_active_outlined,
                      title: '通知使用权',
                      subtitle: '读取支付 App 通知',
                      chip: _statusChip(_notifListener),
                      onTap: _notifListener
                          ? null
                          : () => PayCaptureService.openNotificationSettings(),
                    ),
                    _row(
                      s,
                      icon: Icons.notifications_outlined,
                      title: '通知权限',
                      subtitle: '系统通知总开关',
                      chip: _statusChip(_notifications, okText: '允许', failText: '关闭'),
                      onTap: _notifications
                          ? null
                          : () => PayCaptureService.openAppDetails(),
                    ),
                    _row(
                      s,
                      icon: Icons.battery_saver,
                      title: '电池优化（无限制）',
                      subtitle: '防止后台被省电策略杀掉',
                      chip: _statusChip(_batteryExempt, okText: '无限制', failText: '受限'),
                      onTap: _batteryExempt
                          ? null
                          : () => PayCaptureService.openBatteryOptimizationSettings(),
                    ),
                  ]),

                  const SizedBox(height: 16),

                  // —— 需手动确认（小米私有）——
                  _sectionTitle('需手动确认（小米私有，App 读不到）', s),
                  _card(s, children: [
                    _row(
                      s,
                      icon: Icons.rocket_launch_outlined,
                      title: '自启动',
                      subtitle: '应用信息 → 自启动 → 允许',
                      chip: _statusChip(false, okText: '需手动开', failText: '需手动开'),
                      chipOk: true,
                      onTap: () => PayCaptureService.openAppDetails(),
                    ),
                    _row(
                      s,
                      icon: Icons.open_in_new,
                      title: '后台弹出界面',
                      subtitle: '应用信息 → 权限 → 后台弹出界面 → 允许',
                      chip: _statusChip(false, okText: '需手动开', failText: '需手动开'),
                      chipOk: true,
                      onTap: () => PayCaptureService.openAppDetails(),
                    ),
                    _row(
                      s,
                      icon: Icons.verified_user_outlined,
                      title: '纯净模式 / 允许受限制的设置',
                      subtitle: '安装弹窗提示时临时关闭纯净模式',
                      chip: _statusChip(false, okText: '需手动确认', failText: '需手动确认'),
                      chipOk: true,
                      onTap: () => PayCaptureService.openAppDetails(),
                    ),
                  ]),

                  const SizedBox(height: 12),
                  Center(
                    child: FilledButton.tonalIcon(
                      onPressed: () => PayCaptureService.openAppDetails(),
                      icon: const Icon(Icons.settings),
                      label: const Text('打开应用详情页设置'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _sectionTitle(String t, ColorScheme s) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Text(t,
            style: TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600, color: s.primary)),
      );

  Widget _card(ColorScheme s, {required List<Widget> children}) => Card(
        margin: EdgeInsets.zero,
        child: Column(children: children),
      );

  Widget _row(
    ColorScheme s, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget chip,
    VoidCallback? onTap,
    bool chipOk = false,
  }) {
    return ListTile(
      leading: Icon(icon, color: s.primary),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          chip,
          const SizedBox(width: 4),
          if (onTap != null)
            Icon(Icons.chevron_right, size: 20, color: s.onSurfaceVariant)
          else
            Icon(Icons.check_circle, size: 18, color: Colors.green.shade600),
        ],
      ),
      onTap: onTap,
    );
  }
}
