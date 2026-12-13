import 'package:flutter/material.dart';

/// 金额展示组件：¥（细体小号）+ 数字（粗体）分开渲染。
///
/// 原因：`'¥12.5'` 这类字符串在 Android/Windows 上 ¥（U+00A5）与数字
/// 可能 fallback 到不同字体，导致同一段金额"一个字粗一个字细"的 bug。
/// 拆开后 ¥ 固定细体、数字用调用方字重，视觉统一且是主流记账 App 的样式。
class AmountText extends StatelessWidget {
  const AmountText(
    this.value, {
    super.key,
    required this.style,
    this.color,
    this.symbolScale = 0.7,
  });

  /// 纯数字串（可带 +/- 与千分位），不含 ¥，如 "12.5" / "-1,234.56"
  final String value;

  /// 数字部分样式（调用方决定字重，如 bold / w600）
  final TextStyle style;

  final Color? color;

  /// ¥ 符号相对数字的字号比例
  final double symbolScale;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: style.copyWith(color: color),
        children: [
          TextSpan(
            text: '¥',
            style: TextStyle(
              fontSize: (style.fontSize ?? 16) * symbolScale,
              fontWeight: FontWeight.w400,
              color: color,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
