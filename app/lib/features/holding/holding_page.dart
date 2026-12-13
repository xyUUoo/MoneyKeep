import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';

/// M5-6 投资持仓：手动维护，成本/现价盈亏计算
class HoldingPage extends ConsumerStatefulWidget {
  const HoldingPage({super.key});

  @override
  ConsumerState<HoldingPage> createState() => _HoldingPageState();
}

class _HoldingPageState extends ConsumerState<HoldingPage> {
  @override
  Widget build(BuildContext context) {
    final holdings = ref.watch(holdingsProvider).value ?? const <Holding>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('投资持仓'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '添加持仓',
            onPressed: () => _showEditDialog(context, ref, holding: null),
          ),
        ],
      ),
      body: holdings.isEmpty
          ? const Center(child: Text('暂无持仓，点右上角 + 添加\n\n例：沪深300 ETF · 1000 份 · 成本 4.2 元'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _summaryCard(holdings),
                const SizedBox(height: 12),
                for (var i = 0; i < holdings.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _holdingCard(holdings[i]),
                ],
              ],
            ),
    );
  }

  /// 总市值 / 总成本 / 总盈亏
  Widget _summaryCard(List<Holding> holdings) {
    var cost = 0;
    var market = 0;
    for (final h in holdings) {
      cost += (h.avgCostCents * h.quantity).round();
      if (h.currentPriceCents != null) {
        market += (h.currentPriceCents! * h.quantity).round();
      }
    }
    final pnl = market - cost;
    final hasPrice = holdings.any((h) => h.currentPriceCents != null);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _stat('总成本', _yuan(cost)),
            const SizedBox(width: 24),
            _stat('总市值', _yuan(market)),
            const SizedBox(width: 24),
            _stat(
              '盈亏',
              hasPrice ? _yuan(pnl) : '—',
              color: hasPrice
                  ? (pnl >= 0 ? const Color(0xFF2E7D32) : const Color(0xFFC62828))
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color ?? Theme.of(context).colorScheme.onSurface)),
      ],
    );
  }

  Widget _holdingCard(Holding h) {
    final theme = Theme.of(context);
    final marketCents = h.currentPriceCents == null ? null : (h.currentPriceCents! * h.quantity).round();
    final pnl = marketCents == null ? null : marketCents - (h.avgCostCents * h.quantity).round();
    final pnlRatio = h.avgCostCents <= 0
        ? null
        : ((h.currentPriceCents ?? 0) - h.avgCostCents) / h.avgCostCents;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(h.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (h.code != null && h.code!.isNotEmpty)
                        Text('  ${h.code}',
                            style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
                      const SizedBox(width: 6),
                      Text(h.kind == 'stock' ? '股票' : '基金',
                          style: TextStyle(fontSize: 11, color: theme.colorScheme.outline)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_qty(h.quantity)} 份/股 · 成本 ${_yuan(h.avgCostCents)}'
                    '${h.currentPriceCents != null ? ' · 现价 ${_yuan(h.currentPriceCents!)}' : ''}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (marketCents != null)
                    Text(
                      '市值 ${_yuan(marketCents)} · 盈亏 ${_yuan(pnl!)}'
                      '${pnlRatio != null ? '（${pnlRatio >= 0 ? '+' : ''}${(pnlRatio * 100).toStringAsFixed(2)}%）' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: pnl >= 0 ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
                      ),
                    ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: '编辑',
              onPressed: () => _showEditDialog(context, ref, holding: h),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'delete') {
                  await ref.read(dbProvider).deleteHolding(h.id);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'delete', child: Text('删除')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditDialog(
      BuildContext context, WidgetRef ref, {Holding? holding}) async {
    final isEdit = holding != null;
    final nameCtrl = TextEditingController(text: holding?.name ?? '');
    final codeCtrl = TextEditingController(text: holding?.code ?? '');
    final qtyCtrl = TextEditingController(
        text: holding == null ? '' : _qty(holding.quantity));
    final costCtrl = TextEditingController(
        text: holding == null ? '' : _yuan(holding.avgCostCents));
    final priceCtrl = TextEditingController(
        text: holding == null || holding.currentPriceCents == null
            ? ''
            : _yuan(holding.currentPriceCents!));
    final noteCtrl = TextEditingController(text: holding?.note ?? '');
    String kind = holding?.kind ?? 'fund';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setLocal) => AlertDialog(
          title: Text(isEdit ? '编辑持仓' : '添加持仓'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: '名称', hintText: '如：沪深300 ETF'),
                ),
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: '代码（可选）'),
                ),
                const SizedBox(height: 4),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fund', label: Text('基金')),
                    ButtonSegment(value: 'stock', label: Text('股票')),
                  ],
                  selected: {kind},
                  onSelectionChanged: (s) => setLocal(() => kind = s.first),
                ),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: '份额/股数'),
                ),
                TextField(
                  controller: costCtrl,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: '成本价（元）'),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: '当前价（元，可选）'),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(labelText: '备注（可选）'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                final qty = double.tryParse(qtyCtrl.text.trim());
                final cost = _parseYuan(costCtrl.text);
                if (name.isEmpty || qty == null || qty <= 0 || cost == null || cost <= 0) {
                  return;
                }
                final price = _parseYuan(priceCtrl.text);
                final db = ref.read(dbProvider);
                if (isEdit) {
                  await db.updateHolding(
                    id: holding.id,
                    name: name,
                    code: codeCtrl.text.trim().isEmpty ? null : codeCtrl.text.trim(),
                    kind: kind,
                    quantity: qty,
                    avgCostCents: cost,
                    currentPriceCents: price,
                    note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
                  );
                } else {
                  await db.insertHolding(
                    name: name,
                    code: codeCtrl.text.trim().isEmpty ? null : codeCtrl.text.trim(),
                    kind: kind,
                    quantity: qty,
                    avgCostCents: cost,
                    currentPriceCents: price,
                    note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
                  );
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  int? _parseYuan(String s) {
    var t = s.trim().replaceAll(RegExp(r'[¥￥,，\s]'), '');
    if (t.isEmpty) return null;
    final v = double.tryParse(t);
    if (v == null || v <= 0) return null;
    return (v * 100).round();
  }

  String _yuan(int cents) {
    if (cents % 100 == 0) {
      return '${cents ~/ 100}';
    }
    return (cents / 100).toStringAsFixed(2);
  }

  String _qty(double q) {
    if (q == q.roundToDouble()) {
      return '${q.round()}';
    }
    return q.toString();
  }
}
