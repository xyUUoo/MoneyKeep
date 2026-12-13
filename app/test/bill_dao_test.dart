// BillDao 单元测试：记账保存 / 转账联动 / 统计口径 / 删除与更新回滚
//
// 验收对齐《设计大纲》M2：记账核心“钱”必测。

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/data/bill_dao.dart';
import 'package:moneykeep/data/database.dart';
import 'package:moneykeep/data/statistics.dart';

void main() {
  late AppDatabase db;
  late BillDao dao;
  late int bookId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = BillDao(db);
    bookId = (await db.defaultBook())!.id;
    await db.ensureDefaultAssets();
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> assetIdByName(String name) async {
    final assets = await db.allAssets();
    return assets.firstWhere((a) => a.name == name).id;
  }

  Future<int> balanceOf(int id) async {
    final row = await (db.select(db.assets)..where((a) => a.id.equals(id))).getSingle();
    return row.balanceCents;
  }

  BillInput input({
    required int cents,
    String flow = flowOutflow,
    int? categoryId,
    int? assetId,
    int? transferAssetId,
  }) =>
      BillInput(
        bookId: bookId,
        categoryId: categoryId ?? 1,
        moneyCents: cents,
        moneyFlow: flow,
        billDate: DateTime(2026, 10, 11, 12, 0),
        assetId: assetId,
        transferAssetId: transferAssetId,
      );

  group('记账保存', () {
    test('支出：记入统计 + 资产扣减', () async {
      final cash = await assetIdByName('现金');
      final cash0 = await balanceOf(cash);
      await dao.insertBill(input(cents: 5000, flow: flowOutflow, assetId: cash));

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 5000);
      expect(stats.incomeCents, 0);
      expect(stats.balanceCents, -5000);
      expect(await balanceOf(cash), cash0 - 5000);
    });

    test('收入：记入收入 + 资产增加', () async {
      final cash = await assetIdByName('现金');
      final cash0 = await balanceOf(cash);
      await dao.insertBill(input(cents: 888800, flow: flowInflow, assetId: cash));

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.incomeCents, 888800);
      expect(stats.expenseCents, 0);
      expect(await balanceOf(cash), cash0 + 888800);
    });

    test('不选账户：统计照常，资产不动', () async {
      await dao.insertBill(input(cents: 100, flow: flowOutflow));
      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 100);
    });
  });

  group('转账联动', () {
    test('转账：A 减 B 加，不计收支', () async {
      final cash = await assetIdByName('现金');
      final card = await assetIdByName('银行卡');
      final cash0 = await balanceOf(cash);
      final card0 = await balanceOf(card);

      await dao.insertBill(input(
        cents: 10000,
        flow: flowTransfer,
        assetId: cash,
        transferAssetId: card,
      ));

      expect(await balanceOf(cash), cash0 - 10000);
      expect(await balanceOf(card), card0 + 10000);

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 0);
      expect(stats.incomeCents, 0);
    });
  });

  group('统计口径（§2.3）', () {
    test('退款/报销冲减当月支出，不新增收入', () async {
      await dao.insertBill(input(cents: 5000, flow: flowOutflow));
      await dao.insertBill(input(cents: 1200, flow: flowRefund));
      await dao.insertBill(input(cents: 800, flow: flowReimbursement));

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 5000 - 1200 - 800);
      expect(stats.incomeCents, 0);
    });

    test('借出/收回不计收支，但资产联动', () async {
      final cash = await assetIdByName('现金');
      final cash0 = await balanceOf(cash);
      await dao.insertBill(input(cents: 20000, flow: flowBorrow, assetId: cash));
      await dao.insertBill(input(cents: 20000, flow: flowRepay, assetId: cash));

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 0);
      expect(stats.incomeCents, 0);
      expect(await balanceOf(cash), cash0);
    });

    test('is_include_bill=false 不计入统计', () async {
      await dao.insertBill(BillInput(
        bookId: bookId,
        categoryId: 1,
        moneyCents: 9999,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 11),
        isIncludeBill: false,
      ));
      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 0);
    });

    test('只统计当月：跨月账单不进入本月', () async {
      // 上月一笔
      await dao.insertBill(BillInput(
        bookId: bookId,
        categoryId: 1,
        moneyCents: 100,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 9, 30),
      ));
      // 本月一笔
      await dao.insertBill(input(cents: 100, flow: flowOutflow));
      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 100); // 只含 10 月那笔
    });
  });

  group('删除与更新回滚', () {
    test('删除支出：资产余额回滚，统计消失', () async {
      final cash = await assetIdByName('现金');
      final cash0 = await balanceOf(cash);
      final id = await dao.insertBill(input(cents: 3000, flow: flowOutflow, assetId: cash));
      expect(await balanceOf(cash), cash0 - 3000);

      await dao.softDeleteBill(id);
      expect(await balanceOf(cash), cash0);
      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 0);
    });

    test('更新金额：先回滚旧值再应用新值', () async {
      final cash = await assetIdByName('现金');
      final cash0 = await balanceOf(cash);
      final id = await dao.insertBill(input(cents: 3000, flow: flowOutflow, assetId: cash));
      expect(await balanceOf(cash), cash0 - 3000);

      await dao.updateBill(id, input(cents: 5000, flow: flowOutflow, assetId: cash));
      expect(await balanceOf(cash), cash0 - 5000);

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 5000);
    });

    test('转账改为支出：A/B 余额联动重算', () async {
      final cash = await assetIdByName('现金');
      final card = await assetIdByName('银行卡');
      final cash0 = await balanceOf(cash);
      final card0 = await balanceOf(card);

      final id = await dao.insertBill(input(
        cents: 10000,
        flow: flowTransfer,
        assetId: cash,
        transferAssetId: card,
      ));
      expect(await balanceOf(cash), cash0 - 10000);
      expect(await balanceOf(card), card0 + 10000);

      // 改成从现金支出
      await dao.updateBill(id, input(cents: 10000, flow: flowOutflow, assetId: cash));
      expect(await balanceOf(cash), cash0 - 10000);
      expect(await balanceOf(card), card0);

      final stats = await dao.monthlyStats(bookId, DateTime(2026, 10));
      expect(stats.expenseCents, 10000);
    });
  });
}
