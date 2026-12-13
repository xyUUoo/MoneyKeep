import 'dart:math';

import 'package:drift/drift.dart';

import 'database.dart';
import 'statistics.dart';

/// 记账输入参数（页面收集后交给 BillDao）
class BillInput {
  const BillInput({
    required this.bookId,
    this.categoryId,
    required this.moneyCents,
    required this.moneyFlow,
    required this.billDate,
    this.remark,
    this.assetId,
    this.transferAssetId,
    this.source = 'manual',
    this.isIncludeBill = true,
    this.isIncludeBudget = true,
    this.reimbursementStatus = 0,
  });

  final int bookId;
  final int? categoryId;
  final int moneyCents;
  final String moneyFlow;
  final DateTime billDate;
  final String? remark;
  final int? assetId;
  final int? transferAssetId;
  final String source;
  final bool isIncludeBill;
  final bool isIncludeBudget;

  /// 报销单据：0=未报销 / 1=已报销
  final int reimbursementStatus;

  BillInput copyWith({int? categoryId, int? assetId, int? transferAssetId}) =>
      BillInput(
        bookId: bookId,
        categoryId: categoryId ?? this.categoryId,
        moneyCents: moneyCents,
        moneyFlow: moneyFlow,
        billDate: billDate,
        remark: remark,
        assetId: assetId ?? this.assetId,
        transferAssetId: transferAssetId ?? this.transferAssetId,
        source: source,
        isIncludeBill: isIncludeBill,
        isIncludeBudget: isIncludeBudget,
        reimbursementStatus: reimbursementStatus,
      );
}

/// 账单数据访问层：增删改查 + 资产联动 + 统计聚合
///
/// 资产联动口径见《设计大纲》§2.3：每笔影响资产的流水在事务内同步
/// 更新资产余额；删/改账单后余额回滚（先反向应用旧值，再应用新值）。
class BillDao {
  BillDao(this._db);

  final AppDatabase _db;

  AppDatabase get database => _db;

