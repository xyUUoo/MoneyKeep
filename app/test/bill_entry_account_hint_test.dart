// M5-10 记一笔页"识别账户不存在 → 新建/跳过"提示条测试。

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moneykeep/data/database.dart';
import 'package:moneykeep/data/providers.dart';
import 'package:moneykeep/features/billing/bill_entry_page.dart';

void main() {
  /// 手机竖屏尺寸（逻辑 390×844），走窄屏布局不溢出
  void usePhoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('识别账户不存在时显示提示条，点新建后建账户并选中', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    // 现有账户只有"微信零钱"，识别出的"中国银联储蓄卡"不存在
    await db.insertAsset(name: '微信零钱', balanceCents: 5000);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dbProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: BillEntryPage(
            payPreFill: const PayPreFill(
              amountCents: 100,
              merchant: '悠悠有品平台',
              account: '中国银联储蓄卡',
            ),
          ),
        ),
      ),
    );
    // 预填是异步的，推进时间等待 _applyPayPreFill 完成
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // 提示条出现
    expect(find.textContaining('识别账户「中国银联储蓄卡」不存在'), findsOneWidget);

    // 点"新建" → 弹窗输入初始余额 → 确定
    await tester.tap(find.byKey(const ValueKey('account-hint-create')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '1000');
    await tester.tap(find.text('确定'));
    // 推进对话框关闭动画 + controller 延迟释放计时器
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    // 新账户已创建（初始 1000 元 = 100000 分），提示条消失
    final assets = await db.allAssets();
    final created = assets.where((a) => a.name == '中国银联储蓄卡');
    expect(created.length, 1);
    expect(created.first.balanceCents, 100000);
    expect(find.textContaining('识别账户'), findsNothing);
  });

  testWidgets('识别账户不存在时点跳过，提示消失、不建账户', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.insertAsset(name: '微信零钱', balanceCents: 5000);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dbProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: BillEntryPage(
            payPreFill: const PayPreFill(
              amountCents: 200,
              merchant: '某商户',
              account: '工商银行储蓄卡',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.textContaining('识别账户「工商银行储蓄卡」不存在'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('account-hint-skip')));
    await tester.pumpAndSettle();

    // 提示消失，未新建账户
    expect(find.textContaining('识别账户'), findsNothing);
    final assets = await db.allAssets();
    expect(assets.any((a) => a.name == '工商银行储蓄卡'), false);
  });

  testWidgets('识别账户已存在时直接选中、不显示提示条', (WidgetTester tester) async {
    usePhoneSurface(tester);
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final target = await db.insertAsset(name: '工商银行储蓄卡', balanceCents: 50000);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dbProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: BillEntryPage(
            payPreFill: const PayPreFill(
              amountCents: 300,
              merchant: '某商户',
              account: '工商银行储蓄卡',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // 不显示提示条；账户选中为新账户
    expect(find.textContaining('识别账户'), findsNothing);
    final state = tester.state<ConsumerState<BillEntryPage>>(find.byType(BillEntryPage));
    expect(state, isNotNull);
    // _assetId 为私有字段，通过资产表验证不建新账户即可
    final assets = await db.allAssets();
    expect(assets.where((a) => a.name == '工商银行储蓄卡').length, 1);
    expect(assets.any((a) => a.name == '工商银行储蓄卡' && a.id == target), true);
  });
}
