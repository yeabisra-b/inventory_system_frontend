import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/stock_movement_provider.dart';
import '../../models/stock_movement.dart';

class DailySalesScreen extends StatelessWidget {
  const DailySalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Details'), elevation: 0),
      body: Consumer<StockMovementProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.movements.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.movements.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.error,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'We couldn\'t connect to the server. Please check your connection and try again.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadAllMovements(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final salesMovements = provider.movements
              .where((m) => m.movementType == MovementType.stockOut)
              .toList();

          if (salesMovements.isEmpty) {
            return const Center(child: Text('No sales records available.'));
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadAllMovements(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSummaryCards(context, salesMovements),
                  const SizedBox(height: 24),
                  _buildExpandableSalesList(context, salesMovements),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, List<StockMovement> sales) {
    int totalQuantity = 0;
    double totalRevenue = 0.0;

    for (var sale in sales) {
      totalQuantity += sale.quantity;
      totalRevenue += sale.quantity * (sale.unitPrice ?? 0.0);
    }

    final formatCurrency = NumberFormat.currency(symbol: '\$');

    final isDesktop = MediaQuery.of(context).size.width > 600;

    final card1 = _SummaryCard(
      title: 'Total Items Sold',
      value: totalQuantity.toString(),
      icon: Icons.inventory_2_outlined,
      color: Colors.blue,
    );

    final card2 = _SummaryCard(
      title: 'Total Revenue',
      value: formatCurrency.format(totalRevenue),
      icon: Icons.attach_money,
      color: Theme.of(context).colorScheme.secondary,
    );

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: card1),
          const SizedBox(width: 16),
          Expanded(child: card2),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [card1, const SizedBox(height: 16), card2],
      );
    }
  }

  Widget _buildExpandableSalesList(
    BuildContext context,
    List<StockMovement> sales,
  ) {
    final theme = Theme.of(context);
    final formatCurrency = NumberFormat.currency(symbol: '\$');
    final groupedSales = _groupSalesByDate(sales);

    // Sort keys descending (newest dates first)
    final sortedDates = groupedSales.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Sales History by Date',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedDates.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final dateStr = sortedDates[index];
                final dailySales = groupedSales[dateStr]!;

                int dailyQty = 0;
                double dailyRevenue = 0.0;
                for (var s in dailySales) {
                  dailyQty += s.quantity;
                  dailyRevenue += s.quantity * (s.unitPrice ?? 0.0);
                }

                // Format the title date nicely
                final parsedDate = DateTime.parse(dateStr);
                final niceDate = DateFormat(
                  'EEEE, MMM d, yyyy',
                ).format(parsedDate);

                return ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    niceDate,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${formatCurrency.format(dailyRevenue)} • $dailyQty items sold',
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingTextStyle: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                        columns: const [
                          DataColumn(label: Text('Time')),
                          DataColumn(label: Text('Part Name')),
                          DataColumn(label: Text('Qty'), numeric: true),
                          DataColumn(label: Text('Price'), numeric: true),
                          DataColumn(label: Text('Total'), numeric: true),
                        ],
                        rows: dailySales.map((sale) {
                          final totalSale =
                              sale.quantity * (sale.unitPrice ?? 0.0);
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  DateFormat(
                                    'HH:mm',
                                  ).format(sale.movementDate.toLocal()),
                                ),
                              ),
                              DataCell(Text(sale.partName ?? 'Unknown')),
                              DataCell(Text(sale.quantity.toString())),
                              DataCell(
                                Text(
                                  sale.unitPrice != null
                                      ? formatCurrency.format(sale.unitPrice)
                                      : '-',
                                ),
                              ),
                              DataCell(
                                Text(
                                  formatCurrency.format(totalSale),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<StockMovement>> _groupSalesByDate(
    List<StockMovement> sales,
  ) {
    final Map<String, List<StockMovement>> grouped = {};
    for (var sale in sales) {
      final dateKey = DateFormat(
        'yyyy-MM-dd',
      ).format(sale.movementDate.toLocal());
      grouped.putIfAbsent(dateKey, () => []).add(sale);
    }
    return grouped;
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
