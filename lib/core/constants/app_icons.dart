import 'package:flutter/material.dart';

/// Central registry mapping a stable string key (stored in the database)
/// to a Material [IconData]. Storing keys instead of raw icon code points
/// keeps the DB stable across Flutter/icon-font upgrades.
class AppIcons {
  AppIcons._();

  static const Map<String, IconData> _icons = {
    // Category icons
    'restaurant': Icons.restaurant,
    'shopping_cart': Icons.shopping_cart,
    'directions_car': Icons.directions_car,
    'home': Icons.home,
    'movie': Icons.movie,
    'local_hospital': Icons.local_hospital,
    'school': Icons.school,
    'flight': Icons.flight,
    'sports_esports': Icons.sports_esports,
    'checkroom': Icons.checkroom,
    'pets': Icons.pets,
    'fitness_center': Icons.fitness_center,
    'phone_android': Icons.phone_android,
    'receipt_long': Icons.receipt_long,
    'card_giftcard': Icons.card_giftcard,
    'coffee': Icons.coffee,
    'work': Icons.work,
    'attach_money': Icons.attach_money,
    'trending_up': Icons.trending_up,
    'redeem': Icons.redeem,
    'savings': Icons.savings,
    'more_horiz': Icons.more_horiz,
    // Account icons
    'account_balance_wallet': Icons.account_balance_wallet,
    'account_balance': Icons.account_balance,
    'credit_card': Icons.credit_card,
    'payments': Icons.payments,
    'account_balance_outlined': Icons.account_balance_outlined,
  };

  static IconData resolve(String key) {
    return _icons[key] ?? Icons.category;
  }

  static List<String> get categoryIconKeys => [
        'restaurant',
        'shopping_cart',
        'directions_car',
        'home',
        'movie',
        'local_hospital',
        'school',
        'flight',
        'sports_esports',
        'checkroom',
        'pets',
        'fitness_center',
        'phone_android',
        'receipt_long',
        'card_giftcard',
        'coffee',
        'work',
        'attach_money',
        'trending_up',
        'redeem',
        'savings',
        'more_horiz',
      ];

  static List<String> get accountIconKeys => [
        'account_balance_wallet',
        'account_balance',
        'credit_card',
        'payments',
        'account_balance_outlined',
      ];
}
