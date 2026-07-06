import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_helper.dart';
import '../../models/category_model.dart';
import '../../models/transaction_model.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/transaction_viewmodel.dart';
import '../../widgets/category_icon_avatar.dart';
import '../../widgets/outlined_date_field.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionModel? transaction;
  const AddEditTransactionScreen({super.key, this.transaction});

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  late TransactionType _type;
  String? _categoryId;
  String? _accountId;
  String? _toAccountId;
  late DateTime _date;
  bool _isRecurring = false;
  RecurringFrequency _frequency = RecurringFrequency.monthly;
  DateTime? _recurringEndDate;
  bool _saving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    _amountController = TextEditingController(
      text: t != null ? t.amount.toStringAsFixed(2) : '',
    );
    _noteController = TextEditingController(text: t?.note ?? '');
    _type = t?.type ?? TransactionType.expense;
    _categoryId = t?.categoryId;
    _accountId = t?.accountId;
    _toAccountId = t?.toAccountId;
    _date = t?.date ?? DateTime.now();
    _isRecurring = t?.isRecurring ?? false;
    _frequency = t?.recurringFrequency ?? RecurringFrequency.monthly;
    _recurringEndDate = t?.recurringEndDate;

    WidgetsBinding.instance.addPostFrameCallback((_) => _initDefaults());
  }

  void _initDefaults() {
    final accounts = context.read<AccountViewModel>().accounts;
    final categories = context.read<CategoryViewModel>();
    setState(() {
      _accountId ??= accounts.isNotEmpty ? accounts.first.id : null;
      if (_type != TransactionType.transfer) {
        final list = _type == TransactionType.expense
            ? categories.expenseCategories
            : categories.incomeCategories;
        _categoryId ??= list.isNotEmpty ? list.first.id : null;
      }
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickRecurringEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _recurringEndDate ?? _date.add(const Duration(days: 365)),
      firstDate: _date,
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _recurringEndDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_accountId == null) return;
    if (_type == TransactionType.transfer && _toAccountId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a destination account')));
      return;
    }
    if (_type == TransactionType.transfer && _toAccountId == _accountId) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Source and destination must differ')));
      return;
    }

    setState(() => _saving = true);
    final viewModel = context.read<TransactionViewModel>();
    final amount = double.parse(_amountController.text.trim());
    final note = _noteController.text.trim();

    bool success;
    if (_isEditing) {
      final original = widget.transaction!;
      final updated = original.copyWith(
        amount: amount,
        type: _type,
        categoryId: _type == TransactionType.transfer ? null : _categoryId,
        accountId: _accountId!,
        toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
        date: _date,
        note: note.isEmpty ? null : note,
        isRecurring: _isRecurring,
        recurringFrequency: _isRecurring ? _frequency : null,
        recurringEndDate: _isRecurring ? _recurringEndDate : null,
        clearToAccount: _type != TransactionType.transfer,
        clearCategory: _type == TransactionType.transfer,
      );
      success = await viewModel.updateTransaction(original, updated);
    } else {
      success = await viewModel.addTransaction(
        amount: amount,
        type: _type,
        categoryId: _categoryId,
        accountId: _accountId!,
        toAccountId: _toAccountId,
        date: _date,
        note: note.isEmpty ? null : note,
        isRecurring: _isRecurring,
        recurringFrequency: _isRecurring ? _frequency : null,
        recurringEndDate: _isRecurring ? _recurringEndDate : null,
      );
    }

    if (!mounted) return;
    if (success) {
      await context.read<AccountViewModel>().load();
    }
    setState(() => _saving = false);

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'Something went wrong')),
      );
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final viewModel = context.read<TransactionViewModel>();
    final success = await viewModel.deleteTransaction(widget.transaction!);
    if (!mounted) return;
    if (success) {
      await context.read<AccountViewModel>().load();
      if (!mounted) return;
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<AccountViewModel>().accounts;
    final categoryVm = context.watch<CategoryViewModel>();
    final categories = _type == TransactionType.expense
        ? categoryVm.expenseCategories
        : categoryVm.incomeCategories;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Transaction' : 'New Transaction'),
        actions: [
          if (_isEditing)
            IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.expense, label: Text('Expense')),
                ButtonSegment(value: TransactionType.income, label: Text('Income')),
                ButtonSegment(value: TransactionType.transfer, label: Text('Transfer')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) {
                setState(() {
                  _type = selection.first;
                  _categoryId = null;
                  _initDefaults();
                });
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '  ',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Enter an amount';
                final parsed = double.tryParse(v.trim());
                if (parsed == null || parsed <= 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (_type != TransactionType.transfer) ...[
              DropdownButtonFormField<String>(
                value: categories.any((c) => c.id == _categoryId) ? _categoryId : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories
                    .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Row(
                            children: [
                              CategoryIconAvatar(
                                iconKey: c.iconKey,
                                colorValue: c.colorValue,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(c.name, overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _categoryId = value),
                validator: (v) => v == null ? 'Select a category' : null,
              ),
              const SizedBox(height: 16),
            ],
            DropdownButtonFormField<String>(
              value: accounts.any((a) => a.id == _accountId) ? _accountId : null,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: _type == TransactionType.transfer ? 'From account' : 'Account',
              ),
              items: accounts
                  .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                  .toList(),
              onChanged: (value) => setState(() => _accountId = value),
              validator: (v) => v == null ? 'Select an account' : null,
            ),
            if (_type == TransactionType.transfer) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: accounts.any((a) => a.id == _toAccountId) ? _toAccountId : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'To account'),
                items: accounts
                    .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                    .toList(),
                onChanged: (value) => setState(() => _toAccountId = value),
                validator: (v) => v == null ? 'Select a destination account' : null,
              ),
            ],
            const SizedBox(height: 16),
            OutlinedDateField(
              label: 'Date',
              valueText: DateHelper.dayMonthYear.format(_date),
              onTap: _pickDate,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
              maxLines: 2,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Repeat this transaction'),
              subtitle: const Text('Automatically create future occurrences'),
              value: _isRecurring,
              onChanged: (value) => setState(() => _isRecurring = value),
            ),
            if (_isRecurring) ...[
              DropdownButtonFormField<RecurringFrequency>(
                value: _frequency,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Frequency'),
                items: RecurringFrequency.values
                    .map((f) => DropdownMenuItem(value: f, child: Text(f.label)))
                    .toList(),
                onChanged: (value) => setState(() => _frequency = value ?? _frequency),
              ),
              const SizedBox(height: 16),
              OutlinedDateField(
                label: 'End date (optional)',
                valueText: _recurringEndDate != null
                    ? DateHelper.dayMonthYear.format(_recurringEndDate!)
                    : 'Never',
                onTap: _pickRecurringEndDate,
                trailing: _recurringEndDate != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => setState(() => _recurringEndDate = null),
                          ),
                          const Icon(Icons.calendar_today_outlined),
                        ],
                      )
                    : null,
              ),
            ],
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _type == TransactionType.expense
                    ? AppColors.expense
                    : (_type == TransactionType.income
                        ? AppColors.income
                        : AppColors.transfer),
              ),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isEditing ? 'Save Changes' : 'Add Transaction'),
            ),
          ],
        ),
      ),
    );
  }
}
