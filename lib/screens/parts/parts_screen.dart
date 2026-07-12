import 'package:flutter/material.dart';
import 'parts_desktop.dart';
import 'parts_mobile.dart';

class PartsScreen extends StatelessWidget {
  const PartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return const PartsDesktop();
        }
        return const PartsMobile();
      },
    );
  }
}

