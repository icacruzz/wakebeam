import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // PRD v2.0 Design Tokens - Solaris Chronos
  static const Color canvasBase = Color(0xFF08090C);
  static const Color ambientHorizon = Color(0x732A1D0B); // #2A1D0B 45% opacity
  static const Color glassSurface = Color(0xBF161920); // #161920 75% opacity
  static const Color glassSurfaceSolid = Color(0xFF161920);
  static const Color specularBorderTop = Color(0x26FFFFFF); // 15% opacity
  static const Color specularBorderBottom = Color(0x08FFFFFF); // 3% opacity
  static const Color solarAmberStart = Color(0xFFFFB300);
  static const Color solarAmberEnd = Color(0xFFFF8F00);
  static const Color haloGlow = Color(0x40F59E0B); // 25% opacity
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color syncEmerald = Color(0xFF10B981);

  // Backward compatibility aliases
  static const Color primary = solarAmberStart;
  static const Color primaryVariant = solarAmberEnd;
  static const Color secondary = Color(0xFFFCD34D);
  static const Color backgroundDark = canvasBase;
  static const Color backgroundLight = Color(0xFFF6F1E7);
  static const Color surfaceDark = glassSurfaceSolid;
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color border = Color(0xFF232730);
  static const Color borderLight = Color(0xFFE5E7EB);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textDarkSecondary = Color(0xFF6B7280);
  static const Color success = syncEmerald;
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  static const Color warning = Color(0xFFF59E0B);
  static const Color glowAmber = haloGlow;
  static const Color glowAmberSoft = Color(0x26FFB300);
}

