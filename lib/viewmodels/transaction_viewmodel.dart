import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import 'base_viewmodel.dart';

/// Owns the transaction list plus all the business logic for keeping
/// account balances consistent whenever a transaction is added, edited,
/// or removed (including transfers, which touch two accounts at once).
class TransactionViewModel extends BaseViewModel {
  final TransactionRepository _repository;
  final AccountRepository _accountRepository;
  static const _uuid = Uuid();

  TransactionViewModel({
    TransactionRepository? repository,
    AccountRepository? accountRepository,
  })  : _repository = repository ?? TransactionRepository(),
        _accountRepository = accountRepository ?? AccountRepository();

  List<TransactionModel> _transactions = [];
  List<TransactionModel> get transactions => _transactions;

  TransactionFilter _filter = const TransactionFilter();
  TransactionFilter get filter => _filter;

  Future<void> load({TransactionFilter? filter}) async {
    if (filter != null) _filter = filter;
    await runCatching(() async {
      _transactions = _filter.isEmpty
          ? await _repository.getAll()
          : await _repository.getFiltered(_filter);
      return _transactions;
    });
  }

  Future<void> applyFilter(TransactionFilter filter) => load(filter: filter);

  Future<void> clearFilter() => load(filter: const TransactionFilter());

  Future<List<TransactionModel>> recent({int limit = 5}) {
    return _repository.getRecent(limit: limit);
  }

  Future<bool> addTransaction({
    required double amount,
    required TransactionType type,
    String? categoryId,
    required String accountId,
    String? toAccountId,
    required DateTime date,
    String? note,
    bool isRecurring = false,
    RecurringFrequency? recurringFrequency,
    DateTime? recurringEndDate,
  }) async {
    final result = await runCatching(() async {
      final transaction = TransactionModel(
        id: _uuid.v4(),
        amount: amount,
        type: type,
        categoryId: type == TransactionType.transfer ? null : categoryId,
        accountId: accountId,
        toAccountId: type == TransactionType.transfer ? toAccountId : null,
        date: date,
        note: note,
        isRecurring: isRecurring,
        recurringFrequency: isRecurring ? recurringFrequency : null,
        recurringEndDate: isRecurring ? recurringEndDate : null,
        createdAt: DateTime.now(),
      );
      await _repository.insert(transaction);
      await _applyBalanceEffect(transaction, sign: 1);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateTransaction(
    TransactionModel original,
    TransactionModel updated,
  ) async {
    final result = await runCatching(() async {
      // Revert the old transaction's effect on account balances, then
      // apply the new one. This correctly handles amount/account/type edits.
      await _applyBalanceEffect(original, sign: -1);
      await _repository.update(updated);
      await _applyBalanceEffect(updated, sign: 1);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteTransaction(TransactionModel transaction) async {
    final result = await runCatching(() async {
      await _applyBalanceEffect(transaction, sign: -1);
      await _repository.delete(transaction.id);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<void> _applyBalanceEffect(
    TransactionModel t, {
    required int sign,
  }) async {
    switch (t.type) {
      case TransactionType.income:
        await _accountRepository.adjustBalance(t.accountId, t.amount * sign);
        break;
      case TransactionType.expense:
        await _accountRepository.adjustBalance(t.accountId, -t.amount * sign);
        break;
      case TransactionType.transfer:
        await _accountRepository.adjustBalance(t.accountId, -t.amount * sign);
        if (t.toAccountId != null) {
          await _accountRepository.adjustBalance(t.toAccountId!, t.amount * sign);
        }
        break;
    }
  }
}
