// M5 批量操作 + 标签测试：标签 CRUD、打标签解析、批量改分类、批量删除（资产回滚）。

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

  group('M5 标签', () {
    test('标签 CRUD：新建 / 列表 / 删除', () async {
      final t1 = await db.insertTag('AA 聚餐', color: '#E53935');
      final t2 = await db.insertTag('出差报销');
      var tags = await db.allTags();
      expect(tags.length, 2);
      expect(tags.map((t) => t.name), containsAll(['AA 聚餐', '出差报销']));
      expect(tags.firstWhere((t) => t.id == t1).color, '#E53935');

      await db.deleteTag(t1);
      tags = await db.allTags();
      expect(tags.length, 1);
      expect(tags.first.id, t2);
    });

    test('打标签：tag_ids 存 JSON，billTagIds 正确解析；清除为空', () async {
      final t1 = await db.insertTag('AA 聚餐');
      final t2 = await db.insertTag('报销');
      final book = await db.defaultBook();
      final id = await dao.insertBill(BillInput(
        bookId: book!.id,
        moneyCents: 8888,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 3),
      ));
      await db.setBillTags(id, [t1, t2]);
      var bill = (await dao.billById(id))!;
      expect(db.billTagIds(bill).toSet(), {t1, t2});

      await db.setBillTags(id, []);
      bill = (await dao.billById(id))!;
      expect(db.billTagIds(bill), isEmpty);
    });
  });

  group('M5 批量操作', () {
    test('批量改分类：仅更新 categoryId，资产不受影响', () async {
      final book = await db.defaultBook();
      // 创建支出/收入分类
      final catOut = await db.insertCategory(name: '餐饮', moneyFlow: flowOutflow);
      final catIn = await db.insertCategory(name: '工资', moneyFlow: flowInflow);
      final a1 = await dao.insertBill(BillInput(
        bookId: book!.id,
        moneyCents: 1000,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 1),
      ));
      final a2 = await dao.insertBill(BillInput(
        bookId: book.id,
        moneyCents: 2000,
        moneyFlow: flowInflow,
        billDate: DateTime(2026, 10, 2),
      ));
      final b1 = (await dao.billById(a1))!;
      final b2 = (await dao.billById(a2))!;
      expect(b1.categoryId, isNull);
      expect(b2.categoryId, isNull);

      await db.updateBillCategory(a1, catOut);
      await db.updateBillCategory(a2, catIn);
      expect((await dao.billById(a1))!.categoryId, catOut);
      expect((await dao.billById(a2))!.categoryId, catIn);
      // 资产余额未变（分类改动不影响资产）
      final assets = await db.allAssets();
      expect(assets.every((a) => a.balanceCents == 0), true);
    });

    test('批量删除：逐笔软删 + 资产回滚', () async {
      final book = await db.defaultBook();
      await db.ensureDefaultAssets(); // 测试库无种子资产，先补
      final assets = await db.allAssets();
      final cash = assets.firstWhere((a) => a.name == '现金');
      final id1 = await dao.insertBill(BillInput(
        bookId: book!.id,
        moneyCents: 3000,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 1),
        assetId: cash.id,
      ));
      final id2 = await dao.insertBill(BillInput(
        bookId: book.id,
        moneyCents: 5000,
        moneyFlow: flowOutflow,
        billDate: DateTime(2026, 10, 2),
        assetId: cash.id,
      ));
      // 支出后现金减少
      var after = (await db.allAssets()).firstWhere((a) => a.id == cash.id);
      expect(after.balanceCents, -8000);

      await dao.softDeleteBill(id1);
      await dao.softDeleteBill(id2);
      final bills = await dao.billsForBook(book.id);
      expect(bills, isEmpty);
      // 资产回滚到 0
      after = (await db.allAssets()).firstWhere((a) => a.id == cash.id);
      expect(after.balanceCents, 0);
    });
  });
}
