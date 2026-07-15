import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../models/part.dart';
import '../../../models/category.dart';
import '../../../providers/part_provider.dart';
import '../../../providers/category_provider.dart';
import '../../../providers/stock_movement_provider.dart';
import '../../../providers/dashboard_provider.dart';

class PartFormDialog extends StatefulWidget {
  final Part? part; // If null, we are adding. If not null, we are editing.

  const PartFormDialog({super.key, this.part});

  @override
  State<PartFormDialog> createState() => _PartFormDialogState();
}

class _PartFormDialogState extends State<PartFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _quantityController;
  late TextEditingController _unitPriceController;
  late TextEditingController _lowBoundController;

  Category? _selectedCategory;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.part?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.part?.description ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.part?.quantity.toString() ?? '0',
    );
    _unitPriceController = TextEditingController(
      text: widget.part?.unitPrice.toStringAsFixed(2) ?? '',
    );
    _lowBoundController = TextEditingController(
      text: widget.part?.lowBound.toString() ?? '0',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    _lowBoundController.dispose();
    super.dispose();
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a category')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final newPart = Part(
        id: widget.part?.id ?? 0,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        categoryId: _selectedCategory!.id,
        category: _selectedCategory!.name,
        quantity: int.parse(_quantityController.text.trim()),
        unitPrice: double.parse(_unitPriceController.text.trim()),
        lowBound: int.tryParse(_lowBoundController.text.trim()) ?? 0,
        createdAt: widget.part?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.part == null) {
        await context.read<PartProvider>().addPart(newPart);
      } else {
        await context.read<PartProvider>().updatePart(widget.part!.id, newPart);
      }
      
      if (mounted) {
        context.read<StockMovementProvider>().loadAllMovements();
        context.read<DashboardProvider>().loadAll();
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.part == null
                  ? 'Part added successfully'
                  : 'Part updated successfully',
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
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      floatingLabelStyle: TextStyle(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(6),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        borderRadius: BorderRadius.circular(6),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.error,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, catProvider, child) {
        // Initialize selected category if editing
        if (_selectedCategory == null &&
            widget.part != null &&
            catProvider.categories.isNotEmpty) {
          _selectedCategory = catProvider.categories
              .where((c) => c.id == widget.part!.categoryId)
              .firstOrNull;
        }

        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            widget.part == null ? 'Add New Part' : 'Edit Part',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 400,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: _buildInputDecoration('Name *'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: _buildInputDecoration('Description'),
                      minLines: 3,
                      maxLines: 5,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<Category>(
                      initialValue: _selectedCategory,
                      icon: Icon(
                        Icons.arrow_drop_down,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      decoration: _buildInputDecoration('Category *'),
                      items: catProvider.categories.map((c) {
                        return DropdownMenuItem(value: c, child: Text(c.name));
                      }).toList(),
                      onChanged: (val) =>
                          setState(() => _selectedCategory = val),
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                      if (widget.part == null) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _quantityController,
                          decoration: _buildInputDecoration('Quantity *'),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Required';
                            if (int.tryParse(v.trim()) == null) return 'Must be a valid integer';
                            return null;
                          },
                        ),
                      ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _unitPriceController,
                      decoration: _buildInputDecoration(
                        'Unit Price *',
                      ).copyWith(prefixText: '\$ '),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        if (double.tryParse(v.trim()) == null)
                          return 'Must be a valid number';
                        if (double.parse(v.trim()) < 0)
                          return 'Must be 0 or greater';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _lowBoundController,
                      decoration: _buildInputDecoration(
                        'Low Stock Alert Threshold',
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (v) {
                        if (v != null && v.trim().isNotEmpty) {
                          if (int.tryParse(v.trim()) == null)
                            return 'Must be a valid integer';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 16,
          ),
          actions: [
            TextButton(
              onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.hovered)) {
                    return Theme.of(context).colorScheme.primary;
                  }
                  return Theme.of(context).colorScheme.onSurfaceVariant;
                }),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _isLoading ? null : _save,
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.surface,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ), // A bit more height for modern look
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: _isLoading
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    )
                  : Text(
                      widget.part == null ? 'Add' : 'Save',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
            ),
          ],
        );
      },
    );
  }
}
