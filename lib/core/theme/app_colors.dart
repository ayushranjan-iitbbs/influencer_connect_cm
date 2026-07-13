import 'package:flutter/material.dart';

/// Violet / Indigo palette aligned with ThumbnailBaba branding.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6C4FE0);
  static const Color primaryDark = Color(0xFF5B3FD6);
  static const Color indigo = Color(0xFF4A36C0);
  static const Color primaryLight = Color(0xFF8B6CF0);
  static const Color primarySoft = Color(0xFFEDE9FB);

  // inPass / Pro gold
  static const Color gold = Color(0xFFF2C04D);
  static const Color goldDark = Color(0xFFE0A516);

  static const Color bg = Color(0xFFF7F6FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color dark = Color(0xFF14101F); // dark cards (Paid Campaigns / inPass)

  static const Color textDark = Color(0xFF1A1A2E);
  static const Color textMuted = Color(0xFF6B6B7B);
  static const Color border = Color(0xFFE5E2EF);

  static const Color success = Color(0xFF2BB673);
  static const Color danger = Color(0xFFE5484D);
  static const Color heart = Color(0xFF2BB673);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark, indigo],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [gold, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient walletGradient = LinearGradient(
    colors: [Color(0xFF9B7BE0), Color(0xFFD96B8A), Color(0xFFE05B5B)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
