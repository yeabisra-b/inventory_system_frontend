enum MovementType {
  stockIn,
  stockOut;

  /// Converts the backend string ('IN' / 'OUT') to the enum.
  static MovementType fromString(String value) {
    return switch (value) {
      'IN' => MovementType.stockIn,
      'OUT' => MovementType.stockOut,
      _ => throw ArgumentError('Unknown movement type: $value'),
    };
  }

  /// Converts the enum back to the backend string.
  String toJsonString() {
    return switch (this) {
      MovementType.stockIn => 'IN',
      MovementType.stockOut => 'OUT',
    };
  }
}

class StockMovement {
  final int id;
  final int partId;
  final String? partName;       // joined from parts table
  final MovementType movementType;
  final int quantity;
  final String? reason;
  final double? unitPrice;
  final DateTime movementDate;
  final int? remainingStock;    // computed by window function in backend

  const StockMovement({
    required this.id,
    required this.partId,
    this.partName,
    required this.movementType,
    required this.quantity,
    this.reason,
    this.unitPrice,
    required this.movementDate,
    this.remainingStock,
  });

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      id: json['id'] as int,
      partId: json['part_id'] as int,
      partName: json['part_name'] as String?,
      movementType: MovementType.fromString(json['movement_type'] as String),
      quantity: json['quantity'] as int,
      reason: json['reason'] as String?,
      unitPrice: json['unit_price'] != null
          ? double.tryParse(json['unit_price'].toString())
          : null,
      movementDate: DateTime.parse(json['movement_date'] as String),
      remainingStock: json['remaining_stock'] != null
          ? int.tryParse(json['remaining_stock'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'part_id': partId,
      'quantity': quantity,
      if (reason != null) 'reason': reason,
    };
  }

  StockMovement copyWith({
    int? id,
    int? partId,
    String? partName,
    MovementType? movementType,
    int? quantity,
    String? reason,
    double? unitPrice,
    DateTime? movementDate,
    int? remainingStock,
  }) {
    return StockMovement(
      id: id ?? this.id,
      partId: partId ?? this.partId,
      partName: partName ?? this.partName,
      movementType: movementType ?? this.movementType,
      quantity: quantity ?? this.quantity,
      reason: reason ?? this.reason,
      unitPrice: unitPrice ?? this.unitPrice,
      movementDate: movementDate ?? this.movementDate,
      remainingStock: remainingStock ?? this.remainingStock,
    );
  }

  @override
  String toString() =>
      'StockMovement(id: $id, partId: $partId, '
      'type: ${movementType.toJsonString()}, qty: $quantity)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockMovement &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
