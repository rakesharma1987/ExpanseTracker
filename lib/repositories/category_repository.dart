import '../data/app_database.dart';
import '../data/db_constants.dart';
import '../data/sql_utils.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final AppDatabase _appDb = AppDatabase.instance;

  Future<List<CategoryModel>> getAll() async {
    final db = await _appDb.database;
    final rows = await db.query(DbConstants.tableCategories, orderBy: 'name ASC');
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<List<CategoryModel>> getByType(CategoryType type) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableCategories,
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'name ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<CategoryModel?> getById(String id) async {
    final db = await _appDb.database;
    final rows = await db.query(
      DbConstants.tableCategories,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return CategoryModel.fromMap(rows.first);
  }

  Future<void> insert(CategoryModel category) async {
    final db = await _appDb.database;
    await db.insert(DbConstants.tableCategories, category.toMap());
  }

  Future<void> update(CategoryModel category) async {
    final db = await _appDb.database;
    await db.update(
      DbConstants.tableCategories,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _appDb.database;
    await db.delete(DbConstants.tableCategories, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countTransactionsForCategory(String categoryId) async {
    final db = await _appDb.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as cnt FROM ${DbConstants.tableTransactions} WHERE category_id = ?',
      [categoryId],
    );
    return SqlUtils.firstIntValue(result) ?? 0;
  }
}
