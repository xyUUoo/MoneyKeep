import 'dart:io';

import 'package:flutter/material.dart';

import '../../shared/money_text.dart';
import '../billing/bill_entry_page.dart';
import 'pending_capture_service.dart';

/// 待录入账单（截图队列，v1.0.22）：支付识别静默保存的截图+金额，
/// 打开 App 后逐笔确认「录入」进记账页预填，或「忽略」。
class PendingCapturePage extends StatefulWidget {
  const PendingCapturePage({super.key});

  @override
  State<PendingCapturePage> createState() => _PendingCapturePageState();
}

class _PendingCapturePageState extends State<PendingCapturePage> {
  List<PendingCapture> _items = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    final items = await PendingCaptureService.list();
    if (mounted) {
      setState(() {
        _items = items;
        _loading = false;
      });
    }
  }

  Future<void> _record(PendingCapture c) async {
    await PendingCaptureService.remove(c.prefix);
    // 预填记账页：金额 + 商户（备注）+ 识别账户
    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BillEntryPage(
            payPreFill: PayPreFill(
              amountCents: c.amountCents,
              merchant: c.merchant,
              account: c.account,
            ),
          ),
        ),
      );
      _reload();
    }
  }

  Future<void> _ignore(PendingCapture c) async {
    await PendingCaptureService.remove(c.prefix);
    if (mounted) {
      setState(() => _items = _items.where((x) => x.prefix != c.prefix).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('待录入账单')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined,
                          size: 56, color: theme.colorScheme.outline),
                      const SizedBox(height: 12),
                      Text('暂无待录入账单',
                          style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(height: 4),
                      Text('支付自动记账=截图队列时，识别到的支付会静默存在这里',
                          style: TextStyle(fontSize: 12, color: theme.colorScheme.outline)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final c = _items[i];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 截图缩略（无截图时占位图标）
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: c.shot && File(c.pngPath).existsSync()
                                  ? Image.file(
                                      File(c.pngPath),
                                      width: 64,
                                      height: 64,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) =>
                                          const _ShotPlaceholder(),
                                    )
                                  : const _ShotPlaceholder(),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    formatCentsWithSymbol(c.amountCents),
                                    style: const TextStyle(
                                        fontSize: 18, fontWeight: FontWeight.w700),
                                  ),
                                  if (c.merchant.isNotEmpty)
                                    Text(c.merchant,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 13)),
                                  if (c.account.isNotEmpty)
                                    Text('账户：${c.account}',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: theme.colorScheme.onSurfaceVariant)),
                                  Text(
                                    '${c.timeAt.month}-${c.timeAt.day} ${c.timeAt.hour.toString().padLeft(2, '0')}:${c.timeAt.minute.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                        fontSize: 12, color: theme.colorScheme.outline),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                      visualDensity: VisualDensity.compact),
                                  onPressed: () => _record(c),
                                  child: const Text('录入'),
                                ),
                                const SizedBox(height: 4),
                                TextButton(
                                  style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact),
                                  onPressed: () => _ignore(c),
                                  child: const Text('忽略'),
                                ),
                              ],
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

class _ShotPlaceholder extends StatelessWidget {
  const _ShotPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.receipt_long_outlined,
          color: Theme.of(context).colorScheme.outline),
    );
  }
}
