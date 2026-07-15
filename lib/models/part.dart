class Part {
  final int id;
  final String name;
  final String? description;
  final int categoryId;
  final String? category;
  final int quantity;
  final double unitPrice;
  final int lowBound;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Part({
    required this.id,
    required this.name,
    this.description,
    required this.categoryId,
    this.category,
    required this.quantity,
    required this.unitPrice,
    this.lowBound = 0,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Part.fromJson(Map<String, dynamic> json) {
    return Part(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      categoryId: json['category_id'] as int,
      category: json['category'] as String?,
      quantity: json['quantity'] as int,
      unitPrice: double.tryParse(json['unit_price']?.toString() ?? '') ?? 0.0,
      lowBound: json['low_bound'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (description != null && description!.isNotEmpty)
        'description': description,
      'category_id': categoryId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'low_bound': lowBound,
    };
  }

  Part copyWith({
    int? id,
    String? name,
    String? description,
    int? categoryId,
    String? category,
    int? quantity,
    double? unitPrice,
    int? lowBound,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Part(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      lowBound: lowBound ?? this.lowBound,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'Part(id: $id, name: $name, qty: $quantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Part && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
