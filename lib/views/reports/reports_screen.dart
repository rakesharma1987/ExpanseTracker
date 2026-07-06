import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_helper.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/category_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';
import '../../models/category_model.dart';
import '../../widgets/category_icon_avatar.dart';
import '../../widgets/empty_state.dart';
import '../../core/utils/csv_exporter.dart';
import '../../repositories/transaction_repository.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReportViewModel>().load();
      context.read<CategoryViewModel>().load();
      context.read<AccountViewModel>().load();
    });
  }

  Future<void> _export() async {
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
    final report = context.watch<ReportViewModel>();
    final categoryVm = context.watch<CategoryViewModel>();
    final monthLabel = DateHelper.monthYear.format(report.selectedMonth);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(icon: const Icon(Icons.ios_share), onPressed: _export, tooltip: 'Export CSV'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => context.read<ReportViewModel>().shiftMonth(-1),
              ),
              Text(monthLabel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => context.read<ReportViewModel>().shiftMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Expense by Category', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          if (report.expenseByCategory.isEmpty)
            const EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No expenses this month',
              message: 'Add some expense transactions to see a breakdown here.',
            )
          else
            _CategoryPieChart(
              slices: report.expenseByCategory,
              total: report.totalExpenseForMonth,
              categoryLookup: categoryVm.byId,
            ),
          const SizedBox(height: 28),
          const Text('Income vs Expense (Last 6 Months)',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: _TrendBarChart(points: report.monthlyTrend),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(color: AppColors.income, label: 'Income'),
              SizedBox(width: 20),
              _LegendDot(color: AppColors.expense, label: 'Expense'),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryPieChart extends StatelessWidget {
  final List<CategorySlice> slices;
  final double total;
  final CategoryModel? Function(String?) categoryLookup;

  const _CategoryPieChart({
    required this.slices,
    required this.total,
    required this.categoryLookup,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: slices.map((slice) {
                final category = categoryLookup(slice.categoryId);
                final percent = total == 0 ? 0.0 : (slice.amount / total) * 100;
                return PieChartSectionData(
                  value: slice.amount,
                  color: Color(category?.colorValue ?? 0xFF6B7280),
                  title: '${percent.toStringAsFixed(0)}%',
                  radius: 60,
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Column(
          children: slices.map((slice) {
            final category = categoryLookup(slice.categoryId);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CategoryIconAvatar(
                    iconKey: category?.iconKey ?? 'more_horiz',
                    colorValue: category?.colorValue ?? 0xFF6B7280,
                    size: 32,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(category?.name ?? 'Uncategorized')),
                  Text(
                    CurrencyFormatter.format(slice.amount),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _TrendBarChart extends StatelessWidget {
  final List<MonthlyTrendPoint> points;
  const _TrendBarChart({required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const EmptyState(
        icon: Icons.bar_chart_outlined,
        title: 'No data yet',
        message: 'Trends will appear once you record transactions.',
      );
    }

    final maxValue = points.fold<double>(0, (max, p) {
      final localMax = p.income > p.expense ? p.income : p.expense;
      return localMax > max ? localMax : max;
    });

    return BarChart(
      BarChartData(
        maxY: maxValue == 0 ? 100 : maxValue * 1.2,
        barGroups: [
          for (int i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: points[i].income,
                  color: AppColors.income,
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                BarChartRodData(
                  toY: points[i].expense,
                  color: AppColors.expense,
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= points.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    DateHelper.monthShortYear.format(points[index].month).split(' ').first,
                    style: const TextStyle(fontSize: 11),
                  ),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
