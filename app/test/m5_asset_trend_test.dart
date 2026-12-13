// M5-3 资产趋势测试：月末总资产回推算法（含跨月流水、转账不影响总额）。

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/data/bill_dao.dart';
import 'package:moneykeep/data/database.dart';
import 'package:moneykeep/data/statistics.dart';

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

  group('M5-3 资产趋势', () {
    test('趋势末点 = 当前总资产；早期月份按流水回推', () async {
      final book = await db.defaultBook();
      await db.ensureDefaultAssets();
      final cash = (await db.allAssets()).firstWhere((a) => a.name == '现金');

      final now = DateTime.now();
      // 2 个月前：支出 3000
      final m2 = DateTime(now.year, now.month - 2, 15);
      await dao.insertBill(BillInput(
        bookId: book!.id,
        moneyCents: 3000,
        moneyFlow: flowOutflow,
        billDate: m2,
        assetId: cash.id,
      ));
      // 上月：收入 5000
      final m1 = DateTime(now.year, now.month - 1, 10);
      await dao.insertBill(BillInput(
        bookId: book.id,
        moneyCents: 5000,
        moneyFlow: flowInflow,
        billDate: m1,
        assetId: cash.id,
      ));
      // 本月：支出 2000
      await dao.insertBill(BillInput(
        bookId: book.id,
        moneyCents: 2000,
        moneyFlow: flowOutflow,
        billDate: DateTime(now.year, now.month, 5),
        assetId: cash.id,
      ));

      final trend = await dao.assetTrend(book.id, 12);
      expect(trend.length, 12);
      // 末点 = 当前现金余额 = 0 - 3000 + 5000 - 2000 = 0
      expect(trend.last.totalCents, 0);
      // 上月（不含本月流水）：0 + 2000 = 2000
      final lastMonth = trend[trend.length - 2];
      expect(lastMonth.totalCents, 2000);
      // 2 个月前（不含本月+上月流水）：2000 - 5000 = -3000
      final twoMonthsAgo = trend[trend.length - 3];
      expect(twoMonthsAgo.totalCents, -3000);
      // 更早月份 = 当前余额 − 全部流水 = 0
      expect(trend.first.totalCents, 0);
    });

    test('转账不改变总资产趋势', () async {
      final book = await db.defaultBook();
      await db.ensureDefaultAssets();
      final assets = await db.allAssets();
      final cash = assets.firstWhere((a) => a.name == '现金');
      final card = assets.firstWhere((a) => a.name == '银行卡');

      final now = DateTime.now();
      await dao.insertBill(BillInput(
        bookId: book!.id,
        moneyCents: 10000,
        moneyFlow: flowTransfer,
        billDate: DateTime(now.year, now.month, 3),
        assetId: cash.id,
        transferAssetId: card.id,
      ));

      final trend = await dao.assetTrend(book.id, 12);
      // 转账后总资产 = 现金-100 + 银行卡+100 = 0；所有月份均为 0
      for (final p in trend) {
        expect(p.totalCents, 0);
      }
    });

    test('负债类资产不计入结余，不影响趋势', () async {
      final book = await db.defaultBook();
      await db.ensureDefaultAssets();
      // 建一个信用卡（负债，reckonIn=false）
      final credit = await db.insertAsset(
        name: '信用卡',
        assetType: 'credit_card',
        balanceCents: -20000,
        isLiability: true,
        reckonIn: false,
      );

      final now = DateTime.now();
      await dao.insertBill(BillInput(
        bookId: book!.id,
        moneyCents: 5000,
        moneyFlow: flowOutflow,
        billDate: DateTime(now.year, now.month, 3),
        assetId: credit,
      ));

      // 信用卡 -5000 负债、reckonIn=false：不计入结余趋势
      final trend = await dao.assetTrend(book.id, 12);
      expect(trend.last.totalCents, 0);
    });
  });
}
