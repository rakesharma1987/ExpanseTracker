import 'package:uuid/uuid.dart';
import '../core/utils/date_helper.dart';
import '../models/budget_model.dart';
import '../repositories/budget_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import 'base_viewmodel.dart';
import 'budget_progress.dart';

class BudgetViewModel extends BaseViewModel {
  final BudgetRepository _repository;
  final TransactionRepository _transactionRepository;
  final CategoryRepository _categoryRepository;
  static const _uuid = Uuid();

  BudgetViewModel({
    BudgetRepository? repository,
    TransactionRepository? transactionRepository,
    CategoryRepository? categoryRepository,
  })  : _repository = repository ?? BudgetRepository(),
        _transactionRepository = transactionRepository ?? TransactionRepository(),
        _categoryRepository = categoryRepository ?? CategoryRepository();

  int _month = DateTime.now().month;
  int _year = DateTime.now().year;
  int get month => _month;
  int get year => _year;

  List<BudgetProgress> _items = [];
  List<BudgetProgress> get items => _items;

  double get totalBudgeted =>
      _items.fold(0.0, (sum, i) => sum + i.budget.amount);
  double get totalSpent => _items.fold(0.0, (sum, i) => sum + i.spent);

  void setPeriod(int month, int year) {
    _month = month;
    _year = year;
    load();
  }

  Future<void> load() async {
    await runCatching(() async {
      final budgets = await _repository.getForMonth(_month, _year);
      final start = DateTime(_year, _month, 1);
      final end = DateHelper.endOfMonth(start);
      final results = <BudgetProgress>[];
      for (final budget in budgets) {
        final category = await _categoryRepository.getById(budget.categoryId);
        final spent = await _transactionRepository.sumForCategoryInRange(
          categoryId: budget.categoryId,
          start: start,
          end: end,
        );
        results.add(BudgetProgress(budget: budget, category: category, spent: spent));
      }
      _items = results;
      return _items;
    });
  }

  Future<bool> addOrUpdateBudget({
    String? existingId,
    required String categoryId,
    required double amount,
  }) async {
    final result = await runCatching(() async {
      final existing = await _repository.getForCategoryAndMonth(
        categoryId,
        _month,
        _year,
      );
      if (existing != null) {
        await _repository.update(existing.copyWith(amount: amount));
      } else {
        await _repository.insert(BudgetModel(
          id: _uuid.v4(),
          categoryId: categoryId,
          amount: amount,
          month: _month,
          year: _year,
          createdAt: DateTime.now(),
        ));
      }
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteBudget(String id) async {
    final result = await runCatching(() async {
      await _repository.delete(id);
      await load();
      return true;
    });
    return result ?? false;
  }
}
