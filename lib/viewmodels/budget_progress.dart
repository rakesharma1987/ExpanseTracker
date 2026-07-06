import '../models/budget_model.dart';
import '../models/category_model.dart';

/// A budget joined with how much has actually been spent this period —
/// the shape the Budgets screen renders directly.
class BudgetProgress {
  final BudgetModel budget;
  final CategoryModel? category;
  final double spent;

  const BudgetProgress({
    required this.budget,
    required this.category,
    required this.spent,
  });

  double get remaining => budget.amount - spent;
  double get percentUsed =>
      budget.amount <= 0 ? 0 : (spent / budget.amount).clamp(0, 1.5);
  bool get isOverBudget => spent > budget.amount;
}
