import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Plus Jakarta Sans throughout — clean, modern, professional, renders smoothly.
class AppText {
  AppText._();

  static TextStyle display = GoogleFonts.plusJakartaSans(
      fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.textDark, height: 1.05, letterSpacing: -0.8);
  static TextStyle h1 = GoogleFonts.plusJakartaSans(
      fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark, height: 1.1, letterSpacing: -0.5);
  static TextStyle h2 = GoogleFonts.plusJakartaSans(
      fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.textDark, letterSpacing: -0.3);
  static TextStyle h3 = GoogleFonts.plusJakartaSans(
      fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textDark, letterSpacing: -0.2);
  static TextStyle body = GoogleFonts.plusJakartaSans(
      fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textDark, height: 1.4);
  static TextStyle muted = GoogleFonts.plusJakartaSans(
      fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted, height: 1.4);
  static TextStyle button = GoogleFonts.plusJakartaSans(
      fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.2);
  static TextStyle label = GoogleFonts.plusJakartaSans(
      fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark);
}
