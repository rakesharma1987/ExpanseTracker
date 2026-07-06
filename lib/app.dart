import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'viewmodels/account_viewmodel.dart';
import 'viewmodels/budget_viewmodel.dart';
import 'viewmodels/category_viewmodel.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'viewmodels/recurring_transaction_service.dart';
import 'viewmodels/report_viewmodel.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'viewmodels/transaction_viewmodel.dart';
import 'views/main_nav_screen.dart';

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()),
        ChangeNotifierProvider(create: (_) => CategoryViewModel()),
        ChangeNotifierProvider(create: (_) => TransactionViewModel()),
        ChangeNotifierProvider(create: (_) => BudgetViewModel()),
        // DashboardViewModel reacts to AccountViewModel/TransactionViewModel
        // instead of only loading once. Any add/edit/delete of an account or
        // transaction calls notifyListeners() on one of those two, which
        // reruns `update` here and refreshes the dashboard numbers — even
        // when the Dashboard tab is kept alive off-screen in the bottom
        // nav's IndexedStack and never rebuilds on its own.
        ChangeNotifierProxyProvider2<AccountViewModel, TransactionViewModel,
            DashboardViewModel>(
          create: (_) => DashboardViewModel(),
          update: (context, accountViewModel, transactionViewModel, previous) {
            final dashboardViewModel = previous ?? DashboardViewModel();
            // Defer to a microtask: `update` runs during the widget tree's
            // build/notify phase, and load() calls notifyListeners()
            // synchronously via setLoading(), which would otherwise trigger
            // a rebuild while the tree is still building.
            Future.microtask(dashboardViewModel.load);
            return dashboardViewModel;
          },
        ),
        // Same reasoning as DashboardViewModel above: Reports is also kept
        // alive off-screen, so it needs to react to transaction changes
        // rather than only loading once in initState.
        ChangeNotifierProxyProvider<TransactionViewModel, ReportViewModel>(
          create: (_) => ReportViewModel(),
          update: (context, transactionViewModel, previous) {
            final reportViewModel = previous ?? ReportViewModel();
            Future.microtask(reportViewModel.load);
            return reportViewModel;
          },
        ),
      ],
      child: Consumer<SettingsViewModel>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: 'Expense Tracker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            home: const _StartupGate(),
          );
        },
      ),
    );
  }
}

/// Runs one-time startup work (generating any due recurring transactions)
/// before handing off to the main app shell.
class _StartupGate extends StatefulWidget {
  const _StartupGate();

  @override
  State<_StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<_StartupGate> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = RecurringTransactionService().generateDueTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return const MainNavScreen();
      },
    );
  }
}
