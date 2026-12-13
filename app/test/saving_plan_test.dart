// M5 攒钱计划测试：创建/编辑/软删、存入聚合、达标自动 DONE、撤销回退。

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

  group('M5 攒钱计划', () {
    test('新建计划：默认 ACTIVE、deadline 落库', () async {
      final id = await db.insertSavingPlan(
        name: '日本旅行',
        targetCents: 500000, // ¥5000
        deadline: '2027-03-31T00:00:00.000',
      );
      final plans = await db.allSavingPlans();
      expect(plans.length, 1);
      expect(plans.first.id, id);
      expect(plans.first.name, '日本旅行');
      expect(plans.first.targetCents, 500000);
      expect(plans.first.status, 'ACTIVE');
      expect(plans.first.deadline, startsWith('2027-03-31'));
    });

    test('存入聚合：savedCents 累加、记录倒序返回', () async {
      final id = await db.insertSavingPlan(
        name: '攒手机',
        targetCents: 300000,
        deadline: '2026-12-31T00:00:00.000',
      );
      await db.addSavingDeposit(
        planId: id,
        cents: 100000,
        depositDate: '2026-10-01T09:00:00.000',
      );
      await db.addSavingDeposit(
        planId: id,
        cents: 50000,
        depositDate: '2026-10-02T09:00:00.000',
      );
      expect(await db.savedCentsOfPlan(id), 150000);
      final deps = await db.depositsOfPlan(id);
      expect(deps.length, 2);
      expect(deps.first.cents, 50000); // 日期倒序：10-02 在前
    });

    test('达标自动置 DONE；撤销未达标回退 ACTIVE', () async {
      final id = await db.insertSavingPlan(
        name: '应急金',
        targetCents: 200000,
        deadline: '2027-01-01T00:00:00.000',
      );
      await db.addSavingDeposit(
          planId: id, cents: 150000, depositDate: '2026-10-01T00:00:00.000');
      var plan = (await db.allSavingPlans()).single;
      expect(plan.status, 'ACTIVE'); // 未达标

      await db.addSavingDeposit(
          planId: id, cents: 50000, depositDate: '2026-10-02T00:00:00.000');
      plan = (await db.allSavingPlans()).single;
      expect(plan.status, 'DONE'); // 达到目标

      // 撤销 10-02 那笔（50000），应回退 ACTIVE
      final second = (await db.depositsOfPlan(id))
          .firstWhere((d) => d.cents == 50000);
      await db.deleteSavingDeposit(second.id);
      plan = (await db.allSavingPlans()).single;
      expect(plan.status, 'ACTIVE'); // 撤销后回退
      expect(await db.savedCentsOfPlan(id), 150000);
    });

    test('编辑计划：名称/目标/截止更新；目标下调后自动 DONE', () async {
      final id = await db.insertSavingPlan(
        name: '攒礼物',
        targetCents: 1000000,
        deadline: '2027-06-01T00:00:00.000',
      );
      await db.addSavingDeposit(
          planId: id, cents: 400000, depositDate: '2026-10-01T00:00:00.000');
      await db.updateSavingPlan(
        id: id,
        name: '攒生日礼物',
        targetCents: 300000, // 已存 40 万 > 新目标 30 万
        deadline: '2027-05-01T00:00:00.000',
      );
      final plan = (await db.allSavingPlans()).single;
      expect(plan.name, '攒生日礼物');
      expect(plan.deadline, startsWith('2027-05-01'));
      expect(plan.status, 'DONE');
    });

    test('软删除：计划不再出现在列表，数据保留', () async {
      final id = await db.insertSavingPlan(
        name: '要删的',
        targetCents: 100000,
        deadline: '2027-01-01T00:00:00.000',
      );
      await db.addSavingDeposit(
          planId: id, cents: 10000, depositDate: '2026-10-01T00:00:00.000');
      await db.deleteSavingPlan(id);
      expect(await db.allSavingPlans(), isEmpty);
      // 存入记录仍在（软删保数据）
      expect(await db.depositsOfPlan(id), isNotEmpty);
    });
  });
}
