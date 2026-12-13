import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/statistics.dart';

/// M5-6 账单模板：常用账单一键填 + 周期模板到期提醒
class BillTemplatePage extends ConsumerStatefulWidget {
  const BillTemplatePage({super.key});

  @override
  ConsumerState<BillTemplatePage> createState() => _BillTemplatePageState();
}

class _BillTemplatePageState extends ConsumerState<BillTemplatePage> {
  @override
  Widget build(BuildContext context) {
    final templates = ref.watch(billTemplatesProvider).value ?? const <BillTemplate>[];
    final cats = ref.watch(categoriesMapProvider).value ?? const <int, Category>{};
    final assets = ref.watch(assetsProvider).value ?? const <Asset>[];
    final assetMap = {for (final a in assets) a.id: a};

    return Scaffold(
      appBar: AppBar(
        title: const Text('账单模板'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '新建模板',
            onPressed: () => _showEditDialog(context, ref, template: null),
          ),
        ],
      ),
      body: templates.isEmpty
          ? const Center(child: Text('暂无模板，点右上角 + 新建\n\n例：每月房租（每月 1 号到期提醒）'))
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (var i = 0; i < templates.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  _templateCard(templates[i], cats, assetMap),
                ],
              ],
            ),
    );
  }

  Widget _templateCard(BillTemplate t, Map<int, Category> catMap, Map<int, Asset> assetMap) {
    final theme = Theme.of(context);
    final cat = catMap[t.categoryId];
    final asset = assetMap[t.assetId];
    final freqText = t.frequency == 'monthly'
        ? '每月 ${t.dayOfMonth ?? 1} 号'
        : t.frequency == 'yearly'
            ? '每年 ${t.dayOfMonth ?? 1} 号'
            : '一次性';
    final flowName = switch (t.flow) {
      flowInflow => '收入',
      flowTransfer => '转账',
      flowBorrow => '借出',
      flowRepay => '收回',
      _ => '支出',
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 6),
                      Text(flowName,
                          style: TextStyle(
                              fontSize: 12,
                              color: t.flow == flowInflow
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant)),
                      if (t.active == 0)
                        Text(' 已停用',
                            style: TextStyle(fontSize: 12, color: theme.colorScheme.outline)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_yuanText(t.amountCents)} 元'
                    '${cat != null ? ' · ${cat.name}' : ''}'
                    '${asset != null ? ' · ${asset.name}' : ''}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text('$freqText${t.remark != null && t.remark!.isNotEmpty ? ' · ${t.remark}' : ''}',
                      style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: '编辑',
              onPressed: () => _showEditDialog(context, ref, template: t),
            ),
            IconButton(
              icon: const Icon(Icons.playlist_add_check_circle_outlined, size: 22),
              tooltip: '记一笔',
              onPressed: () => _useTemplate(t),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                final db = ref.read(dbProvider);
                if (v == 'toggle') {
                  await db.setBillTemplateActive(t.id, t.active == 0);
                } else if (v == 'delete') {
                  await db.deleteBillTemplate(t.id);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(t.active == 1 ? '停用' : '启用'),
                ),
                const PopupMenuItem(value: 'delete', child: Text('删除')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 用模板填进记账页
  void _useTemplate(BillTemplate t) {
    GoRouter.of(context).push('/billing', extra: t);
  }

  Future<void> _showEditDialog(
      BuildContext context, WidgetRef ref, {BillTemplate? template}) async {
    final db = ref.read(dbProvider);
    final isEdit = template != null;

    final nameCtrl = TextEditingController(text: template?.name ?? '');
    final remarkCtrl = TextEditingController(text: template?.remark ?? '');
    final amountCtrl = TextEditingController(
        text: template == null ? '' : _yuanText(template.amountCents));

    String flow = template?.flow ?? flowOutflow;
    int? categoryId = template?.categoryId;
    int? assetId = template?.assetId;
    String frequency = template?.frequency ?? 'none';
    int? dayOfMonth = template?.dayOfMonth;

    final outs = await db.categoriesByFlow('OUTFLOW');
    final ins = await db.categoriesByFlow('INFLOW');
    final assets = await db.allAssets();
    if (!context.mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx2, setLocal) {
          final cats = flow == flowInflow ? ins : outs;
          final roots = cats.where((c) => c.parentId == null).toList();
          return AlertDialog(
            title: Text(isEdit ? '编辑模板' : '新建模板'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: '模板名', hintText: '如：每月房租'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: '金额（元）'),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: flowOutflow, label: Text('支出')),
                      ButtonSegment(value: flowInflow, label: Text('收入')),
                    ],
                    selected: {flow},
                    onSelectionChanged: (s) {
                      setLocal(() {
                        flow = s.first;
                        categoryId = null;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  Text('分类', style: Theme.of(ctx2).textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final c in roots)
                        ChoiceChip(
                          label: Text(c.name),
                          selected: categoryId == c.id,
                          onSelected: (_) => setLocal(() => categoryId = c.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('账户', style: Theme.of(ctx2).textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final a in assets)
                        ChoiceChip(
                          label: Text(a.name),
                          selected: assetId == a.id,
                          onSelected: (_) => setLocal(() => assetId = a.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'none', label: Text('一次性')),
                      ButtonSegment(value: 'monthly', label: Text('每月')),
                      ButtonSegment(value: 'yearly', label: Text('每年')),
                    ],
                    selected: {frequency},
                    onSelectionChanged: (s) => setLocal(() => frequency = s.first),
                  ),
                  if (frequency != 'none') ...[
                    const SizedBox(height: 8),
                    Text('每月/每年几号', style: Theme.of(ctx2).textTheme.bodyMedium),
                    DropdownButton<int>(
                      value: dayOfMonth ?? 1,
                      items: [
                        for (var d = 1; d <= 31; d++)
                          DropdownMenuItem(value: d, child: Text('$d 号')),
                      ],
                      onChanged: (v) => setLocal(() => dayOfMonth = v),
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextField(
                    controller: remarkCtrl,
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
                  final cents = yuanToCents(amountCtrl.text);
                  if (name.isEmpty || cents == null || cents <= 0) {
                    return;
                  }
                  if (isEdit) {
                    await db.updateBillTemplate(
                      id: template.id,
                      name: name,
                      flow: flow,
                      amountCents: cents,
                      categoryId: categoryId,
                      assetId: assetId,
                      remark: remarkCtrl.text.trim().isEmpty ? null : remarkCtrl.text.trim(),
                      frequency: frequency,
                      dayOfMonth: frequency == 'none' ? null : (dayOfMonth ?? 1),
                    );
                  } else {
                    await db.insertBillTemplate(
                      name: name,
                      flow: flow,
                      amountCents: cents,
                      categoryId: categoryId,
                      assetId: assetId,
                      remark: remarkCtrl.text.trim().isEmpty ? null : remarkCtrl.text.trim(),
                      frequency: frequency,
                      dayOfMonth: frequency == 'none' ? null : (dayOfMonth ?? 1),
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('保存'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _yuanText(int cents) {
    if (cents % 100 == 0) {
      return '${cents ~/ 100}';
    }
    return (cents / 100).toStringAsFixed(2);
  }
}

/// 元字符串 → 分（有效返回，无效返回 null）
int? yuanToCents(String s) {
  var t = s.trim().replaceAll(RegExp(r'[¥￥,，\s]'), '');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || v <= 0) return null;
  return (v * 100).round();
}
