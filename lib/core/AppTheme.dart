import 'package:flutter/material.dart';
import 'AppColors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.lightGrey,
      fontFamily: 'Inter',
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.dark,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightGrey,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w800, letterSpacing: -1.1),
        headlineMedium: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w800, letterSpacing: -.6),
        titleLarge: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: AppColors.text, height: 1.55),
        bodyMedium: TextStyle(color: AppColors.muted, height: 1.5),
      ),
      dividerColor: AppColors.border,
    );
  }

  static ThemeData get dark {
    const background = Color(0xFF06152D);
    const surface = Color(0xCC071A35);
    const elevatedSurface = Color(0xE6102748);
    const primaryText = Color(0xFFF4F7FF);
    const secondaryText = Color(0xFFCAD8EE);
    const mutedText = Color(0xFFA8BCD8);
    const outline = Color(0x665E91C8);

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: const Color(0xFF9B96FF),
      onPrimary: Colors.white,
      secondary: AppColors.secondary,
      onSecondary: const Color(0xFF17233B),
      surface: surface,
      onSurface: primaryText,
      error: const Color(0xFFFF8A80),
      onError: const Color(0xFF2B0909),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      // Transparent scaffolds allow the shared animated login/register
      // background to remain visible behind every page in dark mode.
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: background,
      fontFamily: 'Inter',
      visualDensity: VisualDensity.adaptivePlatformDensity,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xCC071A35),
        foregroundColor: primaryText,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: outline),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: elevatedSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(color: primaryText, fontWeight: FontWeight.w800, fontSize: 20),
        contentTextStyle: TextStyle(color: secondaryText, height: 1.5),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xB31A3556),
        hintStyle: const TextStyle(color: mutedText),
        labelStyle: const TextStyle(color: secondaryText),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF8BD9FF), width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF087BEA),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF34516F),
          disabledForegroundColor: const Color(0xFFCAD8EE),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFB9C5FF),
          side: const BorderSide(color: outline),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: const Color(0xFFB9C5FF)),
      ),
      iconTheme: const IconThemeData(color: secondaryText),
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: primaryText, fontWeight: FontWeight.w900),
        displayMedium: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
        headlineLarge: TextStyle(color: primaryText, fontWeight: FontWeight.w800, letterSpacing: -1.1),
        headlineMedium: TextStyle(color: primaryText, fontWeight: FontWeight.w800, letterSpacing: -.6),
        titleLarge: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
        titleMedium: TextStyle(color: primaryText, fontWeight: FontWeight.w700),
        titleSmall: TextStyle(color: secondaryText, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(color: secondaryText, height: 1.55),
        bodyMedium: TextStyle(color: mutedText, height: 1.5),
        bodySmall: TextStyle(color: mutedText),
        labelLarge: TextStyle(color: primaryText, fontWeight: FontWeight.w700),
      ),
      dividerColor: outline,
      listTileTheme: const ListTileThemeData(
        textColor: primaryText,
        iconColor: secondaryText,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xE6071A35),
        selectedItemColor: Color(0xFFFFD76A),
        unselectedItemColor: secondaryText,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xE6071A35),
        indicatorColor: Color(0x553F68A0),
        labelTextStyle: WidgetStatePropertyAll(TextStyle(color: secondaryText)),
      ),
    );
  }
}
