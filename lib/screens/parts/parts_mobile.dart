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
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const PartFormDialog(),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Consumer2<PartProvider, CategoryProvider>(
            builder: (context, provider, catProvider, child) {
              return Container(
                color: Theme.of(context).colorScheme.surface,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 40, child: PartSearchBar()),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _SortChipButton(
                            value: provider.sortOption,
                            onChanged: (v) => provider.setSortOption(v),
                          ),
                          const SizedBox(width: 8),
                          _StatusChipButton(
                            value: provider.activeFilter,
                            onChanged: (v) => provider.setActiveFilter(v),
                          ),
                          const SizedBox(width: 8),
                          _CategoryChipButton(
                            selectedCategory: provider.selectedCategory,
                            categories: catProvider.categories.map((c) => c.name).toList(),
                            onChanged: (v) => provider.setCategoryFilter(v),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return PartCard(part: provider.parts[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChipButton extends StatelessWidget {
  final ActiveFilter value;
  final ValueChanged<ActiveFilter> onChanged;

  const _StatusChipButton({required this.value, required this.onChanged});

  String get _label {
    switch (value) {
      case ActiveFilter.active:
        return 'Active';
      case ActiveFilter.inactive:
        return 'Inactive';
      case ActiveFilter.all:
        return 'All';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = value != ActiveFilter.all;

    return PopupMenuButton<ActiveFilter>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (ctx) => const [
        PopupMenuItem(value: ActiveFilter.all, child: Text('All Status')),
        PopupMenuItem(value: ActiveFilter.active, child: Text('Active')),
        PopupMenuItem(value: ActiveFilter.inactive, child: Text('Inactive')),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more,
              size: 16,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChipButton extends StatelessWidget {
  final String? selectedCategory;
  final List<String> categories;
  final ValueChanged<String?> onChanged;

  const _CategoryChipButton({
    required this.selectedCategory,
    required this.categories,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = selectedCategory != null;

    return PopupMenuButton<String>(
      initialValue: selectedCategory ?? '',
      onSelected: (val) {
        if (val == '') {
          onChanged(null);
        } else {
          onChanged(val);
        }
      },
      itemBuilder: (ctx) => [
        const PopupMenuItem(value: '', child: Text('All Categories')),
        ...categories.map((c) => PopupMenuItem(value: c, child: Text(c))),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              selectedCategory ?? 'Category',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more,
              size: 16,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _SortChipButton extends StatelessWidget {
  final PartSortOption value;
  final ValueChanged<PartSortOption> onChanged;

  const _SortChipButton({required this.value, required this.onChanged});

  String get _label {
    switch (value) {
      case PartSortOption.name:
        return 'Name';
      case PartSortOption.priceAsc:
        return 'Price (Low to High)';
      case PartSortOption.priceDesc:
        return 'Price (High to Low)';
      case PartSortOption.quantityAsc:
        return 'Stock (Low to High)';
      case PartSortOption.quantityDesc:
        return 'Stock (High to Low)';
      case PartSortOption.recentlyAdded:
        return 'Recently Added';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isActive = value != PartSortOption.recentlyAdded;

    return PopupMenuButton<PartSortOption>(
      initialValue: value,
      onSelected: onChanged,
      itemBuilder: (ctx) => const [
        PopupMenuItem(value: PartSortOption.recentlyAdded, child: Text('Recently Added')),
        PopupMenuItem(value: PartSortOption.name, child: Text('Name (A-Z)')),
        PopupMenuItem(value: PartSortOption.priceAsc, child: Text('Price (Low to High)')),
        PopupMenuItem(value: PartSortOption.priceDesc, child: Text('Price (High to Low)')),
        PopupMenuItem(value: PartSortOption.quantityAsc, child: Text('Stock (Low to High)')),
        PopupMenuItem(value: PartSortOption.quantityDesc, child: Text('Stock (High to Low)')),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isActive
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surface,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sort,
              size: 16,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              _label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isActive
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more,
              size: 16,
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