  /// 生成稳定唯一 code（时间戳 + 随机段）
  String _newCode() {
    final rand = Random().nextInt(0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return 'bill_${DateTime.now().microsecondsSinceEpoch}_$rand';
  }

  /// 插入一笔账单（事务：写 bill + 资产联动）
  Future<int> insertBill(BillInput input) async {
    final code = _newCode();
    final now = DateTime.now().toIso8601String();
    final deltas = assetDeltasOfOne(BillStat(
      moneyCents: input.moneyCents,
      moneyFlow: input.moneyFlow,
      isIncludeBill: input.isIncludeBill,
      isIncludeBudget: input.isIncludeBudget,
      assetId: input.assetId,
      transferAssetId: input.transferAssetId,
    ));
    return _db.transaction(() async {
      final id = await _db.into(_db.bills).insert(BillsCompanion.insert(
            code: code,
            bookId: input.bookId,
            categoryId: Value(input.categoryId),
            moneyCents: input.moneyCents,
            moneyFlow: Value(input.moneyFlow),
            billDate: input.billDate.toIso8601String(),
            remark: Value(input.remark),
            assetId: Value(input.assetId),
            transferAssetId: Value(input.transferAssetId),
            source: Value(input.source),
            isIncludeBill: Value(input.isIncludeBill),
            isIncludeBudget: Value(input.isIncludeBudget),
            reimbursementStatus: Value(input.reimbursementStatus),
            createdAt: Value(now),
            updatedAt: Value(now),
          ));
      await _applyAssetDeltas(deltas);
      return id;
    });
  }

  /// 更新一笔账单（事务：回滚旧资产影响 → 写新值 → 应用新资产影响）
  Future<void> updateBill(int billId, BillInput input) async {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.bills)..where((b) => b.id.equals(billId)))
          .getSingleOrNull();
      if (existing == null) {
        return;
      }
      // 1. 回滚旧账单对资产的影响（反向应用）
      await _applyAssetDeltas(_negate(assetDeltasOfOne(BillStat(
        moneyCents: existing.moneyCents,
        moneyFlow: existing.moneyFlow,
        isIncludeBill: existing.isIncludeBill,
        isIncludeBudget: existing.isIncludeBudget,
        assetId: existing.assetId,
        transferAssetId: existing.transferAssetId,
      ))));
      // 2. 写新值
      final now = DateTime.now().toIso8601String();
      await (_db.update(_db.bills)..where((b) => b.id.equals(billId))).write(
        BillsCompanion(
          categoryId: Value(input.categoryId),
          moneyCents: Value(input.moneyCents),
          moneyFlow: Value(input.moneyFlow),
          billDate: Value(input.billDate.toIso8601String()),
          remark: Value(input.remark),
          assetId: Value(input.assetId),
          transferAssetId: Value(input.transferAssetId),
          isIncludeBill: Value(input.isIncludeBill),
          isIncludeBudget: Value(input.isIncludeBudget),
          reimbursementStatus: Value(input.reimbursementStatus),
          updatedAt: Value(now),
        ),
      );
      // 3. 应用新账单对资产的影响
      await _applyAssetDeltas(assetDeltasOfOne(BillStat(
        moneyCents: input.moneyCents,
        moneyFlow: input.moneyFlow,
        isIncludeBill: input.isIncludeBill,
        isIncludeBudget: input.isIncludeBudget,
        assetId: input.assetId,
        transferAssetId: input.transferAssetId,
      )));
    });
  }

  /// 软删除一笔账单（deleted=1，保留数据可恢复；同时回滚资产）
  Future<void> softDeleteBill(int billId) async {
    return _db.transaction(() async {
      final existing = await (_db.select(_db.bills)..where((b) => b.id.equals(billId)))
          .getSingleOrNull();
      if (existing == null) {
        return;
      }
      await _applyAssetDeltas(_negate(assetDeltasOfOne(BillStat(
        moneyCents: existing.moneyCents,
        moneyFlow: existing.moneyFlow,
        isIncludeBill: existing.isIncludeBill,
        isIncludeBudget: existing.isIncludeBudget,
        assetId: existing.assetId,
        transferAssetId: existing.transferAssetId,
      ))));
      await (_db.update(_db.bills)..where((b) => b.id.equals(billId))).write(
        const BillsCompanion(deleted: Value(true)),
      );
    });
  }

  /// 某账本全部未删除账单（按日期倒序）
  Future<List<Bill>> billsForBook(int bookId) async {
    final query = _db.select(_db.bills)
      ..where((b) => b.bookId.equals(bookId) & b.deleted.equals(false))
      ..orderBy([(b) => OrderingTerm.desc(b.billDate), (b) => OrderingTerm.desc(b.id)]);
    return query.get();
  }

  /// 按 id 查单笔（含已删，供编辑回填）
  Future<Bill?> billById(int billId) async {
    return (_db.select(_db.bills)..where((b) => b.id.equals(billId))).getSingleOrNull();
  }

  /// 按账本+日期范围查（用于报表/筛选）
  Future<List<Bill>> billsInRange(int bookId, DateTime start, DateTime end) async {
    final query = _db.select(_db.bills)
      ..where((b) =>
          b.bookId.equals(bookId) &
          b.deleted.equals(false) &
          b.billDate.isBiggerOrEqualValue(start.toIso8601String()) &
          b.billDate.isSmallerOrEqualValue(end.toIso8601String()))
      ..orderBy([(b) => OrderingTerm.desc(b.billDate)]);
    return query.get();
  }

  /// 月度收支统计（按 §2.3 口径）
  Future<MonthlyStats> monthlyStats(int bookId, DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1).subtract(const Duration(seconds: 1));
    final bills = await billsInRange(bookId, start, end);
    return aggregateStats(bills.map(billStatFromBill));
  }

  /// 某日（含当日）往前 n 天内的账单（首页速览用）
  Future<List<Bill>> recentBills(int bookId, int days) async {
    final start = DateTime.now().subtract(Duration(days: days - 1));
    return billsInRange(bookId, DateTime(start.year, start.month, start.day), DateTime.now());
  }

  /// 当月各分类支出（预算扣除口径：OUTFLOW 计入，REFUND/REIMBURSEMENT 冲减，
  /// 按分类汇总；仅 isIncludeBudget 的账单参与）——预算扣除用
  Future<Map<int, int>> monthlyCategorySpent(int bookId, DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1).subtract(const Duration(seconds: 1));
    final bills = await billsInRange(bookId, start, end);
    final map = <int, int>{};
    for (final b in bills) {
      if (!b.isIncludeBudget || b.categoryId == null) {
        continue;
      }
      var delta = 0;
      switch (b.moneyFlow) {
        case flowOutflow:
          delta = b.moneyCents;
        case flowRefund:
        case flowReimbursement:
          delta = -b.moneyCents;
        default:
          delta = 0;
      }
      if (delta == 0) {
        continue;
      }
      map[b.categoryId!] = (map[b.categoryId] ?? 0) + delta;
    }
    return map;
  }

  /// 近 n 个月收支序列（报表趋势，含当月）
  Future<List<MonthPoint>> monthlySeries(int bookId, int months) async {
    final now = DateTime.now();
    final result = <MonthPoint>[];
    for (var i = months - 1; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final stats = await monthlyStats(bookId, m);
      result.add(MonthPoint(
        year: m.year,
        month: m.month,
        expenseCents: stats.expenseCents,
        incomeCents: stats.incomeCents,
      ));
    }
    return result;
  }

  /// 当月每日支出（报表柱状/折线：日 -> 支出分，仅含支出的天）
  Future<Map<int, int>> dailySpent(int bookId, DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1).subtract(const Duration(seconds: 1));
    final bills = await billsInRange(bookId, start, end);
    final map = <int, int>{};
    for (final b in bills) {
      if (!countsAgainstBudget(billStatFromBill(b))) {
        continue;
      }
      final day = DateTime.tryParse(b.billDate)?.day ?? 0;
      if (day == 0) {
        continue;
      }
      map[day] = (map[day] ?? 0) + b.moneyCents;
    }
    return map;
  }

  /// 近 12 个月分类支出累计（年视图分类占比）
  Future<List<CategorySpent>> categorySpentYear(int bookId) async {
    final now = DateTime.now();
    final start = DateTime(now.year - 1, now.month + 1, 1);
    final end = now;
    final bills = await billsInRange(bookId, start, end);
    final map = <int, int>{};
    for (final b in bills) {
      if (b.categoryId == null) {
        continue;
      }
      var delta = 0;
      switch (b.moneyFlow) {
        case flowOutflow:
          delta = b.moneyCents;
        case flowRefund:
        case flowReimbursement:
          delta = -b.moneyCents;
        default:
          delta = 0;
      }
      if (delta == 0) {
        continue;
      }
      map[b.categoryId!] = (map[b.categoryId] ?? 0) + delta;
    }
    if (map.isEmpty) {
      return const [];
    }
    final cats = await (_db.select(_db.categories)..where((t) => t.id.isIn(map.keys))).get();
    final names = {for (final c in cats) c.id: c.name};
    final list = map.entries
        .map((e) => CategorySpent(
              categoryId: e.key,
              name: names[e.key] ?? '分类${e.key}',
              cents: e.value,
            ))
        .toList()
      ..sort((a, b) => b.cents.compareTo(a.cents));
    return list;
  }

  /// 某月分类支出聚合（报表分类占比）：OUTFLOW 计入，REFUND/REIMBURSEMENT 冲减
  Future<List<CategorySpent>> categorySpent(int bookId, DateTime month) async {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 1).subtract(const Duration(seconds: 1));
    final bills = await billsInRange(bookId, start, end);
    final map = <int, int>{};
    for (final b in bills) {
      if (b.categoryId == null) {
        continue;
      }
      var delta = 0;
      switch (b.moneyFlow) {
        case flowOutflow:
          delta = b.moneyCents;
        case flowRefund:
        case flowReimbursement:
          delta = -b.moneyCents;
        default:
          delta = 0;
      }
      if (delta == 0) {
        continue;
      }
      map[b.categoryId!] = (map[b.categoryId] ?? 0) + delta;
    }
    if (map.isEmpty) {
      return const [];
    }
    final cats = await (_db.select(_db.categories)..where((t) => t.id.isIn(map.keys))).get();
    final names = {for (final c in cats) c.id: c.name};
    final list = map.entries
        .map((e) => CategorySpent(
              categoryId: e.key,
              name: names[e.key] ?? '分类${e.key}',
              cents: e.value,
            ))
        .toList()
      ..sort((a, b) => b.cents.compareTo(a.cents));
    return list;
  }

  /// 近 n 个月总资产趋势（月末余额，分）
  ///
  /// 算法：月末余额 = 当前余额 − 该月末之后已发生的流水影响之和。
  /// 转账的资产总影响为 0（资产间转移，不改变总额），自然被过滤。
  Future<List<AssetPoint>> assetTrend(int bookId, int months) async {
    final assets = (await _db.allAssets()).where((a) => a.reckonIn).toList();
    final currentTotal = assets.fold(0, (s, a) => s + a.balanceCents);
    final bills = await billsForBook(bookId);
    // 每笔流水对总资产的影响（date, delta）
    final deltas = <(DateTime, int)>[];
    for (final b in bills) {
      final d = DateTime.tryParse(b.billDate);
      if (d == null) {
        continue;
      }
      final total =
          assetDeltasOfOne(billStatFromBill(b)).values.fold(0, (s, v) => s + v);
      if (total != 0) {
        deltas.add((d, total));
      }
    }
    deltas.sort((a, b) => a.$1.compareTo(b.$1));

    final now = DateTime.now();
    final points = <AssetPoint>[];
    var futureDelta = 0;
    var idx = deltas.length - 1;
    for (var i = 0; i < months; i++) {
      final m = DateTime(now.year, now.month - i, 1);
      final monthEnd = DateTime(m.year, m.month + 1, 1);
      while (idx >= 0 && !deltas[idx].$1.isBefore(monthEnd)) {
        futureDelta += deltas[idx].$2;
        idx--;
      }
      points.add(AssetPoint(
        year: m.year,
        month: m.month,
        totalCents: currentTotal - futureDelta,
      ));
    }
    points.sort((a, b) {
      final c = a.year.compareTo(b.year);
      return c != 0 ? c : a.month.compareTo(b.month);
    });
    return points;
  }

  /// 在事务内对资产应用余额变化（deltaCents 可正可负）
  Future<void> _applyAssetDeltas(Map<int, int> deltas) async {
    for (final entry in deltas.entries) {
      if (entry.value == 0) {
        continue;
      }
      await _db.customStatement(
        'UPDATE assets SET balance_cents = balance_cents + ? WHERE id = ?',
        [entry.value, entry.key],
      );
    }
  }

  Map<int, int> _negate(Map<int, int> deltas) =>
      deltas.map((k, v) => MapEntry(k, -v));
}

/// Bill -> BillStat（统计纯函数输入）
BillStat billStatFromBill(Bill bill) => BillStat(
      moneyCents: bill.moneyCents,
      moneyFlow: bill.moneyFlow,
      isIncludeBill: bill.isIncludeBill,
      isIncludeBudget: bill.isIncludeBudget,
      assetId: bill.assetId,
      transferAssetId: bill.transferAssetId,
    );
