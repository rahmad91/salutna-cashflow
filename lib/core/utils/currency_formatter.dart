import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String format(double amount) => _idrFormat.format(amount);

  static String formatSigned(double amount, {required bool isIncome}) {
    final prefix = isIncome ? '+' : '-';
    return '$prefix${_idrFormat.format(amount.abs())}';
  }

  static String formatCompact(double amount) {
    final abs = amount.abs();
    final sign = amount < 0 ? '-' : '';
    if (abs >= 1000000000) {
      return '${sign}Rp ${(abs / 1000000000).toStringAsFixed(1)} M';
    }
    if (abs >= 1000000) {
      return '${sign}Rp ${(abs / 1000000).toStringAsFixed(1)} jt';
    }
    if (abs >= 1000) {
      return '${sign}Rp ${(abs / 1000).toStringAsFixed(0)} rb';
    }
    return '${sign}Rp ${abs.toStringAsFixed(0)}';
  }
}
