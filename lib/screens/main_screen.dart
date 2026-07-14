import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/part_provider.dart';
import '../providers/category_provider.dart';
import '../providers/stock_movement_provider.dart';
import '../providers/dashboard_provider.dart';
import 'dashboard/dashboard_screen.dart';
import 'parts/parts_screen.dart';
import 'categories/categories_screen.dart';
import 'stock/stock_movements_screen.dart';
import 'daily_sales/daily_sales_screen.dart';
import 'settings/settings_screen.dart';
import 'desktop_shell.dart';
import 'mobile_shell.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load initial data once when the app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PartProvider>().loadParts();
      context.read<CategoryProvider>().loadCategories();
      context.read<StockMovementProvider>().loadAllMovements();
      context.read<DashboardProvider>().loadAll();
    });
  }

  // All screens kept alive via IndexedStack
  final List<Widget> _screens = const [
    DashboardScreen(),
    DailySalesScreen(),
    PartsScreen(),
    CategoriesScreen(),
    StockMovementsScreen(),
    SettingsScreen(),
  ];

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = IndexedStack(
      index: _selectedIndex,
      children: _screens,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return DesktopShell(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            child: content,
          );
        }
        return MobileShell(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _onDestinationSelected,
          child: content,
        );
      },
    );
  }
}
