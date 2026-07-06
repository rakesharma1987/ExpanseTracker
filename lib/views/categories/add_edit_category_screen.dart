import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_icons.dart';
import '../../models/category_model.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../widgets/icon_color_picker.dart';

class AddEditCategoryScreen extends StatefulWidget {
  final CategoryModel? category;
  final CategoryType initialType;

  const AddEditCategoryScreen({
    super.key,
    this.category,
    this.initialType = CategoryType.expense,
  });

  @override
  State<AddEditCategoryScreen> createState() => _AddEditCategoryScreenState();
}

class _AddEditCategoryScreenState extends State<AddEditCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late CategoryType _type;
  late String _iconKey;
  late int _colorValue;
  bool _saving = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    final category = widget.category;
    _nameController = TextEditingController(text: category?.name ?? '');
    _type = category?.type ?? widget.initialType;
    _iconKey = category?.iconKey ?? AppIcons.categoryIconKeys.first;
    _colorValue = category?.colorValue ?? AppColors.palette.first.value;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final viewModel = context.read<CategoryViewModel>();
    final name = _nameController.text.trim();

    bool success;
    if (_isEditing) {
      final updated = widget.category!.copyWith(
        name: name,
        type: _type,
        iconKey: _iconKey,
        colorValue: _colorValue,
      );
      success = await viewModel.updateCategory(updated);
    } else {
      success = await viewModel.addCategory(
        name: name,
        type: _type,
        iconKey: _iconKey,
        colorValue: _colorValue,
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
      appBar: AppBar(title: Text(_isEditing ? 'Edit Category' : 'New Category')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Category name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a category name' : null,
            ),
            const SizedBox(height: 16),
            SegmentedButton<CategoryType>(
              segments: const [
                ButtonSegment(value: CategoryType.expense, label: Text('Expense')),
                ButtonSegment(value: CategoryType.income, label: Text('Income')),
              ],
              selected: {_type},
              onSelectionChanged: (selection) => setState(() => _type = selection.first),
            ),
            const SizedBox(height: 20),
            IconColorPicker(
              iconKeys: AppIcons.categoryIconKeys,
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
                  : Text(_isEditing ? 'Save Changes' : 'Add Category'),
            ),
          ],
        ),
      ),
    );
  }
}
