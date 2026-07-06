enum CategoryType {
  income,
  expense;

  String get label => this == CategoryType.income ? 'Income' : 'Expense';

  static CategoryType fromString(String value) =>
      CategoryType.values.firstWhere((e) => e.name == value);
}

class CategoryModel {
  final String id;
  final String name;
  final CategoryType type;
  final String iconKey;
  final int colorValue;
  final bool isDefault;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorValue,
    this.isDefault = false,
  });

  CategoryModel copyWith({
    String? name,
    CategoryType? type,
    String? iconKey,
    int? colorValue,
  }) {
    return CategoryModel(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'icon_key': iconKey,
      'color_value': colorValue,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      type: CategoryType.fromString(map['type'] as String),
      iconKey: map['icon_key'] as String,
      colorValue: map['color_value'] as int,
      isDefault: (map['is_default'] as int) == 1,
    );
  }
}
