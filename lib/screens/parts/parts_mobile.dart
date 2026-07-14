import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/part_provider.dart';
import '../../providers/category_provider.dart';
import 'widgets/search_bar.dart';
import 'widgets/part_card.dart';
import 'widgets/empty_state.dart';

import 'widgets/error_state.dart';

import 'widgets/part_form_dialog.dart';

class PartsMobile extends StatelessWidget {
  const PartsMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parts'),
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(60),
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: PartSearchBar(),
          ),
        ),
      ),
      body: Column(
        children: [
          Consumer2<PartProvider, CategoryProvider>(
            builder: (context, provider, catProvider, child) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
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
                            selected: provider.selectedCategory == category.name,
                            onSelected: (selected) {
                              provider.setCategoryFilter(selected ? category.name : null);
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              );
            },
          ),
          Expanded(
            child: Consumer<PartProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (provider.error != null) {
                  return ErrorState(
                    message: provider.error!,
                    onRetry: () => context.read<PartProvider>().loadParts(),
                  );
                }
                if (provider.parts.isEmpty) {
                  return const EmptyState();
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: provider.parts.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return PartCard(part: provider.parts[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const PartFormDialog(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
