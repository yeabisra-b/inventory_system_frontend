import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/part_provider.dart';
import '../../providers/category_provider.dart';
import 'widgets/search_bar.dart';
import 'widgets/part_table.dart';
import 'widgets/add_part_button.dart';
import 'widgets/empty_state.dart';

import 'widgets/error_state.dart';

class PartsDesktop extends StatefulWidget {
  const PartsDesktop({super.key});

  @override
  State<PartsDesktop> createState() => _PartsDesktopState();
}

class _PartsDesktopState extends State<PartsDesktop> {
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parts'), elevation: 0),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          _searchFocusNode.requestFocus();
        },
        child: Consumer<PartProvider>(
          builder: (context, provider, child) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: PartSearchBar(focusNode: _searchFocusNode),
                      ),
                      const SizedBox(width: 16),
                      SegmentedButton<ActiveFilter>(
                        segments: const [
                          ButtonSegment(
                            value: ActiveFilter.active,
                            label: Text('Active'),
                            icon: Icon(Icons.check_circle_outline, size: 18),
                          ),
                          ButtonSegment(
                            value: ActiveFilter.inactive,
                            label: Text('Inactive'),
                            icon: Icon(Icons.cancel_outlined, size: 18),
                          ),
                          ButtonSegment(
                            value: ActiveFilter.all,
                            label: Text('All'),
                            icon: Icon(Icons.all_inclusive, size: 18),
                          ),
                        ],
                        selected: {provider.activeFilter},
                        onSelectionChanged: (Set<ActiveFilter> selection) {
                          provider.setActiveFilter(selection.first);
                        },
                        style: SegmentedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const AddPartButton(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Consumer<CategoryProvider>(
                    builder: (context, catProvider, child) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('All'),
                              selected: provider.selectedCategory == null,
                              onSelected: (selected) {
                                if (selected) {
                                  provider.setCategoryFilter(null);
                                }
                              },
                            ),
                            const SizedBox(width: 8),
                            ...catProvider.categories.map((category) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: FilterChip(
                                  label: Text(category.name),
                                  selected:
                                      provider.selectedCategory ==
                                      category.name,
                                  onSelected: (selected) {
                                    provider.setCategoryFilter(
                                      selected ? category.name : null,
                                    );
                                  },
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : provider.error != null
                          ? ErrorState(
                              message: provider.error!,
                              onRetry: () =>
                                  context.read<PartProvider>().loadParts(),
                            )
                          : provider.parts.isEmpty
                          ? const EmptyState()
                          : const PartTable(),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
