import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color orange = Color(0xFFFF6B00);
  static const Color orangeLight = Color(0xFFFF8C3A);
  static const Color orangeDark = Color(0xFFCC5500);

  // Accent
  static const Color green = Color(0xFF00C853);
  static const Color greenLight = Color(0xFF4CAF50);
  static const Color blue = Color(0xFF2979FF);

  // Dark Theme Backgrounds
  static const Color background = Color(0xFF0A0A0A);
  static const Color surface = Color(0xFF161616);
  static const Color card = Color(0xFF1E1E1E);
  static const Color cardElevated = Color(0xFF252525);

  // Text
  static const Color textPrimary = Color(0xFFF5F5F5);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color textHint = Color(0xFF666666);
  static const Color textDisabled = Color(0xFF444444);

  // Borders
  static const Color border = Color(0xFF2A2A2A);
  static const Color borderLight = Color(0xFF333333);

  // Status
  static const Color error = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFFCC00);
  static const Color success = Color(0xFF00C853);
  static const Color info = Color(0xFF2979FF);

  // Category Colors
  static const Color catRestaurant = Color(0xFFFF6B6B);
  static const Color catCafe = Color(0xFF8B5CF6);
  static const Color catClothes = Color(0xFFEC4899);
  static const Color catMedical = Color(0xFF10B981);
  static const Color catEducation = Color(0xFF3B82F6);
  static const Color catMaintenance = Color(0xFFF59E0B);
  static const Color catEntertainment = Color(0xFF6366F1);
  static const Color catCars = Color(0xFF14B8A6);
  static const Color catHomeServices = Color(0xFFF97316);

  // Gradients
  static const LinearGradient orangeGradient = LinearGradient(
    colors: [orange, orangeLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [background, surface],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static LinearGradient cardGradient = LinearGradient(
    colors: [card, cardElevated],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
