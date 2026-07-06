enum TransactionType {
  income,
  expense,
  transfer;

  String get label {
    switch (this) {
      case TransactionType.income:
        return 'Income';
      case TransactionType.expense:
        return 'Expense';
      case TransactionType.transfer:
        return 'Transfer';
    }
  }

  static TransactionType fromString(String value) =>
      TransactionType.values.firstWhere((e) => e.name == value);
}

enum RecurringFrequency {
  daily,
  weekly,
  monthly,
  yearly;

  String get label {
    switch (this) {
      case RecurringFrequency.daily:
        return 'Daily';
      case RecurringFrequency.weekly:
        return 'Weekly';
      case RecurringFrequency.monthly:
        return 'Monthly';
      case RecurringFrequency.yearly:
        return 'Yearly';
    }
  }

  static RecurringFrequency fromString(String value) =>
      RecurringFrequency.values.firstWhere((e) => e.name == value);
}

class TransactionModel {
  final String id;
  final double amount;
  final TransactionType type;
  final String? categoryId;
  final String accountId;
  final String? toAccountId;
  final DateTime date;
  final String? note;
  final bool isRecurring;
  final RecurringFrequency? recurringFrequency;
  final DateTime? recurringEndDate;
  final String? parentRecurringId;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    this.categoryId,
    required this.accountId,
    this.toAccountId,
    required this.date,
    this.note,
    this.isRecurring = false,
    this.recurringFrequency,
    this.recurringEndDate,
    this.parentRecurringId,
    required this.createdAt,
  });

  TransactionModel copyWith({
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? accountId,
    String? toAccountId,
    DateTime? date,
    String? note,
    bool? isRecurring,
    RecurringFrequency? recurringFrequency,
    DateTime? recurringEndDate,
    bool clearToAccount = false,
    bool clearCategory = false,
  }) {
    return TransactionModel(
      id: id,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      accountId: accountId ?? this.accountId,
      toAccountId: clearToAccount ? null : (toAccountId ?? this.toAccountId),
      date: date ?? this.date,
      note: note ?? this.note,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringFrequency: recurringFrequency ?? this.recurringFrequency,
      recurringEndDate: recurringEndDate ?? this.recurringEndDate,
      parentRecurringId: parentRecurringId,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type.name,
      'category_id': categoryId,
      'account_id': accountId,
      'to_account_id': toAccountId,
      'date': date.millisecondsSinceEpoch,
      'note': note,
      'is_recurring': isRecurring ? 1 : 0,
      'recurring_frequency': recurringFrequency?.name,
      'recurring_end_date': recurringEndDate?.millisecondsSinceEpoch,
      'parent_recurring_id': parentRecurringId,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.fromString(map['type'] as String),
      categoryId: map['category_id'] as String?,
      accountId: map['account_id'] as String,
      toAccountId: map['to_account_id'] as String?,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: map['note'] as String?,
      isRecurring: (map['is_recurring'] as int) == 1,
      recurringFrequency: map['recurring_frequency'] != null
          ? RecurringFrequency.fromString(map['recurring_frequency'] as String)
          : null,
      recurringEndDate: map['recurring_end_date'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['recurring_end_date'] as int)
          : null,
      parentRecurringId: map['parent_recurring_id'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
