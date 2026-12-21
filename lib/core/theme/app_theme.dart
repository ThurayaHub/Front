import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(AppColors.light, Brightness.light);

  static final ThemeData dark = _build(AppColors.dark, Brightness.dark);

  // Outlines and dividers are neutral in both themes: gold is reserved for
  // the Thuraya Star.
  static ThemeData _build(AppColors colors, Brightness brightness) {
    final styles = AppTextStyles(colors);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        secondary: colors.secondary,
        onSecondary: const Color(0xFF1C1B1B),
        surface: colors.surface,
        onSurface: colors.textPrimary,
        error: colors.error,
        onError: colors.onError,
        outline: colors.controlBorder,
        outlineVariant: colors.panelBorder,
      ),
      scaffoldBackgroundColor: colors.background,
      fontFamily: AppTextStyles.fontFamily,
      textTheme: styles.textTheme.apply(
        bodyColor: colors.textPrimary,
        displayColor: colors.textPrimary,
      ),
      dividerColor: colors.panelBorder,
      canvasColor: colors.surface,
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: styles.cardTitle,
        contentTextStyle: styles.screenSubtitle,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceRaised,
        modalBackgroundColor: colors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: colors.textMuted,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        labelStyle: styles.detailsMetadata,
        floatingLabelStyle: styles.detailsMetadata.copyWith(
          color: colors.primary,
        ),
        hintStyle: styles.screenSubtitle.copyWith(color: colors.textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.primary,
        selectionColor: colors.primary.withValues(alpha: .2),
        selectionHandleColor: colors.primary,
      ),
    );
  }
}
