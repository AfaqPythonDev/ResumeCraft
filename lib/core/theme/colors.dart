import 'package:flutter/material.dart';

class AppColors {
  // Brand Palette
  static const Color primary = Color(0xFF0F2A43); // Deep Midnight Navy
  static const Color secondaryGold = Color(0xFFC9A24B); // Muted Champagne Gold
  static const Color goldHover = Color(0xFFB58E38);

  // Light Mode Colors
  static const Color backgroundLight = Color(0xFFF7F8FA); // Soft off-white
  static const Color surfaceLight = Color(0xFFFFFFFF); // Clean white card
  static const Color textPrimaryLight = Color(0xFF1A2233);
  static const Color textSecondaryLight = Color(0xFF6B7486);
  static const Color borderLight = Color(0xFFE2E8F0);

  // Dark Mode Colors
  static const Color backgroundDark = Color(0xFF0B1220); // Deep dark background
  static const Color surfaceDark = Color(0xFF141C2B); // Dark card surface
  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color borderDark = Color(0xFF26334D);

  // Functional Status Colors
  static const Color success = Color(0xFF2E9E6B);
  static const Color error = Color(0xFFD64545);
  static const Color warning = Color(0xFFE6A23C);
  static const Color info = Color(0xFF3B82F6);

  // Preset Template Swatches for Resume Customization
  static const List<Color> templateSwatches = [
    Color(0xFF0F2A43), // Midnight Navy (Default)
    Color(0xFF1E3A8A), // Royal Blue
    Color(0xFF065F46), // Forest Emerald
    Color(0xFF7C2D12), // Premium Wine/Burgundy
    Color(0xFF312E81), // Deep Indigo
  ];
}
