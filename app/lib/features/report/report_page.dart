import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/bill_dao.dart';
import '../../data/providers.dart';
import '../../data/statistics.dart';
import '../../shared/money_text.dart';

/// M3 报表：月/年切换 + 3 图表（每日/每月收支柱状、分类占比饼图、趋势折线）
/// 全部 CustomPaint 自绘，无第三方图表依赖。
class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  bool _isYear = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('报表'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('月')),
                ButtonSegment(value: true, label: Text('年')),
              ],
              selected: {_isYear},
              onSelectionChanged: (s) => setState(() => _isYear = s.first),
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
            ),
          ),
        ],
      ),
      body: _isYear ? _buildYear() : _buildMonth(),
    );
  }

  // ---------- 月视图 ----------
  Widget _buildMonth() {
    final now = DateTime.now();
    final series = ref.watch(reportSeriesProvider).value ?? const [];
    final daily = ref.watch(_dailyProvider(now)).value ?? const <int, int>{};
    final cats = ref.watch(reportCategoryProvider(now)).value ?? const [];
    final stats = ref.watch(monthlyStatsProvider).value;

    final monthTitle = '${now.year} 年 ${now.month} 月';
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(_dailyProvider(now)),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        children: [
          Text(monthTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statColumn('支出', stats?.expenseCents ?? 0, Theme.of(context).colorScheme.error),
                  _statColumn('收入', stats?.incomeCents ?? 0, Theme.of(context).colorScheme.primary),
                  _statColumn('结余', stats?.balanceCents ?? 0, Colors.orange.shade800),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('每日支出', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          _BarChart(data: daily, isMonth: true, now: now),
          const SizedBox(height: 12),
          Text('分类占比', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          _PieChart(items: cats),
          const SizedBox(height: 12),
          Text('近 6 月趋势', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          _LineChart(series: series.length >= 6 ? series.sublist(series.length - 6) : series),
          const SizedBox(height: 12),
          _buildAssetSection(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// M5-3 资产趋势：总资产折线 + 资产明细
  Widget _buildAssetSection() {
    final trend = ref.watch(assetTrendProvider).value ?? const [];
    final assets = ref.watch(assetOverviewProvider).value ?? const [];
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('资产趋势', style: theme.textTheme.titleSmall),
        const SizedBox(height: 6),
        _AssetLineChart(points: trend),
        if (assets.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('资产明细', style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          Card(
            child: Column(
              children: [
                for (final a in assets)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.account_balance_wallet_outlined, size: 20),
                    title: Text(a.name),
                    trailing: Text(
                      formatCentsWithSymbol(a.balanceCents),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: a.balanceCents >= 0
                            ? const Color(0xFF2E7D32)
                            : theme.colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // ---------- 年视图 ----------
  Widget _buildYear() {
    final series = ref.watch(reportSeriesProvider).value ?? const [];
    final cats = ref.watch(_yearCategoryProvider).value ?? const [];
    final now = DateTime.now();

    final expense = series.fold(0, (s, p) => s + p.expenseCents);
    final income = series.fold(0, (s, p) => s + p.incomeCents);
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Text('近 12 个月', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statColumn('总支出', expense, Theme.of(context).colorScheme.error),
                _statColumn('总收入', income, Theme.of(context).colorScheme.primary),
                _statColumn('净结余', income - expense, Colors.orange.shade800),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('月度收支', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        _BarChart(data: {}, isMonth: false, now: now, series: series),
        const SizedBox(height: 12),
        Text('分类占比（近 12 月）', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        _PieChart(items: cats),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _statColumn(String label, int cents, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 4),
        Text(
          formatCentsWithSymbol(cents),
          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 15),
        ),
      ],
    );
  }
}

/// 当月每日支出 provider（family：按月失效）
final _dailyProvider =
    StreamProvider.family<Map<int, int>, DateTime>((ref, month) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const {});
      return;
    }
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final m = await dao.dailySpent(book.id, month);
      if (!controller.isClosed) {
        controller.add(m);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

/// 年视图：近 12 月分类支出
final _yearCategoryProvider = StreamProvider<List<CategorySpent>>((ref) {
  final db = ref.watch(dbProvider);
  return Stream.multi((controller) async {
    final book = await ref.watch(currentBookProvider.future);
    if (book == null) {
      controller.add(const []);
      return;
    }
    final dao = BillDao(db);
    final sub = db.select(db.bills).watch().listen((_) async {
      final list = await dao.categorySpentYear(book.id);
      if (!controller.isClosed) {
        controller.add(list);
      }
    });
    controller.onCancel = sub.cancel;
  });
});

// ---------- 图表绘制 ----------

/// 柱状图：月=每日支出；年=近 12 月支出（双色支出/收入）
class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.data,
    required this.isMonth,
    required this.now,
    this.series = const [],
  });

  final Map<int, int> data; // 月视图：day -> cents
  final bool isMonth;
  final DateTime now;
  final List<MonthPoint> series; // 年视图

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 160,
        width: double.infinity,
        child: CustomPaint(
          painter: _BarPainter(data, isMonth, now, series, Theme.of(context).colorScheme),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.data, this.isMonth, this.now, this.series, this.scheme);

  final Map<int, int> data;
  final bool isMonth;
  final DateTime now;
  final List<MonthPoint> series;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const padL = 8.0, padB = 22.0, padT = 10.0;
    final plotH = h - padB - padT;
    final plotW = w - padL * 2;
    final labelColor = scheme.onSurfaceVariant;

    if (isMonth) {
      final n = data.isEmpty ? 0 : data.keys.reduce(math.max);
      final maxCents = data.values.isEmpty ? 0 : data.values.reduce(math.max);
      if (maxCents == 0 || n == 0) {
        _empty(canvas, w, h, '本月暂无支出');
        return;
      }
      final slotW = plotW / (n + 1);
      final barW = (slotW * 0.6).clamp(4.0, 18.0);
      for (int d = 1; d <= n; d++) {
        final cents = data[d] ?? 0;
        if (cents <= 0) {
          continue;
        }
        final bh = plotH * (cents / maxCents);
        final x = padL + (d - 0.5) * slotW - barW / 2;
        final y = padT + plotH - bh;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, barW, bh), const Radius.circular(3)),
          Paint()..color = const Color(0xFFE5484D),
        );
      }
      // 日期标签（每 5 天标一个）
      final textP = TextPainter(
        text: TextSpan(style: TextStyle(fontSize: 10, color: labelColor)),
        textDirection: TextDirection.ltr,
      );
      for (int d = 1; d <= n; d += 5) {
        textP.text = TextSpan(
          text: '$d',
          style: TextStyle(fontSize: 10, color: labelColor),
        );
        textP.layout();
        textP.paint(canvas, Offset(padL + (d - 0.5) * slotW - textP.width / 2, h - padB + 4));
      }
    } else {
      if (series.isEmpty) {
        _empty(canvas, w, h, '暂无数据');
        return;
      }
      final maxCents = series
          .fold(0, (m, p) => math.max(m, math.max(p.expenseCents, p.incomeCents)));
      if (maxCents == 0) {
        _empty(canvas, w, h, '暂无数据');
        return;
      }
      final slotW = plotW / series.length;
      final barW = (slotW * 0.28).clamp(3.0, 14.0);
      for (int i = 0; i < series.length; i++) {
        final p = series[i];
        final x0 = padL + i * slotW + slotW / 2;
        // 支出（红）左柱
        final eh = plotH * (p.expenseCents / maxCents);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x0 - barW - 1.5, padT + plotH - eh, barW, eh),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFFE5484D),
        );
        // 收入（绿）右柱
        final ih = plotH * (p.incomeCents / maxCents);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x0 + 1.5, padT + plotH - ih, barW, ih),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xFF2E7D32),
        );
        // 月份标签（每 2 个标一个）
        if (i % 2 == 0 || i == series.length - 1) {
          final tp = TextPainter(
            text: TextSpan(
              text: '${p.month}月',
              style: TextStyle(fontSize: 10, color: labelColor),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(x0 - tp.width / 2, h - padB + 4));
        }
      }
      // 图例
      _legend(canvas, w, ['支出', '收入'], const [Color(0xFFE5484D), Color(0xFF2E7D32)]);
    }
  }

  void _empty(Canvas canvas, double w, double h, String msg) {
    final tp = TextPainter(
      text: TextSpan(text: msg, style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(w / 2 - tp.width / 2, h / 2 - tp.height / 2));
  }

  void _legend(Canvas canvas, double w, List<String> labels, List<Color> colors) {
    double x = w - 80;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i < labels.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 2, 10, 10), const Radius.circular(2)),
        Paint()..color = colors[i],
      );
      tp.text = TextSpan(text: labels[i], style: const TextStyle(fontSize: 10));
      tp.layout();
      tp.paint(canvas, Offset(x + 13, 0));
      x += 13 + tp.width + 16;
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter old) =>
      old.data != data || old.series != series || old.isMonth != isMonth;
}

