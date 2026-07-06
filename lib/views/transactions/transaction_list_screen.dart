import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/date_helper.dart';
import '../../models/transaction_model.dart';
import '../../repositories/transaction_repository.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/transaction_tile.dart';
import 'add_edit_transaction_screen.dart';
import 'transaction_filter_sheet.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TransactionViewModel>().load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openFilters() async {
    final viewModel = context.read<TransactionViewModel>();
    final result = await showModalBottomSheet<TransactionFilter>(
      context: context,
      isScrollControlled: true,
      builder: (_) => TransactionFilterSheet(current: viewModel.filter),
    );
    if (result != null) {
      await viewModel.applyFilter(result);
    }
  }

  void _search(String text) {
    final viewModel = context.read<TransactionViewModel>();
    final current = viewModel.filter;
    viewModel.applyFilter(TransactionFilter(
      startDate: current.startDate,
      endDate: current.endDate,
      accountId: current.accountId,
      categoryId: current.categoryId,
      type: current.type,
      searchText: text,
    ));
  }

  Map<String, List<TransactionModel>> _groupByDay(List<TransactionModel> items) {
    final map = <String, List<TransactionModel>>{};
    for (final t in items) {
      final key = DateHelper.isoDate.format(t.date);
      map.putIfAbsent(key, () => []).add(t);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final transactionVm = context.watch<TransactionViewModel>();
    final accounts = context.watch<AccountViewModel>();
    final categories = context.watch<CategoryViewModel>();
    final grouped = _groupByDay(transactionVm.transactions);
    final dayKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: Icon(
              transactionVm.filter.isEmpty ? Icons.filter_list : Icons.filter_alt,
            ),
            onPressed: _openFilters,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: const InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: transactionVm.transactions.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions found',
                    message: 'Try adjusting your filters or add a new transaction.',
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      MediaQuery.of(context).padding.bottom + 96,
                    ),
                    itemCount: dayKeys.length,
                    itemBuilder: (context, index) {
                      final key = dayKeys[index];
                      final dayTransactions = grouped[key]!;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8, top: 12),
                            child: Text(
                              DateHelper.relativeLabel(dayTransactions.first.date),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Column(
                                children: dayTransactions.map((t) {
                                  return TransactionTile(
                                    transaction: t,
                                    category: categories.byId(t.categoryId),
                                    account: accounts.byId(t.accountId),
                                    toAccount: accounts.byId(t.toAccountId ?? ''),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AddEditTransactionScreen(transaction: t),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
