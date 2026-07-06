import 'package:uuid/uuid.dart';
import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import 'base_viewmodel.dart';

class CategoryViewModel extends BaseViewModel {
  final CategoryRepository _repository;
  static const _uuid = Uuid();

  CategoryViewModel({CategoryRepository? repository})
      : _repository = repository ?? CategoryRepository();

  List<CategoryModel> _categories = [];
  List<CategoryModel> get categories => _categories;

  List<CategoryModel> get expenseCategories =>
      _categories.where((c) => c.type == CategoryType.expense).toList();

  List<CategoryModel> get incomeCategories =>
      _categories.where((c) => c.type == CategoryType.income).toList();

  Map<String, CategoryModel> get categoriesById => {
        for (final c in _categories) c.id: c,
      };

  CategoryModel? byId(String? id) {
    if (id == null) return null;
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> load() async {
    await runCatching(() async {
      _categories = await _repository.getAll();
      return _categories;
    });
  }

  Future<bool> addCategory({
    required String name,
    required CategoryType type,
    required String iconKey,
    required int colorValue,
  }) async {
    final result = await runCatching(() async {
      final category = CategoryModel(
        id: _uuid.v4(),
        name: name,
        type: type,
        iconKey: iconKey,
        colorValue: colorValue,
      );
      await _repository.insert(category);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateCategory(CategoryModel category) async {
    final result = await runCatching(() async {
      await _repository.update(category);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteCategory(String id) async {
    final result = await runCatching(() async {
      final txCount = await _repository.countTransactionsForCategory(id);
      if (txCount > 0) {
        throw Exception(
          'Cannot delete a category used by $txCount transaction(s).',
        );
      }
      await _repository.delete(id);
      await load();
      return true;
    });
    return result ?? false;
  }
}
