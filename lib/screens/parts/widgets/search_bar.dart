import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/part_provider.dart';

class PartSearchBar extends StatefulWidget {
  final FocusNode? focusNode;
  const PartSearchBar({super.key, this.focusNode});

  @override
  State<PartSearchBar> createState() => _PartSearchBarState();
}

class _PartSearchBarState extends State<PartSearchBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    if (value.trim().isEmpty) {
      context.read<PartProvider>().loadParts();
    } else {
      context.read<PartProvider>().searchParts(value.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      autofocus: false,
      focusNode: widget.focusNode,
      controller: _controller,
      decoration: InputDecoration(
        hintText: 'Search parts...',
        prefixIcon: const Icon(Icons.search, size: 20),
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
      ),
      onSubmitted: _onSearch,
      onChanged: (value) {
        if (value.isEmpty) {
          _onSearch(value);
        }
      },
    );
  }
}
