import 'package:flutter/material.dart';

/// Dark theme definition for the Inventory Management System.
///
/// Professional desktop-oriented dark theme following Material 3 guidelines.
/// Uses dark gray backgrounds (no pure black), subtle borders, and
/// a toned-down indigo accent that remains readable on dark surfaces.
ThemeData buildDarkTheme() {
  const seedColor = Color(0xFF818CF8); // Lighter indigo for dark surfaces
  const scaffoldBg = Color(0xFF121212);
  const surfaceColor = Color(0xFF1E1E1E);
  const surfaceContainerColor = Color(0xFF252525);
  const onSurfaceColor = Color(0xFFE2E8F0);
  const secondaryColor = Color(0xFF94A3B8);
  const outlineColor = Color(0xFF3A3A3A);

  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF4F46E5),
    brightness: Brightness.dark,
    primary: seedColor,
    onPrimary: const Color(0xFF1E1E1E),
    surface: surfaceColor,
    onSurface: onSurfaceColor,
    secondary: secondaryColor,
    onSecondary: const Color(0xFF1E1E1E),
    error: const Color(0xFFEF4444),
    onError: Colors.white,
    outline: outlineColor,
    outlineVariant: const Color(0xFF2E2E2E),
    surfaceContainerLowest: const Color(0xFF1A1A1A),
    surfaceContainerLow: const Color(0xFF202020),
    surfaceContainer: surfaceContainerColor,
    surfaceContainerHigh: const Color(0xFF2C2C2C),
    surfaceContainerHighest: const Color(0xFF333333),
    onSurfaceVariant: secondaryColor,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: scaffoldBg,
    textTheme: ThemeData.dark().textTheme.apply(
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
      color: surfaceColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: outlineColor),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surfaceContainerColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(
      color: colorScheme.outlineVariant,
      thickness: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1A1A1A),
      labelStyle: TextStyle(color: secondaryColor),
      floatingLabelStyle: TextStyle(color: secondaryColor),
      hintStyle: TextStyle(color: secondaryColor.withAlpha(150)),
      prefixIconColor: secondaryColor,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: outlineColor),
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
        foregroundColor: const Color(0xFF1E1E1E),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: surfaceContainerColor,
      contentTextStyle: TextStyle(color: onSurfaceColor),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dataTableTheme: DataTableThemeData(
      headingRowColor: WidgetStateProperty.all(const Color(0xFF252525)),
      headingTextStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: onSurfaceColor,
      ),
      dataRowColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return const Color(0xFF2A2A2A);
        }
        if (states.contains(WidgetState.selected)) {
          return seedColor.withAlpha(25);
        }
        return null;
      }),
      dividerThickness: 1,
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surfaceContainerColor,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: const Color(0xFF333333),
        borderRadius: BorderRadius.circular(6),
      ),
      textStyle: TextStyle(color: onSurfaceColor, fontSize: 12),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: surfaceColor,
      indicatorColor: seedColor.withAlpha(40),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: surfaceContainerColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: TextStyle(color: onSurfaceColor, fontSize: 14),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: secondaryColor,
      collapsedIconColor: secondaryColor,
    ),
  );
}