/// 饼图：分类占比（顶部列表 + 环形图）
class _PieChart extends StatelessWidget {
  const _PieChart({required this.items});

  final List<CategorySpent> items;

  static const _colors = [
    Color(0xFFE5484D), Color(0xFFF0A020), Color(0xFF2E7D32), Color(0xFF3B82F6),
    Color(0xFF8B5CF6), Color(0xFF06B6D4), Color(0xFFEC4899), Color(0xFF84CC16),
    Color(0xFF64748B), Color(0xFFF97316),
  ];

  @override
  Widget build(BuildContext context) {
    final top = items.take(6).toList();
    final rest = items.skip(6).fold<int>(0, (s, it) => s + it.cents);
    final total = items.fold<int>(0, (s, it) => s + it.cents);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: total <= 0
            ? SizedBox(
                height: 120,
                child: Center(
                  child: Text('暂无支出数据', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
              )
            : Row(
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: CustomPaint(painter: _PiePainter(top, rest, total, Theme.of(context).colorScheme)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < top.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _colors[i % _colors.length],
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${top[i].name} ${formatCentsWithSymbol(top[i].cents)}',
                                    style: const TextStyle(fontSize: 12),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  '${(top[i].cents / total * 100).toStringAsFixed(0)}%',
                                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        if (rest > 0)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              '其他 ${formatCentsWithSymbol(rest)}',
                              style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.top, this.rest, this.total, this.scheme);

  final List<CategorySpent> top;
  final int rest;
  final int total;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height).deflate(6);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 26;
    var start = -math.pi / 2;
    final colors = _PieChart._colors;

    void drawSector(double ratio, Color color) {
      if (ratio <= 0) return;
      paint.color = color;
      canvas.drawArc(rect, start, ratio * 2 * math.pi, false, paint);
      start += ratio * 2 * math.pi;
    }

    for (int i = 0; i < top.length; i++) {
      drawSector(top[i].cents / total, colors[i % colors.length]);
    }
    if (rest > 0) {
      drawSector(rest / total, scheme.outlineVariant);
    }
    // 中心文字：总支出
    final tp = TextPainter(
      text: TextSpan(
        text: formatCentsWithSymbol(total),
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: scheme.onSurface),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2 - 8));
    final lp = TextPainter(
      text: TextSpan(text: '总支出', style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
      textDirection: TextDirection.ltr,
    )..layout();
    lp.paint(canvas, Offset(size.width / 2 - lp.width / 2, size.height / 2 + 2));
  }

  @override
  bool shouldRepaint(covariant _PiePainter old) =>
      old.top != top || old.rest != rest || old.total != total;
}

/// 折线图：近 N 月支出/收入趋势
class _LineChart extends StatelessWidget {
  const _LineChart({required this.series});

  final List<MonthPoint> series;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 160,
        width: double.infinity,
        child: CustomPaint(painter: _LinePainter(series, Theme.of(context).colorScheme)),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.series, this.scheme);

  final List<MonthPoint> series;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 10.0, padB = 22.0, padT = 14.0, padR = 10.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padB - padT;
    final labelColor = scheme.onSurfaceVariant;
    if (series.isEmpty) {
      final tp = TextPainter(
        text: TextSpan(text: '暂无数据', style: TextStyle(fontSize: 13, color: labelColor)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2));
      return;
    }
    final maxV = series.fold<double>(0, (m, p) => math.max(m, math.max(p.expenseCents, p.incomeCents).toDouble()));
    if (maxV <= 0) {
      final tp = TextPainter(
        text: TextSpan(text: '暂无数据', style: TextStyle(fontSize: 13, color: labelColor)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2));
      return;
    }
    Offset pt(int i, double v) => Offset(
          padL + plotW * i / (series.length - 1),
          padT + plotH - plotH * (v / maxV),
        );

    void drawLine(Color color, double Function(MonthPoint) pick) {
      final path = Path();
      for (int i = 0; i < series.length; i++) {
        final o = pt(i, pick(series[i]));
        if (i == 0) {
          path.moveTo(o.dx, o.dy);
        } else {
          path.lineTo(o.dx, o.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
      for (int i = 0; i < series.length; i++) {
        final o = pt(i, pick(series[i]));
        canvas.drawCircle(o, 3, Paint()..color = color);
      }
    }

    drawLine(const Color(0xFFE5484D), (p) => p.expenseCents.toDouble());
    drawLine(const Color(0xFF2E7D32), (p) => p.incomeCents.toDouble());

    // 横轴标签
    for (int i = 0; i < series.length; i++) {
      if (i % 2 == 0 || i == series.length - 1) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${series[i].month}月',
            style: TextStyle(fontSize: 10, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(padL + plotW * i / (series.length - 1) - tp.width / 2, size.height - padB + 4));
      }
    }
    // 图例
    double x = size.width - 90;
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i < 2; i++) {
      canvas.drawLine(
        Offset(x, 4),
        Offset(x + 14, 4),
        Paint()
          ..color = i == 0 ? const Color(0xFFE5484D) : const Color(0xFF2E7D32)
          ..strokeWidth = 2,
      );
      tp.text = TextSpan(text: i == 0 ? '支出' : '收入', style: const TextStyle(fontSize: 10));
      tp.layout();
      tp.paint(canvas, Offset(x + 18, 0));
      x += 18 + tp.width + 18;
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => old.series != series;
}

/// 资产趋势折线：近 12 月总资产
class _AssetLineChart extends StatelessWidget {
  const _AssetLineChart({required this.points});

  final List<AssetPoint> points;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 150,
        width: double.infinity,
        child: CustomPaint(painter: _AssetLinePainter(points, Theme.of(context).colorScheme)),
      ),
    );
  }
}

