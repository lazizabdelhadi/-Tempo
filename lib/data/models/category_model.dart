class CategoryModel {
  const CategoryModel({
    this.id,
    required this.name,
    this.nameAr,
    required this.colorValue,
    required this.iconCode,
    this.isDefault = false,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final String? nameAr;
  final int colorValue;
  final int iconCode;
  final bool isDefault;
  final DateTime createdAt;

  String displayName(String localeCode) {
    if (localeCode == 'ar' && nameAr != null && nameAr!.trim().isNotEmpty) {
      return nameAr!;
    }
    return name;
  }

  CategoryModel copyWith({
    int? id,
    String? name,
    String? nameAr,
    int? colorValue,
    int? iconCode,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      colorValue: colorValue ?? this.colorValue,
      iconCode: iconCode ?? this.iconCode,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'name': name,
      'name_ar': nameAr,
      'color_value': colorValue,
      'icon_code': iconCode,
      'is_default': isDefault ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory CategoryModel.fromMap(Map<String, Object?> map) {
    return CategoryModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      nameAr: map['name_ar'] as String?,
      colorValue: map['color_value'] as int,
      iconCode: map['icon_code'] as int,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
