import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_helper.dart';
import '../models/account_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import 'category_icon_avatar.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;
  final AccountModel? account;
  final AccountModel? toAccount;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    required this.category,
    required this.account,
    this.toAccount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.type == TransactionType.expense;
    final isTransfer = transaction.type == TransactionType.transfer;

    final amountColor = isTransfer
        ? AppColors.transfer
        : (isExpense ? AppColors.expense : AppColors.income);

    final title = isTransfer
        ? '${account?.name ?? 'Account'} → ${toAccount?.name ?? 'Account'}'
        : (category?.name ?? 'Uncategorized');

    final subtitleParts = <String>[
      DateHelper.relativeLabel(transaction.date),
      if (!isTransfer) account?.name ?? '',
      if (transaction.note != null && transaction.note!.isNotEmpty)
        transaction.note!,
    ].where((s) => s.isNotEmpty).toList();

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      leading: isTransfer
          ? const CategoryIconAvatar(
              iconKey: 'account_balance_wallet',
              colorValue: 0xFF3B6FD6,
            )
          : CategoryIconAvatar(
              iconKey: category?.iconKey ?? 'more_horiz',
              colorValue: category?.colorValue ?? 0xFF6B7280,
            ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        subtitleParts.join(' • '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            isTransfer
                ? CurrencyFormatter.format(transaction.amount)
                : CurrencyFormatter.formatSigned(transaction.amount, isExpense: isExpense),
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (transaction.isRecurring)
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.repeat, size: 14, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}
