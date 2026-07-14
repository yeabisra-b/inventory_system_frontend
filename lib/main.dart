import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/category_provider.dart';
import 'providers/part_provider.dart';
import 'providers/stock_movement_provider.dart';
import 'providers/dashboard_provider.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => PartProvider()),
        ChangeNotifierProvider(create: (_) => StockMovementProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          primary: const Color(0xFF4F46E5),
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF0F172A),
        ).copyWith(
          secondary: const Color(0xFF64748B),
        ),
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: const Color(0xFF64748B),
          displayColor: const Color(0xFF0F172A),
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

