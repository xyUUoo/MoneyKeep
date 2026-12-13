import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/providers.dart';

/// M5 标签管理：新建 / 删除标签；账单打标签在账单列表长按菜单
class TagPage extends ConsumerWidget {
  const TagPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('标签管理'),
        actions: [
          IconButton(
            tooltip: '新建标签',
            icon: const Icon(Icons.add),
            onPressed: () => _createTag(context, ref),
          ),
        ],
      ),
      body: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('标签加载失败：$e')),
        data: (tags) {
          if (tags.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sell_outlined, size: 64, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(height: 12),
                  Text('还没有标签，点右上角 + 新建（如：AA 聚餐 / 出差报销）',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: tags.length,
            itemBuilder: (context, i) {
              final tag = tags[i];
              return ListTile(
                leading: CircleAvatar(
                  radius: 12,
                  backgroundColor: _parseColor(tag.color),
                ),
                title: Text(tag.name),
                trailing: IconButton(
                  icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  tooltip: '删除',
                  onPressed: () => _deleteTag(context, ref, tag),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _createTag(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_TagFormData>(
      context: context,
      builder: (_) => const _TagFormDialog(),
    );
    if (result == null || !context.mounted) return;
    await ref.read(dbProvider).insertTag(result.name, color: result.color);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('标签已创建')));
    }
  }

  Future<void> _deleteTag(BuildContext context, WidgetRef ref, BillTag tag) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除标签？'),
        content: Text('删除「${tag.name}」？已打该标签的账单不再显示此标签（账单本身不删）。'),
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
    if (ok == true) {
      await ref.read(dbProvider).deleteTag(tag.id);
    }
  }
}

const _tagColors = [
  '#E53935', '#D81B60', '#8E24AA', '#5E35B1',
  '#3949AB', '#1E88E5', '#00897B', '#43A047',
  '#F4511E', '#6D4C41', '#FBC02D', '#7CB342',
];

Color _parseColor(String? hex) {
  if (hex == null || hex.isEmpty) return Colors.grey;
  final v = int.tryParse(hex.replaceFirst('#', ''), radix: 16);
  if (v == null) return Colors.grey;
  return Color(0xFF000000 | v);
}

/// 新建标签对话框：名称 + 颜色
class _TagFormDialog extends StatefulWidget {
  const _TagFormDialog();

  @override
  State<_TagFormDialog> createState() => _TagFormDialogState();
}

class _TagFormDialogState extends State<_TagFormDialog> {
  final _nameCtrl = TextEditingController();
  String _color = _tagColors.first;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('新建标签'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            maxLength: 12,
            decoration: const InputDecoration(labelText: '标签名', hintText: '如：AA 聚餐'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in _tagColors)
                GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _parseColor(c),
                      shape: BoxShape.circle,
                      border: _color == c
                          ? Border.all(width: 3, color: Theme.of(context).colorScheme.primary)
                          : null,
                    ),
                    child: _color == c
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('请输入标签名')));
              return;
            }
            Navigator.pop(context, _TagFormData(name: name, color: _color));
          },
          child: const Text('保存'),
        ),
      ],
    );
  }
}

class _TagFormData {
  const _TagFormData({required this.name, required this.color});

  final String name;
  final String color;
}
