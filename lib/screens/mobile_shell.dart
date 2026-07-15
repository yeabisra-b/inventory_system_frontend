import 'package:flutter/material.dart';
import '../../widgets/app_floating_menu.dart';

class MobileShell extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget child;

  const MobileShell({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            builder: (context) => AppFloatingMenu(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                Navigator.pop(context); // Close the menu
                onDestinationSelected(index);
              },
            ),
          );
        },
        child: const Icon(Icons.menu),
      ),
    );
  }
}
