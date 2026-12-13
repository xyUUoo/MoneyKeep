/// 金额工具：分单位整数 <-> 展示字符串
library;

/// 分 -> "1,234.56"（无货币符号，供拼接展示）
String formatCents(int cents) {
  final isNegative = cents < 0;
  final abs = cents.abs();
  final yuan = abs ~/ 100;
  final fen = abs % 100;
  final yuanStr = _thousandsSeparated(yuan.toString());
  return '${isNegative ? '-' : ''}$yuanStr.${fen.toString().padLeft(2, '0')}';
}

/// 分 -> "¥1,234.56"
String formatCentsWithSymbol(int cents) => '¥${formatCents(cents)}';

/// 金额展示（输入过程中：raw 如 "12." 时保持小数点，避免跳动）
String displayFromRaw(String raw) => '¥$raw';

String _thousandsSeparated(String digits) {
  if (digits.length <= 3) {
    return digits;
  }
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// 输入字符串 -> 分（"12" -> 1200；"12.3" -> 1230；"12.34" -> 1234）
int centsFromRaw(String raw) {
  if (raw.isEmpty) {
    return 0;
  }
  final dot = raw.indexOf('.');
  if (dot == -1) {
    return int.parse(raw) * 100;
  }
  final intPart = raw.substring(0, dot);
  final decPart = raw.substring(dot + 1);
  final yuan = intPart.isEmpty ? 0 : int.parse(intPart);
  var fen = 0;
  if (decPart.isNotEmpty) {
    final dec = int.parse(decPart);
    fen = decPart.length == 1 ? dec * 10 : dec;
  }
  return yuan * 100 + fen;
}
