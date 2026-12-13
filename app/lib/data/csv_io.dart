import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fast_gbk/fast_gbk.dart';

import 'database.dart';
import 'statistics.dart';

/// M5-4 CSV 导入导出（对齐大纲 §3.5：先支付宝后微信，顺带通用字段映射）
///
/// 导出：MoneyKeep 账单 CSV（Excel 可直接打开）
/// 导入：自动识别支付宝 / 微信 / 通用表头，字段映射 + 分类关键词映射 + 重复跳过

// ============ 导出 ============

/// 生成账单导出 CSV 文本（UTF-8，带 BOM 便于 Excel 打开）
String buildBillsCsv(
  List<Bill> bills,
  Map<int, Category> catMap,
  Map<int, BillTag> tagMap, {
  Map<int, Asset>? assetMap,
}) {
  final sb = StringBuffer('\uFEFF');
  sb.writeln('日期,类型,分类,金额(元),账户,备注,标签');
  for (final b in bills) {
    final d = DateTime.tryParse(b.billDate);
    final date = d == null
        ? b.billDate
        : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final flowName = _flowName(b.moneyFlow);
    final catName = catMap[b.categoryId]?.name ?? '';
    final assetName = assetMap?[b.assetId]?.name ?? '';
    final tags = _parseTagIds(b.tagIds)
        .map((id) => tagMap[id]?.name ?? '')
        .where((n) => n.isNotEmpty)
        .join('、');
    sb.writeln(_csvRow([
      date,
      flowName,
      catName,
      (b.moneyCents / 100).toStringAsFixed(2),
      assetName,
      b.remark ?? '',
      tags,
    ]));
  }
  return sb.toString();
}

/// 将一行字段拼成 CSV 行（含引号转义）
String _csvRow(List<String> cells) =>
    cells.map((c) => '"${c.replaceAll('"', '""')}"').join(',');

List<int> _parseTagIds(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    return (jsonDecode(raw) as List<dynamic>).whereType<int>().toList();
  } catch (_) {
    return const [];
  }
}

// ============ 导入 ============

/// 导入结果
class CsvImportResult {
  const CsvImportResult({
    required this.total,
    required this.imported,
    required this.skipped,
    required this.failed,
    this.errors = const [],
  });

  final int total;
  final int imported;
  final int skipped;
  final int failed;
  final List<String> errors;
}

/// 解码 CSV 文本：优先 UTF-8（含 BOM），失败回退 GBK（支付宝导出为 GBK）
String decodeCsvText(List<int> bytes) {
  if (bytes.length >= 3 && bytes[0] == 0xEF && bytes[1] == 0xBB && bytes[2] == 0xBF) {
    return utf8.decode(bytes.sublist(3));
  }
  try {
    return utf8.decode(bytes);
  } catch (_) {
    return gbk.decode(bytes);
  }
}

