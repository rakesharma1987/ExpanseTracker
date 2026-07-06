import '../data/app_database.dart';
import '../data/db_constants.dart';
import '../data/sql_utils.dart';
import '../models/account_model.dart';

class AccountRepository {
  final AppDatabase _appDb = AppDatabase.instance;

  Future<List<AccountModel>> getAll() async {
    final db = await _appDb.database;
    final rows = await db.query(DbConstants.tableAccounts, orderBy: 'created_at ASC');
    return rows.map(AccountModel.fromMap).toList();
  }

  Future<AccountModel?> getById(String id) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableAccounts,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AccountModel.fromMap(rows.first);
  }

  Future<void> insert(AccountModel account) async {
    final db = await _appDb.database;
    await db.insert(DbConstants.tableAccounts, account.toMap());
  }

  Future<void> update(AccountModel account) async {
    final db = await _appDb.database;
    await db.update(
      DbConstants.tableAccounts,
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  /// Adjusts a single account's balance by [delta] (can be negative).
  Future<void> adjustBalance(String accountId, double delta) async {
    final db = await _appDb.database;
    await db.rawUpdate(
      'UPDATE ${DbConstants.tableAccounts} SET balance = balance + ? WHERE id = ?',
      [delta, accountId],
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDb.database;
    await db.delete(DbConstants.tableAccounts, where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalBalance() async {
    final db = await _appDb.database;
    final result = await db.rawQuery(
      'SELECT SUM(balance) as total FROM ${DbConstants.tableAccounts}',
    );
    final total = result.first['total'];
    return total == null ? 0.0 : (total as num).toDouble();
  }

  Future<int> countTransactionsForAccount(String accountId) async {
    final db = await _appDb.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM ${DbConstants.tableTransactions} WHERE account_id = ? OR to_account_id = ?',
      [accountId, accountId],
    );
    return SqlUtils.firstIntValue(result) ?? 0;
  }
}
