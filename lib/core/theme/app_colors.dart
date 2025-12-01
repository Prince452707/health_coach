import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // -- Bioluminescent Deep Sea Palette --

  // Backgrounds
  static const Color voidBackground = Color(0xFF000000); // Pure Void
  static const Color deepSea = Color(0xFF02040A); // Almost Black Blue

  // Accents (Neon/Bioluminescent)
  static const Color electricLime = Color(0xFFCCFF00);
  static const Color neonPurple = Color(0xFF9D00FF);
  static const Color cyanLuminescence = Color(0xFF00FFFF);
  static const Color hotPinkEnergy = Color(0xFFFF0099);
  static const Color holographicSilver = Color(0xFFE0E0E0);

  // Gradients (Flux)
  static const LinearGradient fluxGradient = LinearGradient(
    colors: [neonPurple, cyanLuminescence],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient energyGradient = LinearGradient(
    colors: [electricLime, Color(0xFF00FF66)],
    begin: Alignment.bottomLeft,
    end: Alignment.topRight,
  );

  static const LinearGradient voidGradient = LinearGradient(
    colors: [voidBackground, deepSea],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Glass (Ethereal)
  static Color glassVoid = Colors.black.withOpacity(0.3);
  static Color glassLuminescence = Colors.white.withOpacity(0.05);
  static Color glassBorder = Colors.white.withOpacity(0.1);

  // Text
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF888888); // Muted Silver

  // Legacy Mappings (for compatibility during migration)
  static const Color primary = electricLime;
  static const Color secondary = neonPurple;
  static const Color accent = cyanLuminescence;
  static const Color darkBackground = voidBackground;
  static const Color lightBackground = Colors.white; // Unused in this design
  static const Color darkSurface = deepSea;
  static const Color lightSurface = Colors.white;
  static const Color error = Color(0xFFFF3333);
  static const Color success = electricLime;
  static const Color warning = Color(0xFFFFCC00);
  static const Color info = cyanLuminescence;

  static const Color darkTextPrimary = textPrimary;
  static const Color darkTextSecondary = textSecondary;
  static const Color lightTextPrimary = Colors.black;
  static const Color lightTextSecondary = Colors.grey;

  static Color glassDark = glassVoid;
  static Color glassLight = glassLuminescence;
  static Color glassBorderDark = glassBorder;
  static Color glassBorderLight = Colors.black12;

  static const LinearGradient primaryGradient = fluxGradient;
  static const LinearGradient secondaryGradient = energyGradient;
  static const LinearGradient accentGradient = LinearGradient(
    colors: [hotPinkEnergy, Colors.orange],
  );
  static const LinearGradient successGradient = energyGradient;
  static const LinearGradient warningGradient = LinearGradient(
    colors: [warning, Colors.orange],
  );
  static const LinearGradient errorGradient = LinearGradient(
    colors: [error, Color(0xFF990000)],
  );
  static const LinearGradient purpleGradient = fluxGradient;

  // Shadows
  static List<BoxShadow> glow(Color color) => [
    BoxShadow(color: color.withOpacity(0.6), blurRadius: 20, spreadRadius: -5),
  ];

  // Spacing Constants
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 16.0;
  static const double spacingLg = 24.0;
  static const double spacingXl = 32.0;
  static const double spacingXxl = 48.0;

  // Border Radius
  static const double radiusSm = 8.0;
  static const double radiusMd = 16.0;
  static const double radiusLg = 24.0;
  static const double radiusXl = 32.0;
  static const double radiusFull = 9999.0;
}
