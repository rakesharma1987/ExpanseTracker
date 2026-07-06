import 'package:uuid/uuid.dart';
import '../models/account_model.dart';
import '../repositories/account_repository.dart';
import 'base_viewmodel.dart';

class AccountViewModel extends BaseViewModel {
  final AccountRepository _repository;
  static const _uuid = Uuid();

  AccountViewModel({AccountRepository? repository})
      : _repository = repository ?? AccountRepository();

  List<AccountModel> _accounts = [];
  List<AccountModel> get accounts => _accounts;

  double get totalBalance =>
      _accounts.fold(0.0, (sum, a) => sum + a.balance);

  AccountModel? byId(String id) {
    for (final a in _accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  Map<String, AccountModel> get accountsById => {
        for (final a in _accounts) a.id: a,
      };

  Future<void> load() async {
    await runCatching(() async {
      _accounts = await _repository.getAll();
      return _accounts;
    });
  }

  Future<bool> addAccount({
    required String name,
    required String iconKey,
    required int colorValue,
    required double initialBalance,
  }) async {
    final result = await runCatching(() async {
      final account = AccountModel(
        id: _uuid.v4(),
        name: name,
        iconKey: iconKey,
        colorValue: colorValue,
        initialBalance: initialBalance,
        balance: initialBalance,
        createdAt: DateTime.now(),
      );
      await _repository.insert(account);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> updateAccount(AccountModel account) async {
    final result = await runCatching(() async {
      await _repository.update(account);
      await load();
      return true;
    });
    return result ?? false;
  }

  Future<bool> deleteAccount(String id) async {
    final result = await runCatching(() async {
      final txCount = await _repository.countTransactionsForAccount(id);
      if (txCount > 0) {
        throw Exception(
          'Cannot delete an account that has $txCount linked transaction(s). '
          'Delete or reassign those transactions first.',
        );
      }
      await _repository.delete(id);
      await load();
      return true;
    });
    return result ?? false;
  }

  /// Applies the balance impact of a transaction. Positive [delta] increases
  /// the account balance (income / money received), negative decreases it.
  Future<void> applyDelta(String accountId, double delta) async {
    await _repository.adjustBalance(accountId, delta);
    await load();
  }
}
