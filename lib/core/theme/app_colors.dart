import 'package:flutter/material.dart';

class AppColors {
  // Private constructor to prevent instantiation
  const AppColors._();

  // Primary Brand Colors
  static const Color primary = Color(0xFF2962FF); // Royal Blue - Trust
  static const Color secondary = Color(0xFF00E676); // Electric Mint - Growth
  static const Color tertiary = Color(
    0xFFFF6D00,
  ); // Solar Orange - Alerts/Action

  // Neutral Colors (Light)
  static const Color white = Color(0xFFFFFFFF);
  static const Color backgroundLight = Color(0xFFF2F4F7); // Cool Grey
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textMainLight = Color(0xFF1A1D1E); // Nearly Black
  static const Color textSubLight = Color(0xFF6C6F72); // Slate Grey

  // Neutral Colors (Dark)
  static const Color black = Color(0xFF000000);
  static const Color backgroundDark = Color(0xFF0A0E17); // Deep Midnight
  static const Color surfaceDark = Color(0xFF151922); // Soft Midnight
  static const Color textMainDark = Color(0xFFECEDEE); // Soft White
  static const Color textSubDark = Color(0xFF9EA3A8); // Muted Grey

  // Semantic Colors
  static const Color success = Color(0xFF00C853);
  static const Color error = Color(0xFFD50000);
  static const Color warning = Color(0xFFFFAB00);
  static const Color info = Color(0xFF2979FF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF2962FF), Color(0xFF448AFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF1A1D1E), Color(0xFF424242)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
