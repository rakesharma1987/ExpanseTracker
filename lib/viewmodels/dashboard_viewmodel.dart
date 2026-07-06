import '../core/utils/date_helper.dart';
import '../models/transaction_model.dart';
import '../repositories/account_repository.dart';
import '../repositories/transaction_repository.dart';
import 'base_viewmodel.dart';

/// Aggregates the numbers shown on the Dashboard home screen: total
/// balance across accounts, this month's income/expense, and a short
/// list of the most recent transactions.
class DashboardViewModel extends BaseViewModel {
  final AccountRepository _accountRepository;
  final TransactionRepository _transactionRepository;

  DashboardViewModel({
    AccountRepository? accountRepository,
    TransactionRepository? transactionRepository,
  })  : _accountRepository = accountRepository ?? AccountRepository(),
        _transactionRepository = transactionRepository ?? TransactionRepository();

  double totalBalance = 0;
  double monthlyIncome = 0;
  double monthlyExpense = 0;
  List<TransactionModel> recentTransactions = [];

  double get monthlyNet => monthlyIncome - monthlyExpense;

  Future<void> load() async {
    await runCatching(() async {
      final now = DateTime.now();
      final start = DateHelper.startOfMonth(now);
      final end = DateHelper.endOfMonth(now);

      totalBalance = await _accountRepository.getTotalBalance();
      monthlyIncome = await _transactionRepository.sumByType(
        TransactionType.income,
        start: start,
        end: end,
      );
      monthlyExpense = await _transactionRepository.sumByType(
        TransactionType.expense,
        start: start,
        end: end,
      );
      recentTransactions = await _transactionRepository.getRecent(limit: 6);
      return true;
    });
  }
}
