import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/pay_capture_service.dart';
import '../../data/providers.dart';

/// M5-5 支付识别规则管理：用户自定义（增删改/禁用）+ 内置规则 + 习惯学习记录
class PayRulePage extends ConsumerWidget {
  const PayRulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(payRulesProvider).value ?? const <PayRule>[];
    final catMap = ref.watch(categoriesMapProvider).value ?? const <int, Category>{};

    final userRules = rules.where((r) => r.source == 'user').toList();
    final staticRules = rules.where((r) => r.source == 'static').toList();
    final learnedRules = rules.where((r) => r.source == 'learned').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('支付识别规则'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '新建规则',
            onPressed: () => _showAddDialog(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('商户关键词 → 分类。支付成功后按 用户规则 → 内置 → 习惯 顺序匹配。',
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 8),
          if (userRules.isNotEmpty) _section('我的规则', userRules, catMap, ref, context),
          if (staticRules.isNotEmpty) _section('内置规则', staticRules, catMap, ref, context),
          if (learnedRules.isNotEmpty) ...[
            _section('习惯学习（按命中次数）', learnedRules, catMap, ref, context),
            TextButton.icon(
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('清除全部习惯记录'),
              onPressed: () async {
                final db = ref.read(dbProvider);
                final learned = await db.allPayRules();
                for (final r in learned.where((r) => r.source == 'learned')) {
                  await db.deletePayRule(r.id);
                }
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('习惯记录已清除')));
                }
              },
            ),
          ],
          if (rules.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: Text('暂无规则，点右上角 + 新建')),
            ),
        ],
      ),
    );
  }

  Widget _section(String title, List<PayRule> rules, Map<int, Category> catMap,
      WidgetRef ref, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < rules.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _ruleTile(rules[i], catMap, ref, context),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _ruleTile(PayRule rule, Map<int, Category> catMap, WidgetRef ref, BuildContext context) {
    final cat = catMap[rule.categoryId];
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      leading: Icon(
        Icons.tag,
        size: 20,
        color: rule.source == 'user'
            ? theme.colorScheme.primary
            : rule.source == 'static'
                ? theme.colorScheme.tertiary
                : theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(rule.keyword, style: const TextStyle(fontSize: 14)),
      subtitle: Text(
        '${cat?.name ?? '未知分类'}'
        '${rule.source == 'learned' ? ' · 命中 ${rule.hitCount} 次' : ''}',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: rule.enabled == 1,
            onChanged: (v) async {
              await ref.read(dbProvider).setPayRuleEnabled(rule.id, v);
            },
          ),
          if (rule.source != 'static')
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 18),
              onPressed: () async {
                await ref.read(dbProvider).deletePayRule(rule.id);
              },
            ),
        ],
      ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final db = ref.read(dbProvider);
    final outs = await db.categoriesByFlow('OUTFLOW');
    final roots = outs.where((c) => c.parentId == null).toList();
    if (!context.mounted) return;

    final keywordCtrl = TextEditingController();
    int? categoryId;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新建识别规则'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: keywordCtrl,
              decoration: const InputDecoration(
                labelText: '商户关键词',
                hintText: '如：美团 / 某奶茶店',
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('归类到', style: Theme.of(ctx).textTheme.bodyMedium),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in roots)
                  ChoiceChip(
                    label: Text(c.name),
                    selected: categoryId == c.id,
                    onSelected: (_) => categoryId = c.id,
                  ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          FilledButton(
            onPressed: () async {
              final kw = normalizeKeyword(keywordCtrl.text);
              if (kw.isEmpty || categoryId == null) {
                return;
              }
              await db.insertPayRule(keyword: kw, categoryId: categoryId!);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}
