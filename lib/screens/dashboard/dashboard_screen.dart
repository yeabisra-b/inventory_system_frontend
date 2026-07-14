import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/dashboard_stats.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Dashboard'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DashboardProvider>().loadAll();
            },
            tooltip: 'Refresh Dashboard',
          ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.stats == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null && provider.stats == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'We couldn\'t connect to the server. Please check your connection and try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => provider.loadAll(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final stats = provider.stats;
          if (stats == null) return const SizedBox.shrink();

          return RefreshIndicator(
            onRefresh: provider.loadAll,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatCards(context, stats),
                  const SizedBox(height: 24),
                  if (provider.dailySales.isNotEmpty) ...[
                    Text(
                      'Sales Trend (Last 30 Days)',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildSalesChart(context, provider),
                    const SizedBox(height: 24),
                  ],
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 800) {
                        return SizedBox(
                          height: 400,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildLowStockList(context, stats.lowStockParts),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildRecentMovementsList(context, stats.recentMovements),
                              ),
                            ],
                          ),
                        );
                      } else {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 350,
                              child: _buildLowStockList(context, stats.lowStockParts),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 350,
                              child: _buildRecentMovementsList(context, stats.recentMovements),
                            ),
                          ],
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCards(BuildContext context, DashboardStats stats) {
    final formatCurrency = NumberFormat.currency(symbol: '\$');
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 400 ? 2 : 1);
        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.5,
          children: [
            _StatCard(
              title: 'Total Parts',
              value: stats.totalParts.toString(),
              icon: Icons.inventory_2_outlined,
              color: Colors.blue,
            ),
            _StatCard(
              title: 'Categories',
              value: stats.totalCategories.toString(),
              icon: Icons.category_outlined,
              color: Colors.purple,
            ),
            _StatCard(
              title: 'Stock Value',
              value: formatCurrency.format(stats.totalStockValue),
              icon: Icons.attach_money,
              color: Colors.green,
            ),
            _StatCard(
              title: 'Low Stock Alerts',
              value: stats.lowStockParts.length.toString(),
              icon: Icons.warning_amber_rounded,
              color: Colors.orange,
            ),
          ],
        );
      }
    );
  }

  Widget _buildSalesChart(BuildContext context, DashboardProvider provider) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SizedBox(
          height: 300,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: true,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.colorScheme.surfaceContainerHighest,
                  strokeWidth: 1,
                ),
                getDrawingVerticalLine: (value) => FlLine(
                  color: theme.colorScheme.surfaceContainerHighest,
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    interval: 1,
                    getTitlesWidget: (value, meta) {
                      if (value.toInt() < 0 || value.toInt() >= provider.dailySales.length) {
                        return const Text('');
                      }
                      // Show title only every 5 days or first/last to avoid crowding
                      if (value.toInt() % 5 != 0 && value.toInt() != provider.dailySales.length - 1 && value.toInt() != 0) {
                         return const Text('');
                      }
                      final date = provider.dailySales[value.toInt()].date;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          DateFormat('MM/dd').format(date),
                          style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: _getLeftInterval(provider),
                    reservedSize: 42,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        NumberFormat.compactCurrency(symbol: '\$').format(value),
                        style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(
                show: true,
                border: Border.all(color: theme.colorScheme.surfaceContainerHighest),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: provider.dailySales.asMap().entries.map((entry) {
                    return FlSpot(entry.key.toDouble(), entry.value.totalSales);
                  }).toList(),
                  isCurved: true,
                  color: theme.colorScheme.primary,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: theme.colorScheme.primary.withAlpha(50),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _getLeftInterval(DashboardProvider provider) {
     if (provider.dailySales.isEmpty) return 100;
     double max = 0;
     for (var sale in provider.dailySales) {
       if (sale.totalSales > max) max = sale.totalSales;
     }
     if (max == 0) return 100;
     return (max / 5).ceilToDouble();
  }

  Widget _buildLowStockList(BuildContext context, List<Map<String, dynamic>> items) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange[700]),
                const SizedBox(width: 8),
                Text(
                  'Low Stock Alerts',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('No low stock alerts')),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    title: Text(item['name'] ?? 'Unknown Part'),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha(30),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Text(
                        '${item['quantity']} left',
                        style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentMovementsList(BuildContext context, List<Map<String, dynamic>> items) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const Icon(Icons.history, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Recent Movements',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('No recent movements')),
            )
          else
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isOut = item['movement_type'] == 'out';
                  final dateStr = item['movement_date'] as String?;
                  final date = dateStr != null ? DateTime.tryParse(dateStr) : null;
                  
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: (isOut ? Colors.red : Colors.green).withAlpha(30),
                      child: Icon(
                        isOut ? Icons.arrow_downward : Icons.arrow_upward,
                        color: isOut ? Colors.red : Colors.green,
                        size: 18,
                      ),
                    ),
                    title: Text(item['part_name'] ?? 'Unknown Part'),
                    subtitle: Text(date != null ? DateFormat('MMM dd, yyyy HH:mm').format(date) : ''),
                    trailing: Text(
                      '${isOut ? "-" : "+"}${item['quantity']}',
                      style: TextStyle(
                        color: isOut ? Colors.red : Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withAlpha(30),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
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
