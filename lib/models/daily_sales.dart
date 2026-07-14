class DailySales {
  final DateTime date;
  final int totalQuantity;
  final double totalSales;

  const DailySales({
    required this.date,
    required this.totalQuantity,
    required this.totalSales,
  });

  factory DailySales.fromJson(Map<String, dynamic> json) {
    return DailySales(
      date: DateTime.parse(json['date'] as String),
      totalQuantity: int.tryParse(json['total_quantity'].toString()) ?? 0,
      totalSales: double.tryParse(json['total_sales'].toString()) ?? 0.0,
    );
  }
}
