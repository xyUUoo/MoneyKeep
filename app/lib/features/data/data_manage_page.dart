import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bill_dao.dart';
import '../../data/csv_io.dart';
import '../../data/providers.dart';

/// M5-4 数据管理：导出账单 CSV / 导入支付宝·微信账单 CSV
class DataManagePage extends ConsumerStatefulWidget {
  const DataManagePage({super.key});

  @override
  ConsumerState<DataManagePage> createState() => _DataManagePageState();
}

class _DataManagePageState extends ConsumerState<DataManagePage> {
  bool _busy = false;

  Future<void> _exportCsv() async {
    final db = ref.read(dbProvider);
    final book = await ref.read(currentBookProvider.future);
    if (book == null) {
      _toast('没有可用账本');
      return;
    }
    setState(() => _busy = true);
    try {
      final dao = BillDao(db);
      final bills = await dao.billsForBook(book.id);
      final catMap = await ref.read(categoriesMapProvider.future);
      final tagMap = await ref.read(tagsMapProvider.future);
      final assets = await db.allAssets();
      final assetMap = {for (final a in assets) a.id: a};
      final csv = buildBillsCsv(bills, catMap, tagMap, assetMap: assetMap);

      final name = 'moneykeep_${book.name}_${DateTime.now().toIso8601String().split('T').first}.csv';
      final uri = await FilePicker.saveFile(
        dialogTitle: '导出账单 CSV',
        fileName: name,
        bytes: utf8.encode(csv),
      );
      if (uri != null) {
        _toast('已导出 ${bills.length} 笔账单\n${uri.toFilePath()}');
      }
    } catch (e) {
      _toast('导出失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importCsv() async {
    final db = ref.read(dbProvider);
    final book = await ref.read(currentBookProvider.future);
    if (book == null) {
      _toast('没有可用账本');
      return;
    }
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['csv'],
      dialogTitle: '选择支付宝/微信导出的账单 CSV',
    );
    if (picked == null) return;
    final path = picked.path;
    if (path == null || path.isEmpty) {
      _toast('无法读取所选文件（可能是内存文件）');
      return;
    }
    setState(() => _busy = true);
    try {
      final bytes = await File(path).readAsBytes();
      final content = decodeCsvText(bytes);
      final out = await db.categoriesByFlow('OUTFLOW');
      final inn = await db.categoriesByFlow('INFLOW');
      final r = await importBillsCsv(db, book.id, content,
          outflowCategories: out, inflowCategories: inn);
      if (!mounted) return;
      await _showResult(r);
    } catch (e) {
      _toast('导入失败：$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showResult(CsvImportResult r) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('导入完成'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('共识别 ${r.total} 行'),
            const SizedBox(height: 6),
            Text('成功导入：${r.imported} 笔'),
            Text('跳过（不计收支/重复）：${r.skipped} 行'),
            if (r.failed > 0) Text('失败：${r.failed} 行', style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
            if (r.errors.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('前几条问题：', style: const TextStyle(fontWeight: FontWeight.w600)),
              for (final e in r.errors.take(5))
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(e, style: const TextStyle(fontSize: 12)),
                ),
            ],
            const SizedBox(height: 8),
            const Text('导入账单不带账户，不影响资产余额', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('知道了')),
        ],
      ),
    );
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('数据管理')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('导入导出', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_outlined),
                  title: const Text('导入账单 CSV'),
                  subtitle: const Text('支付宝 / 微信导出的账单，自动识别字段与分类'),
                  trailing: _busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.chevron_right),
                  onTap: _busy ? null : _importCsv,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('导出账单 CSV'),
                  subtitle: const Text('当前账本全部账单，Excel 可直接打开'),
                  trailing: _busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.chevron_right),
                  onTap: _busy ? null : _exportCsv,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('导入说明', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 6),
                  Text(
                    '· 支付宝：账单 → 导出，选 CSV 文件\n'
                    '· 微信：我 → 服务 → 钱包 → 账单 → 常见问题 → 下载账单\n'
                    '· 重复账单（同日期同金额同方向）自动跳过\n'
                    '· 分类按关键词自动映射，可导入后手动改\n'
                    '· 导入账单不带账户，不影响资产余额',
                    style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
