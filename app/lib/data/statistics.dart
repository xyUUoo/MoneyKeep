/// 统计口径（对齐《设计大纲》§2.3 统计口径表）
///
/// 所有函数为纯函数，输入 bill 记录（金额/流向/是否计入），输出统计结果，
/// 便于单元测试直接断言。账单数据被三处消费：首页收支统计、预算扣除、资产余额。
library;

/// 流向常量（与 drift 表 moneyFlow 字段一致）
const String flowOutflow = 'OUTFLOW';
const String flowInflow = 'INFLOW';
const String flowTransfer = 'TRANSFER';
const String flowBorrow = 'BORROW';
const String flowRepay = 'REPAY';
const String flowRefund = 'REFUND';
const String flowReimbursement = 'REIMBURSEMENT';

/// 记账页 6 种模式（不含 REPAY 单列，REPAY 归"借还"模式下的收回）
const List<String> kEntryFlows = [
  flowOutflow,
  flowInflow,
  flowTransfer,
  flowBorrow,
  flowReimbursement,
  flowRefund,
];

/// 统计所需的 bill 最小字段抽象（drift Bill 与测试桩均可传入）
class BillStat {
  const BillStat({
    required this.moneyCents,
    required this.moneyFlow,
    this.isIncludeBill = true,
    this.isIncludeBudget = true,
    this.assetId,
    this.transferAssetId,
  });

  final int moneyCents;
  final String moneyFlow;

  /// 计入收支统计（账单页/首页/报表）
  final bool isIncludeBill;

  /// 计入预算扣除
  final bool isIncludeBudget;

  /// 支出/收入/借还/报销/退款账户
  final int? assetId;

  /// 转账目标账户
  final int? transferAssetId;
}

/// 月度收支统计结果
class MonthlyStats {
  const MonthlyStats({required this.expenseCents, required this.incomeCents});

  /// 支出合计（OUTFLOW 计入，REFUND/REIMBURSEMENT 冲减）
  final int expenseCents;

  /// 收入合计（仅 INFLOW 计入）
  final int incomeCents;

  /// 月结余 = 收入 − 支出
  int get balanceCents => incomeCents - expenseCents;

  MonthlyStats operator +(MonthlyStats other) => MonthlyStats(
        expenseCents: expenseCents + other.expenseCents,
        incomeCents: incomeCents + other.incomeCents,
      );
}

/// 单条 bill 对收支统计的贡献（按 §2.3 口径）
MonthlyStats statsOfOne(BillStat bill) {
  if (!bill.isIncludeBill) {
    return const MonthlyStats(expenseCents: 0, incomeCents: 0);
  }
  switch (bill.moneyFlow) {
    case flowOutflow:
      return MonthlyStats(expenseCents: bill.moneyCents, incomeCents: 0);
    case flowInflow:
      return MonthlyStats(expenseCents: 0, incomeCents: bill.moneyCents);
    case flowRefund:
    case flowReimbursement:
      // 冲减当月支出（不是新增收入）
      return MonthlyStats(expenseCents: -bill.moneyCents, incomeCents: 0);
    case flowTransfer:
    case flowBorrow:
    case flowRepay:
      // 不记入收支（防"借出1000"虚高本月支出）
      return const MonthlyStats(expenseCents: 0, incomeCents: 0);
    default:
      return const MonthlyStats(expenseCents: 0, incomeCents: 0);
  }
}

/// 多条 bill 的收支聚合
MonthlyStats aggregateStats(Iterable<BillStat> bills) {
  var expense = 0;
  var income = 0;
  for (final bill in bills) {
    final s = statsOfOne(bill);
    expense += s.expenseCents;
    income += s.incomeCents;
  }
  return MonthlyStats(expenseCents: expense, incomeCents: income);
}

/// 该 flow 是否计入预算扣除（§2.3：仅 OUTFLOW 扣除，REFUND/REIMBURSEMENT 退回）
bool countsAgainstBudget(BillStat bill) {
  if (!bill.isIncludeBudget) {
    return false;
  }
  return bill.moneyFlow == flowOutflow;
}

/// 月度收支点（报表趋势）
class MonthPoint {
  const MonthPoint({
    required this.year,
    required this.month,
    required this.expenseCents,
    required this.incomeCents,
  });

  final int year;
  final int month;
  final int expenseCents;
  final int incomeCents;

  String get label => '$year-${month.toString().padLeft(2, '0')}';
}

/// 资产趋势点：某月末总资产（计入结余资产之和，分）
class AssetPoint {
  const AssetPoint({required this.year, required this.month, required this.totalCents});

  final int year;
  final int month;
  final int totalCents;

  String get label => '$year-${month.toString().padLeft(2, '0')}';
}

/// 分类支出（报表分类占比）
class CategorySpent {
  const CategorySpent({
    required this.categoryId,
    required this.name,
    required this.cents,
  });

  final int categoryId;
  final String name;
  final int cents;
}

/// 单条 bill 对资产余额的影响（返回 {assetId: 变化分, transferAssetId: 变化分}）
///
/// 口径：
/// - OUTFLOW 支出 → 从资产扣减
/// - INFLOW 收入 → 加入资产
/// - TRANSFER 转账 → 从 A 扣减、加入 B
/// - BORROW 借出 → 从资产扣减
/// - REPAY 收回借出款 → 加入资产（仅指收回借出）
/// - REFUND 退款 / REIMBURSEMENT 报销 → 加入资产
/// 返回空 map 表示该 bill 不影响任何资产余额。
Map<int, int> assetDeltasOfOne(BillStat bill) {
  switch (bill.moneyFlow) {
    case flowOutflow:
    case flowBorrow:
      if (bill.assetId == null) {
        return const {};
      }
      return {bill.assetId!: -bill.moneyCents};
    case flowInflow:
    case flowRepay:
    case flowRefund:
    case flowReimbursement:
      if (bill.assetId == null) {
        return const {};
      }
      return {bill.assetId!: bill.moneyCents};
    case flowTransfer:
      final result = <int, int>{};
      if (bill.assetId != null) {
        result[bill.assetId!] = -bill.moneyCents;
      }
      if (bill.transferAssetId != null) {
        result[bill.transferAssetId!] = bill.moneyCents;
      }
      return result;
    default:
      return const {};
  }
}
