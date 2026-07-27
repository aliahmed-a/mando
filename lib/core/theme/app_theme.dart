import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const double radius = 14;

  // Teal ramp — kept as named constants so screens needing a one-off tint
  // (e.g. a status chip) can reach for the same palette instead of ad-hoc hex.
  static const teal50 = Color(0xFFE1F5EE);
  static const teal200 = Color(0xFF5DCAA5);
  static const teal600 = Color(0xFF0F6E56);
  static const teal800 = Color(0xFF085041);

  static const pageBackground = Color(0xFFF5F7F6);
  static const _cardBorder = Color(0xFFE3E8E6);

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(seedColor: teal600).copyWith(
      primary: teal600,
      onPrimary: Colors.white,
      primaryContainer: teal50,
      onPrimaryContainer: teal800,
      secondaryContainer: teal50,
      onSecondaryContainer: teal800,
      surface: Colors.white,
      surfaceContainerHighest: Colors.white,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: const BorderSide(color: _cardBorder),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: pageBackground,
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
        titleSmall: TextStyle(fontWeight: FontWeight.w600),
      ).apply(bodyColor: const Color(0xFF1B1F1E), displayColor: const Color(0xFF1B1F1E)),
      appBarTheme: const AppBarTheme(
        backgroundColor: pageBackground,
        foregroundColor: Color(0xFF1B1F1E),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Color(0xFF1B1F1E)),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: shape,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: Color(0xFFF0F2F1),
        side: BorderSide.none,
        shape: StadiumBorder(),
        labelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      dividerTheme: const DividerThemeData(color: _cardBorder, thickness: 1, space: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        elevation: 0,
        indicatorColor: teal50,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? teal800 : const Color(0xFF6B726F),
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected) ? teal800 : const Color(0xFF6B726F),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: _cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: _cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        // Without this, focusing an invalid field falls back to focusedBorder
        // and the red outline disappears exactly when the user taps in to fix
        // it — the one moment it needs to still be there.
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: colorScheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          side: const BorderSide(color: _cardBorder),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
        iconColor: const Color(0xFF6B726F),
      ),
    );
  }
}
