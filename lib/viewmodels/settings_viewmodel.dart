import 'package:flutter/material.dart';
import '../core/utils/currency_formatter.dart';

/// App-wide preferences. Kept in memory for this build; swap the setters to
/// persist via shared_preferences if you want settings to survive reinstall
/// (balances/transactions already persist through the SQLite database).
class SettingsViewModel extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  static const currencyOptions = <String, String>{
    '₹': 'Indian Rupee (₹)',
    '\$': 'US Dollar (\$)',
    '€': 'Euro (€)',
    '£': 'British Pound (£)',
    '¥': 'Japanese Yen (¥)',
  };

  String _currencySymbol = '₹';
  String get currencySymbol => _currencySymbol;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setCurrency(String symbol) {
    _currencySymbol = symbol;
    CurrencyFormatter.symbol = symbol;
    notifyListeners();
  }
}
