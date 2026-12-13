// M3 测试：多账本 CRUD、资产 CRUD+余额调整、预算设置、报表聚合口径。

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

  group('M3 多账本', () {
    test('新建账本：首个默认、后续非默认、sort 递增', () async {
      final b1 = await db.insertBook('家庭账本');
      final b2 = await db.insertBook('旅行账本');
      final books = await db.allBooks();
      expect(books.length, 3); // 种子默认账本 + 2
      expect(books.first.isDefault, true); // 种子默认仍是默认
      final nb = books.firstWhere((b) => b.id == b2);
      expect(nb.isDefault, false);
      expect(nb.sort, greaterThan(books.firstWhere((b) => b.id == b1).sort));
    });

    test('切换默认账本后 defaultBook 跟随', () async {
      final nb = await db.insertBook('新默认');
      await db.setDefaultBook(nb);
      final cur = await db.defaultBook();
      expect(cur!.id, nb);
      // 旧的默认不再是默认
      final books = await db.allBooks();
      expect(books.where((b) => b.isDefault).length, 1);
    });

    test('软删除：唯一/默认不可删，可删普通账本并连带软删账单', () async {
      final b = await db.insertBook('待删账本');
      // 账单挂到待删账本
      await dao.insertBill(BillInput(
        bookId: b,
        categoryId: null,
        moneyCents: 1000,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 1),
      ));
      final ok = await db.softDeleteBook(b);
      expect(ok, true);
      final books = await db.allBooks();
      expect(books.any((x) => x.id == b), false);
      // 该账本账单已软删
      final bills = await dao.billsForBook(b);
      expect(bills, isEmpty);

      // 默认账本不可删
      final def = await db.defaultBook();
      final okDef = await db.softDeleteBook(def!.id);
      expect(okDef, false);
    });
  });

  group('M3 资产', () {
    test('新增/编辑/余额调整/软删', () async {
      final id = await db.insertAsset(name: '钱包', balanceCents: 5000);
      await db.updateAssetInfo(id: id, name: '现金钱包', isLiability: false);
      await db.adjustBalance(id, 8800);
      final list = await db.allAssets();
      final a = list.firstWhere((x) => x.id == id);
      expect(a.name, '现金钱包');
      expect(a.balanceCents, 8800);

      await db.softDeleteAsset(id);
      final list2 = await db.allAssets();
      expect(list2.any((x) => x.id == id), false);
    });

    test('记账支出自动扣减资产余额', () async {
      final id = await db.insertAsset(name: '卡', balanceCents: 10000);
      await dao.insertBill(BillInput(
        bookId: 1,
        moneyCents: 3000,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 1),
        assetId: id,
      ));
      final list = await db.allAssets();
      expect(list.firstWhere((x) => x.id == id).balanceCents, 7000);
    });
  });

  group('M3 预算', () {
    test('设置/更新/查询/删除', () async {
      await db.setBudget(budgetTime: '2026-10', amountCents: 200000, bookId: 1);
      await db.setBudget(budgetTime: '2026-10', amountCents: 30000, categoryId: 5, bookId: 1);
      final all = await db.budgetsForMonth('2026-10', bookId: 1);
      expect(all.length, 2);
      final total = await db.budgetFor('2026-10', bookId: 1);
      expect(total!.amountCents, 200000);
      // 更新走 upsert
      await db.setBudget(budgetTime: '2026-10', amountCents: 150000, bookId: 1);
      final total2 = await db.budgetFor('2026-10', bookId: 1);
      expect(total2!.amountCents, 150000);
      expect(await db.budgetsForMonth('2026-10', bookId: 1), hasLength(2));

      await db.deleteBudget(total2.id);
      final total3 = await db.budgetFor('2026-10', bookId: 1);
      expect(total3, isNull);
    });

    test('预算扣除口径：仅 OUTFLOW 计入，退款/报销冲减', () async {
      await db.setBudget(budgetTime: '2026-10', amountCents: 100000, bookId: 1);
      // 餐饮(5)支出 80 元、退款 20 元（同分类冲减）
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 8000,
        moneyFlow: flowOutflow, billDate: DateTime(2026, 10, 5),
      ));
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 2000,
        moneyFlow: flowRefund, billDate: DateTime(2026, 10, 6),
      ));
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 5000,
        moneyFlow: flowTransfer, billDate: DateTime(2026, 10, 7),
      )); // 转账不计入预算
      final spent = await dao.monthlyCategorySpent(1, DateTime(2026, 10, 1));
      expect(spent[5], 6000); // 8000 - 2000
    });
  });

  group('M3 报表聚合', () {
    test('月度序列与每日支出', () async {
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 3000,
        moneyFlow: flowOutflow, billDate: DateTime(2026, 10, 1, 10),
      ));
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 2000,
        moneyFlow: flowOutflow, billDate: DateTime(2026, 10, 2, 9),
      ));
      final daily = await dao.dailySpent(1, DateTime(2026, 10, 1));
      expect(daily[1], 3000);
      expect(daily[2], 2000);
      expect(daily.length, 2);
    });

    test('分类聚合：OUTFLOW 计入、退款冲减、取前 N 排序', () async {
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 9000,
        moneyFlow: flowOutflow, billDate: DateTime(2026, 10, 1),
      ));
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 6, moneyCents: 4000,
        moneyFlow: flowOutflow, billDate: DateTime(2026, 10, 2),
      ));
      await dao.insertBill(BillInput(
        bookId: 1, categoryId: 5, moneyCents: 1000,
        moneyFlow: flowReimbursement, billDate: DateTime(2026, 10, 3),
      ));
      final list = await dao.categorySpent(1, DateTime(2026, 10, 1));
      expect(list.length, 2);
      expect(list.first.cents, 8000); // 餐饮 9000-1000 排第一
      expect(list.first.name, isNotEmpty);
    });
  });
}
