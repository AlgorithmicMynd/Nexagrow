import 'package:flutter/material.dart';

/// Brand colors matching the NexaGrow website CSS variables.
class AppColors {
  // Leaf green scale — exact match to website CSS variables
  static const leaf50 = Color(0xFFF5F7F2);   // --leaf-50
  static const leaf100 = Color(0xFFE8EEDF);  // --leaf-100
  static const leaf200 = Color(0xFFD4DFC4);  // --leaf-200
  static const leaf300 = Color(0xFFB5C99A);  // --leaf-300
  static const leaf400 = Color(0xFF8FA86A);  // --leaf-400
  static const leaf500 = Color(0xFF6B8F4C);  // --leaf-500 / primary
  static const leaf600 = Color(0xFF547238);  // --leaf-600
  static const leaf700 = Color(0xFF435A2F);  // --leaf-700
  static const leaf800 = Color(0xFF384928);  // --leaf-800
  static const leaf900 = Color(0xFF2F3D22);  // --leaf-900

  // Earthy tones — exact match to website CSS variables
  static const stem = Color(0xFF7D6B52);       // --stem
  static const stemLight = Color(0xFFA08F76);  // --stem-light
  static const cream = Color(0xFFFAF8F5);      // --cream
  static const paper = Color(0xFFF5F0E8);      // --paper

  // Semantic
  static const primary = leaf500;
  static const secondary = stem;
  static const accent = Color(0xFF8FA86A);
  static const background = cream;
  static const surface = Colors.white;
  static const error = Color(0xFFDC2626);
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);

  // Text
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF6B7280);
  static const textLight = Color(0xFF9CA3AF);
}
