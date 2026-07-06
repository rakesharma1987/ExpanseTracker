import '../core/utils/date_helper.dart';
import '../models/transaction_model.dart';
import '../repositories/transaction_repository.dart';
import 'base_viewmodel.dart';

class CategorySlice {
  final String categoryId;
  final double amount;
  const CategorySlice({required this.categoryId, required this.amount});
}

class MonthlyTrendPoint {
  final DateTime month;
  final double income;
  final double expense;
  const MonthlyTrendPoint({
    required this.month,
    required this.income,
    required this.expense,
  });
}

/// Drives the Reports screen: expense-by-category breakdown for a selected
/// month (pie chart) and an income-vs-expense trend for the last 6 months
/// (bar chart).
class ReportViewModel extends BaseViewModel {
  final TransactionRepository _repository;

  ReportViewModel({TransactionRepository? repository})
      : _repository = repository ?? TransactionRepository();

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime get selectedMonth => _selectedMonth;

  List<CategorySlice> expenseByCategory = [];
  List<CategorySlice> incomeByCategory = [];
  List<MonthlyTrendPoint> monthlyTrend = [];

  double get totalExpenseForMonth =>
      expenseByCategory.fold(0.0, (sum, s) => sum + s.amount);
  double get totalIncomeForMonth =>
      incomeByCategory.fold(0.0, (sum, s) => sum + s.amount);

  void setMonth(DateTime month) {
    _selectedMonth = DateTime(month.year, month.month, 1);
    load();
  }

  void shiftMonth(int delta) {
    setMonth(DateHelper.addMonthsSafe(_selectedMonth, delta));
  }

  Future<void> load() async {
    await runCatching(() async {
      final start = DateHelper.startOfMonth(_selectedMonth);
      final end = DateHelper.endOfMonth(_selectedMonth);

      final expenseMap = await _repository.sumByCategory(
        type: TransactionType.expense,
        start: start,
        end: end,
      );
      expenseByCategory = expenseMap.entries
          .map((e) => CategorySlice(categoryId: e.key, amount: e.value))
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      final incomeMap = await _repository.sumByCategory(
        type: TransactionType.income,
        start: start,
        end: end,
      );
      incomeByCategory = incomeMap.entries
          .map((e) => CategorySlice(categoryId: e.key, amount: e.value))
          .toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));

      final months = DateHelper.lastMonths(6, from: _selectedMonth);
      final trend = <MonthlyTrendPoint>[];
      for (final m in months) {
        final mStart = DateHelper.startOfMonth(m);
        final mEnd = DateHelper.endOfMonth(m);
        final income = await _repository.sumByType(
          TransactionType.income,
          start: mStart,
          end: mEnd,
        );
        final expense = await _repository.sumByType(
          TransactionType.expense,
          start: mStart,
          end: mEnd,
        );
        trend.add(MonthlyTrendPoint(month: m, income: income, expense: expense));
      }
      monthlyTrend = trend;
      return true;
    });
  }
}
