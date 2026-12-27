import 'package:flutter/material.dart';

/// Mehnat Se brand palette from the supplied Figma design pack.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF625CEB);
  static const Color primaryDark = Color(0xFF514BCF);
  static const Color secondary = Color(0xFFFFC52B);
  static const Color dark = Color(0xFF202334);
  static const Color text = Color(0xFF35384B);
  static const Color muted = Color(0xFF777B91);
  static const Color white = Colors.white;
  static const Color lightGrey = Color(0xFFF5F5FB);
  static const Color border = Color(0xFFE8E8F1);
  static const Color teal = Color(0xFF2B9BAA);
  static const Color success = Color(0xFF249B78);
  static const Color navy = Color(0xFF092B70);
  static const Color blue = Color(0xFF086FE8);
  static const Color deepBlue = Color(0xFF0645B5);
  static const Color borderBlue = Color(0xFFC5E3FF);
  static const Color surfaceTint = Color(0xFFF4F9FF);
  static const Color surfaceTintEnd = Color(0xFFE7F2FF);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF817BFF)],
  );
}
