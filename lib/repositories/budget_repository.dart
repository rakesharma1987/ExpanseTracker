import '../data/app_database.dart';
import '../data/db_constants.dart';
import '../models/budget_model.dart';

class BudgetRepository {
  final AppDatabase _appDb = AppDatabase.instance;

  Future<List<BudgetModel>> getForMonth(int month, int year) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableBudgets,
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    return rows.map(BudgetModel.fromMap).toList();
  }

  Future<BudgetModel?> getForCategoryAndMonth(
    String categoryId,
    int month,
    int year,
  ) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableBudgets,
      where: 'category_id = ? AND month = ? AND year = ?',
      whereArgs: [categoryId, month, year],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BudgetModel.fromMap(rows.first);
  }

  Future<void> insert(BudgetModel budget) async {
    final db = await _appDb.database;
    await db.insert(DbConstants.tableBudgets, budget.toMap());
  }

  Future<void> update(BudgetModel budget) async {
    final db = await _appDb.database;
    await db.update(
      DbConstants.tableBudgets,
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDb.database;
    await db.delete(DbConstants.tableBudgets, where: 'id = ?', whereArgs: [id]);
  }
}
