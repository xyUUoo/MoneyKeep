import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'database.g.dart';

// ============ 表定义（对齐《设计大纲》§2.1） ============

/// 账本
class AccountBooks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()(); // 稳定标识（同步/导入导出用）
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get cover => text().nullable()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))(); // 软删除
}

/// 分类（树形，隶属账本；bookId 空 = 全局默认）
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get icon => text().nullable()();
  TextColumn get iconCode => text().nullable()();
  TextColumn get moneyFlow => text().withDefault(const Constant('OUTFLOW'))(); // INFLOW/OUTFLOW/TRANSFER
  IntColumn get parentId => integer().nullable()();
  IntColumn get sort => integer().withDefault(const Constant(0))();
  BoolColumn get keepAlive => boolean().withDefault(const Constant(false))();
}

/// 账单主表
class Bills extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  IntColumn get bookId => integer()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get moneyCents => integer()(); // 分单位整数，避免浮点误差
  TextColumn get moneyFlow => text().withDefault(const Constant('OUTFLOW'))(); // OUTFLOW/INFLOW/TRANSFER/BORROW/REPAY/REFUND/REIMBURSEMENT
  TextColumn get billDate => text()(); // ISO 本地时间
  TextColumn get remark => text().nullable()();
  IntColumn get assetId => integer().nullable()();
  IntColumn get transferAssetId => integer().nullable()();
  IntColumn get borrowAssetId => integer().nullable()();
  TextColumn get tagIds => text().nullable()(); // JSON 数组（P2）
  TextColumn get images => text().nullable()(); // JSON 数组（app 私有目录绝对路径）
  TextColumn get source => text().withDefault(const Constant('manual'))(); // manual/import/auto
  BoolColumn get isIncludeBill => boolean().withDefault(const Constant(true))();
  BoolColumn get isIncludeBudget => boolean().withDefault(const Constant(true))();
  IntColumn get reimbursementStatus => integer().withDefault(const Constant(0))(); // 报销单据：0=未报销/1=已报销
  BoolColumn get deleted => boolean().withDefault(const Constant(false))(); // 软删除
  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
}

/// 资产账户
class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get code => text().unique()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get assetType => text().withDefault(const Constant('cash'))(); // cash/debit_card/credit_card/bus_card/fund/stock
  IntColumn get balanceCents => integer().withDefault(const Constant(0))(); // 分
  IntColumn get creditCents => integer().withDefault(const Constant(0))(); // 信用卡额度（分）
  TextColumn get currency => text().withDefault(const Constant('RMB'))(); // 第一版仅 RMB
  TextColumn get icon => text().nullable()();
  BoolColumn get isLiability => boolean().withDefault(const Constant(false))(); // 负债类
  BoolColumn get reckonIn => boolean().withDefault(const Constant(true))(); // 计入结余
  IntColumn get sort => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();
}

/// 预算
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().nullable()();
  IntColumn get categoryId => integer().nullable()(); // null = 总预算
  IntColumn get amountCents => integer()(); // 分
  TextColumn get budgetTime => text()(); // '2026-10' 按月
}

/// 标签（P2）
class BillTags extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get name => text().withLength(min: 1)();
  TextColumn get color => text().nullable()();
}

/// 备份记录
class SyncSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get version => text().nullable()();
  TextColumn get createdAt => text().nullable()();
  TextColumn get filePath => text().nullable()();
  TextColumn get hash => text().nullable()();
  TextColumn get device => text().nullable()();
}

/// 攒钱计划（M5 P2）：目标金额 + 截止日期，存入记录见 [SavingDeposits]
class SavingPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get name => text().withLength(min: 1)(); // 目标名，如"日本旅行"
  IntColumn get targetCents => integer()(); // 目标金额（分）
  TextColumn get startDate => text()(); // 开始日期 ISO
  TextColumn get deadline => text()(); // 截止日期 ISO
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))(); // ACTIVE/DONE/DELETED
  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
}

/// 攒钱计划存入记录（每笔转入；不生成 bill，避免虚高收支统计）
class SavingDeposits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get planId => integer()();
  IntColumn get cents => integer()(); // 分
  TextColumn get depositDate => text()(); // ISO 本地日期
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text().nullable()();
}