/// 导入账单 CSV（支付宝 / 微信 / 通用列名均可）
///
/// - 分类按关键词映射到现有默认分类，未命中落"其他支出/其他收入"
/// - 导入账单不带账户（不动资产余额）；重复（日期+金额+流向一致）自动跳过
Future<CsvImportResult> importBillsCsv(
  AppDatabase db,
  int bookId,
  String content, {
  List<Category>? outflowCategories,
  List<Category>? inflowCategories,
}) async {
  final outCats = outflowCategories ?? await db.categoriesByFlow(flowOutflow);
  final inCats = inflowCategories ?? await db.categoriesByFlow(flowInflow);

  final rows = parseCsv(content);
  final headerIdx = _findHeaderRow(rows);
  if (headerIdx < 0) {
    return const CsvImportResult(total: 0, imported: 0, skipped: 0, failed: 1, errors: ['未找到表头（需包含 交易时间 / 金额 等列）']);
  }
  final header = rows[headerIdx];
  final colIdx = _mapColumns(header);
  if (colIdx['date'] == null || colIdx['amount'] == null || colIdx['flow'] == null) {
    return CsvImportResult(
      total: 0,
      imported: 0,
      skipped: 0,
      failed: 1,
      errors: ['表头缺少必要列（交易时间 / 金额 / 收-支），请确认为支付宝或微信导出的账单 CSV'],
    );
  }

  // 分类名 → Category（一级分类）
  final outByName = {for (final c in outCats) c.name: c};
  final inByName = {for (final c in inCats) c.name: c};

  // 已有账单（去重用）
  final existing = await (db.select(db.bills)
        ..where((b) => b.bookId.equals(bookId) & b.deleted.equals(false)))
      .get();
  final seen = <String>{for (final b in existing) _dupKey(b)};

  var total = 0, imported = 0, skipped = 0, failed = 0;
  final errors = <String>[];

  for (var i = headerIdx + 1; i < rows.length; i++) {
    final r = rows[i];
    if (r.isEmpty || r.every((c) => c.trim().isEmpty)) {
      continue;
    }
    total++;
    final date = _cell(r, colIdx['date']);
    final amountText = _cell(r, colIdx['amount']);
    final flowText = _cell(r, colIdx['flow']);
    final typeText = _cell(r, colIdx['type']);
    final merchant = _cell(r, colIdx['merchant']);
    final remark = _cell(r, colIdx['remark']);

    final flow = _flowFromCell(flowText, typeText);
    if (flow == null) {
      skipped++; // 不计收支（如退款、已退款等行）
      continue;
    }
    final d = parseCsvDate(date);
    if (d == null) {
      failed++;
      errors.add('第 ${i + 1} 行：日期无法解析（$date）');
      continue;
    }
    final cents = parseYuanToCents(amountText);
    if (cents == null || cents <= 0) {
      failed++;
      errors.add('第 ${i + 1} 行：金额无法解析（$amountText）');
      continue;
    }

    // 分类映射：先看"交易分类/交易类型/商品"是否命中关键词，再看交易对方
    final probe = '$typeText ${_cell(r, colIdx['product'])} $merchant';
    final cat = _mapCategory(probe, flow, outByName, inByName);

    final bill = BillsCompanion.insert(
      code: 'import_${DateTime.now().microsecondsSinceEpoch}_$total',
      bookId: bookId,
      categoryId: Value(cat?.id),
      moneyCents: cents,
      moneyFlow: Value(flow),
      billDate: d.toIso8601String(),
      remark: Value(remark.isEmpty ? null : remark),
      source: const Value('import'),
      isIncludeBill: const Value(true),
      isIncludeBudget: const Value(true),
      createdAt: Value(DateTime.now().toIso8601String()),
      updatedAt: Value(DateTime.now().toIso8601String()),
    );

    final key = _dupKeyFor(cents, flow, d);
    if (seen.contains(key)) {
      skipped++;
      continue;
    }
    seen.add(key);
    await db.into(db.bills).insert(bill);
    imported++;
  }

  return CsvImportResult(
    total: total,
    imported: imported,
    skipped: skipped,
    failed: failed,
    errors: errors.take(10).toList(),
  );
}

/// 找表头行：包含"交易时间"（支付宝/微信表头）或"时间"+金额关键词
int _findHeaderRow(List<List<String>> rows) {
  for (var i = 0; i < rows.length && i < 10; i++) {
    final joined = rows[i].join(',');
    if (joined.contains('交易时间') || (joined.contains('时间') && joined.contains('金额'))) {
      return i;
    }
  }
  return -1;
}

/// 列名 → 语义索引
Map<String, int> _mapColumns(List<String> header) {
  final idx = <String, int>{};
  for (var i = 0; i < header.length; i++) {
    final h = header[i].trim();
    if (h.contains('交易时间') || h == '时间') idx['date'] = i;
    if (h.contains('金额')) idx['amount'] = i;
    if (h.contains('收/支') || h == '收支') idx['flow'] = i;
    if (h.contains('交易分类') || h.contains('交易类型') || h.contains('类型')) idx['type'] = i;
    if (h.contains('商品')) idx['product'] = i;
    if (h.contains('交易对方') || h.contains('对方')) idx['merchant'] = i;
    if (h.contains('备注') || h.contains('说明')) idx['remark'] = i;
  }
  return idx;
}

String _cell(List<String> row, int? i) => (i == null || i >= row.length) ? '' : row[i].trim();

/// 收支流向识别（忽略不计收支的行）
String? _flowFromCell(String flowCell, String typeCell) {
  final t = '$flowCell $typeCell';
  if (t.contains('支出')) {
    return flowOutflow;
  }
  if (t.contains('收入')) {
    return flowInflow;
  }
  if (t.contains('支') && !t.contains('收入')) {
    return flowOutflow;
  }
  if (t.contains('收') && !t.contains('支出')) {
    return flowInflow;
  }
  return null;
}

