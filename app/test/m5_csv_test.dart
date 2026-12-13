// M5-4 CSV 测试：解析器、日期/金额解析、导出格式、支付宝/微信导入、重复跳过。

import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:fast_gbk/fast_gbk.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/data/bill_dao.dart';
import 'package:moneykeep/data/csv_io.dart';
import 'package:moneykeep/data/database.dart';

void main() {
  late AppDatabase db;
  late BillDao dao;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = BillDao(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('CSV 解析工具', () {
    test('parseCsv：处理引号内逗号与换行', () {
      const csv = 'a,"b,c",d\n"x""y",z,1';
      final rows = parseCsv(csv);
      expect(rows.length, 2);
      expect(rows[0], ['a', 'b,c', 'd']);
      expect(rows[1], ['x"y', 'z', '1']);
    });

    test('parseYuanToCents：¥/千分位/负数', () {
      expect(parseYuanToCents('12.34'), 1234);
      expect(parseYuanToCents('¥1,234.50'), 123450);
      expect(parseYuanToCents('-50.00'), -5000);
      expect(parseYuanToCents(''), isNull);
      expect(parseYuanToCents('abc'), isNull);
    });

    test('parseCsvDate：多种格式', () {
      expect(parseCsvDate('2026-09-30 12:00:00'), DateTime(2026, 9, 30));
      expect(parseCsvDate('2026/09/30'), DateTime(2026, 9, 30));
      expect(parseCsvDate('2026年9月30日'), DateTime(2026, 9, 30));
      expect(parseCsvDate('abc'), isNull);
    });

    test('decodeCsvText：UTF-8 与 GBK 回退', () {
      final utf8Bytes = utf8.encode('交易时间,金额');
      expect(decodeCsvText(utf8Bytes), '交易时间,金额');
      // GBK 编码中文（支付宝导出格式）
      final gbkBytes = gbk.encode('交易时间,金额');
      expect(decodeCsvText(gbkBytes), '交易时间,金额');
    });
  });

  group('CSV 导出', () {
    test('buildBillsCsv：字段完整、转义正确、UTF-8 BOM', () async {
      final book = await db.defaultBook();
      await db.insertCategory(name: '餐饮', moneyFlow: 'OUTFLOW');
      final cats = await db.categoriesByFlow('OUTFLOW');
      final dining = cats.firstWhere((c) => c.name == '餐饮');

      final bill = BillsCompanion.insert(
        code: 't1',
        bookId: book!.id,
        categoryId: Value(dining.id),
        moneyCents: 123456,
        moneyFlow: const Value('OUTFLOW'),
        billDate: '2026-10-01T09:00:00.000',
        remark: const Value('午餐，含"饮料"'),
        source: const Value('manual'),
      );
      final id = await db.into(db.bills).insert(bill);
      expect(id, greaterThan(0));
      final bills = await dao.billsForBook(book.id);
      final catMap = {for (final c in cats) c.id: c};

      final csv = buildBillsCsv(bills, catMap, {});
      expect(csv.startsWith('\uFEFF'), true);
      final firstLine = csv.split('\n').first;
      expect(firstLine.substring(1), '日期,类型,分类,金额(元),账户,备注,标签');
      expect(csv.contains('1234.56'), true);
      expect(csv.contains('午餐'), true);
      expect(csv.contains('""'), true);
    });
  });

  group('CSV 导入', () {
    test('导入支付宝格式：识别表头、分类映射、入库', () async {
      final book = await db.defaultBook();
      const alipayCsv = '''
交易时间,交易分类,交易对方,商品说明,收/支,金额(元),支付方式,交易单号,商户单号,备注
2026-09-30 12:00:00,餐饮美食,美团,午餐,支出,25.50,余额宝,123,456,午餐外卖
2026-09-29 09:00:00,收入,公司,工资,收入,8000.00,银行卡,789,012,
''';
      final r = await importBillsCsv(db, book!.id, alipayCsv);
      expect(r.total, 2);
      expect(r.imported, 2);
      expect(r.failed, 0);

      final bills = await dao.billsForBook(book.id);
      expect(bills.length, 2);
      final out = bills.firstWhere((b) => b.moneyFlow == 'OUTFLOW');
      expect(out.moneyCents, 2550);
      expect(out.remark, '午餐外卖');
      expect(out.source, 'import');
      expect(out.billDate, startsWith('2026-09-30'));
      // 分类映射：午餐 → 餐饮
      final cats = await db.categoriesByFlow('OUTFLOW');
      expect(cats.firstWhere((c) => c.id == out.categoryId).name, '餐饮');
    });

    test('导入微信格式：收/支单字、重复跳过', () async {
      final book = await db.defaultBook();
      const wechatCsv = '''
交易时间,交易类型,交易对方,商品,收/支,金额(元),支付方式,当前状态,交易单号,商户单号,备注
2026-09-28 08:00:00,商户消费,京东,数码,支,199.00,零钱,支付成功,1,1,
2026-09-28 08:00:00,商户消费,京东,数码,支,199.00,零钱,支付成功,1,1,
2026-09-27 07:00:00,转账,朋友,转账,收,50.00,零钱,已收钱,2,2,红包
''';
      final r = await importBillsCsv(db, book!.id, wechatCsv);
      expect(r.total, 3);
      expect(r.imported, 2); // 重复行跳过 1
      expect(r.skipped, 1);
      final bills = await dao.billsForBook(book.id);
      expect(bills.length, 2);
      expect(bills.where((b) => b.moneyCents == 19900).length, 1);
      expect(bills.where((b) => b.moneyFlow == 'INFLOW').single.moneyCents, 5000);
    });

    test('无表头或缺少必要列时报错', () async {
      final book = await db.defaultBook();
      final r1 = await importBillsCsv(db, book!.id, '随便,几列,数据\n1,2,3');
      expect(r1.failed, 1);
      expect(r1.errors.isNotEmpty, true);

      const badHeader = '名字,电话\n张三,10086';
      final r2 = await importBillsCsv(db, book.id, badHeader);
      expect(r2.failed, 1);
    });
  });
}
