import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1E3A5F);     // Primary brand color
  static const Color secondary = Color(0xFF3B82F6);   // Secondary accent color
  static const Color background = Color(0xFFF8FAFC);  // Screen background color
  static const Color surface = Color(0xFFFFFFFF);     // Cards and surfaces color
  
  // Text colors
  static const Color textPrimary = Color(0xFF1E293B);   // Primary text color
  static const Color textSecondary = Color(0xFF64748B); // Secondary and muted text color
  
  // Status and feedback colors
  static const Color success = Color(0xFF16A34A);     // Green - In stock / Successful operation
  static const Color warning = Color(0xFFF59E0B);     // Orange - Low stock warning
  static const Color error = Color(0xFFDC2626);       // Red - Out of stock / Error
  
  // General utility colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  // Splash screen gradient colors (dark navy)
  static const Color splashTop = Color(0xFF0B2545);     // Gradient start (top)
  static const Color splashBottom = Color(0xFF050E1C);  // Gradient end (bottom)
}