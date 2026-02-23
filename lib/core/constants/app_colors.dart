import 'package:flutter/material.dart';

/// App color palette based on UI designs
class AppColors {
  AppColors._();

  // Primary colors
  static const Color primary = Color(0xFFF16D34);
  static const Color primaryLight = Color(0xFFFC9E65);
  static const Color primaryDark = Color(0xFFC85628);

  // Background colors
  static const Color background = Color(0xFFFDFDFD);
  static const Color backgroundSecondary = Color(0xFFF8F9FA);
  static const Color surface = Color(0xFFFFFFFF);

  // Text colors
  static const Color textPrimary = Color(0xFF212529);
  static const Color textSecondary = Color(0xFF6C757D);
  static const Color textTertiary = Color(0xFFCED4DA);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Border and outline colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderFocused = primary;
  static const Color divider = Color(0xFFEEEEEE);

  // Status colors
  static const Color success = Color(0xFF28A745);
  static const Color error = Color(0xFFDC3545);
  static const Color warning = Color(0xFFFFC107);
  static const Color info = Color(0xFF17A2B8);

  // Button colors
  static const Color buttonDisabled = Color(0xFFD1D1D1);
  static const Color buttonTextDisabled = Color(0xFF6C757D);

  // Overlay colors
  static const Color overlay = Color(0x80000000);
  static const Color shimmer = Color(0xFFE0E0E0);

  // Icon colors
  static const Color iconPrimary = Color(0xFF212529);
  static const Color iconSecondary = Color(0xFF6C757D);
  static const Color iconOnPrimary = Color(0xFFE9ECEF);
}
