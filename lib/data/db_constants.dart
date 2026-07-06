/// Table and column name constants shared between [AppDatabase] and the
/// repository layer, to avoid typo-prone magic strings scattered around.
class DbConstants {
  DbConstants._();

  static const String dbName = 'expense_tracker.db';
  static const int dbVersion = 1;

  static const String tableAccounts = 'accounts';
  static const String tableCategories = 'categories';
  static const String tableTransactions = 'transactions';
  static const String tableBudgets = 'budgets';
}
