import 'package:flutter/material.dart';

class AppTheme {
  // 🎨 Color Palette
  static const Color midnightBlue = Color(0xFF0B1320); // Background
  static const Color deepFogBlue = Color(0xFF13263A); // Cards
  static const Color ashBlue = Color(0xFF1E3A4C); // Inputs
  static const Color anomalyRed = Color(0xFFE53935); // Primary CTA
  static const Color neonMagenta = Color(0xFFFF2E93); // Focus/Active
  static const Color mistWhite = Color(0xFFE6EDF3); // Primary text
  static const Color mutedFog = Color(0xFF9FB3C8); // Secondary text
  static const Color shadowBlack = Color(0xFF05080D); // Overlay

  // 🧠 Typography
  static final TextStyle heading = TextStyle(
    fontFamily: 'Oswald',
    fontWeight: FontWeight.w700,
    letterSpacing: 0.04,
    color: mistWhite,
  );

  static final TextStyle body = TextStyle(
    fontFamily: 'Inter',
    fontWeight: FontWeight.w400,
    color: mistWhite,
    height: 1.6,
  );

  static final TextStyle techAccent = TextStyle(
    fontFamily: 'JetBrainsMono',
    fontWeight: FontWeight.w500,
    color: mistWhite,
  );

  // 🧩 UI Components
  static BoxDecoration cardDecoration = BoxDecoration(
    color: deepFogBlue,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.55),
        blurRadius: 40,
        offset: Offset(0, 12),
      ),
    ],
  );

  static InputBorder inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: ashBlue, width: 1),
  );

  static InputBorder inputBorderFocused = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: neonMagenta, width: 1),
  );
}
