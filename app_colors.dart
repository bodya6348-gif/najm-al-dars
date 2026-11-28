import 'package:flutter/material.dart';

/// لوحة ألوان "نجم الدرس": كحلي ليلي عميق مع ذهبي النجمة.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF141B4D);
  static const Color navyDeep = Color(0xFF0B1033);
  static const Color indigo = Color(0xFF3A3FBF);
  static const Color gold = Color(0xFFF5B841);
  static const Color goldSoft = Color(0xFFFFE1A1);
  static const Color success = Color(0xFF1FA67A);
  static const Color danger = Color(0xFFE5484D);

  static const Color lightBackground = Color(0xFFF5F6FB);
  static const Color lightSurface = Colors.white;
  static const Color darkBackground = Color(0xFF0A0E27);
  static const Color darkSurface = Color(0xFF161B3D);

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF232C7A), navy, navyDeep],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFFFD27A), gold, Color(0xFFE09A1C)],
  );

  static const LinearGradient indigoGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF5B61E8), indigo],
  );
}
