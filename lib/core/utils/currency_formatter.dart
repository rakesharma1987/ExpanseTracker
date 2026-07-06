import 'package:intl/intl.dart';

/// Formats amounts using the currency symbol chosen in Settings.
/// Kept as a lightweight static helper (fed by SettingsViewModel) rather
/// than a Provider dependency, since it's used inside many leaf widgets.
class CurrencyFormatter {
  CurrencyFormatter._();

  static String symbol = '₹'; // Rupee sign by default

  static NumberFormat get _format => NumberFormat.currency(
        locale: 'en_US',
        symbol: symbol,
        decimalDigits: 2,
      );

  static String format(double amount) => _format.format(amount);

  static String formatSigned(double amount, {required bool isExpense}) {
    final prefix = isExpense ? '-' : '+';
    return '$prefix${_format.format(amount.abs())}';
  }

  static String formatCompact(double amount) {
    return NumberFormat.compactCurrency(
      locale: 'en_US',
      symbol: symbol,
      decimalDigits: 1,
    ).format(amount);
  }
}
