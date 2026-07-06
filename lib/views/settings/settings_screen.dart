import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/utils/csv_exporter.dart';
import '../../repositories/transaction_repository.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/settings_viewmodel.dart';
import '../accounts/accounts_screen.dart';
import '../categories/categories_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _export(BuildContext context) async {
    final transactions = await TransactionRepository().getAll();
    final accountsById = context.read<AccountViewModel>().accountsById;
    final categoriesById = context.read<CategoryViewModel>().categoriesById;
    await CsvExporter.exportTransactions(
      transactions: transactions,
      accountsById: accountsById,
      categoriesById: categoriesById,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        children: [
          const _SectionHeader('Organize'),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Accounts'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AccountsScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Categories'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CategoriesScreen()),
            ),
          ),
          const Divider(),
          const _SectionHeader('Preferences'),
          ListTile(
            leading: const Icon(Icons.currency_exchange),
            title: const Text('Currency'),
            trailing: DropdownButton<String>(
              value: settings.currencySymbol,
              underline: const SizedBox.shrink(),
              items: SettingsViewModel.currencyOptions.entries
                  .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (value) {
                if (value != null) context.read<SettingsViewModel>().setCurrency(value);
              },
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: settings.themeMode == ThemeMode.dark,
            onChanged: (value) => context.read<SettingsViewModel>().toggleTheme(value),
          ),
          const Divider(),
          const _SectionHeader('Data'),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export transactions (CSV)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _export(context),
          ),
          const Divider(),
          const _SectionHeader('About'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Expense Tracker'),
            subtitle: Text('Version 1.0.0 · Flutter · MVVM · SQLite'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Colors.grey.shade600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
