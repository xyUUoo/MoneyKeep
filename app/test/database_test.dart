// 数据库种子数据测试：验证建表 + 默认账本 + 默认分类写入。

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

  test('默认账本写入', () async {
    final books = await db.select(db.accountBooks).get();
    expect(books.length, 1);
    expect(books.first.name, '默认账本');
    expect(books.first.isDefault, true);
  });

  test('默认分类种子：50 条（44 支出 + 6 收入）', () async {
    final cats = await db.select(db.categories).get();
    expect(cats.length, 50);

    final out = cats.where((c) => c.moneyFlow == 'OUTFLOW');
    final inn = cats.where((c) => c.moneyFlow == 'INFLOW');
    expect(out.length, 44);
    expect(inn.length, 6);

    // 顶级支出分组都在
    final rootNames = out.where((c) => c.parentId == null).map((c) => c.name).toSet();
    expect(rootNames, containsAll(['餐饮', '交通', '购物', '居住', '娱乐', '医疗', '教育', '人情', '通讯', '旅游', '其他支出']));
  });

  test('分类树：餐饮下 6 个子分类', () async {
    final groups = await db.select(db.categories).get();
    final dinner = groups.firstWhere((c) => c.name == '餐饮' && c.parentId == null);
    final children = groups.where((c) => c.parentId == dinner.id).toList();
    expect(children.length, 6);
    expect(children.map((c) => c.name), containsAll(['早餐', '午餐', '晚餐', '外卖', '饮料', '聚餐']));
  });
}
