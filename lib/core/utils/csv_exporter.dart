import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/transaction_model.dart';
import '../../models/account_model.dart';
import '../../models/category_model.dart';
import 'date_helper.dart';

/// Exports transactions to a CSV file and opens the OS share sheet so the
/// user can save/send it wherever they like.
class CsvExporter {
  CsvExporter._();

  static Future<String> exportTransactions({
    required List<TransactionModel> transactions,
    required Map<String, AccountModel> accountsById,
    required Map<String, CategoryModel> categoriesById,
  }) async {
    final rows = <List<dynamic>>[
      ['Date', 'Type', 'Category', 'Account', 'To Account', 'Amount', 'Note'],
    ];

    for (final t in transactions) {
      rows.add([
        DateHelper.dayMonthYear.format(t.date),
        t.type.label,
        t.categoryId != null
            ? (categoriesById[t.categoryId]?.name ?? 'Uncategorized')
            : '-',
        accountsById[t.accountId]?.name ?? 'Unknown',
        t.toAccountId != null
            ? (accountsById[t.toAccountId]?.name ?? 'Unknown')
            : '-',
        t.amount.toStringAsFixed(2),
        t.note ?? '',
      ]);
    }

    final csvData = const ListToCsvConverter().convert(rows);
    final dir = await getTemporaryDirectory();
    final fileName =
        'expense_tracker_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(csvData);

    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Expense Tracker Export',
    );

    return file.path;
  }
}
