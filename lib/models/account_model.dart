class AccountModel {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final double initialBalance;
  final double balance;
  final DateTime createdAt;

  const AccountModel({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.initialBalance,
    required this.balance,
    required this.createdAt,
  });

  AccountModel copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    double? initialBalance,
    double? balance,
  }) {
    return AccountModel(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      initialBalance: initialBalance ?? this.initialBalance,
      balance: balance ?? this.balance,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon_key': iconKey,
      'color_value': colorValue,
      'initial_balance': initialBalance,
      'balance': balance,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory AccountModel.fromMap(Map<String, dynamic> map) {
    return AccountModel(
      id: map['id'] as String,
      name: map['name'] as String,
      iconKey: map['icon_key'] as String,
      colorValue: map['color_value'] as int,
      initialBalance: (map['initial_balance'] as num).toDouble(),
      balance: (map['balance'] as num).toDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }
}
