import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_helper.dart';
import '../../viewmodels/budget_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../widgets/budget_progress_tile.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_budget_sheet.dart';

class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryViewModel>().load();
      context.read<BudgetViewModel>().load();
    });
  }

  void _shiftMonth(int delta) {
    final viewModel = context.read<BudgetViewModel>();
    final current = DateTime(viewModel.year, viewModel.month, 1);
    final next = DateHelper.addMonthsSafe(current, delta);
    viewModel.setPeriod(next.month, next.year);
  }

  Future<void> _openBudgetSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddEditBudgetSheet(),
    );
  }

  Future<void> _confirmDelete(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete budget?'),
        content: const Text('This will remove this category\'s budget for the month.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<BudgetViewModel>().deleteBudget(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BudgetViewModel>();
    final monthLabel = DateHelper.monthYear.format(DateTime(viewModel.year, viewModel.month, 1));

    return Scaffold(
      appBar: AppBar(title: const Text('Budgets')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shiftMonth(-1),
                ),
                Text(monthLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shiftMonth(1),
                ),
              ],
            ),
          ),
          if (viewModel.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Budgeted: ${CurrencyFormatter.format(viewModel.totalBudgeted)}'),
                  Text('Spent: ${CurrencyFormatter.format(viewModel.totalSpent)}'),
                ],
              ),
            ),
          Expanded(
            child: viewModel.items.isEmpty
                ? const EmptyState(
                    icon: Icons.pie_chart_outline,
                    title: 'No budgets set for this month',
                    message: 'Tap + to set a spending limit for a category.',
                  )
                : ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      MediaQuery.of(context).padding.bottom + 96,
                    ),
                    itemCount: viewModel.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final progress = viewModel.items[index];
                      return GestureDetector(
                        onLongPress: () => _confirmDelete(progress.budget.id),
                        child: BudgetProgressTile(
                          progress: progress,
                          onTap: () => showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (_) => AddEditBudgetSheet(budget: progress.budget),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openBudgetSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}
