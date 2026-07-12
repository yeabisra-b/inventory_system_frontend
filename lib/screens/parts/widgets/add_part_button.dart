import 'package:flutter/material.dart';
import 'part_form_dialog.dart';

class AddPartButton extends StatelessWidget {
  const AddPartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      ),
      onPressed: () {
        showDialog(
          context: context,
          barrierColor: const Color.fromRGBO(15, 23, 42, 0.5),
          builder: (context) => const PartFormDialog(),
        );
      },
      icon: const Icon(Icons.add),
      label: const Text('Add Part'),
    );
  }
}
