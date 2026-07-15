import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/part.dart';
import '../../../providers/stock_movement_provider.dart';
import '../../../providers/part_provider.dart';

class StockMovementDialog extends StatefulWidget {
  final Part part;
  final String movementType; // 'IN' or 'OUT'

  const StockMovementDialog({
    super.key,
    required this.part,
    required this.movementType,
  });

  @override
  State<StockMovementDialog> createState() => _StockMovementDialogState();
}

class _StockMovementDialogState extends State<StockMovementDialog> {
  final _formKey = GlobalKey<FormState>();
  final _quantityController = TextEditingController();
  final _reasonController = TextEditingController();

  List<String> get _reasonSuggestions => widget.movementType == 'IN'
      ? ['Restock', 'Customer Return']
      : ['Sale', 'Damaged'];

  @override
  void dispose() {
    _quantityController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIn = widget.movementType == 'IN';

    return AlertDialog(
      title: Text('Stock ${isIn ? 'In' : 'Out'} — ${widget.part.name}'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity *',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Required';
                  final qty = int.tryParse(v.trim());
                  if (qty == null || qty <= 0) {
                    return 'Must be a positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return _reasonSuggestions;
                  }
                  return _reasonSuggestions.where(
                    (option) => option
                        .toLowerCase()
                        .contains(textEditingValue.text.toLowerCase()),
                  );
                },
                onSelected: (String selection) {
                  _reasonController.text = selection;
                },
                fieldViewBuilder:
                    (context, textController, focusNode, onEditingComplete) {
                  // Keep our controller in sync
                  textController.addListener(() {
                    _reasonController.text = textController.text;
                  });
                  return TextFormField(
                    controller: textController,
                    focusNode: focusNode,
                    onEditingComplete: onEditingComplete,
                    decoration: InputDecoration(
                      labelText: 'Reason',
                      hintText: isIn
                          ? 'e.g. Restock, Customer Return'
                          : 'e.g. Sale, Damaged',
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 1,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Record')),
      ],
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop();

    final qty = int.parse(_quantityController.text.trim());
    final reason = _reasonController.text.trim().isEmpty
        ? null
        : _reasonController.text.trim();
    final stockProvider = context.read<StockMovementProvider>();
    final partProvider = context.read<PartProvider>();

    try {
      if (widget.movementType == 'IN') {
        await stockProvider.stockIn(
          widget.part.id,
          qty,
          reason: reason,
          partProvider: partProvider,
        );
      } else {
        await stockProvider.stockOut(
          widget.part.id,
          qty,
          reason: reason,
          partProvider: partProvider,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Stock ${widget.movementType == 'IN' ? 'in' : 'out'} recorded for ${widget.part.name}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