/// 日期解析：yyyy-MM-dd / yyyy/MM/dd / yyyy年M月d日（含时间部分忽略）
DateTime? parseCsvDate(String s) {
  final m = RegExp(r'(\d{4})[-/年](\d{1,2})[-/月](\d{1,2})').firstMatch(s.trim());
  if (m == null) return null;
  final y = int.tryParse(m.group(1)!);
  final mo = int.tryParse(m.group(2)!);
  final d = int.tryParse(m.group(3)!);
  if (y == null || mo == null || d == null || mo < 1 || mo > 12 || d < 1 || d > 31) {
    return null;
  }
  return DateTime(y, mo, d);
}

/// 元（可含 ¥/负号/千分位）→ 分；无效返回 null
int? parseYuanToCents(String s) {
  var t = s.trim().replaceAll(RegExp(r'[¥￥,，\s]'), '');
  if (t.isEmpty) return null;
  var neg = false;
  if (t.startsWith('-')) {
    neg = true;
    t = t.substring(1);
  }
  final v = double.tryParse(t);
  if (v == null || v < 0) return null;
  final cents = (v * 100).round();
  return neg ? -cents : cents;
}

/// 分类关键词映射（一级分类名 → 关键词）
const Map<String, List<String>> _categoryKeywords = {
  '餐饮': ['餐', '饭', '外卖', '美团', '饿了么', '麦当劳', '肯德基', '星巴克', '瑞幸', '咖啡', '茶', '食堂', '小吃', '火锅', '烧烤', '奶茶', '饮料', '聚餐'],
  '交通': ['地铁', '公交', '打车', '滴滴', '出租', '加油', '停车', '机票', '火车', '高铁', '单车', '出行', '交通', '过路'],
  '购物': ['超市', '便利店', '淘宝', '京东', '拼多多', '天猫', '商场', '百货', '购物', '商店', '电商'],
  '居住': ['房租', '水电', '燃气', '物业', '宽带', '居住'],
  '娱乐': ['游戏', '视频', '电影', '会员', '娱乐', 'KTV', '唱', '演出'],
  '医疗': ['医院', '药', '诊所', '医疗', '挂号', '体检'],
  '教育': ['课程', '学费', '书', '教育', '培训', '考试', '学习'],
  '人情': ['红包', '礼', '人情', '转账给', '随礼'],
  '通讯': ['话费', '流量', '通讯', '手机', '宽带'],
  '旅游': ['酒店', '景点', '旅游', '旅行', '门票'],
};

/// 按关键词映射到一级分类；未命中返回 null（调用方落"其他"）
Category? _mapCategory(
  String probe,
  String flow,
  Map<String, Category> outByName,
  Map<String, Category> inByName,
) {
  final map = flow == flowOutflow ? outByName : inByName;
  // 收入：未命中统一"其他收入"
  if (flow != flowOutflow) {
    return map['其他收入'];
  }
  for (final entry in _categoryKeywords.entries) {
    if (entry.value.any((k) => probe.contains(k))) {
      return map[entry.key];
    }
  }
  return map['其他支出'];
}

/// 重复键：日期 + 金额 + 流向
String _dupKey(Bill b) => _dupKeyFor(b.moneyCents, b.moneyFlow, DateTime.tryParse(b.billDate));
String _dupKeyFor(int cents, String flow, DateTime? d) {
  if (d == null) return '${cents}_$flow';
  return '${d.year}${d.month}${d.day}_${cents}_$flow';
}

// ============ CSV 解析 ============

/// 简易 CSV 解析：支持双引号包裹字段（含引号内逗号/换行）
List<List<String>> parseCsv(String content) {
  final rows = <List<String>>[];
  var row = <String>[];
  final sb = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < content.length; i++) {
    final c = content[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < content.length && content[i + 1] == '"') {
          sb.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        sb.write(c);
      }
    } else {
      if (c == '"') {
        inQuotes = true;
      } else if (c == ',') {
        row.add(sb.toString());
        sb.clear();
      } else if (c == '\n' || c == '\r') {
        if (c == '\r' && i + 1 < content.length && content[i + 1] == '\n') {
          i++;
        }
        row.add(sb.toString());
        sb.clear();
        if (row.isNotEmpty || row.isNotEmpty) {
          rows.add(row);
          row = <String>[];
        }
      } else {
        sb.write(c);
      }
    }
  }
  if (sb.isNotEmpty || row.isNotEmpty) {
    row.add(sb.toString());
    rows.add(row);
  }
  return rows;
}

String _flowName(String flow) => switch (flow) {
      flowOutflow => '支出',
      flowInflow => '收入',
      flowTransfer => '转账',
      flowBorrow => '借出',
      flowRepay => '收回',
      flowRefund => '退款',
      flowReimbursement => '报销',
      _ => '支出',
    };
