import '../data/app_database.dart';
import '../data/db_constants.dart';
import '../data/sql_utils.dart';
import '../models/transaction_model.dart';

/// Optional filter set used by [TransactionRepository.getFiltered] and by
/// [TransactionViewModel] to drive the transaction list screen's UI filters.
class TransactionFilter {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? accountId;
  final String? categoryId;
  final TransactionType? type;
  final String? searchText;

  const TransactionFilter({
    this.startDate,
    this.endDate,
    this.accountId,
    this.categoryId,
    this.type,
    this.searchText,
  });

  bool get isEmpty =>
      startDate == null &&
      endDate == null &&
      accountId == null &&
      categoryId == null &&
      type == null &&
      (searchText == null || searchText!.isEmpty);
}

class TransactionRepository {
  final AppDatabase _appDb = AppDatabase.instance;

  Future<List<TransactionModel>> getAll({String orderBy = 'date DESC'}) async {
    final db = await _appDb.database;
    final rows = await db.query(DbConstants.tableTransactions, orderBy: orderBy);
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<TransactionModel?> getById(String id) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TransactionModel.fromMap(rows.first);
  }

  Future<List<TransactionModel>> getFiltered(TransactionFilter filter) async {
    final db = await _appDb.database;
    final where = <String>[];
    final args = <Object?>[];

    if (filter.startDate != null) {
      where.add('date >= ?');
      args.add(filter.startDate!.millisecondsSinceEpoch);
    }
    if (filter.endDate != null) {
      where.add('date <= ?');
      args.add(filter.endDate!.millisecondsSinceEpoch);
    }
    if (filter.accountId != null) {
      where.add('(account_id = ? OR to_account_id = ?)');
      args.add(filter.accountId);
      args.add(filter.accountId);
    }
    if (filter.categoryId != null) {
      where.add('category_id = ?');
      args.add(filter.categoryId);
    }
    if (filter.type != null) {
      where.add('type = ?');
      args.add(filter.type!.name);
    }
    if (filter.searchText != null && filter.searchText!.isNotEmpty) {
      where.add('note LIKE ?');
      args.add('%${filter.searchText}%');
    }

    final rows = await db.query(
      DbConstants.tableTransactions,
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: where.isEmpty ? null : args,
      orderBy: 'date DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<List<TransactionModel>> getRecent({int limit = 5}) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableTransactions,
      orderBy: 'date DESC, created_at DESC',
      limit: limit,
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<void> insert(TransactionModel transaction) async {
    final db = await _appDb.database;
    await db.insert(DbConstants.tableTransactions, transaction.toMap());
  }

  Future<void> update(TransactionModel transaction) async {
    final db = await _appDb.database;
    await db.update(
      DbConstants.tableTransactions,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDb.database;
    await db.delete(DbConstants.tableTransactions, where: 'id = ?', whereArgs: [id]);
  }

  /// Sum of amounts for a [type] within an inclusive date range.
  Future<double> sumByType(
    TransactionType type, {
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await _appDb.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM ${DbConstants.tableTransactions} '
      'WHERE type = ? AND date >= ? AND date <= ?',
      [type.name, start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );
    return SqlUtils.firstDoubleValue(result);
  }

  /// Expense total grouped by category within a date range. Returns a map
  /// of categoryId -> total spent, used by the reports pie chart and by
  /// budget progress calculations.
  Future<Map<String, double>> sumByCategory({
    required TransactionType type,
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await _appDb.database;
    final rows = await db.rawQuery(
      'SELECT category_id, SUM(amount) as total FROM ${DbConstants.tableTransactions} '
      'WHERE type = ? AND date >= ? AND date <= ? AND category_id IS NOT NULL '
      'GROUP BY category_id',
      [type.name, start.millisecondsSinceEpoch, end.millisecondsSinceEpoch],
    );
    final map = <String, double>{};
    for (final row in rows) {
      final catId = row['category_id'] as String?;
      if (catId == null) continue;
      map[catId] = (row['total'] as num).toDouble();
    }
    return map;
  }

  /// Spend total for a single category within a date range (used by budgets).
  Future<double> sumForCategoryInRange({
    required String categoryId,
    required DateTime start,
    required DateTime end,
  }) async {
    final db = await _appDb.database;
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM ${DbConstants.tableTransactions} '
      'WHERE category_id = ? AND type = ? AND date >= ? AND date <= ?',
      [
        categoryId,
        TransactionType.expense.name,
        start.millisecondsSinceEpoch,
        end.millisecondsSinceEpoch,
      ],
    );
    return SqlUtils.firstDoubleValue(result);
  }

  /// Fetches recurring "template" transactions (isRecurring = true) that are
  /// still active (no end date, or end date in the future).
  Future<List<TransactionModel>> getActiveRecurringTemplates() async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableTransactions,
      where: 'is_recurring = 1 AND parent_recurring_id IS NULL',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  /// Returns the most recent generated occurrence date for a given
  /// recurring template id (used to know where to resume generation).
  Future<DateTime?> getLastOccurrenceDate(String templateId) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableTransactions,
      where: 'parent_recurring_id = ?',
      whereArgs: [templateId],
      orderBy: 'date DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return TransactionModel.fromMap(rows.first).date;
  }
}
