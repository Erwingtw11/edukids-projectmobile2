import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF4A90E2); // Biru
  static const Color secondary = Color(0xFFFFB347); // Oranye
  static const Color success = Color(0xFF6BCF7F); // Hijau
  static const Color tertiary = Color(0xFFB19CD9); // Ungu

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, tertiary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [secondary, Color(0xFFFF8C42)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [success, Color(0xFF45B96F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [tertiary, Color(0xFF9B6BA8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [Color(0xFFE91E63), Color(0xFFC2185B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Neutral colors
  static const Color white = Colors.white;
  static const Color black = Colors.black87;
  static const Color grey = Colors.grey;
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color darkGrey = Color(0xFF757575);
  static const Color background = lightGrey;

  // Status colors
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF42A5F5);

  // Letter color mapping for gradient based on letter index
  static LinearGradient getLetterGradient(int index) {
    final letter = String.fromCharCode(65 + index); // A = 65

    if (index < 6) return orangeGradient; // A-F
    if (index < 13) {
      return LinearGradient(
        colors: [primary, Color(0xFF1E88E5)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ); // G-M
    }
    if (index < 19) return greenGradient; // N-S
    return purpleGradient; // T-Z
  }

  // Number color mapping for gradient based on number index
  static LinearGradient getNumberGradient(int index) {
    switch (index % 4) {
      case 0:
        return orangeGradient; // 0, 4, 8
      case 1:
        return LinearGradient(
          colors: [primary, Color(0xFF1E88E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ); // 1, 5, 9
      case 2:
        return greenGradient; // 2, 6, 10
      default:
        return purpleGradient; // 3, 7
    }
  }
}
