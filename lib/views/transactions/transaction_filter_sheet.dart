import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/date_helper.dart';
import '../../models/transaction_model.dart';
import '../../repositories/transaction_repository.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../widgets/outlined_date_field.dart';

class TransactionFilterSheet extends StatefulWidget {
  final TransactionFilter current;
  const TransactionFilterSheet({super.key, required this.current});

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  DateTime? _start;
  DateTime? _end;
  String? _accountId;
  String? _categoryId;
  TransactionType? _type;

  @override
  void initState() {
    super.initState();
    _start = widget.current.startDate;
    _end = widget.current.endDate;
    _accountId = widget.current.accountId;
    _categoryId = widget.current.categoryId;
    _type = widget.current.type;
  }

  Future<void> _pickRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
      initialDateRange: _start != null && _end != null
          ? DateTimeRange(start: _start!, end: _end!)
          : null,
    );
    if (range != null) {
      setState(() {
        _start = DateHelper.startOfDay(range.start);
        _end = DateHelper.endOfDay(range.end);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<AccountViewModel>().accounts;
    final categories = context.watch<CategoryViewModel>().categories;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            MediaQuery.of(context).padding.bottom +
            16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Filter Transactions',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _start = null;
                      _end = null;
                      _accountId = null;
                      _categoryId = null;
                      _type = null;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedDateField(
              label: 'Date range',
              valueText: _start != null && _end != null
                  ? '${DateHelper.dayMonth.format(_start!)} - ${DateHelper.dayMonthYear.format(_end!)}'
                  : 'All time',
              onTap: _pickRange,
              trailing: const Icon(Icons.date_range),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TransactionType?>(
              value: _type,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: null, child: Text('All types')),
                DropdownMenuItem(value: TransactionType.income, child: Text('Income')),
                DropdownMenuItem(value: TransactionType.expense, child: Text('Expense')),
                DropdownMenuItem(value: TransactionType.transfer, child: Text('Transfer')),
              ],
              onChanged: (value) => setState(() => _type = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: accounts.any((a) => a.id == _accountId) ? _accountId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Account'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All accounts')),
                ...accounts.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))),
              ],
              onChanged: (value) => setState(() => _accountId = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: categories.any((c) => c.id == _categoryId) ? _categoryId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All categories')),
                ...categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(TransactionFilter(
                  startDate: _start,
                  endDate: _end,
                  accountId: _accountId,
                  categoryId: _categoryId,
                  type: _type,
                  searchText: widget.current.searchText,
                ));
              },
              child: const Text('Apply Filters'),
            ),
          ],
        ),
      ),
    );
  }
}
