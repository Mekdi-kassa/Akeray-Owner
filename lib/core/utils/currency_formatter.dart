import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat('#,##0.00', 'en_US');
  static final NumberFormat _compactFormatter = NumberFormat.compact();

  static String format(num? amount, {String symbol = 'ETB'}) {
    if (amount == null) return '0.00 $symbol';
    return '${_formatter.format(amount)} $symbol';
  }

  static String formatCompact(num? amount, {String symbol = 'ETB'}) {
    if (amount == null) return '0 $symbol';
    return '${_compactFormatter.format(amount)} $symbol';
  }
}
