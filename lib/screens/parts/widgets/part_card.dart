import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/part.dart';
import '../../../providers/part_provider.dart';
import '../../../providers/category_provider.dart';

import 'part_form_dialog.dart';
import 'stock_movement_dialog.dart';

class PartCard extends StatelessWidget {
  final Part part;

  const PartCard({super.key, required this.part});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    part.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    part.category ??
                        context
                            .read<CategoryProvider>()
                            .categories
                            .where((c) => c.id == part.categoryId)
                            .firstOrNull
                            ?.name ??
                        'Category: ${part.categoryId}',
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              part.description ?? 'No description provided.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoColumn(context, 'Quantity', part.quantity.toString()),
                _buildInfoColumn(
                  context,
                  'Unit Price',
                  part.unitPrice?.toStringAsFixed(2) ?? '-',
                ),
                _buildInfoColumn(
                  context,
                  'Last Updated',
                  '${part.updatedAt.toLocal()}'.split(' ')[0],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => StockMovementDialog(
                            part: part,
                            movementType: 'IN',
                          ),
                        );
                      },
                      icon: Icon(
                        Icons.add_circle,
                        size: 18,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                      label: const Text('In'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (_) => StockMovementDialog(
                            part: part,
                            movementType: 'OUT',
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.remove_circle,
                        size: 18,
                        color: Colors.orange,
                      ),
                      label: const Text('Out'),
                    ),
                    OutlinedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => PartFormDialog(part: part),
                        );
                      },
                      child: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: part.isActive
                      ? TextButton.icon(
                          onPressed: () => _confirmDeactivate(context, part),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.error,
                          ),
                          icon: Icon(Icons.delete),
                          label: Text('Deactivate'),
                        )
                      : TextButton.icon(
                          onPressed: () => _confirmActivate(context, part),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.secondary,
                          ),
                          icon: const Icon(Icons.restore),
                          label: const Text('Activate'),
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeactivate(BuildContext context, Part part) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Deactivate Part'),
        content: Text('Are you sure you want to deactivate ${part.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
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
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
  }

  void _confirmActivate(BuildContext context, Part part) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Activate Part'),
        content: Text('Are you sure you want to activate ${part.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.secondary,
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
            child: const Text('Activate'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(BuildContext context, String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