/// 支付识别规则/习惯（M5-5 自动弹记账分类推荐用，大纲 §2.1 pay_rule）
class PayRules extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get keyword => text()(); // 归一化商户关键词（小写、去空格/emoji，不存商户原文）
  IntColumn get categoryId => integer()();
  TextColumn get source => text().withDefault(const Constant('static'))(); // static=内置 / user=用户 / learned=习惯
  IntColumn get hitCount => integer().withDefault(const Constant(0))(); // 命中次数（learned 取最高频）
  IntColumn get enabled => integer().withDefault(const Constant(1))(); // 用户可禁用
  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
}

/// 账单模板（M5-6：常用账单一键填 + 周期模板到期提醒）
class BillTemplates extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get name => text()(); // 模板名，如"每月房租"
  TextColumn get flow => text()(); // 支出/收入/转账…
  IntColumn get categoryId => integer().nullable()();
  IntColumn get assetId => integer().nullable()();
  IntColumn get amountCents => integer()();
  TextColumn get remark => text().nullable()();
  TextColumn get frequency => text().withDefault(const Constant('none'))(); // none=一次性 / monthly / yearly
  IntColumn get dayOfMonth => integer().nullable()(); // 每月/每年几号（1-31）
  IntColumn get active => integer().withDefault(const Constant(1))();
  TextColumn get lastGenerated => text().nullable()(); // 上次生成日期（防重复）
  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
}

/// 投资持仓（M5-6：手动维护，盈亏计算；金额不入账单）
class Holdings extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().nullable()();
  TextColumn get name => text()(); // 名称（如"沪深300 ETF"）
  TextColumn get code => text().nullable()(); // 代码（可选）
  TextColumn get kind => text().withDefault(const Constant('fund'))(); // fund/stock
  RealColumn get quantity => real()(); // 份额/股数
  IntColumn get avgCostCents => integer()(); // 平均成本（分/份）
  IntColumn get currentPriceCents => integer().nullable()(); // 当前价（分/份）
  TextColumn get note => text().nullable()();
  TextColumn get createdAt => text().nullable()();
  TextColumn get updatedAt => text().nullable()();
}

// ============ 数据库 ============

