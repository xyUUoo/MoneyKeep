import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../shared/money_text.dart';
/// M3 资产账户：列表（余额）/ 新增 / 编辑 / 余额调整 / 删除
class AssetPage extends ConsumerWidget {
  const AssetPage({super.key});

  static const _types = <(String, String, IconData)>[
    ('cash', '现金', Icons.payments),
    ('debit_card', '储蓄卡', Icons.credit_card),
    ('credit_card', '信用卡', Icons.credit_score),
    ('bus_card', '公交卡', Icons.directions_bus),
    ('fund', '基金', Icons.trending_up),
    ('stock', '股票', Icons.show_chart),
  ];

  IconData _typeIcon(String t) =>
      _types.firstWhere((e) => e.$1 == t, orElse: () => _types.first).$3;

  String _typeName(String t) =>
      _types.firstWhere((e) => e.$1 == t, orElse: () => _types.first).$2;

  Future<void> _editAsset(
    BuildContext context,
    WidgetRef ref, {
    Asset? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final balCtrl = TextEditingController(
      text: existing == null ? '' : (existing.balanceCents / 100).toStringAsFixed(2),
    );
    var type = existing?.assetType ?? 'cash';
    var liability = existing?.isLiability ?? false;
    var reckonIn = existing?.reckonIn ?? true;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? '新增账户' : '编辑账户'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  maxLength: 8,
                  decoration: const InputDecoration(
                    labelText: '账户名称',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: balCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: '余额（元）',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: '类型',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    for (final t in _types)
                      DropdownMenuItem(value: t.$1, child: Text(t.$2)),
                  ],
                  onChanged: (v) => setState(() => type = v ?? 'cash'),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('负债账户（欠款）', style: TextStyle(fontSize: 13)),
                  value: liability,
                  onChanged: (v) => setState(() => liability = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('计入资产结余', style: TextStyle(fontSize: 13)),
                  value: reckonIn,
                  onChanged: (v) => setState(() => reckonIn = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(existing == null ? '创建' : '保存'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
    balCtrl.dispose();
    if (saved != true) return;

    final name = nameCtrl.text.trim();
    if (name.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('账户名称不能为空')));
      }
      return;
    }
    final bal = double.tryParse(balCtrl.text.trim()) ?? 0;
    final cents = (bal * 100).round();
    final db = ref.read(dbProvider);
    if (existing == null) {
      await db.insertAsset(
        name: name,
        assetType: type,
        balanceCents: cents,
        isLiability: liability,
        reckonIn: reckonIn,
      );
    } else {
      await db.updateAssetInfo(
        id: existing.id,
        name: name,
        assetType: type,
        isLiability: liability,
        reckonIn: reckonIn,
      );
      if (cents != existing.balanceCents) {
        await db.adjustBalance(existing.id, cents);
      }
    }
  }

  Future<void> _deleteAsset(BuildContext context, WidgetRef ref, Asset a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除账户'),
        content: Text('删除「${a.name}」？历史账单不受影响（仅账户不可再选）。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(dbProvider).softDeleteAsset(a.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assets = ref.watch(assetsProvider);
    final book = ref.watch(currentBookProvider).value;
    return Scaffold(
      appBar: AppBar(
        title: Text('资产账户${book == null ? '' : ' · ${book.name}'}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '新增账户',
            onPressed: () => _editAsset(context, ref),
          ),
        ],
      ),
      body: assets.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (list) {
          if (list.isEmpty) {
            return const Center(child: Text('暂无账户，点右上角 + 新增'));
          }
          final total = list
              .where((a) => a.reckonIn && !a.isLiability)
              .fold(0, (s, a) => s + a.balanceCents);
          final liability =
              list.where((a) => a.isLiability).fold(0, (s, a) => s + a.balanceCents);
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('总资产（计入结余）', style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Text(
                        formatCentsWithSymbol(total),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      if (liability != 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          '负债合计：-${formatCentsWithSymbol(liability)}',
                          style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...list.map((a) => Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        child: Icon(_typeIcon(a.assetType), size: 20),
                      ),
                      title: Text(a.name),
                      subtitle: Text(
                        '${_typeName(a.assetType)}${a.isLiability ? ' · 负债' : ''}${!a.reckonIn ? ' · 不计结余' : ''}',
                      ),
                      trailing: Text(
                        formatCentsWithSymbol(a.balanceCents),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: a.isLiability
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      onTap: () => _editAsset(context, ref, existing: a),
                      onLongPress: () => _deleteAsset(context, ref, a),
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
