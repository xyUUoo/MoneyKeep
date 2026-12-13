import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/background_service.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/statistics.dart';
import '../../shared/amount_text.dart';
import '../../shared/category_icons.dart';
import '../../shared/money_text.dart';
import '../pay/pending_capture_page.dart';
import '../pay/pending_capture_service.dart';

/// 首页：本月收支总览 + 近 3 日账单速览 + 快捷记一笔
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  /// M5-7 自定义背景路径（null = 默认）
  String? _bgPath;

  @override
  void initState() {
    super.initState();
    _loadBg();
  }

  Future<void> _loadBg() async {
    final p = await BackgroundService.current();
    if (mounted) {
      setState(() => _bgPath = p);
    }
  }

  /// M5-6 周期模板到期横幅（本期到期且未生成）
  List<Widget> _dueTemplateBanners(ThemeData theme, WidgetRef ref, BuildContext context) {
    final due = ref.watch(dueTemplatesProvider).value ?? const <BillTemplate>[];
    if (due.isEmpty) {
      return const [];
    }
    return [
      for (final t in due)
        Card(
          color: theme.colorScheme.primaryContainer,
          child: ListTile(
            leading: Icon(Icons.event_repeat, color: theme.colorScheme.onPrimaryContainer),
            title: Text('${t.name} 到期',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onPrimaryContainer)),
            subtitle: Text(
              '${(t.amountCents / 100).toStringAsFixed(2)} 元 · 点此记一笔',
              style: TextStyle(fontSize: 12, color: theme.colorScheme.onPrimaryContainer),
            ),
            trailing: Icon(Icons.chevron_right, color: theme.colorScheme.onPrimaryContainer),
            onTap: () => context.push('/billing', extra: t),
          ),
        ),
      const SizedBox(height: 8),
    ];
  }

  /// v1.0.22 截图队列：待录入账单横幅（非空才显示）
  Widget _pendingCaptureBanner(ThemeData theme, BuildContext context) {
    return FutureBuilder<List<PendingCapture>>(
      future: PendingCaptureService.list(),
      builder: (context, snap) {
        final items = snap.data ?? const <PendingCapture>[];
        if (items.isEmpty) return const SizedBox.shrink();
        final total = items.fold<int>(0, (s, c) => s + c.amountCents);
        return Card(
          color: theme.colorScheme.tertiaryContainer,
          child: ListTile(
            leading: Icon(Icons.photo_library_outlined,
                color: theme.colorScheme.onTertiaryContainer),
            title: Text('待录入账单 ${items.length} 笔',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onTertiaryContainer)),
            subtitle: Text(
              '共 ${formatCentsWithSymbol(total)} · 支付识别静默保存，点此逐笔确认',
              style: TextStyle(fontSize: 12, color: theme.colorScheme.onTertiaryContainer),
            ),
            trailing: Icon(Icons.chevron_right,
                color: theme.colorScheme.onTertiaryContainer),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PendingCapturePage()),
              );
              if (mounted) setState(() {});
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(monthlyStatsProvider);
    final book = ref.watch(currentBookProvider).value;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('MoneyKeep${book == null ? '' : ' · ${book.name}'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu_book_outlined),
            tooltip: '账本管理',
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/billing'),
        icon: const Icon(Icons.add),
        label: const Text('记一笔'),
      ),
      body: stats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('统计加载失败：$e')),
        data: (s) => _bgPath == null
            ? _content(s, theme, ref)
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(_bgPath!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                  // 半透明遮罩保证内容可读性
                  ColoredBox(
                    color: theme.colorScheme.surface.withValues(alpha: 0.72),
                  ),
                  _content(s, theme, ref),
                ],
              ),
      ),
    );
  }

  /// 首页内容（ListView，可置于自定义背景之上）
  Widget _content(MonthlyStats s, ThemeData theme, WidgetRef ref) {
    final recent = ref.watch(recentBillsProvider);
    final categories = ref.watch(categoriesMapProvider);
    final budget = ref.watch(budgetProgressProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // —— M5-6 周期模板到期提醒 ——
        ..._dueTemplateBanners(theme, ref, context),
        // —— v1.0.22 截图队列：待录入账单 ——
        _pendingCaptureBanner(theme, context),
        // —— 本月总览卡片 ——
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('本月（${DateTime.now().year}年${DateTime.now().month}月）',
                        style: theme.textTheme.labelLarge),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _StatCell(
                          label: '支出',
                          value: formatCents(s.expenseCents),
                          color: theme.colorScheme.error,
                        ),
                        _StatCell(
                          label: '收入',
                          value: formatCents(s.incomeCents),
                          color: const Color(0xFF2E7D32),
                        ),
                        _StatCell(
                          label: '结余',
                          value: formatCents(s.balanceCents),
                          color: theme.colorScheme.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // —— 预算进度 ——
            budget.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (p) {
                if (p.totalBudgetCents <= 0) {
                  return const SizedBox.shrink();
                }
                final ratio = (p.totalSpentCents / p.totalBudgetCents).clamp(0.0, 1.0);
                final over = p.totalSpentCents > p.totalBudgetCents;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('本月预算', style: theme.textTheme.labelLarge),
                            Text(
                              over
                                  ? '已超支 ${formatCents(p.totalSpentCents - p.totalBudgetCents)}'
                                  : '剩余 ${formatCents(p.totalBudgetCents - p.totalSpentCents)}',
                              style: TextStyle(
                                fontSize: 13,
                                color: over ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 8,
                            color: over ? theme.colorScheme.error : theme.colorScheme.primary,
                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '已用 ${formatCents(p.totalSpentCents)} / 预算 ${formatCents(p.totalBudgetCents)}',
                          style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            // —— 近 3 日账单 ——
            Text('近 3 日账单', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            recent.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('账单加载失败：$e'),
              data: (bills) {
                if (bills.isEmpty) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(height: 8),
                            Text('暂无账单，点右下角记一笔', style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                final catMap = categories.value ?? const {};
                return Card(
                  child: Column(
                    children: [
                      for (final b in bills.take(8))
                        ListTile(
                          dense: true,
                          leading: Icon(
                            categoryIconFor(catMap[b.categoryId]?.name),
                            color: _flowColor(theme, b.moneyFlow),
                          ),
                          title: Text(catMap[b.categoryId]?.name ?? _flowFallbackName(b.moneyFlow)),
                          subtitle: b.remark?.isNotEmpty == true ? Text(b.remark!) : null,
                          trailing: AmountText(
                            '${b.moneyFlow == flowInflow || b.moneyFlow == flowRepay || b.moneyFlow == flowRefund || b.moneyFlow == flowReimbursement ? '+' : '-'}${formatCents(b.moneyCents)}',
                            style: TextStyle(
                              color: _flowColor(theme, b.moneyFlow),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () => context.push('/bills'),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: AmountText(
              value,
              style: (Theme.of(context).textTheme.titleLarge ??
                      const TextStyle(fontSize: 22))
                  .copyWith(fontWeight: FontWeight.bold),
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

String _flowFallbackName(String flow) => switch (flow) {
      flowTransfer => '转账',
      flowBorrow => '借出',
      flowRepay => '收回',
      flowRefund => '退款',
      flowReimbursement => '报销',
      flowInflow => '收入',
      _ => '支出',
    };

Color _flowColor(ThemeData theme, String flow) => switch (flow) {
      flowOutflow || flowBorrow || flowTransfer => theme.colorScheme.error,
      flowInflow || flowRepay || flowRefund || flowReimbursement =>
        const Color(0xFF2E7D32),
      _ => theme.colorScheme.onSurface,
    };
