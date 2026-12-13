import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'bill_dao.dart';
import 'database.dart';
import 'statistics.dart';

/// 全局数据库实例（懒初始化）
final dbProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  // 老库数据修正（幂等）：聚餐归属调整等
  db.fixDiningCategory();
  ref.onDispose(db.close);
  return db;
});

/// 账单数据访问层
final billDaoProvider = Provider<BillDao>((ref) => BillDao(ref.watch(dbProvider)));

/// 默认账本
final defaultBookProvider = FutureProvider<AccountBook?>((ref) async {
  final db = ref.watch(dbProvider);
  return db.defaultBook();
});

/// 当前账本（响应账本表变化自动跟随默认账本切换）
final currentBookProvider = StreamProvider<AccountBook?>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.accountBooks).watch().listen((_) async {
      final book = await db.defaultBook();
      if (!controller.isClosed) {
        controller.add(book);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 全部账本（我的页 / 账本管理）
final booksProvider = StreamProvider<List<AccountBook>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.accountBooks).watch().listen((_) async {
      final books = await db.allBooks();
      if (!controller.isClosed) {
        controller.add(books);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 全部资产（记账选账户用）
final assetsProvider = FutureProvider<List<Asset>>((ref) async {
  final db = ref.watch(dbProvider);
  return db.allAssets();
});

/// 指定流向的分类列表（记账页分类九宫格）
final categoriesByFlowProvider = FutureProvider.family<List<Category>, String>(
  (ref, flow) async => ref.watch(dbProvider).categoriesByFlow(flow),
);

/// 记账页状态：当前选择（flow/分类/账户等）
class EntryState {
  const EntryState({
    this.flow = flowOutflow,
    this.categoryId,
    this.assetId,
    this.transferAssetId,
    this.moneyCents = 0,
    this.remark = '',
    this.billDate,
  });

  final String flow;
  final int? categoryId;
  final int? assetId;
  final int? transferAssetId;
  final int moneyCents;
  final String remark;
  final DateTime? billDate;
}

final entryStateProvider = NotifierProvider<EntryStateNotifier, EntryState>(EntryStateNotifier.new);

class EntryStateNotifier extends Notifier<EntryState> {
  @override
  EntryState build() => const EntryState();

  void setFlow(String flow) => state = EntryState(
        flow: flow,
        assetId: state.assetId,
        transferAssetId: state.transferAssetId,
        moneyCents: state.moneyCents,
        remark: state.remark,
        billDate: state.billDate,
      );

  void setCategory(int? categoryId) => state = EntryState(
        flow: state.flow,
        categoryId: categoryId,
        assetId: state.assetId,
        transferAssetId: state.transferAssetId,
        moneyCents: state.moneyCents,
        remark: state.remark,
        billDate: state.billDate,
      );

  void setAsset(int? assetId) => state = EntryState(
        flow: state.flow,
        categoryId: state.categoryId,
        assetId: assetId,
        transferAssetId: state.transferAssetId,
        moneyCents: state.moneyCents,
        remark: state.remark,
        billDate: state.billDate,
      );

  void setTransferAsset(int? transferAssetId) => state = EntryState(
        flow: state.flow,
        categoryId: state.categoryId,
        assetId: state.assetId,
        transferAssetId: transferAssetId,
        moneyCents: state.moneyCents,
        remark: state.remark,
        billDate: state.billDate,
      );

  void setMoneyCents(int moneyCents) => state = EntryState(
        flow: state.flow,
        categoryId: state.categoryId,
        assetId: state.assetId,
        transferAssetId: state.transferAssetId,
        moneyCents: moneyCents,
        remark: state.remark,
        billDate: state.billDate,
      );

  void setRemark(String remark) => state = EntryState(
        flow: state.flow,
        categoryId: state.categoryId,
        assetId: state.assetId,
        transferAssetId: state.transferAssetId,
        moneyCents: state.moneyCents,
        remark: remark,
        billDate: state.billDate,
      );

  void setBillDate(DateTime billDate) => state = EntryState(
        flow: state.flow,
        categoryId: state.categoryId,
        assetId: state.assetId,
        transferAssetId: state.transferAssetId,
        moneyCents: state.moneyCents,
        remark: state.remark,
        billDate: billDate,
      );

  /// 从已有账单回填（编辑模式）
  void loadFrom(Bill bill) {
    state = EntryState(
      flow: bill.moneyFlow,
      categoryId: bill.categoryId,
      assetId: bill.assetId,
      transferAssetId: bill.transferAssetId,
      moneyCents: bill.moneyCents,
      remark: bill.remark ?? '',
      billDate: DateTime.tryParse(bill.billDate),
    );
  }

  void reset() => state = const EntryState();
}

/// 首页月度统计（响应 bills 表变化自动刷新，跟随当前账本）
final monthlyStatsProvider = StreamProvider<MonthlyStats>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const MonthlyStats(expenseCents: 0, incomeCents: 0));
      return;
    }
    final now = DateTime.now();
    final sub = db.select(db.bills).watch().listen((_) async {
      final dao = BillDao(db);
      final stats = await dao.monthlyStats(book.id, now);
      if (!controller.isClosed) {
        controller.add(stats);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 首页近 3 日账单速览（跟随当前账本）
final recentBillsProvider = StreamProvider<List<Bill>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final bills = await dao.recentBills(book.id, 3);
      if (!controller.isClosed) {
        controller.add(bills);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 账单列表（全部未删，按日期倒序，跟随当前账本）
final billsProvider = StreamProvider<List<Bill>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final bills = await dao.billsForBook(book.id);
      if (!controller.isClosed) {
        controller.add(bills);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 当月预算列表（跟随当前账本；budgetTime = 'YYYY-MM'）
final budgetsProvider = StreamProvider<List<Budget>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final time = _monthKey(DateTime.now());
    final sub = db.select(db.budgets).watch().listen((_) async {
      final budgets = await db.budgetsForMonth(time, bookId: book.id);
      if (!controller.isClosed) {
        controller.add(budgets);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 当月预算进度（预算 vs 支出，按分类；跟随当前账本）
final budgetProgressProvider = StreamProvider<BudgetProgress>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const BudgetProgress(totalBudgetCents: 0, items: []));
      return;
    }
    final now = DateTime.now();
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final budgets = await db.budgetsForMonth(_monthKey(now), bookId: book.id);
      final spent = await dao.monthlyCategorySpent(book.id, now);
      if (!controller.isClosed) {
        controller.add(BudgetProgress.from(budgets, spent));
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 近 N 个月收支序列（报表趋势，跟随当前账本）
final reportSeriesProvider = StreamProvider<List<MonthPoint>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final series = await dao.monthlySeries(book.id, 6);
      if (!controller.isClosed) {
        controller.add(series);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 指定月份分类支出聚合（报表分类占比，跟随当前账本）
final reportCategoryProvider =
    StreamProvider.family<List<CategorySpent>, DateTime>((ref, month) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final list = await dao.categorySpent(book.id, month);
      if (!controller.isClosed) {
        controller.add(list);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

String _monthKey(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

/// 预算进度（总预算 + 各分类条目）
class BudgetProgress {
  const BudgetProgress({required this.totalBudgetCents, required this.items});

  /// 总预算（categoryId null 的预算；无则 0）
  final int totalBudgetCents;

  /// 分类预算条目（不含总预算）
  final List<BudgetItem> items;

  int get totalSpentCents =>
      items.fold(0, (sum, it) => sum + it.spentCents);

  factory BudgetProgress.from(List<Budget> budgets, Map<int, int> categorySpent) {
    var totalBudget = 0;
    final items = <BudgetItem>[];
    for (final b in budgets) {
      if (b.categoryId == null) {
        totalBudget = b.amountCents;
      } else {
        items.add(BudgetItem(
          categoryId: b.categoryId!,
          budgetCents: b.amountCents,
          spentCents: categorySpent[b.categoryId] ?? 0,
        ));
      }
    }
    return BudgetProgress(totalBudgetCents: totalBudget, items: items);
  }
}

class BudgetItem {
  const BudgetItem({
    required this.categoryId,
    required this.budgetCents,
    required this.spentCents,
  });

  final int categoryId;
  final int budgetCents;
  final int spentCents;

  int get remainCents => budgetCents - spentCents;
  double get ratio => budgetCents <= 0 ? 0 : (spentCents / budgetCents).clamp(0, 1.5);
}

/// 月度收支点（报表趋势）
/// （MonthPoint/CategorySpent 定义在 statistics.dart，此处仅作使用）

/// 全部分类映射（id -> Category），账单列表显示分类名/图标用
final categoriesMapProvider = FutureProvider<Map<int, Category>>((ref) async {
  final db = ref.watch(dbProvider);
  final all = await (db.select(db.categories)..orderBy([(t) => OrderingTerm.asc(t.sort)])).get();
  return {for (final c in all) c.id: c};
});

/// 账单页筛选状态：收支方向（null=全部）
class BillFilter extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? flow) => state = flow;
}

final billFilterProvider = NotifierProvider<BillFilter, String?>(BillFilter.new);

/// 攒钱计划（含进度：已存/目标/比例/状态），跟随当前账本
final savingPlansProvider = StreamProvider<List<SavingPlanProgress>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    final sub = db.select(db.savingPlans).watch().listen((_) async {
      final plans = await db.allSavingPlans();
      final result = <SavingPlanProgress>[];
      for (final p in plans) {
        if (book != null && p.bookId != null && p.bookId != book.id) {
          continue;
        }
        final saved = await db.savedCentsOfPlan(p.id);
        result.add(SavingPlanProgress.from(p, saved));
      }
      if (!controller.isClosed) {
        controller.add(result);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 攒钱计划 + 实时进度
class SavingPlanProgress {
  const SavingPlanProgress({
    required this.plan,
    required this.savedCents,
  });

  final SavingPlan plan;
  final int savedCents;

  factory SavingPlanProgress.from(SavingPlan plan, int savedCents) =>
      SavingPlanProgress(plan: plan, savedCents: savedCents);

  int get targetCents => plan.targetCents;
  double get ratio =>
      targetCents <= 0 ? 0 : (savedCents / targetCents).clamp(0.0, 1.0);
  bool get done => savedCents >= targetCents;

  /// 是否已过截止日且未达标
  bool get overdue {
    final deadline = DateTime.tryParse(plan.deadline);
    if (deadline == null) return false;
    return !done && deadline.isBefore(DateTime.now());
  }
}

/// 全部标签（流式，跟随 billTags 表变化）
final tagsProvider = StreamProvider<List<BillTag>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.billTags).watch().listen((_) async {
      final tags = await db.allTags();
      if (!controller.isClosed) {
        controller.add(tags);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 标签 id -> BillTag 映射（账单显示标签名用）
final tagsMapProvider = FutureProvider<Map<int, BillTag>>((ref) async {
  final tags = await ref.watch(tagsProvider.future);
  return {for (final t in tags) t.id: t};
});

/// 账单页标签筛选（null = 全部）
class BillTagFilter extends Notifier<int?> {
  @override
  int? build() => null;

  void set(int? tagId) => state = tagId;
}

final billTagFilterProvider = NotifierProvider<BillTagFilter, int?>(BillTagFilter.new);

/// 近 N 个月总资产趋势（月末余额 = 当前余额 − 该月末之后已发生流水之和）
final assetTrendProvider = StreamProvider<List<AssetPoint>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final dao = BillDao(db);
    Future<void> emit() async {
      final points = await dao.assetTrend(book.id, 12);
      if (!controller.isClosed) {
        controller.add(points);
      }
    }

    final subs = [
      db.select(db.bills).watch().listen((_) => emit()),
      db.select(db.assets).watch().listen((_) => emit()),
    ];
    controller.onCancel = () {
      for (final s in subs) {
        s.cancel();
      }
    };
    emit();
  });
});

/// 资产明细：计入结余资产当前余额（报表页资产概览）
final assetOverviewProvider = StreamProvider<List<Asset>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.assets).watch().listen((_) async {
      final assets = await db.allAssets();
      final list = assets.where((a) => a.reckonIn).toList();
      if (!controller.isClosed) {
        controller.add(list);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

// ============ M5-5：支付自动弹记账 ============

/// 支付自动记账总开关（默认关；SharedPreferences 'pay_capture_enabled'）
class PayCaptureToggle extends Notifier<bool> {
  @override
  bool build() {
    final prefs = SharedPreferences.getInstance();
    // 同步拿不到则先 false，异步更新
    var enabled = false;
    prefs.then((p) {
      final v = p.getBool('pay_capture_enabled') ?? false;
      if (v != state) {
        state = v;
      }
    });
    return enabled;
  }

  Future<void> set(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pay_capture_enabled', enabled);
    state = enabled;
  }
}

final payCaptureEnabledProvider =
    NotifierProvider<PayCaptureToggle, bool>(PayCaptureToggle.new);

/// 全部支付识别规则（流式，跟随 payRules 表）
final payRulesProvider = StreamProvider<List<PayRule>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.payRules).watch().listen((_) async {
      final rules = await db.allPayRules();
      if (!controller.isClosed) {
        controller.add(rules);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

// ============ M5-6：账单模板 / 投资持仓 ============

/// 全部账单模板（流式）
final billTemplatesProvider = StreamProvider<List<BillTemplate>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.billTemplates).watch().listen((_) async {
      final list = await db.allBillTemplates();
      if (!controller.isClosed) {
        controller.add(list);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 本期到期且未生成的周期模板（首页/账单页提醒）
final dueTemplatesProvider = FutureProvider<List<BillTemplate>>((ref) async {
  final db = ref.watch(dbProvider);
  return db.dueTemplates();
});

/// 全部投资持仓（流式）
final holdingsProvider = StreamProvider<List<Holding>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final sub = db.select(db.holdings).watch().listen((_) async {
      final list = await db.allHoldings();
      if (!controller.isClosed) {
        controller.add(list);
      }
    });
    controller.onCancel = sub.cancel;
  });
});
