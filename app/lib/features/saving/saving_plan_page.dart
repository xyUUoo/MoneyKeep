import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';
import '../../shared/money_text.dart';

/// M5 攒钱计划：目标金额 + 截止日期，每笔存入记入进度
/// 存入不生成账单（不进收支统计，避免虚高收入/支出）
class SavingPlanPage extends ConsumerStatefulWidget {
  const SavingPlanPage({super.key});

  @override
  ConsumerState<SavingPlanPage> createState() => _SavingPlanPageState();
}

class _SavingPlanPageState extends ConsumerState<SavingPlanPage> {
  Future<void> _createPlan() async {
    final result = await showDialog<_PlanFormData>(
      context: context,
      builder: (_) => const _PlanFormDialog(),
    );
    if (result == null || !mounted) return;
    final db = ref.read(dbProvider);
    await db.insertSavingPlan(
      name: result.name,
      targetCents: result.targetCents,
      deadline: result.deadline,
      bookId: (await ref.read(currentBookProvider.future))?.id,
    );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('攒钱计划已创建')));
    }
  }

  Future<void> _editPlan(SavingPlanProgress p) async {
    final result = await showDialog<_PlanFormData>(
      context: context,
      builder: (_) => _PlanFormDialog(
        initialName: p.plan.name,
        initialTargetCents: p.targetCents,
        initialDeadline: p.plan.deadline,
      ),
    );
    if (result == null || !mounted) return;
    await ref.read(dbProvider).updateSavingPlan(
          id: p.plan.id,
          name: result.name,
          targetCents: result.targetCents,
          deadline: result.deadline,
        );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('计划已更新')));
    }
  }

  Future<void> _deletePlan(SavingPlanProgress p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除攒钱计划'),
        content: Text('删除「${p.plan.name}」？存入记录一并保留但不再显示。'),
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
    if (ok != true || !mounted) return;
    await ref.read(dbProvider).deleteSavingPlan(p.plan.id);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('计划已删除')));
    }
  }

  Future<void> _showDeposit(SavingPlanProgress p) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _DepositSheet(plan: p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(savingPlansProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('攒钱计划'),
        actions: [
          IconButton(
            tooltip: '新建计划',
            icon: const Icon(Icons.add),
            onPressed: _createPlan,
          ),
        ],
      ),
      body: plansAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败：$e')),
        data: (plans) {
          if (plans.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.savings_outlined,
                      size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('还没有攒钱计划，点右上角 + 新建一个目标', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: plans.length,
            itemBuilder: (context, i) => _PlanCard(
              progress: plans[i],
              onDeposit: () => _showDeposit(plans[i]),
              onEdit: () => _editPlan(plans[i]),
              onDelete: () => _deletePlan(plans[i]),
              onTap: () => _showDeposit(plans[i]),
            ),
          );
        },
      ),
    );
  }
}

/// 计划卡片：名称 + 状态徽标 + 进度条 + 已存/目标 + 截止
class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.progress,
    required this.onDeposit,
    required this.onEdit,
    required this.onDelete,
    required this.onTap,
  });

  final SavingPlanProgress progress;
  final VoidCallback onDeposit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final scheme = Theme.of(context).colorScheme;
    final done = p.done;
    final overdue = p.overdue;
    final badge = done
        ? (scheme.primary, '已完成')
        : overdue
            ? (scheme.error, '已到期')
            : (scheme.outlineVariant, '进行中');
    final deadlineDate = DateTime.tryParse(p.plan.deadline);
    final deadlineText = deadlineDate == null
        ? p.plan.deadline
        : '${deadlineDate.year}-${deadlineDate.month.toString().padLeft(2, '0')}-${deadlineDate.day.toString().padLeft(2, '0')}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(p.plan.name,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: badge.$1.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      badge.$2,
                      style: TextStyle(fontSize: 11, color: badge.$1),
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'deposit') onDeposit();
                      if (v == 'edit') onEdit();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'deposit', child: Text('存入一笔')),
                      PopupMenuItem(value: 'edit', child: Text('编辑')),
                      PopupMenuItem(value: 'delete', child: Text('删除')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: p.ratio,
                  minHeight: 8,
                  color: done ? scheme.primary : overdue ? scheme.error : scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '已存 ${formatCentsWithSymbol(p.savedCents)} / 目标 ${formatCentsWithSymbol(p.targetCents)}',
                    style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
                  ),
                  Text(
                    '截止 $deadlineText',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 新建/编辑计划表单
class _PlanFormDialog extends StatefulWidget {
  const _PlanFormDialog({this.initialName, this.initialTargetCents, this.initialDeadline});

  final String? initialName;
  final int? initialTargetCents;
  final String? initialDeadline;

  @override
  State<_PlanFormDialog> createState() => _PlanFormDialogState();
}

class _PlanFormDialogState extends State<_PlanFormDialog> {
  late final _nameCtrl = TextEditingController(text: widget.initialName ?? '');
  late final _amountCtrl = TextEditingController(
    text: widget.initialTargetCents == null
        ? ''
        : (widget.initialTargetCents! / 100)
            .toStringAsFixed(widget.initialTargetCents! % 100 == 0 ? 0 : 2),
  );
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    _deadline = widget.initialDeadline == null
        ? null
        : DateTime.tryParse(widget.initialDeadline!);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  /// 元文本 → 分；非法/空返回 null
  int? _parseCents(String text) {
    final v = double.tryParse(text.trim());
    if (v == null || v <= 0) return null;
    return (v * 100).round();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 10)),
    );
    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final deadlineText = _deadline == null
        ? '请选择'
        : '${_deadline!.year}-${_deadline!.month.toString().padLeft(2, '0')}-${_deadline!.day.toString().padLeft(2, '0')}';
    return AlertDialog(
      title: Text(widget.initialName == null ? '新建攒钱计划' : '编辑攒钱计划'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            maxLength: 20,
            decoration: const InputDecoration(labelText: '目标名称', hintText: '如：日本旅行 / 换手机'),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: '目标金额（元）',
              hintText: '如 5000',
              prefixText: '¥ ',
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.event_outlined),
            title: const Text('截止日期'),
            trailing: Text(deadlineText, style: TextStyle(color: scheme.primary)),
            onTap: _pickDeadline,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            final cents = _parseCents(_amountCtrl.text);
            if (name.isEmpty || cents == null || _deadline == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请填写名称、金额和截止日期')),
              );
              return;
            }
            Navigator.pop(
              context,
              _PlanFormData(
                name: name,
                targetCents: cents,
                deadline: _deadline!.toIso8601String(),
              ),
            );
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _PlanFormData {
  const _PlanFormData({required this.name, required this.targetCents, required this.deadline});

  final String name;
  final int targetCents;
  final String deadline;
}

