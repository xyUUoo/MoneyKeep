import 'package:flutter/material.dart';

import '../../data/pay_capture_service.dart';

/// M5-9 识别诊断日志页：查看通知/无障碍通道每次识别尝试的断点，
/// 用于排查"支付后没弹记账"卡在哪个环节。
class CaptureLogPage extends StatefulWidget {
  const CaptureLogPage({super.key});

  @override
  State<CaptureLogPage> createState() => _CaptureLogPageState();
}

class _CaptureLogPageState extends State<CaptureLogPage> {
  List<Map<String, dynamic>> _logs = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final logs = await PayCaptureService.getCaptureLog();
    if (mounted) {
      setState(() {
        _logs = logs.reversed.toList(); // 最新在前
        _loading = false;
      });
    }
  }

  Future<void> _clear() async {
    await PayCaptureService.clearCaptureLog();
    await _load();
  }

  Future<void> _share() async {
    final ok = await PayCaptureService.shareLog();
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('导出失败，请重试')),
      );
    }
  }

  String _fmtTime(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';
  }

  String _evLabel(String ev) => switch (ev) {
        'TRIGGERED' => '✅ 已触发',
        'posted' => '📩 收到通知',
        'screen' => '🖥 屏幕文本',
        'throttle' => '⏱ 节流跳过',
        'no_root' => '⚠️ 无窗口内容',
        'no_pay_semantics' => '❌ 无支付语义',
        'no_amount' => '❌ 未解析到金额',
        'dedup' => '♻️ 6秒去重',
        'ocr_start' => '📷 OCR 开始',
        'ocr_text' => '📝 OCR 文本',
        'ocr_fail' => '⚠️ OCR 失败',
        _ => ev,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('识别日志'),
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share),
            tooltip: '一键导出（分享诊断日志）',
            onPressed: _share,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: '刷新',
            onPressed: _load,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: '清空',
            onPressed: _clear,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      '暂无识别日志\n\n做一笔支付/收款后再来看，\n能看到识别卡在哪个环节',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _logs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final e = _logs[i];
                    final ev = (e['ev'] as String?) ?? '?';
                    final channel = (e['channel'] as String?) ?? '';
                    final time = _fmtTime((e['time'] as num?)?.toInt() ?? 0);
                    final triggered = ev == 'TRIGGERED';
                    return Card(
                      color: triggered
                          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.35)
                          : null,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(_evLabel(ev),
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: triggered ? theme.colorScheme.primary : null)),
                                const Spacer(),
                                Text('$time · ${channel == 'notification' ? '通知' : '无障碍'}',
                                    style: TextStyle(
                                        fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
                              ],
                            ),
                            if (e['pkg'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '包名: ${e['pkg']}',
                                  style: TextStyle(
                                      fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                            if (e['amount'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '金额: ${(e['amount'] as num) / 100} 元'
                                  '${e['merchant'] != null ? ' · 商户: ${e['merchant']}' : ''}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            if (e['text'] != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${e['text']}',
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
