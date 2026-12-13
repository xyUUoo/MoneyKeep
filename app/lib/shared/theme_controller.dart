import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 主题模式：跟随系统 / 浅色 / 深色，持久化到 shared_preferences
///
/// 首次启动默认跟随系统（ThemeMode.system）；在「我的-外观」切换后写入 prefs，
/// 重启后由 [loadThemeMode] 恢复。
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

const _prefKey = 'theme_mode';

/// 启动时从持久化恢复用户主题选择
Future<void> loadThemeMode(WidgetRef ref) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_prefKey);
  if (saved == null) return;
  ref.read(themeModeProvider.notifier).set(switch (saved) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  });
}

/// 切换主题并持久化
Future<void> setThemeMode(WidgetRef ref, ThemeMode mode) async {
  ref.read(themeModeProvider.notifier).set(mode);
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _prefKey,
    switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    },
  );
}
