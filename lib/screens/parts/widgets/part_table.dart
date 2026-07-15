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
                _sortableColumn(
                  'Unit Price',
                  SortColumn.unitPrice,
                  numeric: true,
                ),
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
                            icon: Icon(
                              Icons.add_circle,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => StockMovementDialog(
                                  part: part,
                                  movementType: 'IN',
                                ),
                              );
                            },
                            tooltip: 'Stock In',
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle,
                              color: Colors.orange,
                            ),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (_) => StockMovementDialog(
                                  part: part,
                                  movementType: 'OUT',
                                ),
                              );
                            },
                            tooltip: 'Stock Out',
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              showDialog(
                                context: context,
                                barrierColor: const Color.fromRGBO(
                                  15,
                                  23,
                                  42,
                                  0.5,
                                ),
                                builder: (context) =>
                                    PartFormDialog(part: part),
                              );
                            },
                            tooltip: 'Edit Part',
                          ),
                          if (part.isActive)
                            IconButton(
                              icon: Icon(
                                Icons.delete,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              onPressed: () {
                                _confirmDeactivate(context, part);
                              },
                              tooltip: 'Delete Part',
                            )
                          else
                            IconButton(
                              icon: Icon(
                                Icons.restore,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              onPressed: () {
                                _confirmActivate(context, part);
                              },
                              tooltip: 'Activate Part',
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
  DataColumn _sortableColumn(
    String label,
    SortColumn column, {
    bool numeric = false,
  }) {
    return DataColumn(
      numeric: numeric,
      onSort: (colIndex, _) => _onSort(column),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  void _confirmDeactivate(BuildContext context, Part part) {
    showDialog(
      context: context,
      barrierColor: const Color.fromRGBO(15, 23, 42, 0.5),
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Deactivate Part',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to deactivate "${part.name}"?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered))
                  return Theme.of(context).colorScheme.primary;
                return Theme.of(context).colorScheme.onSurfaceVariant;
              }),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await context.read<PartProvider>().deactivatePart(part.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Part deactivated successfully'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Deactivate',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmActivate(BuildContext context, Part part) {
    showDialog(
      context: context,
      barrierColor: const Color.fromRGBO(15, 23, 42, 0.5),
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          'Activate Part',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to activate "${part.name}"?',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 16,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered))
                  return Theme.of(context).colorScheme.primary;
                return Theme.of(context).colorScheme.onSurfaceVariant;
              }),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              foregroundColor: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              try {
                await context.read<PartProvider>().activatePart(part.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Part activated successfully'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString().replaceAll('Exception: ', '')),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Activate',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
