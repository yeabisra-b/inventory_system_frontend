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
      setState(() => _searchQuery = _searchController.text.trim().toLowerCase());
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
      final matchesSearch = _searchQuery.isEmpty ||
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
          cmp = (a.partName ?? '')
              .toLowerCase()
              .compareTo((b.partName ?? '').toLowerCase());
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
      backgroundColor: Colors.white,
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
                color: active ? const Color(0xFF4F46E5) : Colors.grey,
                size: 20,
              ),
              title: Text(
                label,
                style: TextStyle(
                  fontWeight:
                      active ? FontWeight.w600 : FontWeight.normal,
                  color: active
                      ? const Color(0xFF4F46E5)
                      : const Color(0xFF0F172A),
                ),
              ),
              trailing: active
                  ? const Icon(Icons.check,
                      color: Color(0xFF4F46E5), size: 18)
                  : null,
            );
          }

          return SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text('Sort by',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: Color(0xFF0F172A))),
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
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Stock Movements',
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
            Text(
              'Track incoming and outgoing inventory transactions.',
              style: TextStyle(
                color: Color(0xFF64748B),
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
                  const Icon(Icons.error_outline,
                      size: 48, color: Color(0xFFDC2626)),
                  const SizedBox(height: 16),
                  Text(provider.error!,
                      style: const TextStyle(color: Color(0xFF64748B))),
                  const SizedBox(height: 16),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4F46E5)),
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
    final hasFilters =
        searchController.text.isNotEmpty || typeFilter != 'All';

    return Column(
      children: [
        // ── Mobile filter bar ──────────────────────────────────────────
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              // Search
              Expanded(
                child: TextField(
                  controller: searchController,
                  decoration: InputDecoration(
                    hintText: 'Search part…',
                    hintStyle:
                        const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                    prefixIcon: const Icon(Icons.search,
                        color: Color(0xFF94A3B8), size: 18),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide:
                          const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: Color(0xFF4F46E5), width: 1.5),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Type filter chip
              _TypeChipButton(
                value: typeFilter,
                onChanged: onTypeChanged,
              ),
              const SizedBox(width: 8),
              // Sort button
              InkWell(
                onTap: onSortTap,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFFF8FAFC),
                  ),
                  child: const Icon(Icons.sort_rounded,
                      color: Color(0xFF64748B), size: 20),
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
                  itemBuilder: (context, i) =>
                      _MovementCard(movement: rows[i]),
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
                  ? const Color(0xFF4F46E5)
                  : const Color(0xFFCBD5E1)),
          borderRadius: BorderRadius.circular(8),
          color: value != 'All'
              ? const Color(0xFFEEF2FF)
              : const Color(0xFFF8FAFC),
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
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.expand_more,
                size: 16,
                color: value != 'All'
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFF64748B)),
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
              iconBg: const Color(0xFFEEF2FF),
              iconColor: const Color(0xFF4F46E5),
              label: 'Total',
              value: movements.length.toString()),
          const SizedBox(width: 8),
          _MiniStat(
              icon: Icons.trending_up_rounded,
              iconBg: const Color(0xFFDCFCE7),
              iconColor: const Color(0xFF15803D),
              label: 'In',
              value: '+$totalIn'),
          const SizedBox(width: 8),
          _MiniStat(
              icon: Icons.trending_down_rounded,
              iconBg: const Color(0xFFFEE2E2),
              iconColor: const Color(0xFFB91C1C),
              label: 'Out',
              value: '-$totalOut'),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  color: iconBg, borderRadius: BorderRadius.circular(6)),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          color: Color(0xFF64748B), fontSize: 10)),
                  Text(value,
                      style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isIn
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isIn ? 'Stock In' : 'Stock Out',
                    style: TextStyle(
                      color: isIn
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB91C1C),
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
                  iconColor:
                      isIn ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                  label:
                      '${isIn ? '+' : '-'}${movement.quantity} units',
                ),
                const SizedBox(width: 8),
                // Remaining stock
                if (movement.remainingStock != null)
                  _CardPill(
                    icon: Icons.inventory_2_outlined,
                    iconColor: const Color(0xFF4F46E5),
                    label: '${movement.remainingStock} left',
                  ),
                const Spacer(),
                // Timestamp
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(dateStr,
                        style: const TextStyle(
                            color: Color(0xFF64748B), fontSize: 12)),
                    Text(timeStr,
                        style: const TextStyle(
                            color: Color(0xFF94A3B8), fontSize: 11)),
                  ],
                ),
              ],
            ),
            // Row 3: Reason (if present)
            if (movement.reason != null && movement.reason!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.info_outline,
                      size: 13, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      movement.reason!,
                      style: const TextStyle(
                          color: Color(0xFF94A3B8), fontSize: 12),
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

  const _CardPill(
      {required this.icon, required this.iconColor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: iconColor),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: iconColor, fontSize: 12, fontWeight: FontWeight.w500)),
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
    final hasFilters =
        searchController.text.isNotEmpty || typeFilter != 'All';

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
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFE2E8F0)),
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
              hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
              prefixIcon:
                  const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFF4F46E5), width: 1.5),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: typeFilter,
              icon: const Icon(Icons.expand_more,
                  size: 18, color: Color(0xFF64748B)),
              items: const [
                DropdownMenuItem(value: 'All', child: Text('All Types')),
                DropdownMenuItem(value: 'IN', child: Text('Stock In')),
                DropdownMenuItem(value: 'OUT', child: Text('Stock Out')),
              ],
              onChanged: onTypeChanged,
              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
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
          iconBg: const Color(0xFFEEF2FF),
          iconColor: const Color(0xFF4F46E5),
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Total Stock In',
          value: '+$totalIn',
          icon: Icons.trending_up_rounded,
          iconBg: const Color(0xFFDCFCE7),
          iconColor: const Color(0xFF15803D),
        ),
        const SizedBox(width: 12),
        _StatCard(
          label: 'Total Stock Out',
          value: '-$totalOut',
          icon: Icons.trending_down_rounded,
          iconBg: const Color(0xFFFEE2E2),
          iconColor: const Color(0xFFB91C1C),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: iconBg, borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Color(0xFF64748B), fontSize: 12)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w700,
                        fontSize: 18)),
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
    const accent = Color(0xFF4F46E5);
    final isActive = col != null && sortBy == col;

    return DataColumn(
      onSort: col != null ? (i, asc) => onSort(col) : null,
      label: col == null
          ? Text(label,
              style: const TextStyle(fontWeight: FontWeight.w600))
          : GestureDetector(
              onTap: () => onSort(col),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isActive ? accent : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: isActive
                          ? Icon(
                              ascending
                                  ? Icons.arrow_upward
                                  : Icons.arrow_downward,
                              key: ValueKey('${col.name}_$ascending'),
                              size: 13,
                              color: accent,
                            )
                          : Icon(
                              Icons.unfold_more,
                              key: ValueKey('${col.name}_inactive'),
                              size: 13,
                              color: Colors.grey.shade400,
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor:
              WidgetStateProperty.all(const Color(0xFFF8FAFC)),
          headingTextStyle: const TextStyle(
              fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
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

            return DataRow(cells: [
              DataCell(Text(dateStr,
                  style: const TextStyle(
                      color: Color(0xFF64748B), fontSize: 13))),
              DataCell(Text(
                m.partName ?? 'Part #${m.partId}',
                style: const TextStyle(
                    fontWeight: FontWeight.w500, color: Color(0xFF0F172A)),
              )),
              DataCell(
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isIn
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isIn ? 'Stock In' : 'Stock Out',
                    style: TextStyle(
                      color: isIn
                          ? const Color(0xFF15803D)
                          : const Color(0xFFB91C1C),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              DataCell(Text(
                isIn ? '+${m.quantity}' : '-${m.quantity}',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isIn
                      ? const Color(0xFF15803D)
                      : const Color(0xFFB91C1C),
                ),
              )),
              DataCell(Text(
                m.remainingStock?.toString() ?? '—',
                style: const TextStyle(color: Color(0xFF0F172A)),
              )),
              DataCell(Text(
                m.reason ?? 'Manual Adjustment',
                style: const TextStyle(color: Color(0xFF64748B)),
                overflow: TextOverflow.ellipsis,
              )),
            ]);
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
            color: const Color(0xFF4F46E5).withAlpha(80),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters ? 'No matching transactions' : 'No stock movements yet',
            style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
                fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try adjusting your search or filter.'
                : 'Use + / − on Parts to record transactions.',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
