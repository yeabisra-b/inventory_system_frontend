class DashboardStats {
  final int totalParts;
  final int totalCategories;
  final double totalStockValue;
  final List<Map<String, dynamic>> lowStockParts;
  final List<Map<String, dynamic>> recentMovements;

  const DashboardStats({
    required this.totalParts,
    required this.totalCategories,
    required this.totalStockValue,
    required this.lowStockParts,
    required this.recentMovements,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalParts: json['total_parts'] as int? ?? 0,
      totalCategories: json['total_categories'] as int? ?? 0,
      totalStockValue:
          double.tryParse(json['total_stock_value'].toString()) ?? 0.0,
      lowStockParts:
          (json['low_stock_parts'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      recentMovements:
          (json['recent_movements'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }
}
