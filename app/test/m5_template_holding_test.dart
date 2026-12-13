// M5-6 测试：账单模板（CRUD/周期到期/已生成标记）+ 投资持仓（CRUD/盈亏数据）。

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/data/database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('账单模板', () {
    test('CRUD：新建/更新/删除', () async {
      final id = await db.insertBillTemplate(
        name: '每月房租',
        flow: 'OUTFLOW',
        amountCents: 150000,
        frequency: 'monthly',
        dayOfMonth: 1,
        remark: '房租',
      );
      expect(id, greaterThan(0));

      var all = await db.allBillTemplates();
      expect(all.length, 1);
      expect(all.first.name, '每月房租');
      expect(all.first.frequency, 'monthly');

      await db.updateBillTemplate(
        id: id,
        name: '季度房租',
        flow: 'OUTFLOW',
        amountCents: 450000,
        frequency: 'yearly',
        dayOfMonth: 1,
      );
      all = await db.allBillTemplates();
      expect(all.first.name, '季度房租');
      expect(all.first.amountCents, 450000);

      await db.deleteBillTemplate(id);
      expect(await db.allBillTemplates(), isEmpty);
    });

    test('周期到期：dayOfMonth 判定 + 已生成不重复提醒', () async {
      // 每月 5 号到期
      await db.insertBillTemplate(
        name: '话费',
        flow: 'OUTFLOW',
        amountCents: 5000,
        frequency: 'monthly',
        dayOfMonth: 5,
      );
      // 每月 25 号到期（今天 10 号未到期）
      await db.insertBillTemplate(
        name: '信用卡',
        flow: 'OUTFLOW',
        amountCents: 300000,
        frequency: 'monthly',
        dayOfMonth: 25,
      );

      final now = DateTime(2026, 10, 10);
      var due = await db.dueTemplates(now: now);
      expect(due.length, 1);
      expect(due.first.name, '话费');

      // 已生成标记后不再提醒
      await db.markTemplateGenerated(due.first.id, date: now);
      due = await db.dueTemplates(now: now);
      expect(due, isEmpty);

      // 下个月又到期
      due = await db.dueTemplates(now: DateTime(2026, 11, 6));
      expect(due.length, 1);
      expect(due.first.name, '话费');
    });

    test('一次性模板不参与到期提醒', () async {
      await db.insertBillTemplate(
        name: '一次消费',
        flow: 'OUTFLOW',
        amountCents: 9900,
      );
      expect(await db.dueTemplates(now: DateTime(2026, 10, 1)), isEmpty);
    });
  });

  group('投资持仓', () {
    test('CRUD：新建/更新/删除', () async {
      final id = await db.insertHolding(
        name: '沪深300 ETF',
        code: '510300',
        quantity: 1000,
        avgCostCents: 420,
        currentPriceCents: 450,
      );
      expect(id, greaterThan(0));
      var all = await db.allHoldings();
      expect(all.length, 1);
      expect(all.first.name, '沪深300 ETF');
      expect(all.first.quantity, 1000);

      await db.updateHolding(
        id: id,
        name: '沪深300 ETF',
        quantity: 1200,
        avgCostCents: 420,
        currentPriceCents: 460,
      );
      all = await db.allHoldings();
      expect(all.first.quantity, 1200);
      expect(all.first.currentPriceCents, 460);

      await db.deleteHolding(id);
      expect(await db.allHoldings(), isEmpty);
    });

    test('盈亏数据可计算（成本/现价 → 盈亏）', () async {
      // 成本 4.2 元 × 1000 份 = 4200 元；现价 4.5 元 → 市值 4500 元，盈亏 +300 元
      final id = await db.insertHolding(
        name: '测试基金',
        quantity: 1000,
        avgCostCents: 420,
        currentPriceCents: 450,
      );
      final h = (await db.allHoldings()).first;
      expect(h.id, id);
      final marketCents = (h.currentPriceCents! * h.quantity).round();
      final pnl = marketCents - (h.avgCostCents * h.quantity).round();
      expect(marketCents, 450000);
      expect(pnl, 30000);
    });
  });
}