@DriftDatabase(
  tables: [
    AccountBooks,
    Categories,
    Bills,
    Assets,
    Budgets,
    BillTags,
    SyncSnapshots,
    SavingPlans,
    SavingDeposits,
    PayRules,
    BillTemplates,
    Holdings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// 测试用：注入内存/临时查询执行器
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultData();
          await _seedPayRules();
        },
        onUpgrade: (m, from, to) async {
          // v2：新增攒钱计划表（老库升级时创建）
          if (from < 2) {
            await m.createTable(savingPlans);
            await m.createTable(savingDeposits);
          }
          // v3：新增支付识别规则表（M5-5 自动弹记账）
          if (from < 3) {
            await m.createTable(payRules);
            await _seedPayRules();
          }
          // v4：新增账单模板表 + 投资持仓表（M5-6）
          if (from < 4) {
            await m.createTable(billTemplates);
            await m.createTable(holdings);
          }
        },
      );

  /// 默认账本 + 默认分类种子数据（参照《设计大纲》§2.4）
  Future<void> _seedDefaultData() async {    await into(accountBooks).insert(
      AccountBooksCompanion.insert(
        code: 'book_default',
        name: '默认账本',
        sort: const Value(0),
        isDefault: const Value(true),
      ),
    );

    int seq = 0;

    // 支出分类（根 + 子）
    const outGroups = [
      ('餐饮', ['早餐', '午餐', '晚餐', '外卖', '饮料', '聚餐']),
      ('交通', ['地铁公交', '打车', '加油', '停车费']),
      ('购物', ['超市生活', '美妆护肤', '衣物鞋帽', '数码电器']),
      ('居住', ['房租', '水电燃气', '物业', '家具家电']),
      ('娱乐', ['游戏', '视频会员', '电影演出']),
      ('医疗', ['看病拿药', '保健品']),
      ('教育', ['课程费', '书籍', '考试费']),
      ('人情', ['红包', '礼物']),
      ('通讯', ['话费', '流量']),
      ('旅游', ['机票', '酒店', '景点']),
      ('其他支出', []),
    ];
    for (final group in outGroups) {
      final rootId = await into(categories).insert(
        CategoriesCompanion.insert(
          code: 'cat_out_$seq',
          name: group.$1,
          moneyFlow: const Value('OUTFLOW'),
          sort: Value(seq++),
          keepAlive: const Value(true),
        ),
      );
      for (final child in group.$2) {
        await into(categories).insert(
          CategoriesCompanion.insert(
            code: 'cat_out_$seq',
            name: child,
            moneyFlow: const Value('OUTFLOW'),
            parentId: Value(rootId),
            sort: Value(seq++),
          ),
        );
      }
    }

    // 收入分类
    const inNames = ['工资', '奖金', '理财收益', '兼职加班', '红包收入', '其他收入'];
    for (final name in inNames) {
      await into(categories).insert(
        CategoriesCompanion.insert(
          code: 'cat_in_$seq',
          name: name,
          moneyFlow: const Value('INFLOW'),
          sort: Value(seq++),
          keepAlive: const Value(true),
        ),
      );
    }
  }

  // ============ 便捷查询（M2 记账闭环用） ============

  /// 默认账本（isDefault=1 且未删）
  Future<AccountBook?> defaultBook() async {
    final query = select(accountBooks)
      ..where((t) => t.isDefault.equals(true) & t.status.equals('ACTIVE'))
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// 某账本下指定流向的分类（根分类 + 子分类，按 sort 排序）
  Future<List<Category>> categoriesByFlow(String moneyFlow) async {
    final query = select(categories)
      ..where((t) => t.moneyFlow.equals(moneyFlow))
      ..orderBy([(t) => OrderingTerm.asc(t.sort)]);
    return query.get();
  }

  /// 新建分类（一级传 parentId=null，二级传一级 id）；icon 传图标名（可选）
  Future<int> insertCategory({
    required String name,
    required String moneyFlow,
    int? parentId,
    String? icon,
  }) async {
    final flow = moneyFlow.isEmpty ? 'OUTFLOW' : moneyFlow;
    final seq = await _nextCategorySort(flow);
    return into(categories).insert(
      CategoriesCompanion.insert(
        code: 'cat_custom_$seq',
        name: name,
        moneyFlow: Value(flow),
        parentId: Value(parentId),
        icon: Value(icon),
        sort: Value(seq),
      ),
    );
  }

  /// 更新分类（名称/图标）
  Future<void> updateCategory({
    required int id,
    String? name,
    String? icon,
  }) async {
    await (update(categories)..where((t) => t.id.equals(id))).write(
      CategoriesCompanion(
        name: name == null ? const Value.absent() : Value(name),
        icon: icon == null ? const Value.absent() : Value(icon),
      ),
    );
  }

  Future<int> _nextCategorySort(String moneyFlow) async {
    final rows = await categoriesByFlow(moneyFlow);
    if (rows.isEmpty) {
      return 0;
    }
    var max = rows.first.sort;
    for (final r in rows) {
      if (r.sort > max) {
        max = r.sort;
      }
    }
    return max + 1;
  }

  /// 老库修正：把「聚餐AA」从「人情」移到「餐饮」下并改名「聚餐」
  /// （种子数据已更新，新库无此数据；老库启动时执行一次）
  Future<void> fixDiningCategory() async {
    final ren = await (select(categories)
          ..where((t) => t.name.equals('聚餐AA')))
        .getSingleOrNull();
    if (ren == null) {
      return;
    }
    final dining = await (select(categories)
          ..where((t) => t.name.equals('餐饮') & t.parentId.isNull()))
        .getSingleOrNull();
    if (dining == null) {
      return;
    }
    await (update(categories)..where((t) => t.id.equals(ren.id))).write(
      CategoriesCompanion(
        name: const Value('聚餐'),
        parentId: Value(dining.id),
      ),
    );
  }

  /// 全部资产（未删，按 sort 排序）
  Future<List<Asset>> allAssets() async {
    final query = select(assets)
      ..where((t) => t.status.equals('ACTIVE'))
      ..orderBy([(t) => OrderingTerm.asc(t.sort)]);
    return query.get();
  }

  /// 幂等种子默认资产：资产表为空时插入「现金 / 银行卡」（M2 记账选账户用）
  ///
  /// 放在运行时而非 migration，兼容已有库（M1 建库时无资产种子）。
  Future<void> ensureDefaultAssets() async {
    final existing =
        await (select(assets)..where((t) => t.status.equals('ACTIVE'))).get();
    if (existing.isNotEmpty) {
      return;
    }
    final book = await defaultBook();
    final bookId = book?.id;
    var seq = 0;
    for (final name in const ['现金', '银行卡']) {
      final isCard = seq == 1;
      await into(assets).insert(
        AssetsCompanion.insert(
          code: 'asset_default_${seq++}',
          bookId: Value(bookId),
          name: name,
          assetType: Value(isCard ? 'debit_card' : 'cash'),
          sort: Value(seq),
        ),
      );
    }
  }

  // ============ M3：多账本 ============

  /// 全部账本（未删，按 sort）
  Future<List<AccountBook>> allBooks() async {
    final query = select(accountBooks)
      ..where((t) => t.status.equals('ACTIVE'))
      ..orderBy([(t) => OrderingTerm.asc(t.sort)]);
    return query.get();
  }

  /// 新建账本（若当前无账本则自动设为默认）
  Future<int> insertBook(String name) async {
    return transaction(() async {
      final all = await allBooks();
      final seq = all.length;
      final id = await into(accountBooks).insert(
        AccountBooksCompanion.insert(
          code: 'book_${DateTime.now().microsecondsSinceEpoch}',
          name: name,
          sort: Value(seq),
          isDefault: Value(all.isEmpty),
        ),
      );
      return id;
    });
  }

  /// 重命名账本
  Future<void> renameBook(int id, String name) async {
    await (update(accountBooks)..where((t) => t.id.equals(id)))
        .write(AccountBooksCompanion(name: Value(name)));
  }

  /// 设为默认账本（事务：清旧默认 → 设新默认）
  Future<void> setDefaultBook(int id) async {
    await transaction(() async {
      await (update(accountBooks)..where((t) => t.isDefault.equals(true)))
          .write(const AccountBooksCompanion(isDefault: Value(false)));
      await (update(accountBooks)..where((t) => t.id.equals(id)))
          .write(const AccountBooksCompanion(isDefault: Value(true)));
    });
  }

  /// 软删除账本（不能删唯一账本/默认账本；删除前可先移交默认）
  Future<bool> softDeleteBook(int id) async {
    return transaction(() async {
      final all = await allBooks();
      if (all.length <= 1) {
        return false;
      }
      final target = await (select(accountBooks)..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (target == null || target.isDefault) {
        return false;
      }
      // 其账单软删（保数据），资产保留（可复用于其他账本）
      await (update(bills)..where((t) => t.bookId.equals(id)))
          .write(const BillsCompanion(deleted: Value(true)));
      await (update(accountBooks)..where((t) => t.id.equals(id)))
          .write(const AccountBooksCompanion(status: Value('DELETED')));
      return true;
    });
  }

  // ============ M3：资产账户 CRUD ============

  /// 新建资产
  Future<int> insertAsset({
    required String name,
    String assetType = 'cash',
    int balanceCents = 0,
    int creditCents = 0,
    bool isLiability = false,
    bool reckonIn = true,
    int? bookId,
  }) async {
    final seq = (await allAssets()).length;
    return into(assets).insert(
      AssetsCompanion.insert(
        code: 'asset_${DateTime.now().microsecondsSinceEpoch}',
        bookId: Value(bookId),
        name: name,
        assetType: Value(assetType),
        balanceCents: Value(balanceCents),
        creditCents: Value(creditCents),
        isLiability: Value(isLiability),
        reckonIn: Value(reckonIn),
        sort: Value(seq),
      ),
    );
  }

  /// 更新资产资料（名称/类型/是否负债/是否计入结余）
  Future<void> updateAssetInfo({
    required int id,
    String? name,
    String? assetType,
    bool? isLiability,
    bool? reckonIn,
  }) async {
    await (update(assets)..where((t) => t.id.equals(id))).write(
      AssetsCompanion(
        name: name == null ? const Value.absent() : Value(name),
        assetType: assetType == null ? const Value.absent() : Value(assetType),
        isLiability: isLiability == null ? const Value.absent() : Value(isLiability),
        reckonIn: reckonIn == null ? const Value.absent() : Value(reckonIn),
      ),
    );
  }

  /// 手工调整余额（记账外：期初录入/纠错；直接写 balance）
  Future<void> adjustBalance(int id, int newBalanceCents) async {
    await (update(assets)..where((t) => t.id.equals(id)))
        .write(AssetsCompanion(balanceCents: Value(newBalanceCents)));
  }

  /// 软删除资产
  Future<void> softDeleteAsset(int id) async {
    await (update(assets)..where((t) => t.id.equals(id)))
        .write(const AssetsCompanion(status: Value('DELETED')));
  }

  // ============ M3：预算 ============

  /// 查询某月预算记录（categoryId null = 总预算）
  Future<Budget?> budgetFor(String budgetTime, {int? categoryId, int? bookId}) async {
    final query = select(budgets)
      ..where((t) =>
          t.budgetTime.equals(budgetTime) &
          t.bookId.equals(bookId ?? 0));
    if (categoryId == null) {
      query.where((t) => t.categoryId.isNull());
    } else {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    return query.getSingleOrNull();
  }

  /// 设置预算（存在则更新，不存在则插入）
  Future<void> setBudget({
    required String budgetTime,
    required int amountCents,
    int? categoryId,
    int? bookId,
  }) async {
    final existing = await budgetFor(budgetTime, categoryId: categoryId, bookId: bookId);
    if (existing != null) {
      await (update(budgets)..where((t) => t.id.equals(existing.id)))
          .write(BudgetsCompanion(amountCents: Value(amountCents)));
    } else {
      await into(budgets).insert(
        BudgetsCompanion.insert(
          bookId: Value(bookId),
          categoryId: Value(categoryId),
          amountCents: amountCents,
          budgetTime: budgetTime,
        ),
      );
    }
  }

  /// 某账本某月全部预算（含总预算，categoryId null 排最后）
  Future<List<Budget>> budgetsForMonth(String budgetTime, {int? bookId}) async {
    final query = select(budgets)
      ..where((t) => t.budgetTime.equals(budgetTime) & t.bookId.equals(bookId ?? 0))
      ..orderBy([(t) => OrderingTerm.asc(t.categoryId)]);
    return query.get();
  }

  /// 删除预算
  Future<void> deleteBudget(int id) async {
    await (delete(budgets)..where((t) => t.id.equals(id))).go();
  }

  // ============ M5：攒钱计划 ============

  /// 全部攒钱计划（ACTIVE 进行中 + DONE 已完成，按 deadline 升序）
  Future<List<SavingPlan>> allSavingPlans() async {
    final query = select(savingPlans)
      ..where((t) => t.status.isIn(['ACTIVE', 'DONE']))
      ..orderBy([(t) => OrderingTerm.asc(t.deadline)]);
    return query.get();
  }

  /// 某计划的存入记录（按日期倒序）
  Future<List<SavingDeposit>> depositsOfPlan(int planId) async {
    final query = select(savingDeposits)
      ..where((t) => t.planId.equals(planId))
      ..orderBy([(t) => OrderingTerm.desc(t.depositDate), (t) => OrderingTerm.desc(t.id)]);
    return query.get();
  }

  /// 某计划已存总额（分）
  Future<int> savedCentsOfPlan(int planId) async {
    final rows = await depositsOfPlan(planId);
    var sum = 0;
    for (final r in rows) {
      sum += r.cents;
    }
    return sum;
  }

  /// 新建攒钱计划
  Future<int> insertSavingPlan({
    required String name,
    required int targetCents,
    required String deadline,
    int? bookId,
  }) async {
    final now = DateTime.now().toIso8601String();
    return into(savingPlans).insert(
      SavingPlansCompanion.insert(
        bookId: Value(bookId),
        name: name,
        targetCents: targetCents,
        startDate: now,
        deadline: deadline,
        createdAt: Value(now),
      ),
    );
  }

  /// 更新攒钱计划（名称/目标/截止；已存入超过新目标自动置 DONE）
  Future<void> updateSavingPlan({
    required int id,
    required String name,
    required int targetCents,
    required String deadline,
  }) async {
    final saved = await savedCentsOfPlan(id);
    await (update(savingPlans)..where((t) => t.id.equals(id))).write(
      SavingPlansCompanion(
        name: Value(name),
        targetCents: Value(targetCents),
        deadline: Value(deadline),
        status: Value(saved >= targetCents ? 'DONE' : 'ACTIVE'),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// 软删除攒钱计划（保数据）
  Future<void> deleteSavingPlan(int id) async {
    await (update(savingPlans)..where((t) => t.id.equals(id)))
        .write(const SavingPlansCompanion(status: Value('DELETED')));
  }

  /// 存入一笔；达到目标自动置 DONE
  Future<void> addSavingDeposit({
    required int planId,
    required int cents,
    required String depositDate,
    String? note,
  }) async {
    await transaction(() async {
      await into(savingDeposits).insert(
        SavingDepositsCompanion.insert(
          planId: planId,
          cents: cents,
          depositDate: depositDate,
          note: Value(note),
          createdAt: Value(DateTime.now().toIso8601String()),
        ),
      );
      final saved = await savedCentsOfPlan(planId);
      final plan = await (select(savingPlans)..where((t) => t.id.equals(planId)))
          .getSingle();
      if (saved >= plan.targetCents && plan.status == 'ACTIVE') {
        await (update(savingPlans)..where((t) => t.id.equals(planId)))
            .write(const SavingPlansCompanion(status: Value('DONE')));
      }
    });
  }

  /// 撤销一笔存入（重新评估计划状态）
  Future<void> deleteSavingDeposit(int depositId) async {
    await transaction(() async {
      final dep = await (select(savingDeposits)..where((t) => t.id.equals(depositId)))
          .getSingleOrNull();
      if (dep == null) {
        return;
      }
      await (delete(savingDeposits)..where((t) => t.id.equals(depositId))).go();
      final saved = await savedCentsOfPlan(dep.planId);
      final plan = await (select(savingPlans)..where((t) => t.id.equals(dep.planId)))
          .getSingle();
      final newStatus = saved >= plan.targetCents ? 'DONE' : 'ACTIVE';
      if (plan.status != newStatus) {
        await (update(savingPlans)..where((t) => t.id.equals(dep.planId)))
            .write(SavingPlansCompanion(status: Value(newStatus)));
      }
    });
  }

  // ============ M5：标签 ============

  /// 全部标签（按创建序）
  Future<List<BillTag>> allTags() async {
    final query = select(billTags)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  /// 新建标签
  Future<int> insertTag(String name, {String? color}) async {
    return into(billTags).insert(
      BillTagsCompanion.insert(name: name, color: Value(color)),
    );
  }

  /// 删除标签（仅删标签本体；历史账单 tag_ids 中残留的 id 会被 UI 忽略）
  Future<void> deleteTag(int id) async {
    await (delete(billTags)..where((t) => t.id.equals(id))).go();
  }

  /// 给账单设置标签（tagIds 空 = 清除）；tag_ids 存 JSON 数组
  Future<void> setBillTags(int billId, List<int> tagIds) async {
    await (update(bills)..where((t) => t.id.equals(billId)))
        .write(BillsCompanion(
      tagIds: Value(tagIds.isEmpty ? null : jsonEncode(tagIds)),
    ));
  }

  /// 解析账单标签 id 列表（无标签返回空）
  List<int> billTagIds(Bill bill) {
    final raw = bill.tagIds;
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.whereType<int>().toList();
    } catch (_) {
      return const [];
    }
  }

  /// 批量改账单分类（仅改 categoryId，不影响资产余额/统计口径）
  Future<void> updateBillCategory(int billId, int categoryId) async {
    await (update(bills)..where((t) => t.id.equals(billId)))
        .write(BillsCompanion(categoryId: Value(categoryId)));
  }

  // ============ M5-5：支付识别规则（pay_rule） ============

  /// 全部规则（按创建序）
  Future<List<PayRule>> allPayRules() async {
    final query = select(payRules)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  /// 某关键词的精确规则（用户规则 > 内置规则；习惯规则不参与精确命中）
  Future<PayRule?> enabledRuleFor(String keyword) async {
    final rules = await (select(payRules)
          ..where((t) => t.keyword.equals(keyword) & t.enabled.equals(1)))
        .get();
    PayRule? user;
    PayRule? staticRule;
    for (final r in rules) {
      if (r.source == 'user') {
        user = r;
      } else if (r.source == 'static') {
        staticRule ??= r;
      }
    }
    return user ?? staticRule;
  }

  /// 习惯学习：某关键词最高频 learned 规则（取 hit_count 最大）
  Future<PayRule?> topLearnedRule(String keyword) async {
    final query = select(payRules)
      ..where((t) =>
          t.keyword.equals(keyword) & t.source.equals('learned') & t.enabled.equals(1))
      ..orderBy([
        (t) => OrderingTerm.desc(t.hitCount),
        (t) => OrderingTerm.asc(t.id),
      ])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// 新建规则（用户自定义）
  Future<int> insertPayRule({
    required String keyword,
    required int categoryId,
    String source = 'user',
  }) async {
    final now = DateTime.now().toIso8601String();
    return into(payRules).insert(
      PayRulesCompanion.insert(
        keyword: keyword,
        categoryId: categoryId,
        source: Value(source),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// 删除规则
  Future<void> deletePayRule(int id) async {
    await (delete(payRules)..where((t) => t.id.equals(id))).go();
  }

  /// 启用 / 禁用规则
  Future<void> setPayRuleEnabled(int id, bool enabled) async {
    await (update(payRules)..where((t) => t.id.equals(id)))
        .write(PayRulesCompanion(enabled: Value(enabled ? 1 : 0)));
  }

  /// 习惯命中 +1（同 keyword+分类已存在则自增，否则新建 learned 记录）
  Future<void> bumpLearned(String keyword, int categoryId) async {
    final now = DateTime.now().toIso8601String();
    final existing = await (select(payRules)
          ..where((t) =>
              t.keyword.equals(keyword) &
              t.source.equals('learned') &
              t.categoryId.equals(categoryId)))
        .getSingleOrNull();
    if (existing != null) {
      await (update(payRules)..where((t) => t.id.equals(existing.id)))
          .write(PayRulesCompanion(
        hitCount: Value(existing.hitCount + 1),
        updatedAt: Value(now),
      ));
    } else {
      await into(payRules).insert(
        PayRulesCompanion.insert(
          keyword: keyword,
          categoryId: categoryId,
          source: const Value('learned'),
          hitCount: const Value(1),
          createdAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }
  }

  /// 内置规则种子（幂等；需分类种子已存在）
  Future<void> _seedPayRules() async {
    final outs = await categoriesByFlow('OUTFLOW');
    Category? byName(String n) {
      for (final c in outs) {
        if (c.parentId == null && c.name == n) {
          return c;
        }
      }
      return null;
    }

    const seed = <String, List<String>>{
      '餐饮': ['美团', '饿了么', '外卖', '肯德基', '麦当劳', '星巴克', '瑞幸', '奶茶', '聚餐', '餐'],
      '交通': ['滴滴', '地铁', '公交', '加油', '停车', '高德', '打车'],
      '购物': ['淘宝', '京东', '拼多多', '天猫', '超市', '便利店'],
      '居住': ['水电', '燃气', '房租', '物业'],
      '娱乐': ['游戏', '视频会员', '电影', 'KTV', '腾讯视频', '爱奇艺', 'B站'],
      '医疗': ['药店', '医院', '诊所'],
      '通讯': ['话费', '中国移动', '中国联通', '中国电信'],
      '旅游': ['酒店', '机票', '携程', '去哪儿'],
    };
    for (final e in seed.entries) {
      final cat = byName(e.key);
      if (cat == null) {
        continue;
      }
      for (final kw in e.value) {
        final exists = await (select(payRules)
              ..where((t) => t.keyword.equals(kw) & t.source.equals('static')))
            .getSingleOrNull();
        if (exists == null) {
          await into(payRules).insert(
            PayRulesCompanion.insert(
              keyword: kw,
              categoryId: cat.id,
              source: const Value('static'),
            ),
          );
        }
      }
    }
  }

  // ============ M5-6：账单模板 ============

  /// 全部模板（按创建序）
  Future<List<BillTemplate>> allBillTemplates() async {
    final query = select(billTemplates)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  /// 启用中的周期模板（定时到期提醒用）
  Future<List<BillTemplate>> activeRecurringTemplates() async {
    final query = select(billTemplates)
      ..where((t) => t.active.equals(1) & t.frequency.isNotValue('none'))
      ..orderBy([(t) => OrderingTerm.asc(t.dayOfMonth)]);
    return query.get();
  }

  /// 新建模板
  Future<int> insertBillTemplate({
    required String name,
    required String flow,
    required int amountCents,
    int? categoryId,
    int? assetId,
    String? remark,
    String frequency = 'none',
    int? dayOfMonth,
  }) async {
    final now = DateTime.now().toIso8601String();
    return into(billTemplates).insert(
      BillTemplatesCompanion.insert(
        name: name,
        flow: flow,
        categoryId: Value(categoryId),
        assetId: Value(assetId),
        amountCents: amountCents,
        remark: Value(remark),
        frequency: Value(frequency),
        dayOfMonth: Value(dayOfMonth),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// 更新模板
  Future<void> updateBillTemplate({
    required int id,
    required String name,
    required String flow,
    required int amountCents,
    int? categoryId,
    int? assetId,
    String? remark,
    String frequency = 'none',
    int? dayOfMonth,
  }) async {
    await (update(billTemplates)..where((t) => t.id.equals(id))).write(
      BillTemplatesCompanion(
        name: Value(name),
        flow: Value(flow),
        categoryId: Value(categoryId),
        assetId: Value(assetId),
        amountCents: Value(amountCents),
        remark: Value(remark),
        frequency: Value(frequency),
        dayOfMonth: Value(dayOfMonth),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// 删除模板
  Future<void> deleteBillTemplate(int id) async {
    await (delete(billTemplates)..where((t) => t.id.equals(id))).go();
  }

  /// 启用 / 停用模板
  Future<void> setBillTemplateActive(int id, bool active) async {
    await (update(billTemplates)..where((t) => t.id.equals(id)))
        .write(BillTemplatesCompanion(active: Value(active ? 1 : 0)));
  }

  /// 记录"已按本期生成"（last_generated = 当前年月）
  Future<void> markTemplateGenerated(int id, {DateTime? date}) async {
    final d = date ?? DateTime.now();
    final ym = '${d.year}-${d.month.toString().padLeft(2, '0')}';
    await (update(billTemplates)..where((t) => t.id.equals(id)))
        .write(BillTemplatesCompanion(lastGenerated: Value(ym)));
  }

  /// 周期模板本期是否已生成（同月/同年不重复提醒）
  bool templateGeneratedThisPeriod(BillTemplate t, {DateTime? now}) {
    final d = now ?? DateTime.now();
    final ym = '${d.year}-${d.month.toString().padLeft(2, '0')}';
    if (t.frequency == 'yearly') {
      return t.lastGenerated != null && t.lastGenerated!.startsWith('${d.year}');
    }
    return t.lastGenerated == ym;
  }

  /// 本期到期且未生成的启用模板（用于首页/账单页提醒）
  Future<List<BillTemplate>> dueTemplates({DateTime? now}) async {
    final d = now ?? DateTime.now();
    final recurring = await activeRecurringTemplates();
    return recurring.where((t) {
      if (templateGeneratedThisPeriod(t, now: d)) {
        return false;
      }
      final dom = t.dayOfMonth ?? 1;
      return d.day >= dom;
    }).toList();
  }

  // ============ M5-6：投资持仓 ============

  /// 全部持仓（按创建序）
  Future<List<Holding>> allHoldings() async {
    final query = select(holdings)..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.get();
  }

  /// 新建持仓
  Future<int> insertHolding({
    required String name,
    required double quantity,
    required int avgCostCents,
    String? code,
    String kind = 'fund',
    int? currentPriceCents,
    String? note,
  }) async {
    final now = DateTime.now().toIso8601String();
    return into(holdings).insert(
      HoldingsCompanion.insert(
        name: name,
        code: Value(code),
        kind: Value(kind),
        quantity: quantity,
        avgCostCents: avgCostCents,
        currentPriceCents: Value(currentPriceCents),
        note: Value(note),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// 更新持仓
  Future<void> updateHolding({
    required int id,
    required String name,
    required double quantity,
    required int avgCostCents,
    String? code,
    String kind = 'fund',
    int? currentPriceCents,
    String? note,
  }) async {
    await (update(holdings)..where((t) => t.id.equals(id))).write(
      HoldingsCompanion(
        name: Value(name),
        code: Value(code),
        kind: Value(kind),
        quantity: Value(quantity),
        avgCostCents: Value(avgCostCents),
        currentPriceCents: Value(currentPriceCents),
        note: Value(note),
        updatedAt: Value(DateTime.now().toIso8601String()),
      ),
    );
  }

  /// 删除持仓
  Future<void> deleteHolding(int id) async {
    await (delete(holdings)..where((t) => t.id.equals(id))).go();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/moneykeep.db');
    // 把真实数据库目录写给原生（悬浮窗 QuickCaptureWindow 直读 SQLite 用，
    // 避免原生 getDir 路径猜测失败导致悬浮窗无法落库）
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString('mk_db_dir', dir.path);
    } catch (_) {
      // 写失败不影响 drift 自身使用
    }
    return NativeDatabase.createInBackground(file);
  });
}
