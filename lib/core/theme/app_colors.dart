import 'package:flutter/material.dart';

/// Single source of truth for every colour used in the app.
class AppColors {
  AppColors._();

  // Brand
  static const Color primary = Color(0xFF5B4BFF);
  static const Color primaryDark = Color(0xFF3B2FD1);
  static const Color primaryLight = Color(0xFFE9E7FF);
  static const Color secondary = Color(0xFF00C2A8);
  static const Color accent = Color(0xFFFF8A5B);

  // Light palette
  static const Color lightBackground = Color(0xFFF7F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF14142B);
  static const Color lightTextSecondary = Color(0xFF6E6E85);
  static const Color lightBorder = Color(0xFFE4E4EF);

  // Dark palette
  static const Color darkBackground = Color(0xFF0F0F1A);
  static const Color darkSurface = Color(0xFF1A1A2B);
  static const Color darkTextPrimary = Color(0xFFF2F2FA);
  static const Color darkTextSecondary = Color(0xFFA0A0B8);
  static const Color darkBorder = Color(0xFF2E2E45);
  static const Color darkPrimaryContainer = Color(0xFF2A2570);

  // Semantic
  static const Color success = Color(0xFF16A34A);
  static const Color error = Color(0xFFE5484D);
  static const Color warning = Color(0xFFF5A524);

  // Overlays
  static const Color scrim = Color(0x99000000);
  static const Color onHero = Color(0xFFFFFFFF);
  static const Color onHeroMuted = Color(0xCCFFFFFF);
  static const Color heroOverlay = Color(0x2EFFFFFF);

  // Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6C5CFF), Color(0xFF3B2FD1), Color(0xFF241A9A)],
  );

  static const LinearGradient successGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF22C55E), Color(0xFF00C2A8)],
  );
}
