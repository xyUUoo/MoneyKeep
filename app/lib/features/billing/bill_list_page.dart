import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/statistics.dart';
import '../../shared/amount_text.dart';
import '../../shared/category_icons.dart';
import '../../shared/money_text.dart';

/// 账单列表：按日期分组（今天 / 昨天 / 更早），点击编辑、长按删除
/// M5 增强：批量改分类 / 批量删除 / 打标签 / 标签筛选
class BillListPage extends ConsumerStatefulWidget {
  const BillListPage({super.key});

  @override
  ConsumerState<BillListPage> createState() => _BillListPageState();
}

class _BillListPageState extends ConsumerState<BillListPage> {
  /// 批量选择模式
  bool _batchMode = false;
  final Set<int> _selected = {};

  void _toggleBatchMode() {
    setState(() {
      _batchMode = !_batchMode;
      _selected.clear();
    });
  }

  void _toggleSelect(int id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  void _selectAll(List<Bill> visible) {
    setState(() {
      _selected
        ..clear()
        ..addAll(visible.map((b) => b.id));
    });
  }

  /// 批量改分类：弹窗选择（支出 / 收入分类混排，根分类加粗）
  Future<void> _batchChangeCategory(List<Bill> targets) async {
    final db = ref.read(dbProvider);
    final all = await db.categoriesByFlow(flowOutflow);
    final allIn = await db.categoriesByFlow(flowInflow);
    if (!mounted) return;
    final result = await showModalBottomSheet<Category>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _CategoryPickerSheet(
        outflowCats: all,
        inflowCats: allIn,
      ),
    );
    if (result == null || !mounted) return;
    for (final b in targets) {
      await db.updateBillCategory(b.id, result.id);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已将 ${targets.length} 笔账单改为「${result.name}」')),
      );
    }
  }

  /// 批量删除（软删 + 资产回滚，逐笔走事务）
  Future<void> _batchDelete(List<Bill> targets) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除所选账单？'),
        content: Text('共 ${targets.length} 笔账单将被删除，资产余额同步回滚。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final dao = ref.read(billDaoProvider);
    for (final b in targets) {
      await dao.softDeleteBill(b.id);
    }
    setState(() {
      _batchMode = false;
      _selected.clear();
    });
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('已删除 ${targets.length} 笔账单')));
    }
  }

  /// 打标签：多选弹窗
  Future<void> _editTags(Bill bill) async {
    final db = ref.read(dbProvider);
    final tags = await ref.read(tagsProvider.future);
    if (!mounted) return;
    final current = db.billTagIds(bill).toSet();
    final result = await showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _TagPickerSheet(tags: tags, selected: current),
    );
    if (result == null || !mounted) return;
    await db.setBillTags(bill.id, result.toList());
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Bill bill) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除这笔账单？'),
        content: Text(
          '${_flowFallbackName(bill.moneyFlow)} ${formatCentsWithSymbol(bill.moneyCents)}'
          '${bill.remark?.isNotEmpty == true ? '（${bill.remark}）' : ''}\n删除后资产余额同步回滚。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(billDaoProvider).softDeleteBill(bill.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final billsAsync = ref.watch(billsProvider);
    final categories = ref.watch(categoriesMapProvider);
    final filter = ref.watch(billFilterProvider);
    final tagFilter = ref.watch(billTagFilterProvider);
    final tagMap = ref.watch(tagsMapProvider);
    final theme = Theme.of(context);
    final db = ref.read(dbProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_batchMode ? '已选 ${_selected.length} 笔' : '账单'),
        leading: _batchMode
            ? IconButton(
                icon: const Icon(Icons.close),
                tooltip: '退出批量',
                onPressed: _toggleBatchMode,
              )
            : null,
        actions: [
          if (!_batchMode) ...[
            // —— 筛选：收支方向 + 标签 ——
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list),
              tooltip: '筛选',
              onSelected: (v) {
                if (v == 'all') {
                  ref.read(billFilterProvider.notifier).set(null);
                  ref.read(billTagFilterProvider.notifier).set(null);
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'all',
                  child: Text(
                    filter == null && tagFilter == null ? '✓ 全部账单' : '全部账单',
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  enabled: false,
                  child: Text('收支方向', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                PopupMenuItem(
                  value: 'f_out',
                  child: Text(filter == flowOutflow ? '✓ 只看支出' : '只看支出'),
                  onTap: () => ref.read(billFilterProvider.notifier).set(flowOutflow),
                ),
                PopupMenuItem(
                  value: 'f_in',
                  child: Text(filter == flowInflow ? '✓ 只看收入' : '只看收入'),
                  onTap: () => ref.read(billFilterProvider.notifier).set(flowInflow),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  enabled: false,
                  child: Text('标签', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
                if (tagFilter == null)
                  const PopupMenuItem(
                    enabled: false,
                    child: Text('（暂无标签筛选）'),
                  ),
              ],
            ),
            // —— 标签筛选下拉（独立于弹出菜单，便于直接选） ——
            _TagFilterButton(tagFilter: tagFilter),
            IconButton(
              icon: const Icon(Icons.checklist),
              tooltip: '批量操作',
              onPressed: _toggleBatchMode,
            ),
          ],
        ],
      ),
      body: billsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('账单加载失败：$e')),
        data: (bills) {
          final catMap = categories.value ?? const {};
          var filtered = bills;
          if (filter != null) {
            filtered = filtered.where((b) => b.moneyFlow == filter).toList();
          }
          if (tagFilter != null) {
            filtered =
                filtered.where((b) => db.billTagIds(b).contains(tagFilter)).toList();
          }
          if (filtered.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('暂无账单', style: theme.textTheme.bodyLarge),
                ],
              ),
            );
          }
          final groups = _groupByDay(filtered);
          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 100),
            itemCount: groups.length,
            itemBuilder: (context, i) {
              final group = groups[i];
              final dayBills = group.bills;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        Text(_dayLabel(group.day), style: theme.textTheme.titleSmall),
                        const Spacer(),
                        Text(
                          _daySummary(dayBills),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        for (final b in dayBills)
                          _BillTile(
                            bill: b,
                            tagMap: tagMap.value ?? const {},
                            categoryName:
                                catMap[b.categoryId]?.name ?? _flowFallbackName(b.moneyFlow),
                            categoryIconName: catMap[b.categoryId]?.name,
                            batchMode: _batchMode,
                            selected: _selected.contains(b.id),
                            onTap: () {
                              if (_batchMode) {
                                _toggleSelect(b.id);
                              } else {
                                context.push('/billing?edit=${b.id}');
                              }
                            },
                            onLongPress: _batchMode
                                ? null
                                : () => _showBillMenu(b),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: _batchMode
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final all = _allVisibleBills(billsAsync.value ?? const []);
                          _selectAll(all);
                        },
                        icon: const Icon(Icons.select_all, size: 18),
                        label: const Text('全选'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _selected.isEmpty
                            ? null
                            : () => _batchChangeCategory(
                                  _selectedBills(billsAsync.value ?? const [])),
                        icon: const Icon(Icons.drive_file_rename_outline, size: 18),
                        label: const Text('改分类'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _selected.isEmpty
                            ? null
                            : () => _batchDelete(
                                  _selectedBills(billsAsync.value ?? const [])),
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.error,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('删除'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  List<Bill> _selectedBills(List<Bill> all) =>
      all.where((b) => _selected.contains(b.id)).toList();

  List<Bill> _allVisibleBills(List<Bill> all) {
    final db = ref.read(dbProvider);
    final filter = ref.read(billFilterProvider);
    final tagFilter = ref.read(billTagFilterProvider);
    var list = all;
    if (filter != null) {
      list = list.where((b) => b.moneyFlow == filter).toList();
    }
    if (tagFilter != null) {
      list = list.where((b) => db.billTagIds(b).contains(tagFilter)).toList();
    }
    return list;
  }

  /// 单笔长按菜单：编辑 / 设置标签 / 删除
  Future<void> _showBillMenu(Bill bill) async {
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('编辑'),
              onTap: () {
                Navigator.of(context).pop();
                context.push('/billing?edit=${bill.id}');
              },
            ),
            ListTile(
              leading: const Icon(Icons.sell_outlined),
              title: const Text('设置标签'),
              onTap: () {
                Navigator.of(context).pop();
                _editTags(bill);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              title: Text('删除', style: TextStyle(color: theme.colorScheme.error)),
              onTap: () {
                Navigator.of(context).pop();
                _confirmDelete(context, ref, bill);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 标签筛选按钮：弹出标签选择（点选即筛选）
class _TagFilterButton extends ConsumerWidget {
  const _TagFilterButton({required this.tagFilter});

  final int? tagFilter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);
    final theme = Theme.of(context);
    return IconButton(
      icon: Icon(
        Icons.label_outline,
        color: tagFilter == null ? null : theme.colorScheme.primary,
      ),
      tooltip: '按标签筛选',
      onPressed: () async {
        final tags = tagsAsync.value ?? const [];
        if (tags.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('还没有标签，先去「我的 → 标签管理」新建')),
          );
          return;
        }
        final picked = await showModalBottomSheet<int?>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text(
                    tagFilter == null ? '✓ 全部标签' : '全部标签',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => Navigator.pop(ctx, null),
                ),
                const Divider(height: 1),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: tags.length,
                    itemBuilder: (ctx, i) {
                      final t = tags[i];
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.label, size: 20),
                        title: Text(t.name),
                        trailing: tagFilter == t.id ? const Icon(Icons.check) : null,
                        onTap: () => Navigator.pop(ctx, t.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
        if (picked != null || tagFilter != null) {
          ref.read(billTagFilterProvider.notifier).set(picked);
        }
      },
    );
  }
}

/// 分类选择（批量改分类用）：支出 / 收入分区，根分类加粗
class _CategoryPickerSheet extends StatefulWidget {
  const _CategoryPickerSheet({required this.outflowCats, required this.inflowCats});

  final List<Category> outflowCats;
  final List<Category> inflowCats;

  @override
  State<_CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<_CategoryPickerSheet> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cats = _tab == 0 ? widget.outflowCats : widget.inflowCats;
    final roots = cats.where((c) => c.parentId == null).toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('选择新分类', style: theme.textTheme.titleMedium),
          ),
          Row(
            children: [
              for (final (i, label) in const [(0, '支出'), (1, '收入')])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: SegmentedButton<int>(
                      segments: [ButtonSegment(value: i, label: Text(label))],
                      selected: {_tab},
                      onSelectionChanged: (s) => setState(() => _tab = s.first),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final root in roots) ...[
                  ListTile(
                    dense: true,
                    title: Text(root.name,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    leading: const Icon(Icons.folder_outlined, size: 20),
                    onTap: () => Navigator.pop(context, root),
                  ),
                  for (final child in cats.where((c) => c.parentId == root.id))
                    ListTile(
                      dense: true,
                      contentPadding: const EdgeInsets.only(left: 40),
                      title: Text(child.name),
                      leading: const Icon(Icons.folder, size: 18),
                      onTap: () => Navigator.pop(context, child),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 打标签多选
class _TagPickerSheet extends StatefulWidget {
  const _TagPickerSheet({required this.tags, required this.selected});

  final List<BillTag> tags;
  final Set<int> selected;

  @override
  State<_TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<_TagPickerSheet> {
  late final Set<int> _selected = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text('设置标签', style: theme.textTheme.titleMedium),
          ),
          if (widget.tags.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('还没有标签，先去「我的 → 标签管理」新建'),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final t in widget.tags)
                    CheckboxListTile(
                      dense: true,
                      value: _selected.contains(t.id),
                      title: Text(t.name),
                      secondary: const Icon(Icons.label_outlined, size: 20),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _selected.add(t.id);
                        } else {
                          _selected.remove(t.id);
                        }
                      }),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, _selected),
                    child: const Text('保存'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BillTile extends StatelessWidget {
  const _BillTile({
    required this.bill,
    required this.tagMap,
    required this.categoryName,
    required this.categoryIconName,
    required this.batchMode,
    required this.selected,
    required this.onTap,
    required this.onLongPress,
  });

  final Bill bill;
  final Map<int, BillTag> tagMap;
  final String categoryName;
  final String? categoryIconName;
  final bool batchMode;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOut = _isOutflowLike(bill.moneyFlow);
    final tagIds = _parseTagIds(bill.tagIds);
    final billTags = tagIds.map((id) => tagMap[id]).whereType<BillTag>().toList();
    return ListTile(
      leading: batchMode
          ? Checkbox(value: selected, onChanged: (_) => onTap())
          : CircleAvatar(
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                categoryIconFor(categoryIconName),
                color: isOut ? theme.colorScheme.error : const Color(0xFF2E7D32),
              ),
            ),
      title: Text(categoryName),
      subtitle: bill.remark?.isNotEmpty == true || billTags.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (bill.remark?.isNotEmpty == true) Text(bill.remark!),
                if (billTags.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: [
                        for (final t in billTags)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '#${t.name}',
                              style: TextStyle(fontSize: 11, color: theme.colorScheme.onSecondaryContainer),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            )
          : null,
      trailing: AmountText(
        '${isOut ? '-' : '+'}${formatCents(bill.moneyCents)}',
        style: TextStyle(
          color: isOut ? theme.colorScheme.error : const Color(0xFF2E7D32),
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }

  List<int> _parseTagIds(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      return (jsonDecode(raw) as List<dynamic>).whereType<int>().toList();
    } catch (_) {
      return const [];
    }
  }
}

// ============ 分组与工具函数 ============

class _DayGroup {
  _DayGroup(this.day, this.bills);

  final DateTime day;
  final List<Bill> bills;
}

List<_DayGroup> _groupByDay(List<Bill> bills) {
  final groups = <String, _DayGroup>{};
  for (final b in bills) {
    final d = DateTime.tryParse(b.billDate) ?? DateTime.now();
    final key = '${d.year}-${d.month}-${d.day}';
    final day = DateTime(d.year, d.month, d.day);
    final existing = groups[key];
    if (existing == null) {
      groups[key] = _DayGroup(day, [b]);
    } else {
      existing.bills.add(b);
    }
  }
  final list = groups.values.toList();
  list.sort((a, b) => b.day.compareTo(a.day));
  return list;
}

String _dayLabel(DateTime day) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final that = DateTime(day.year, day.month, day.day);
  final diff = today.difference(that).inDays;
  if (diff == 0) {
    return '今天';
  }
  if (diff == 1) {
    return '昨天';
  }
  return '${day.month}月${day.day}日';
}

String _daySummary(List<Bill> bills) {
  var out = 0;
  var inn = 0;
  for (final b in bills) {
    if (_isOutflowLike(b.moneyFlow)) {
      out += b.moneyCents;
    } else {
      inn += b.moneyCents;
    }
  }
  final parts = <String>[];
  if (out > 0) {
    parts.add('支 ${formatCents(out)}');
  }
  if (inn > 0) {
    parts.add('收 ${formatCents(inn)}');
  }
  return parts.join(' · ');
}

bool _isOutflowLike(String flow) => flow == flowOutflow || flow == flowBorrow;

String _flowFallbackName(String flow) => switch (flow) {
      flowTransfer => '转账',
      flowBorrow => '借出',
      flowRepay => '收回',
      flowRefund => '退款',
      flowReimbursement => '报销',
      flowInflow => '收入',
      _ => '支出',
    };
