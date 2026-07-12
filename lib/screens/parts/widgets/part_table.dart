import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/part.dart';
import '../../../providers/part_provider.dart';
import '../../../providers/category_provider.dart';

import 'part_form_dialog.dart';
import 'stock_movement_dialog.dart';

// Enum to track which column is sorted
enum SortColumn { name, category, quantity, unitPrice }

class PartTable extends StatefulWidget {
  const PartTable({super.key});

  @override
  State<PartTable> createState() => _PartTableState();
}

class _PartTableState extends State<PartTable> {
  SortColumn _sortBy = SortColumn.name;
  bool _ascending = true;

  void _onSort(SortColumn column) {
    setState(() {
      if (_sortBy == column) {
        _ascending = !_ascending;
      } else {
        _sortBy = column;
        _ascending = true;
      }
    });
  }

  List<Part> _sortedParts(List<Part> parts, CategoryProvider catProvider) {
    final sorted = List<Part>.from(parts);
    sorted.sort((a, b) {
      int cmp;
      switch (_sortBy) {
        case SortColumn.name:
          cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          break;
        case SortColumn.category:
          final aName = _categoryName(a, catProvider).toLowerCase();
          final bName = _categoryName(b, catProvider).toLowerCase();
          cmp = aName.compareTo(bName);
          break;
        case SortColumn.quantity:
          cmp = a.quantity.compareTo(b.quantity);
          break;
        case SortColumn.unitPrice:
          final aPrice = a.unitPrice ?? 0.0;
          final bPrice = b.unitPrice ?? 0.0;
          cmp = aPrice.compareTo(bPrice);
          break;
      }
      return _ascending ? cmp : -cmp;
    });
    return sorted;
  }

  String _categoryName(Part part, CategoryProvider catProvider) {
    return part.category ??
        catProvider.categories
            .where((c) => c.id == part.categoryId)
            .firstOrNull
            ?.name ??
        part.categoryId.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PartProvider, CategoryProvider>(
      builder: (context, provider, catProvider, child) {
        final sortedParts = _sortedParts(provider.parts, catProvider);

        return SingleChildScrollView(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingTextStyle: const TextStyle(fontWeight: FontWeight.bold),
              sortColumnIndex: _sortBy.index,
              sortAscending: _ascending,
              columns: [
                _sortableColumn('Name', SortColumn.name),
                const DataColumn(label: Text('Description')),
                _sortableColumn('Category', SortColumn.category),
                _sortableColumn('Quantity', SortColumn.quantity, numeric: true),
                _sortableColumn('Unit Price', SortColumn.unitPrice, numeric: true),
                const DataColumn(label: Text('Last Updated')),
                const DataColumn(label: Text('Actions')),
              ],
              rows: sortedParts.map((part) {
                return DataRow(
                  cells: [
                    DataCell(Text(part.name)),
                    DataCell(Text(part.description ?? '-')),
                    DataCell(Text(_categoryName(part, catProvider))),
                    DataCell(Text(part.quantity.toString())),
                    DataCell(Text(part.unitPrice?.toStringAsFixed(2) ?? '-')),
                    DataCell(Text('${part.updatedAt.toLocal()}'.split(' ')[0])),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: Colors.green),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => StockMovementDialog(part: part, movementType: 'IN'),
                              );
                            },
                            tooltip: 'Stock In',
                          ),
                          IconButton(
                            icon: const Icon(Icons.remove_circle, color: Colors.orange),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => StockMovementDialog(part: part, movementType: 'OUT'),
                              );
                            },
                            tooltip: 'Stock Out',
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              showDialog(
                                context: context,
                                barrierColor: const Color.fromRGBO(15, 23, 42, 0.5),
                                builder: (context) => PartFormDialog(part: part),
                              );
                            },
                            tooltip: 'Edit Part',
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _confirmDelete(context, part);
                            },
                            tooltip: 'Delete Part',
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  /// Builds an interactive, styled sortable column header.
  DataColumn _sortableColumn(String label, SortColumn column, {bool numeric = false}) {
    final isActive = _sortBy == column;
    const accentColor = Color(0xFF4F46E5);

    return DataColumn(
      numeric: numeric,
      onSort: (colIndex, _) => _onSort(column),
      label: GestureDetector(
        onTap: () => _onSort(column),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isActive ? accentColor : null,
                ),
              ),
              const SizedBox(width: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: isActive
                    ? Icon(
                        _ascending ? Icons.arrow_upward : Icons.arrow_downward,
                        key: ValueKey('${column.name}_$_ascending'),
                        size: 14,
                        color: accentColor,
                      )
                    : Icon(
                        Icons.unfold_more,
                        key: ValueKey('${column.name}_inactive'),
                        size: 14,
                        color: Colors.grey.shade400,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, Part part) {
    showDialog(
      context: context,
      barrierColor: const Color.fromRGBO(15, 23, 42, 0.5),
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFFFFFF),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          'Delete Part',
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w600),
        ),
        content: Text('Are you sure you want to delete "${part.name}"?',
            style: const TextStyle(color: Color(0xFF64748B))),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered)) return const Color(0xFF4F46E5);
                return const Color(0xFF64748B);
              }),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await context.read<PartProvider>().deletePart(part.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Part deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
}
