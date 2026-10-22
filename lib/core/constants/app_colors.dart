import 'package:flutter/material.dart';

/// Semantic and design tokens defined in Stitch Project 3777255762657226274
/// Campus Lost & Found Design System ("Campus Reconnect")
class AppColors {
  AppColors._();

  // Primary Institutional Palette
  static const Color primary = Color(0xFF1C2DC4);
  static const Color primaryHover = Color(0xFF2E3BB0);
  static const Color primaryContainer = Color(0xFFEEF0FD);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onPrimaryContainer = Color(0xFF0B1569);

  // LOST Semantic Accent (Amber / Coral)
  static const Color lostAccent = Color(0xFFE8590C);
  static const Color lostContainer = Color(0xFFFFF2EB);
  static const Color onLostContainer = Color(0xFF4A1800);

  // FOUND Semantic Accent (Balanced Teal Green)
  static const Color foundAccent = Color(0xFF0C8F7A);
  static const Color foundContainer = Color(0xFFE7F8F4);
  static const Color onFoundContainer = Color(0xFF00382E);

  // Surfaces & Backgrounds
  static const Color surface = Color(0xFFFAFAFC);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceContainer = Color(0xFFF1F2F6);
  static const Color surfaceContainerLow = Color(0xFFF6F7FA);
  static const Color surfaceContainerHigh = Color(0xFFE8E8EA);

  // Text Hierarchies
  static const Color textPrimary = Color(0xFF14161F);
  static const Color textSecondary = Color(0xFF636878);
  static const Color textTertiary = Color(0xFF8F94A6);

  // Outlines & Dividers
  static const Color outline = Color(0xFFE2E4EB);
  static const Color outlineVariant = Color(0xFFECEEF4);

  // Feedback Colors
  static const Color success = Color(0xFF1E8E3E);
  static const Color warning = Color(0xFFB26A00);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);
}
