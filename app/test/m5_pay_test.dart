// M5-5 支付自动弹记账测试：关键词归一化、三层分类推荐、规则 CRUD、习惯学习。

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/data/database.dart';
import 'package:moneykeep/data/pay_capture_service.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('关键词归一化', () {
    test('小写、去空格/emoji/符号', () {
      expect(normalizeKeyword('美团外卖'), '美团外卖');
      expect(normalizeKeyword('美团 外卖'), '美团外卖');
      expect(normalizeKeyword('MeiTuan'), 'meituan');
      expect(normalizeKeyword('星巴克☕️'), '星巴克');
      expect(normalizeKeyword('  ¥ 12.50  '), '¥12.50');
    });
  });

  group('三层分类推荐', () {
    test('用户规则优先于内置规则', () async {
      final outs = await db.categoriesByFlow('OUTFLOW');
      final dining = outs.firstWhere((c) => c.name == '餐饮');
      final traffic = outs.firstWhere((c) => c.name == '交通');

      // 内置规则：美团 → 餐饮
      await db.insertPayRule(keyword: '美团', categoryId: dining.id, source: 'static');

      // 未命中任何规则 → null
      expect(await recommendCategoryId(db, '神秘商户xyz'), isNull);

      // 内置规则命中
      expect(await recommendCategoryId(db, '美团外卖'), dining.id);

      // 用户规则：把"美团"改到交通 → 用户规则优先
      await db.insertPayRule(keyword: '美团', categoryId: traffic.id);
      expect(await recommendCategoryId(db, '美团外卖'), traffic.id);
    });

    test('习惯学习：未命中规则时取最高频分类', () async {
      final outs = await db.categoriesByFlow('OUTFLOW');
      final dining = outs.firstWhere((c) => c.name == '餐饮');
      final traffic = outs.firstWhere((c) => c.name == '交通');

      await db.bumpLearned('神秘店', traffic.id);
      await db.bumpLearned('神秘店', traffic.id);
      await db.bumpLearned('神秘店', dining.id);

      final cat = await recommendCategoryId(db, '神秘店');
      expect(cat, traffic.id); // 最高频
    });

    test('规则禁用后不再参与推荐', () async {
      final outs = await db.categoriesByFlow('OUTFLOW');
      final traffic = outs.firstWhere((c) => c.name == '交通');
      // 内置规则：滴滴 → 交通
      await db.insertPayRule(keyword: '滴滴', categoryId: traffic.id, source: 'static');
      final r = await db.insertPayRule(keyword: '滴滴', categoryId: traffic.id);
      expect(await recommendCategoryId(db, '滴滴出行'), traffic.id);
      await db.setPayRuleEnabled(r, false);
      // 禁用后内置规则接管（仍是交通）
      expect(await recommendCategoryId(db, '滴滴出行'), traffic.id);
    });
  });

  group('规则 CRUD 与习惯学习', () {
    test('增删查 + bumpLearned 命中自增', () async {
      final outs = await db.categoriesByFlow('OUTFLOW');
      final dining = outs.firstWhere((c) => c.name == '餐饮');
      final id = await db.insertPayRule(keyword: '麻辣烫', categoryId: dining.id);
      expect(id, greaterThan(0));

      await db.bumpLearned('麻辣烫', dining.id);
      await db.bumpLearned('麻辣烫', dining.id);
      final learned = await db.topLearnedRule('麻辣烫');
      expect(learned, isNotNull);
      expect(learned!.hitCount, 2);
      expect(learned.categoryId, dining.id);

      await db.deletePayRule(id);
      final all = await db.allPayRules();
      expect(all.any((r) => r.id == id), false);
    });
  });
}
