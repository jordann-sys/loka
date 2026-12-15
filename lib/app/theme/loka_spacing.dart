import 'package:flutter/material.dart';

/// Consistent spacing, radius, and elevation tokens for LOKA.
abstract final class LokaSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;

  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 22;
  static const double radiusXl = 28;
  static const double radiusPill = 999;

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  static List<BoxShadow> get cardShadow => const [
        BoxShadow(
          color: Color(0x0D20243A),
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
        BoxShadow(
          color: Color(0x0520243A),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get floatingShadow => const [
        BoxShadow(
          color: Color(0x1820243A),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
      ];
}
