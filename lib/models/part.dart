class Part {
  final int id;
  final String name;
  final String? description;
  final int categoryId;
  final String? category; // Added to support category name from search/join
  final int quantity;
  final double? unitPrice;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Part({
    required this.id,
    required this.name,
    this.description,
    required this.categoryId,
    this.category,
    required this.quantity,
    this.unitPrice,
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
      unitPrice: json['unit_price'] != null
          ? double.tryParse(json['unit_price'].toString())
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Serializes to JSON for create/update requests.
  /// Uses `category` (name) for creation, `category_id` for updates.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      if (description != null) 'description': description,
      'category_id': categoryId,
      'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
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
