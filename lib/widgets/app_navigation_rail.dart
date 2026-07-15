import 'package:flutter/material.dart';

class AppNavigationRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const AppNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final sidebarBg = isDark
        ? theme.colorScheme.surfaceContainer
        : const Color(0xFF1E293B);
    const activeText = Colors.white;
    const inactiveText = Color(0xFF64748B);
    final primaryAccent = theme.colorScheme.primary;

    return Container(
      width: 100,
      decoration: BoxDecoration(color: sidebarBg),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24.0),
            child: Column(
              children: [
                Icon(
                  Icons.inventory_rounded,
                  size: 32,
                  color: primaryAccent,
                ),
                const SizedBox(height: 8),
                Text(
                  'Inventory',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: primaryAccent,
                  ),
                ),
              ],
            ),
          ),
          _NavItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard,
            label: 'Dashboard',
            isSelected: selectedIndex == 0,
            onTap: () => onDestinationSelected(0),
            activeColor: activeText,
            inactiveColor: inactiveText,
            accentColor: primaryAccent,
          ),
          _NavItem(
            icon: Icons.auto_graph_outlined,
            selectedIcon: Icons.auto_graph,
            label: 'Sales',
            isSelected: selectedIndex == 1,
            onTap: () => onDestinationSelected(1),
            activeColor: activeText,
            inactiveColor: inactiveText,
            accentColor: primaryAccent,
          ),
          _NavItem(
            icon: Icons.inventory_2_outlined,
            selectedIcon: Icons.inventory_2,
            label: 'Parts',
            isSelected: selectedIndex == 2,
            onTap: () => onDestinationSelected(2),
            activeColor: activeText,
            inactiveColor: inactiveText,
            accentColor: primaryAccent,
          ),
          _NavItem(
            icon: Icons.category_outlined,
            selectedIcon: Icons.category,
            label: 'Categories',
            isSelected: selectedIndex == 3,
            onTap: () => onDestinationSelected(3),
            activeColor: activeText,
            inactiveColor: inactiveText,
            accentColor: primaryAccent,
          ),
          _NavItem(
            icon: Icons.swap_horiz_outlined,
            selectedIcon: Icons.swap_horiz_rounded,
            label: 'Movements',
            isSelected: selectedIndex == 4,
            onTap: () => onDestinationSelected(4),
            activeColor: activeText,
            inactiveColor: inactiveText,
            accentColor: primaryAccent,
          ),
          const Spacer(),
          _NavItem(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings,
            label: 'Settings',
            isSelected: selectedIndex == 5,
            onTap: () => onDestinationSelected(5),
            activeColor: activeText,
            inactiveColor: inactiveText,
            accentColor: primaryAccent,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;
  final Color accentColor;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      hoverColor: Colors.white.withAlpha(10),
      child: SizedBox(
        height: 72,
        child: Stack(
          children: [
            if (isSelected)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 3, color: accentColor),
              ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? selectedIcon : icon,
                    color: isSelected ? activeColor : inactiveColor,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? activeColor : inactiveColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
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
