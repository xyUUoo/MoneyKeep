import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/update_checker.dart';
import '../../shared/theme_controller.dart';
import '../../shared/update_dialog.dart';
import '../../data/background_service.dart';
import '../../data/pay_capture_service.dart';
import '../../data/providers.dart';
import '../asset/asset_page.dart';
import '../budget/budget_page.dart';
import '../ledger/ledger_page.dart';
import '../saving/saving_plan_page.dart';
import '../tags/tag_page.dart';
import '../data/data_manage_page.dart';
import '../pay/pay_rule_page.dart';
import '../pay/capture_log_page.dart';
import '../pay/permission_check_page.dart';
import '../template/bill_template_page.dart';
import '../holding/holding_page.dart';

/// 我的页：在线更新设置（更新服务地址 + 手动检查）
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _hostCtrl = TextEditingController();

  /// 检查状态：null=未检查 / 进行中 / 结果文本
  String? _status;
  bool _checking = false;

  /// 当前版本号（versionName + buildNumber），进页面加载一次
  String _currentVersion = '';

  /// 记账方式（v1.0.22）：overlay=悬浮窗 / jump=跳转 / queue=截图队列
  String _captureMode = 'overlay';

  @override
  void initState() {
    super.initState();
    _loadHost();
    _loadCurrentVersion();
    _loadCaptureMode();
  }

  @override
  void dispose() {
    _hostCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrentVersion() async {
    final v = await UpdateChecker().currentVersion();
    if (!mounted) return;
    setState(() {
      _currentVersion = '${v.$1}（${v.$2}）';
    });
  }

  Future<void> _loadHost() async {
    final host = await UpdateChecker().savedHost();
    if (!mounted) return;
    setState(() {
      _hostCtrl.text = host ?? '';
    });
  }

  Future<void> _saveHost() async {
    await UpdateChecker().saveHost(_hostCtrl.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('更新地址已保存')),
    );
  }

  Future<void> _check() async {
    final checker = UpdateChecker();
    final host = _hostCtrl.text.trim().replaceAll(RegExp(r'/+$'), '');
    if (host.isEmpty) {
      setState(() => _status = '请先填写更新服务地址');
      return;
    }
    await _saveHost();

    setState(() {
      _checking = true;
      _status = '检查中…';
    });

    final current = await checker.currentVersion();
    final remote = await checker.fetchUpdateInfo(host);
    if (!mounted) return;

    if (remote == null) {
      setState(() {
        _checking = false;
        _status = '连接更新服务失败（地址：$host）';
      });
      return;
    }
    final hasNew = checker.hasUpdate(remote, current.$2);
    setState(() {
      _checking = false;
      _status = hasNew
          ? '发现新版本 ${remote.versionName}（当前 ${current.$1}）'
          : '已是最新版本 ${remote.versionName}（当前 ${current.$1}）';
    });
    if (hasNew) {
      await showUpdateDialog(
        context,
        remote: remote,
        currentName: current.$1,
        host: host,
      );
    } else if (mounted) {
      // 已是最新版：明确弹提示，避免误以为检查失败
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已经是最新版（当前 ${current.$1}）')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Text('在线更新', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text(
                _currentVersion.isEmpty ? '当前版本…' : '当前版本：$_currentVersion',
                style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '填更新服务地址即可检查并下载新版本。\n局域网：http://电脑IP:9036\n内网穿透：https://xxxx.trycloudflare.com',
            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _hostCtrl,
            enabled: !_checking,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: '更新服务地址',
              hintText: 'http://192.168.x.x:9036',
              border: OutlineInputBorder(),
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _checking ? null : _saveHost,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: const Text('保存地址'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _checking ? null : _check,
                  icon: _checking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.system_update_outlined, size: 18),
                  label: Text(_checking ? '检查中…' : '检查更新'),
                ),
              ),
            ],
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(_status!, style: const TextStyle(fontSize: 13)),
          ],
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          Text('支付自动记账', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('开启支付自动记账'),
                  subtitle: const Text('支付成功后自动弹记账（仅 Android）'),
                  value: ref.watch(payCaptureEnabledProvider),
                  onChanged: (v) => _onPayCaptureSwitch(v),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tune_outlined),
                  title: const Text('记账方式'),
                  subtitle: Text(
                    _captureMode == 'overlay'
                        ? '悬浮窗：不离开支付 App，识别后弹悬浮窗快速记'
                        : _captureMode == 'jump'
                            ? '跳转：识别后直接跳到记账页（旧行为）'
                            : '截图队列：静默保存截图，打开 App 后逐笔录入',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _pickCaptureMode(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.accessibility_new_outlined),
                  title: const Text('无障碍辅助通道'),
                  subtitle: const Text('支付 App 通知未开时，识别支付完成页兜底触发'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _onOpenAccessibility(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.rule_outlined),
                  title: const Text('支付识别规则'),
                  subtitle: const Text('商户关键词 → 分类 · 内置规则 / 习惯学习'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PayRulePage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.health_and_safety_outlined),
                  title: const Text('权限自检'),
                  subtitle: const Text('支付自动记账前置权限体检 · 一键跳转设置'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PermissionCheckPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.bug_report_outlined),
                  title: const Text('识别日志'),
                  subtitle: const Text('没弹记账时看这里 · 排查卡在哪个环节'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CaptureLogPage()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          Text('外观', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Card(
            child: Column(
              children: [
                _ThemeModeGroup(),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.wallpaper_outlined),
                  title: const Text('自定义背景'),
                  subtitle: const Text('主界面背景照片 · 可清除恢复默认'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showBackgroundSheet(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          Text('账本与资产', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('账本管理'),
                  subtitle: const Text('新建 / 切换 / 重命名 / 删除账本'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LedgerPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('资产账户'),
                  subtitle: const Text('现金 / 银行卡 / 信用卡 · 余额调整'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AssetPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.savings_outlined),
                  title: const Text('预算'),
                  subtitle: const Text('总预算 / 分类预算 · 超支提醒'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BudgetPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('攒钱计划'),
                  subtitle: const Text('目标金额 + 截止日期 · 每笔存入记进度'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SavingPlanPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sell_outlined),
                  title: const Text('标签管理'),
                  subtitle: const Text('新建 / 删除标签 · 账单长按可打标签'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const TagPage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.repeat_outlined),
                  title: const Text('账单模板'),
                  subtitle: const Text('常用账单一键填 · 周期模板到期提醒'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BillTemplatePage()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.trending_up_outlined),
                  title: const Text('投资持仓'),
                  subtitle: const Text('基金 / 股票 · 成本现价盈亏'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const HoldingPage()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.swap_vert_circle_outlined),
              title: const Text('数据管理'),
              subtitle: const Text('导入支付宝/微信 CSV · 导出账单 CSV'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DataManagePage()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text('备份（P3 长期：GitHub 自动备份待接）', style: TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  /// 记账方式读取（v1.0.22，与原生 flutter.capture_mode 同 key）
  Future<void> _loadCaptureMode() async {
    final sp = await SharedPreferences.getInstance();
    final mode = sp.getString('capture_mode') ?? 'overlay';
    if (mounted) setState(() => _captureMode = mode);
  }

  /// 记账方式选择弹窗：悬浮窗 / 跳转 / 截图队列
  Future<void> _pickCaptureMode() async {
    final ctx = context;
    final picked = await showModalBottomSheet<String>(
      context: ctx,
      builder: (bctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('记账方式',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ),
            RadioGroup<String>(
              groupValue: _captureMode,
              onChanged: (v) => Navigator.pop(bctx, v),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    value: 'overlay',
                    title: const Text('悬浮窗记账'),
                    subtitle: const Text('不离开支付 App，识别后弹悬浮窗快速记一笔'),
                  ),
                  RadioListTile<String>(
                    value: 'jump',
                    title: const Text('跳转记账'),
                    subtitle: const Text('识别后直接跳到记账页，金额商户自动填好'),
                  ),
                  RadioListTile<String>(
                    value: 'queue',
                    title: const Text('截图队列'),
                    subtitle: const Text('静默保存截图和金额，打开 App 后逐笔确认录入'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked == null) return;
    await _onCaptureMode(picked);
  }

  /// 记账方式切换：overlay=悬浮窗 / jump=跳转 / queue=截图队列
  Future<void> _onCaptureMode(String mode) async {
    final ctx = context;
    if (mode == 'overlay') {
      final hasOverlay = await PayCaptureService.canDrawOverlays();
      if (!ctx.mounted) return;
      if (!hasOverlay) {
        final go = await showDialog<bool>(
          context: ctx,
          builder: (dctx) => AlertDialog(
            title: const Text('需要悬浮窗权限'),
            content: const Text('悬浮窗记账要在支付页面上方弹窗，需要系统允许「显示在其他应用上层」。\n\n前往系统设置授权后返回，再选择悬浮窗模式即可。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dctx, false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dctx, true),
                child: const Text('去授权'),
              ),
            ],
          ),
        );
        if (go == true) {
          await PayCaptureService.openOverlaySettings();
        }
        return;
      }
    }
    final sp = await SharedPreferences.getInstance();
    await sp.setString('capture_mode', mode);
    if (ctx.mounted) setState(() => _captureMode = mode);
  }

  /// M5-8 支付自动记账总开关：任一通道（通知使用权 / 无障碍）可用即开启，
  /// 都不可用时弹窗让用户选一条通道去系统设置开启
  Future<void> _onPayCaptureSwitch(bool v) async {
    final ctx = context;
    if (!v) {
      await ref.read(payCaptureEnabledProvider.notifier).set(false);
      return;
    }
    final hasNotif = await PayCaptureService.isNotificationAccessEnabled();
    final hasAcc = await PayCaptureService.isAccessibilityEnabled();
    if (!ctx.mounted) return;
    if (hasNotif || hasAcc) {
      await ref.read(payCaptureEnabledProvider.notifier).set(true);
      return;
    }
    // 两条通道都未开启：弹窗二选一引导
    final choice = await showDialog<String>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        title: const Text('开启自动记账需要一条识别通道'),
        content: const Text(
          '二选一即可：\n\n'
          '① 通知使用权：读取支付 App 的付款通知（需支付 App 通知开启）\n\n'
          '② 无障碍辅助：读取支付完成页屏幕内容，支付 App 通知没开也能用',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, 'notif'),
            child: const Text('通知使用权'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, 'acc'),
            child: const Text('无障碍辅助'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, null),
            child: const Text('取消'),
          ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice == 'notif') {
      await PayCaptureService.openNotificationSettings();
    } else {
      await PayCaptureService.openAccessibilitySettings();
    }
    // 保留开关开启：授权完成后即生效
    await ref.read(payCaptureEnabledProvider.notifier).set(true);
  }

  /// M5-8 无障碍辅助通道：检查状态并引导开启
  Future<void> _onOpenAccessibility() async {
    final ctx = context;
    final enabled = await PayCaptureService.isAccessibilityEnabled();
    if (!ctx.mounted) return;
    if (enabled) {
      ScaffoldMessenger.of(ctx).showSnackBar(
        const SnackBar(content: Text('无障碍辅助通道已开启')),
      );
      return;
    }
    final go = await showDialog<bool>(
      context: ctx,
      builder: (dctx) => AlertDialog(
        title: const Text('开启无障碍辅助通道'),
        content: const Text(
          '用于识别支付完成页的金额与商户（如支付宝付款成功页、微信到账页）。\n\n'
          '仅在你打开支付类 App 时解析屏幕文本，本地完成、不存储不上传。\n\n'
          '前往系统设置 → 无障碍 → MoneyKeep 支付识别（辅助），开启即可。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: const Text('暂不开启'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: const Text('去开启'),
          ),
        ],
      ),
    );
    if (go == true) {
      await PayCaptureService.openAccessibilitySettings();
    }
  }

  /// M5-7 自定义背景：选图设置 / 清除
  Future<void> _showBackgroundSheet(BuildContext context) async {
    final hasBg = await BackgroundService.current() != null;
    if (!context.mounted) return;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('选择照片作为背景'),
              onTap: () => Navigator.pop(ctx, 'pick'),
            ),
            if (hasBg)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('清除背景，恢复默认'),
                onTap: () => Navigator.pop(ctx, 'clear'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;

    if (action == 'clear') {
      await BackgroundService.clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('已恢复默认背景')));
      }
      return;
    }

    try {
      final file = await FilePicker.pickFile(type: FileType.image);
      if (file == null || file.path == null || file.path!.isEmpty) return;
      final bytes = await File(file.path!).readAsBytes();
      final path = await BackgroundService.save(bytes);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('背景已设置')));
      }
      debugPrint('bg saved: $path');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('设置背景失败：$e')));
      }
    }
  }
}

/// 主题模式单选组：跟随系统 / 浅色 / 深色
class _ThemeModeGroup extends ConsumerWidget {
  const _ThemeModeGroup();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(themeModeProvider);
    return RadioGroup<ThemeMode>(
      groupValue: current,
      onChanged: (m) {
        if (m != null) {
          setThemeMode(ref, m);
        }
      },
      child: const Column(
        children: [
          RadioListTile(value: ThemeMode.system, title: Text('跟随系统'), dense: true),
          Divider(height: 1),
          RadioListTile(value: ThemeMode.light, title: Text('浅色'), dense: true),
          Divider(height: 1),
          RadioListTile(value: ThemeMode.dark, title: Text('深色'), dense: true),
        ],
      ),
    );
  }
}
