import 'package:flutter/material.dart';

import 'money_text.dart';

/// 青账式数字键盘（4 列 × 4 行）
///
/// 布局（对齐小青账）：
///   1  2  3  ⌫
///   4  5  6  −
///   7  8  9  +
///   再记 0  .  保存
///
/// 输入规则：
/// - 最多保留 2 位小数；小数点只能出现一次
/// - ⌫ 退格 / − 清空 / + 保存（等同底部保存）
/// - 金额变化通过 [onChanged] 以分单位回传
class Numpad extends StatefulWidget {
  const Numpad({
    super.key,
    required this.onChanged,
    this.onRawChanged,
    this.onDone,
    this.onAgain,
    this.doneLabel = '保存',
    this.againLabel = '再记',
    this.initialRaw = '',
  });

  final ValueChanged<int> onChanged;
  final ValueChanged<String>? onRawChanged;
  final VoidCallback? onDone;
  final VoidCallback? onAgain;
  final String doneLabel;
  final String againLabel;
  final String initialRaw;

  @override
  State<Numpad> createState() => _NumpadState();
}

class _NumpadState extends State<Numpad> {
  late String _raw = widget.initialRaw;

  void _press(String key) {
    setState(() {
      if (key == 'C') {
        _raw = '';
      } else if (key == '⌫') {
        if (_raw.isNotEmpty) {
          _raw = _raw.substring(0, _raw.length - 1);
        }
      } else if (key == '.') {
        if (!_raw.contains('.')) {
          _raw = _raw.isEmpty ? '0.' : '$_raw.';
        }
      } else if (_raw.contains('.')) {
        final dec = _raw.substring(_raw.indexOf('.') + 1);
        if (dec.length < 2) {
          _raw += key;
        }
      } else {
        if (_raw == '0') {
          _raw = key; // 避免前导 0
        } else {
          _raw += key;
        }
      }
    });
    widget.onChanged(centsFromRaw(_raw));
    widget.onRawChanged?.call(_raw);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget key(String label, {VoidCallback? onTap, Color? bg, Color? fg}) {
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Material(
            color: bg ?? theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onTap ?? () => _press(label),
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: fg ?? theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget row(List<Widget> children) {
      return Expanded(child: Row(children: children));
    }

    return Column(
      children: [
        row([
          key('1'),
          key('2'),
          key('3'),
          key('⌫', fg: theme.colorScheme.onSurfaceVariant),
        ]),
        row([
          key('4'),
          key('5'),
          key('6'),
          key('−', onTap: () => _press('C'), fg: theme.colorScheme.error),
        ]),
        row([
          key('7'),
          key('8'),
          key('9'),
          key('+', onTap: () => widget.onDone?.call(), fg: theme.colorScheme.primary),
        ]),
        row([
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Material(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: widget.onAgain,
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        widget.againLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          key('0'),
          key('.'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: FilledButton(
                onPressed: widget.onDone ?? () {},
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(widget.doneLabel),
              ),
            ),
          ),
        ]),
      ],
    );
  }
}