class _AssetLinePainter extends CustomPainter {
  _AssetLinePainter(this.points, this.scheme);

  final List<AssetPoint> points;
  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    const padL = 10.0, padB = 22.0, padT = 14.0, padR = 10.0;
    final plotW = size.width - padL - padR;
    final plotH = size.height - padB - padT;
    final labelColor = scheme.onSurfaceVariant;
    if (points.isEmpty) {
      final tp = TextPainter(
        text: TextSpan(text: '暂无数据', style: TextStyle(fontSize: 13, color: labelColor)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2));
      return;
    }
    final maxV = points.fold<double>(
        0, (m, p) => math.max(m, p.totalCents.toDouble().abs()));
    if (maxV <= 0) {
      final tp = TextPainter(
        text: TextSpan(text: '暂无数据', style: TextStyle(fontSize: 13, color: labelColor)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(size.width / 2 - tp.width / 2, size.height / 2 - tp.height / 2));
      return;
    }
    Offset pt(int i, double v) => Offset(
          padL + plotW * i / (points.length - 1),
          padT + plotH - plotH * (v / maxV),
        );

    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final o = pt(i, points[i].totalCents.toDouble());
      if (i == 0) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    final lineColor = const Color(0xFF2E7D32);
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    // 面积填充
    final fill = Path.from(path)
      ..lineTo(padL + plotW, padT + plotH)
      ..lineTo(padL, padT + plotH)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = lineColor.withValues(alpha: 0.12),
    );
    for (int i = 0; i < points.length; i++) {
      final o = pt(i, points[i].totalCents.toDouble());
      canvas.drawCircle(o, 2.5, Paint()..color = lineColor);
    }
    // 横轴标签
    for (int i = 0; i < points.length; i++) {
      if (i % 2 == 0 || i == points.length - 1) {
        final tp = TextPainter(
          text: TextSpan(
            text: '${points[i].month}月',
            style: TextStyle(fontSize: 10, color: labelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas,
            Offset(padL + plotW * i / (points.length - 1) - tp.width / 2, size.height - padB + 4));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AssetLinePainter old) => old.points != points;
}
