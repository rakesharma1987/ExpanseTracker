import 'package:uuid/uuid.dart';
import '../core/utils/date_helper.dart';
import '../models/transaction_model.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';

/// Generates concrete transaction rows from recurring "templates" (a
/// transaction with `isRecurring = true`). Run once on app startup so the
/// user's recurring bills/income show up as real transactions without
/// needing a background job or push notifications.
class RecurringTransactionService {
  final TransactionRepository _transactionRepository;
  final AccountRepository _accountRepository;
  static const _uuid = Uuid();

  RecurringTransactionService({
    TransactionRepository? transactionRepository,
    AccountRepository? accountRepository,
  })  : _transactionRepository = transactionRepository ?? TransactionRepository(),
        _accountRepository = accountRepository ?? AccountRepository();

  Future<int> generateDueTransactions({DateTime? asOf}) async {
    final now = asOf ?? DateTime.now();
    final templates = await _transactionRepository.getActiveRecurringTemplates();
    var generatedCount = 0;

    for (final template in templates) {
      if (template.recurringFrequency == null) continue;

      final lastOccurrence =
          await _transactionRepository.getLastOccurrenceDate(template.id);
      var nextDate = lastOccurrence != null
          ? _advance(lastOccurrence, template.recurringFrequency!)
          : template.date;

      while (!nextDate.isAfter(now)) {
        if (template.recurringEndDate != null &&
            nextDate.isAfter(template.recurringEndDate!)) {
          break;
        }

        final occurrence = TransactionModel(
          id: _uuid.v4(),
          amount: template.amount,
          type: template.type,
          categoryId: template.categoryId,
          accountId: template.accountId,
          toAccountId: template.toAccountId,
          date: nextDate,
          note: template.note,
          isRecurring: false,
          parentRecurringId: template.id,
          createdAt: DateTime.now(),
        );

        await _transactionRepository.insert(occurrence);
        await _applyBalanceEffect(occurrence);
        generatedCount++;

        nextDate = _advance(nextDate, template.recurringFrequency!);
      }
    }

    return generatedCount;
  }

  DateTime _advance(DateTime date, RecurringFrequency frequency) {
    switch (frequency) {
      case RecurringFrequency.daily:
        return date.add(const Duration(days: 1));
      case RecurringFrequency.weekly:
        return date.add(const Duration(days: 7));
      case RecurringFrequency.monthly:
        return DateHelper.addMonthsSafe(date, 1);
      case RecurringFrequency.yearly:
        return DateHelper.addMonthsSafe(date, 12);
    }
  }

  Future<void> _applyBalanceEffect(TransactionModel t) async {
    switch (t.type) {
      case TransactionType.income:
        await _accountRepository.adjustBalance(t.accountId, t.amount);
        break;
      case TransactionType.expense:
        await _accountRepository.adjustBalance(t.accountId, -t.amount);
        break;
      case TransactionType.transfer:
        await _accountRepository.adjustBalance(t.accountId, -t.amount);
        if (t.toAccountId != null) {
          await _accountRepository.adjustBalance(t.toAccountId!, t.amount);
        }
        break;
    }
  }
}
