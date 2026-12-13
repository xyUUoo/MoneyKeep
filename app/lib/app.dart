import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/database.dart';
import 'data/pay_capture_service.dart';
import 'data/providers.dart';
import 'features/billing/bill_entry_page.dart';
import 'features/billing/bill_list_page.dart';
import 'features/home/home_page.dart';
import 'features/profile/profile_page.dart';
import 'features/report/report_page.dart';
import 'shared/theme_controller.dart';
import 'shared/update_dialog.dart';

/// MoneyKeep 品牌色（绿色系，浅色/深色共用 seed）
const Color _brandSeed = Color(0xFF2E7D32);

/// 深色主题（与浅色同 seed，Material 3 自动派生暗色方案）
ThemeData _darkTheme() => ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: _brandSeed,
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
      fontFamily: _appFontFamily(),
    );

/// Windows 桌面全局中文字体：Flutter 默认主字体（Segoe UI）不含汉字，
/// 会按字符 fallback 到不同中文字体，造成同词内"账/还/销"等字粗细/字形不一致。
/// 显式指定微软雅黑，全部汉字统一渲染。
String? _appFontFamily() =>
    Platform.isWindows ? 'Microsoft YaHei' : null;

/// 应用根组件：主题 + 路由 + 启动静默检查更新
class MoneyKeepApp extends ConsumerStatefulWidget {
  const MoneyKeepApp({super.key});

  @override
  ConsumerState<MoneyKeepApp> createState() => _MoneyKeepAppState();
}

class _MoneyKeepAppState extends ConsumerState<MoneyKeepApp> {
  StreamSubscription<PayCapture>? _paySub;

  @override
  void initState() {
    super.initState();
    // 恢复用户主题选择（默认跟随系统）
    loadThemeMode(ref);
    // 启动后静默检查在线更新（未配置地址 / 无新版 / 检查失败均不打扰）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      silentCheckUpdate(ref, context);
    });
    // M5-5 支付自动弹记账：监听支付捕获（仅 Android 生效）
    if (Platform.isAndroid) {
      _paySub = PayCaptureService.captureStream().listen((capture) async {
        if (!ref.read(payCaptureEnabledProvider)) {
          return;
        }
        final db = ref.read(dbProvider);
        final cat = await recommendCategoryId(db, capture.merchant);
        if (!mounted) {
          return;
        }
        ref.read(routerProvider).push(
              '/billing',
              extra: PayPreFill(
                amountCents: capture.amountCents,
                merchant: capture.merchant,
                recommendedCategoryId: cat,
                account: capture.account,
                flow: capture.flow,
                remark: capture.remark,
              ),
            );
      });
    }
  }

  @override
  void dispose() {
    _paySub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: 'MoneyKeep 记账',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _brandSeed),
        useMaterial3: true,
        fontFamily: _appFontFamily(),
      ),
      darkTheme: _darkTheme(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

/// go_router：四 Tab + 独立记账页
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/', builder: (c, s) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/bills', builder: (c, s) => const BillListPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/report', builder: (c, s) => const ReportPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (c, s) => const ProfilePage()),
          ]),
        ],
      ),
      GoRoute(
        path: '/billing',
        builder: (c, s) => BillEntryPage(
          editingBillId: int.tryParse(s.uri.queryParameters['edit'] ?? ''),
          payPreFill: s.extra is PayPreFill ? s.extra as PayPreFill : null,
          templateFill: s.extra is BillTemplate ? s.extra as BillTemplate : null,
        ),
      ),
    ],
  );
});

/// 导航壳：宽屏（Windows 桌面）用左侧 NavigationRail，窄屏（手机）用底部 NavigationBar
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        if (isWide) {
          // —— 桌面宽屏布局 ——
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: (index) => navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  ),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('首页'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.receipt_long_outlined),
                      selectedIcon: Icon(Icons.receipt_long),
                      label: Text('账单'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.pie_chart_outline),
                      selectedIcon: Icon(Icons.pie_chart),
                      label: Text('报表'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('我的'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: navigationShell),
              ],
            ),
          );
        }
        // —— 手机窄屏布局 ——
        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) =>
                navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: '首页'),
              NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: '账单'),
              NavigationDestination(icon: Icon(Icons.pie_chart_outline), selectedIcon: Icon(Icons.pie_chart), label: '报表'),
              NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: '我的'),
            ],
          ),
        );
      },
    );
  }
}
