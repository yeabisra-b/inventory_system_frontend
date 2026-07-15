import 'package:flutter/material.dart';

/// Light theme definition for the Inventory Management System.
///
/// Preserves the existing visual identity with an indigo primary,
/// slate-toned text hierarchy, and light gray scaffold background.
ThemeData buildLightTheme() {
  const seedColor = Color(0xFF4F46E5);
  const onSurfaceColor = Color(0xFF0F172A);
  const secondaryColor = Color(0xFF64748B);
  const scaffoldBg = Color(0xFFF8FAFC);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: seedColor,
    brightness: Brightness.light,
    primary: seedColor,
    onPrimary: Colors.white,
    surface: const Color(0xFFFFFFFF),
    onSurface: onSurfaceColor,
    secondary: secondaryColor,
    onSecondary: Colors.white,
    error: const Color(0xFFDC2626),
    onError: Colors.white,
    outline: const Color(0xFFCBD5E1),
    outlineVariant: const Color(0xFFE2E8F0),
    surfaceContainerLowest: const Color(0xFFF8FAFC),
    surfaceContainerLow: const Color(0xFFF1F5F9),
    surfaceContainer: const Color(0xFFE2E8F0),
    surfaceContainerHigh: const Color(0xFFCBD5E1),
    surfaceContainerHighest: const Color(0xFFF1F5F9),
    onSurfaceVariant: secondaryColor,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: scaffoldBg,
    textTheme: ThemeData.light().textTheme.apply(
      bodyColor: secondaryColor,
      displayColor: onSurfaceColor,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBg,
      foregroundColor: onSurfaceColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: onSurfaceColor,
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      labelStyle: TextStyle(color: secondaryColor),
      floatingLabelStyle: TextStyle(color: secondaryColor),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: colorScheme.outline),
        borderRadius: BorderRadius.circular(6),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: seedColor, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: colorScheme.error),
        borderRadius: BorderRadius.circular(6),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: seedColor,
        foregroundColor: Colors.white,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
      headingTextStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: onSurfaceColor,
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: onSurfaceColor,
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: const TextStyle(color: Colors.white, fontSize: 12),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: seedColor.withAlpha(30),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: TextStyle(color: onSurfaceColor, fontSize: 14),
    ),
  );
}
