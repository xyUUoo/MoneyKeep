// MoneyKeep 冒烟测试：应用可启动、四 Tab 骨架可渲染（数据库用内存库替换）。

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/app.dart';
import 'package:moneykeep/data/database.dart';
import 'package:moneykeep/data/providers.dart';

void main() {
  testWidgets('App boots and shows bottom navigation', (WidgetTester tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dbProvider.overrideWithValue(db)],
        child: const MoneyKeepApp(),
      ),
    );
    // 有限 pump：避免 pumpAndSettle 被 loading 转圈动画卡死
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    // 底部导航四个 Tab 都在
    expect(find.text('首页'), findsOneWidget);
    expect(find.text('账单'), findsOneWidget);
    expect(find.text('报表'), findsOneWidget);
    expect(find.text('我的'), findsOneWidget);

    // 卸载整棵树触发 provider dispose，推进 fake 时钟排掉 drift watch 的 0 秒 timer
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });
}
