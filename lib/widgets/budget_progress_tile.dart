import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../viewmodels/budget_progress.dart';
import 'category_icon_avatar.dart';

class BudgetProgressTile extends StatelessWidget {
  final BudgetProgress progress;
  final VoidCallback? onTap;

  const BudgetProgressTile({super.key, required this.progress, this.onTap});

  @override
  Widget build(BuildContext context) {
    final category = progress.category;
    final barColor = progress.isOverBudget ? AppColors.expense : AppColors.primary;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CategoryIconAvatar(
                    iconKey: category?.iconKey ?? 'more_horiz',
                    colorValue: category?.colorValue ?? 0xFF6B7280,
                    size: 36,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      category?.name ?? 'Unknown category',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    '${CurrencyFormatter.format(progress.spent)} / ${CurrencyFormatter.format(progress.budget.amount)}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.percentUsed > 1 ? 1 : progress.percentUsed.toDouble(),
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(barColor),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                progress.isOverBudget
                    ? 'Over budget by ${CurrencyFormatter.format(progress.spent - progress.budget.amount)}'
                    : '${CurrencyFormatter.format(progress.remaining)} remaining',
                style: TextStyle(
                  fontSize: 12,
                  color: progress.isOverBudget ? AppColors.expense : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
