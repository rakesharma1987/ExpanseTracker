import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import 'db_constants.dart';

/// Thin singleton wrapper around the sqflite [Database] instance.
///
/// This is the only class in the app that knows raw SQL / table schema.
/// Everything above it (repositories) talks to this class, never to
/// sqflite directly. That keeps the MVVM layers (ViewModels -> Views)
/// completely decoupled from persistence details.
class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static Database? _db;
  static const _uuid = Uuid();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, DbConstants.dbName);

    return openDatabase(
      path,
      version: DbConstants.dbVersion,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.tableAccounts} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        initial_balance REAL NOT NULL DEFAULT 0,
        balance REAL NOT NULL DEFAULT 0,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableCategories} (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableTransactions} (
        id TEXT PRIMARY KEY,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category_id TEXT,
        account_id TEXT NOT NULL,
        to_account_id TEXT,
        date INTEGER NOT NULL,
        note TEXT,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        recurring_frequency TEXT,
        recurring_end_date INTEGER,
        parent_recurring_id TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES ${DbConstants.tableCategories} (id) ON DELETE SET NULL,
        FOREIGN KEY (account_id) REFERENCES ${DbConstants.tableAccounts} (id) ON DELETE CASCADE,
        FOREIGN KEY (to_account_id) REFERENCES ${DbConstants.tableAccounts} (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbConstants.tableBudgets} (
        id TEXT PRIMARY KEY,
        category_id TEXT NOT NULL,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES ${DbConstants.tableCategories} (id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_transactions_date ON ${DbConstants.tableTransactions} (date)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_account ON ${DbConstants.tableTransactions} (account_id)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_category ON ${DbConstants.tableTransactions} (category_id)',
    );

    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    final defaultAccounts = [
      {
        'id': _uuid.v4(),
        'name': 'Cash',
        'icon_key': 'account_balance_wallet',
        'color_value': 0xFF2E7D5B,
        'initial_balance': 0.0,
        'balance': 0.0,
        'created_at': now,
      },
      {
        'id': _uuid.v4(),
        'name': 'Bank Account',
        'icon_key': 'account_balance',
        'color_value': 0xFF3B6FD6,
        'initial_balance': 0.0,
        'balance': 0.0,
        'created_at': now,
      },
    ];
    for (final a in defaultAccounts) {
      await db.insert(DbConstants.tableAccounts, a);
    }

    final expenseCategories = <List<dynamic>>[
      ['Food & Dining', 'restaurant', 0xFFD64545],
      ['Shopping', 'shopping_cart', 0xFFE8A33D],
      ['Transport', 'directions_car', 0xFF3B6FD6],
      ['Bills & Utilities', 'receipt_long', 0xFF6B7280],
      ['Rent', 'home', 0xFF8E5FD1],
      ['Entertainment', 'movie', 0xFFE0578C],
      ['Health', 'local_hospital', 0xFF00A3A3],
      ['Education', 'school', 0xFF5C6BC0],
      ['Travel', 'flight', 0xFF00897B],
      ['Groceries', 'shopping_cart', 0xFFEF6C00],
      ['Others', 'more_horiz', 0xFF6B7280],
    ];
    final incomeCategories = <List<dynamic>>[
      ['Salary', 'work', 0xFF2E7D5B],
      ['Business', 'attach_money', 0xFF00897B],
      ['Investments', 'trending_up', 0xFF3B6FD6],
      ['Gifts', 'redeem', 0xFFE0578C],
      ['Other Income', 'savings', 0xFF6B7280],
    ];

    for (final c in expenseCategories) {
      await db.insert(DbConstants.tableCategories, {
        'id': _uuid.v4(),
        'name': c[0],
        'type': 'expense',
        'icon_key': c[1],
        'color_value': c[2],
        'is_default': 1,
      });
    }
    for (final c in incomeCategories) {
      await db.insert(DbConstants.tableCategories, {
        'id': _uuid.v4(),
        'name': c[0],
        'type': 'income',
        'icon_key': c[1],
        'color_value': c[2],
        'is_default': 1,
      });
    }
  }

  Future<void> close() async {
    final db = _db;
    if (db != null) {
      await db.close();
      _db = null;
    }
  }
}
