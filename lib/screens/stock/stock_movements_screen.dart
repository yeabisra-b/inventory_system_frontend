import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/stock_movement.dart';
import '../../providers/stock_movement_provider.dart';

enum _SortCol { timestamp, partName, quantity }

class StockMovementsScreen extends StatefulWidget {
  const StockMovementsScreen({super.key});

  @override
  State<StockMovementsScreen> createState() => _StockMovementsScreenState();
}

class _StockMovementsScreenState extends State<StockMovementsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _typeFilter = 'All'; // 'All' | 'IN' | 'OUT'

  _SortCol _sortBy = _SortCol.timestamp;
  bool _ascending = false; // newest first by default

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StockMovementProvider>().loadAllMovements();
    });
    _searchController.addListener(() {
      setState(
        () => _searchQuery = _searchController.text.trim().toLowerCase(),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSort(_SortCol col) {
    setState(() {
      if (_sortBy == col) {
        _ascending = !_ascending;
      } else {
        _sortBy = col;
        _ascending = col != _SortCol.timestamp;
      }
    });
  }

  List<StockMovement> _applyFiltersAndSort(List<StockMovement> all) {
    var filtered = all.where((m) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          (m.partName?.toLowerCase().contains(_searchQuery) ?? false);
      final matchesType =
          _typeFilter == 'All' || m.movementType.toJsonString() == _typeFilter;
      return matchesSearch && matchesType;
    }).toList();

    filtered.sort((a, b) {
      int cmp;
      switch (_sortBy) {
        case _SortCol.timestamp:
          cmp = a.movementDate.compareTo(b.movementDate);
          break;
        case _SortCol.partName:
          cmp = (a.partName ?? '').toLowerCase().compareTo(
            (b.partName ?? '').toLowerCase(),
          );
          break;
        case _SortCol.quantity:
          cmp = a.quantity.compareTo(b.quantity);
          break;
      }
      return _ascending ? cmp : -cmp;
    });
    return filtered;
  }

  // Mobile sort sheet
  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          void pick(_SortCol col) {
            setState(() {
              if (_sortBy == col) {
                _ascending = !_ascending;
              } else {
                _sortBy = col;
                _ascending = col != _SortCol.timestamp;
              }
            });
            setSheetState(() {});
          }

          Widget tile(String label, _SortCol col) {
            final active = _sortBy == col;
            return ListTile(
              onTap: () => pick(col),
              leading: Icon(
                active
                    ? (_ascending ? Icons.arrow_upward : Icons.arrow_downward)
                    : Icons.unfold_more,
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
              title: Text(
                label,
                style: TextStyle(
                  fontWeight: active ? FontWeight.w600 : FontWeight.normal,
                  color: active
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
              trailing: active
                  ? Icon(
                      Icons.check,
                      color: Theme.of(context).colorScheme.primary,
                      size: 18,
                    )
                  : null,
            );
          }

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Sort by',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                tile('Timestamp', _SortCol.timestamp),
                tile('Part Name', _SortCol.partName),
                tile('Quantity Changed', _SortCol.quantity),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stock Movements',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            Text(
              'Track incoming and outgoing inventory transactions.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: Consumer<StockMovementProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'We couldn\'t connect to the server. Please check your connection and try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () => provider.loadAllMovements(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final rows = _applyFiltersAndSort(provider.movements);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 700;
              return isMobile
                  ? _MobileLayout(
                      movements: provider.movements,
                      rows: rows,
                      searchController: _searchController,
                      typeFilter: _typeFilter,
                      onTypeChanged: (v) =>
                          setState(() => _typeFilter = v ?? 'All'),
                      onSortTap: _showSortSheet,
                      sortBy: _sortBy,
                      ascending: _ascending,
                    )
                  : _DesktopLayout(
                      movements: provider.movements,
                      rows: rows,
                      searchController: _searchController,
                      typeFilter: _typeFilter,
                      onTypeChanged: (v) =>
                          setState(() => _typeFilter = v ?? 'All'),
                      sortBy: _sortBy,
                      ascending: _ascending,
                      onSort: _onSort,
                    );
            },
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// MOBILE LAYOUT
// ═══════════════════════════════════════════════════════════════════════════

class _MobileLayout extends StatelessWidget {
  final List<StockMovement> movements;
  final List<StockMovement> rows;
  final TextEditingController searchController;
  final String typeFilter;
  final ValueChanged<String?> onTypeChanged;
  final VoidCallback onSortTap;
  final _SortCol sortBy;
  final bool ascending;

  const _MobileLayout({
    required this.movements,
    required this.rows,
    required this.searchController,
    required this.typeFilter,
    required this.onTypeChanged,
    required this.onSortTap,
    required this.sortBy,
    required this.ascending,
  });

  @override
  Widget build(BuildContext context) {
    final hasFilters = searchController.text.isNotEmpty || typeFilter != 'All';

    return Column(
      children: [
        // ── Mobile filter bar ──────────────────────────────────────────
        Container(
          color: Theme.of(context).colorScheme.surface,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              // Search
              Expanded(
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Search part…',
                    hintStyle: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withAlpha(150),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withAlpha(150),
                      size: 18,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    filled: true,
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerLowest,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Type filter chip
              _TypeChipButton(value: typeFilter, onChanged: onTypeChanged),
              const SizedBox(width: 8),
              // Sort button
              InkWell(
                onTap: onSortTap,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    borderRadius: BorderRadius.circular(8),
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  ),
                  child: Icon(
                    Icons.sort_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),
        // ── Mini stats strip ───────────────────────────────────────────
        _MobileStatsStrip(movements: movements),

        // ── Card list ─────────────────────────────────────────────────
        Expanded(
          child: rows.isEmpty
              ? _EmptyState(hasFilters: hasFilters)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: rows.length,
                  itemBuilder: (context, i) => _MovementCard(movement: rows[i]),
                ),
        ),
      ],
    );
  }
}

// Small filter chip for movement type on mobile
class _TypeChipButton extends StatelessWidget {
  final String value;
  final ValueChanged<String?> onChanged;

  const _TypeChipButton({required this.value, required this.onChanged});

  String get _label => switch (value) {
    'IN' => 'In',
    'OUT' => 'Out',
    _ => 'All',
  };

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      initialValue: value,
      onSelected: (v) => onChanged(v),
      itemBuilder: (ctx) => [
        const PopupMenuItem(value: 'All', child: Text('All Types')),
        const PopupMenuItem(value: 'IN', child: Text('Stock In')),
        const PopupMenuItem(value: 'OUT', child: Text('Stock Out')),
      ],
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          border: Border.all(
            color: value != 'All'
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
          borderRadius: BorderRadius.circular(8),
          color: value != 'All'
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerLowest,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: value != 'All'
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.expand_more,
              size: 16,
              color: value != 'All'
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

// Compact horizontal stats strip for mobile
class _MobileStatsStrip extends StatelessWidget {
  final List<StockMovement> movements;
  const _MobileStatsStrip({required this.movements});

  @override
  Widget build(BuildContext context) {
    final totalIn = movements
        .where((m) => m.movementType == MovementType.stockIn)
        .fold(0, (s, m) => s + m.quantity);
    final totalOut = movements
        .where((m) => m.movementType == MovementType.stockOut)
        .fold(0, (s, m) => s + m.quantity);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          _MiniStat(
            icon: Icons.swap_horiz_rounded,
            iconBg: Theme.of(context).colorScheme.primaryContainer,
            iconColor: Theme.of(context).colorScheme.primary,
            label: 'Total',
            value: movements.length.toString(),
          ),
          const SizedBox(width: 8),
          _MiniStat(
            icon: Icons.trending_up_rounded,
            iconBg: Theme.of(context).colorScheme.secondaryContainer,
            iconColor: Theme.of(context).colorScheme.secondary,
            label: 'In',
            value: '+$totalIn',
          ),
          const SizedBox(width: 8),
          _MiniStat(
            icon: Icons.trending_down_rounded,
            iconBg: Theme.of(context).colorScheme.errorContainer,
            iconColor: Theme.of(context).colorScheme.error,
            label: 'Out',
            value: '-$totalOut',
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  const _MiniStat({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                  Text(
                    value,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Individual transaction card for mobile
class _MovementCard extends StatelessWidget {
  final StockMovement movement;
  const _MovementCard({required this.movement});

  @override
  Widget build(BuildContext context) {
    final isIn = movement.movementType == MovementType.stockIn;
    final date = movement.movementDate.toLocal();
    final dateStr =
        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Part name + badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    movement.partName ?? 'Part #${movement.partId}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isIn
                        ? Theme.of(context).colorScheme.secondaryContainer
                        : Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isIn ? 'Stock In' : 'Stock Out',
                    style: TextStyle(
                      color: isIn
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Row 2: Quantity + Remaining + Timestamp
            Row(
              children: [
                // Qty delta
                _CardPill(
                  icon: isIn ? Icons.add : Icons.remove,
                  iconColor: isIn
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).colorScheme.error,
                  label: '${isIn ? '+' : '-'}${movement.quantity} units',
                ),
                const SizedBox(width: 8),
                // Remaining stock
                if (movement.remainingStock != null)
                  _CardPill(
                    icon: Icons.inventory_2_outlined,
                    iconColor: Theme.of(context).colorScheme.primary,
                    label: '${movement.remainingStock} left',
                  ),
                const Spacer(),
                // Timestamp
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      dateStr,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      timeStr,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant.withAlpha(150),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            // Row 3: Reason (if present)
            if (movement.reason != null && movement.reason!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 13,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurfaceVariant.withAlpha(150),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      movement.reason!,
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurfaceVariant.withAlpha(150),
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CardPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _CardPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: iconColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// DESKTOP LAYOUT
// ═══════════════════════════════════════════════════════════════════════════

class _DesktopLayout extends StatelessWidget {
  final List<StockMovement> movements;
  final List<StockMovement> rows;
  final TextEditingController searchController;
  final String typeFilter;
  final ValueChanged<String?> onTypeChanged;
  final _SortCol sortBy;
  final bool ascending;
  final ValueChanged<_SortCol> onSort;

  const _DesktopLayout({
    required this.movements,
    required this.rows,
    required this.searchController,
    required this.typeFilter,
    required this.onTypeChanged,
    required this.sortBy,
    required this.ascending,
    required this.onSort,
  });

  @override
  Widget build(BuildContext context) {
    final hasFilters = searchController.text.isNotEmpty || typeFilter != 'All';

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Filter bar
          _DesktopFilterBar(
            searchController: searchController,
            typeFilter: typeFilter,
            onTypeChanged: onTypeChanged,
          ),
          const SizedBox(height: 20),
          // Stats cards
          _StatsRow(movements: movements),
          const SizedBox(height: 20),
          // Table
          Expanded(
            child: Card(
              elevation: 0,
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: rows.isEmpty
                  ? _EmptyState(hasFilters: hasFilters)
                  : _MovementsTable(
                      rows: rows,
                      sortBy: sortBy,
                      ascending: ascending,
                      onSort: onSort,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DesktopFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final String typeFilter;
  final ValueChanged<String?> onTypeChanged;

  const _DesktopFilterBar({
    required this.searchController,
    required this.typeFilter,
    required this.onTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: 'Search by part name…',
              hintStyle: TextStyle(
                color: Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant.withAlpha(150),
              ),
              prefixIcon: Icon(
                Icons.search,
                color: Theme.of(
                  context,
                ).colorScheme.onSurfaceVariant.withAlpha(150),
                size: 20,
              ),
              filled: true,
              fillColor: Theme.of(context).colorScheme.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Theme.of(context).colorScheme.outline),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: typeFilter,
              icon: Icon(
                Icons.expand_more,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Types')),
                DropdownMenuItem(value: 'IN', child: Text('Stock In')),
                DropdownMenuItem(value: 'OUT', child: Text('Stock Out')),
              ],
              onChanged: onTypeChanged,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Stats row (desktop) ─────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final List<StockMovement> movements;
  const _StatsRow({required this.movements});

  @override
  Widget build(BuildContext context) {
    final totalIn = movements
        .where((m) => m.movementType == MovementType.stockIn)
        .fold(0, (s, m) => s + m.quantity);
    final totalOut = movements
        .where((m) => m.movementType == MovementType.stockOut)
        .fold(0, (s, m) => s + m.quantity);

    return Row(
      children: [
        _StatCard(
          label: 'Total Transactions',
          value: movements.length.toString(),
          icon: Icons.swap_horiz_rounded,
          iconBg: Theme.of(context).colorScheme.primaryContainer,
          iconColor: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Total Stock In',
          value: '+$totalIn',
          icon: Icons.trending_up_rounded,
          iconBg: Theme.of(context).colorScheme.secondaryContainer,
          iconColor: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Total Stock Out',
          value: '-$totalOut',
          icon: Icons.trending_down_rounded,
          iconBg: Theme.of(context).colorScheme.errorContainer,
          iconColor: Theme.of(context).colorScheme.error,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Desktop data table ───────────────────────────────────────────────────────

class _MovementsTable extends StatelessWidget {
  final List<StockMovement> rows;
  final _SortCol sortBy;
  final bool ascending;
  final ValueChanged<_SortCol> onSort;

  const _MovementsTable({
    required this.rows,
    required this.sortBy,
    required this.ascending,
    required this.onSort,
  });

  DataColumn _col(String label, _SortCol? col) {
    return DataColumn(
      onSort: col != null ? (i, asc) => onSort(col) : null,
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Theme.of(context).colorScheme.surfaceContainerLowest,
          ),
          headingTextStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          dataRowMinHeight: 52,
          dataRowMaxHeight: 52,
          dividerThickness: 1,
          columns: [
            _col('Timestamp', _SortCol.timestamp),
            _col('Part Name', _SortCol.partName),
            _col('Type', null),
            _col('Qty Changed', _SortCol.quantity),
            _col('Remaining Stock', null),
            _col('Reason / Source', null),
          ],
          rows: rows.map((m) {
            final isIn = m.movementType == MovementType.stockIn;
            final date = m.movementDate.toLocal();
            final dateStr =
                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}  '
                '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

            return DataRow(
              cells: [
                DataCell(
                  Text(
                    dateStr,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    m.partName ?? 'Part #${m.partId}',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isIn
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isIn ? 'Stock In' : 'Stock Out',
                      style: TextStyle(
                        color: isIn
                            ? Theme.of(context).colorScheme.secondary
                            : Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    isIn ? '+${m.quantity}' : '-${m.quantity}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isIn
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    m.remainingStock?.toString() ?? '—',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    m.reason ?? 'Manual Adjustment',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ── Shared empty state ───────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool hasFilters;
  const _EmptyState({required this.hasFilters});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.search_off : Icons.swap_horiz_rounded,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withAlpha(80),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No matching transactions' : 'No stock movements yet',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try adjusting your search or filter.'
                : 'Use + / − on Parts to record transactions.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
