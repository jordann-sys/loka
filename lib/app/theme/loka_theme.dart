import 'package:flutter/material.dart';

import 'loka_colors.dart';
import 'loka_spacing.dart';
import 'loka_typography.dart';

/// Central Material 3 theme definition for LOKA.
abstract final class LokaTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: LokaColors.primary,
      onPrimary: LokaColors.textOnPrimary,
      primaryContainer: LokaColors.primarySoft,
      onPrimaryContainer: LokaColors.primary,
      secondary: LokaColors.secondary,
      onSecondary: LokaColors.textOnPrimary,
      secondaryContainer: LokaColors.surfaceMuted,
      onSecondaryContainer: LokaColors.textPrimary,
      error: LokaColors.emergency,
      onError: LokaColors.textOnPrimary,
      errorContainer: LokaColors.emergencySoft,
      onErrorContainer: LokaColors.emergency,
      surface: LokaColors.surface,
      onSurface: LokaColors.textPrimary,
      surfaceContainerHighest: LokaColors.surfaceMuted,
      onSurfaceVariant: LokaColors.textSecondary,
      outline: LokaColors.border,
      outlineVariant: LokaColors.border,
      shadow: LokaColors.shadow,
    );

    final textTheme = LokaTypography.textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: LokaColors.background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: LokaColors.background,
        foregroundColor: LokaColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: LokaColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusLg),
          side: const BorderSide(color: LokaColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LokaColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: LokaSpacing.md,
          vertical: LokaSpacing.md,
        ),
        hintStyle: textTheme.bodyMedium,
        labelStyle: textTheme.bodyMedium,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          borderSide: const BorderSide(color: LokaColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          borderSide: const BorderSide(color: LokaColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          borderSide: const BorderSide(color: LokaColors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          borderSide: const BorderSide(color: LokaColors.emergency),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          borderSide: const BorderSide(color: LokaColors.emergency, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LokaColors.primary,
          foregroundColor: LokaColors.textOnPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LokaColors.textPrimary,
          side: const BorderSide(color: LokaColors.border),
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: LokaColors.border,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: LokaColors.textPrimary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: LokaColors.textOnPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LokaSpacing.radiusMd),
        ),
      ),
    );
  }
}
