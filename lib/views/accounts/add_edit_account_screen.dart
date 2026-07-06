import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_icons.dart';
import '../../models/account_model.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../widgets/icon_color_picker.dart';

class AddEditAccountScreen extends StatefulWidget {
  final AccountModel? account;
  const AddEditAccountScreen({super.key, this.account});

  @override
  State<AddEditAccountScreen> createState() => _AddEditAccountScreenState();
}

class _AddEditAccountScreenState extends State<AddEditAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _balanceController;
  late String _iconKey;
  late int _colorValue;
  bool _saving = false;

  bool get _isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();
    final account = widget.account;
    _nameController = TextEditingController(text: account?.name ?? '');
    _balanceController = TextEditingController(
      text: account != null ? account.initialBalance.toStringAsFixed(2) : '',
    );
    _iconKey = account?.iconKey ?? AppIcons.accountIconKeys.first;
    _colorValue = account?.colorValue ?? AppColors.palette.first.value;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final viewModel = context.read<AccountViewModel>();
    final name = _nameController.text.trim();
    final balance = double.tryParse(_balanceController.text.trim()) ?? 0;

    bool success;
    if (_isEditing) {
      final updated = widget.account!.copyWith(
        name: name,
        iconKey: _iconKey,
        colorValue: _colorValue,
      );
      success = await viewModel.updateAccount(updated);
    } else {
      success = await viewModel.addAccount(
        name: name,
        iconKey: _iconKey,
        colorValue: _colorValue,
        initialBalance: balance,
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Account' : 'New Account')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Account name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter an account name' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _balanceController,
              enabled: !_isEditing,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Opening balance',
                helperText: _isEditing
                    ? 'Opening balance can\'t be changed once transactions exist.'
                    : null,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return null;
                return double.tryParse(v.trim()) == null ? 'Enter a valid number' : null;
              },
            ),
            const SizedBox(height: 20),
            IconColorPicker(
              iconKeys: AppIcons.accountIconKeys,
              selectedIconKey: _iconKey,
              selectedColorValue: _colorValue,
              onIconSelected: (key) => setState(() => _iconKey = key),
              onColorSelected: (value) => setState(() => _colorValue = value),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isEditing ? 'Save Changes' : 'Add Account'),
            ),
          ],
        ),
      ),
    );
  }
}
