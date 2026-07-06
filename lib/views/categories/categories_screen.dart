import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/category_model.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../widgets/category_icon_avatar.dart';
import '../../widgets/empty_state.dart';
import 'add_edit_category_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryViewModel>().load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text('This will remove "$name" permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final viewModel = context.read<CategoryViewModel>();
    final success = await viewModel.deleteCategory(id);
    if (!mounted) return;
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.errorMessage ?? 'Could not delete category')),
      );
    }
  }

  Widget _buildList(List<CategoryModel> categories) {
    if (categories.isEmpty) {
      return const EmptyState(
        icon: Icons.category_outlined,
        title: 'No categories yet',
        message: 'Add a category to start organizing transactions.',
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        // Extra clearance so the last row isn't hidden behind the FAB or
        // the bottom safe area (home indicator / gesture bar).
        MediaQuery.of(context).padding.bottom + 96,
      ),
      itemCount: categories.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (context, index) {
        final category = categories[index];
        return ListTile(
          leading: CategoryIconAvatar(
            iconKey: category.iconKey,
            colorValue: category.colorValue,
          ),
          title: Text(category.name),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(category.id, category.name),
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AddEditCategoryScreen(category: category),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CategoryViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [Tab(text: 'Expense'), Tab(text: 'Income')],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(viewModel.expenseCategories),
          _buildList(viewModel.incomeCategories),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddEditCategoryScreen(
              initialType:
                  _tabController.index == 0 ? CategoryType.expense : CategoryType.income,
            ),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