/// 存入一笔 + 存入记录列表
class _DepositSheet extends ConsumerStatefulWidget {
  const _DepositSheet({required this.plan});

  final SavingPlanProgress plan;

  @override
  ConsumerState<_DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<_DepositSheet> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  int? _parseCents(String text) {
    final v = double.tryParse(text.trim());
    if (v == null || v <= 0) return null;
    return (v * 100).round();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _deposit() async {
    final cents = _parseCents(_amountCtrl.text);
    if (cents == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('请输入有效的存入金额')));
      return;
    }
    setState(() => _saving = true);
    await ref.read(dbProvider).addSavingDeposit(
          planId: widget.plan.plan.id,
          cents: cents,
          depositDate: _date.toIso8601String(),
          note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _amountCtrl.clear();
      _noteCtrl.clear();
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已存入')));
  }

  Future<void> _undoDeposit(SavingDeposit dep) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('撤销这笔存入？'),
        content: Text('${formatCentsWithSymbol(dep.cents)} · ${_fmtDate(dep.depositDate)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('撤销'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(dbProvider).deleteSavingDeposit(dep.id);
    }
  }

  String _fmtDate(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return iso;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final p = widget.plan;
    final deposits = ref.watch(savingDepositsProvider(p.plan.id));
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('存入「${p.plan.name}」',
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              Text(
                '${formatCentsWithSymbol(p.savedCents)} / ${formatCentsWithSymbol(p.targetCents)}',
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: p.ratio,
              minHeight: 6,
              color: scheme.primary,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _amountCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: '存入金额（元）',
                    prefixText: '¥ ',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: '备注（可选）', isDense: true),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _pickDate,
                child: Text('${_date.month}/${_date.day}'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : _deposit,
              icon: _saving
                  ? const SizedBox(
                      width: 16, height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add, size: 18),
              label: Text(_saving ? '存入中…' : '存入一笔'),
            ),
          ),
          const SizedBox(height: 12),
          Text('存入记录', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Flexible(
            child: deposits.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Text('记录加载失败：$e'),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text('暂无记录', style: TextStyle(color: scheme.onSurfaceVariant)),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final d = list[i];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.savings_outlined, size: 20),
                          title: Text(formatCentsWithSymbol(d.cents),
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: d.note == null || d.note!.isEmpty
                              ? null
                              : Text(d.note!, maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_fmtDate(d.depositDate),
                                  style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                              IconButton(
                                icon: const Icon(Icons.undo, size: 18),
                                tooltip: '撤销',
                                onPressed: () => _undoDeposit(d),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 某计划存入记录（流式，跟随 savingDeposits 表变化）
final savingDepositsProvider =
    StreamProvider.family<List<SavingDeposit>, int>((ref, planId) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.savingDeposits).watch().listen((_) async {
      final list = await db.depositsOfPlan(planId);
      if (!controller.isClosed) {
        controller.add(list);
      }
    });
    controller.onCancel = sub.cancel;
  });
});
