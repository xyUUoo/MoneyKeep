import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../../shared/category_icons.dart';
import '../../shared/money_text.dart';

/// M3 预算：总预算 + 各分类预算（当月，跟随当前账本）
class BudgetPage extends ConsumerWidget {
  const BudgetPage({super.key});

  static const _presets = <int>[500, 1000, 2000, 5000, 10000];

  Future<void> _editBudget(
    BuildContext context,
    WidgetRef ref, {
    String? title,
    int? categoryId,
    int initialCents = 0,
  }) async {
    final ctrl = TextEditingController(
      text: initialCents == 0 ? '' : (initialCents / 100).toStringAsFixed(2),
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(title ?? '设置预算'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: '预算金额（元）',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final p in _presets)
                    ActionChip(
                      label: Text('$p'),
                      onPressed: () => setState(() {
                        ctrl.text = p.toString();
                      }),
                    ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (saved != true) return;
    final cents = ((double.tryParse(ctrl.text.trim()) ?? 0) * 100).round();
    final book = ref.read(currentBookProvider).value;
    if (book == null) return;
    await ref.read(dbProvider).setBudget(
          budgetTime: _monthKey(DateTime.now()),
          amountCents: cents,
          categoryId: categoryId,
          bookId: book.id,
        );
  }

  String _monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(budgetProgressProvider);
    final cats = ref.watch(categoriesMapProvider).value ?? {};
    return Scaffold(
      appBar: AppBar(title: const Text('预算')),
      body: progress.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (p) {
          final now = DateTime.now();
          final monthTitle = '${now.year} 年 ${now.month} 月';
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // 总预算卡
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(monthTitle, style: Theme.of(context).textTheme.titleMedium),
                          TextButton(
                            onPressed: () => _editBudget(
                              context,
                              ref,
                              title: '总预算',
                              initialCents: p.totalBudgetCents,
                            ),
                            child: Text(p.totalBudgetCents == 0 ? '设置总预算' : '调整'),
                          ),
                        ],
                      ),
                      if (p.totalBudgetCents > 0) ...[
                        const SizedBox(height: 8),
                        _progressRow(
                          context,
                          label: '已用',
                          spent: p.totalSpentCents,
                          budget: p.totalBudgetCents,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text('分类预算', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (p.items.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('还没有分类预算，点击下方分类设置', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  ),
                ),
              ...p.items.map((item) {
                final cat = cats[item.categoryId];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      cat != null
                          ? iconFromStored(cat.icon, fallback: categoryIconFor(cat.name))
                          : Icons.category_outlined,
                      size: 22,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    title: Text(cat?.name ?? '分类${item.categoryId}'),
                    subtitle: Text(
                      '预算 ${formatCentsWithSymbol(item.budgetCents)} · 已用 ${formatCentsWithSymbol(item.spentCents)}',
                    ),
                    trailing: item.ratio >= 1
                        ? Text('超支', style: TextStyle(color: Theme.of(context).colorScheme.error))
                        : Text('剩余 ${formatCentsWithSymbol(item.remainCents)}',
                            style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    onTap: () => _editBudget(
                      context,
                      ref,
                      title: '分类预算 · ${cat?.name ?? ''}',
                      categoryId: item.categoryId,
                      initialCents: item.budgetCents,
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              // 可设置预算的分类（有当月支出的分类 + 主要支出分类）
              Text('按分类设置', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    for (final entry in cats.entries)
                      if (entry.value.parentId == null &&
                          entry.value.moneyFlow == 'OUTFLOW')
                        ListTile(
                          dense: true,
                          leading: Icon(
                            iconFromStored(
                              entry.value.icon,
                              fallback: categoryIconFor(entry.value.name),
                            ),
                            size: 18,
                          ),
                          title: Text(entry.value.name),
                          trailing: const Icon(Icons.add_circle_outline, size: 20),
                          onTap: () => _editBudget(
                            context,
                            ref,
                            title: '预算 · ${entry.value.name}',
                            categoryId: entry.value.id,
                          ),
                        ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _progressRow(BuildContext context, {
    required String label,
    required int spent,
    required int budget,
  }) {
    final ratio = budget <= 0 ? 0.0 : (spent / budget).clamp(0.0, 1.5);
    final color = ratio >= 1
        ? Theme.of(context).colorScheme.error
        : ratio >= 0.8
            ? Colors.orange
            : Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$label ${formatCentsWithSymbol(spent)}',
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
            Text('预算 ${formatCentsWithSymbol(budget)}',
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (ratio).clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
        ),
        if (ratio > 1)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '已超支 ${formatCentsWithSymbol(spent - budget)}',
              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
