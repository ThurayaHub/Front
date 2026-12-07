import 'package:flutter/material.dart';

/// The Thuraya palette for one brightness. Read it with `context.colors`.
final class AppColors {
  const AppColors._({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.surface,
    required this.background,
    required this.panel,
    required this.panelBorder,
    required this.controlBorder,
    required this.selection,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.inputHint,
    required this.inputBorder,
    required this.ratingAccent,
    required this.awardSurface,
    required this.awardFill,
    required this.awardBorder,
    required this.quoteBorder,
    required this.photoFallback,
    required this.mapCanvas,
    required this.success,
    required this.error,
    required this.onError,
    required this.barrier,
    required this.wheelSegments,
  });

  /// The brand navy. Use [primary] unless the background stays the same in
  /// both themes.
  static const Color navy = Color(0xFF000666);

  final Color primary;
  final Color onPrimary;

  /// Gold, reserved for the Thuraya Star.
  final Color secondary;
  final Color surface;
  final Color background;
  final Color panel;
  final Color panelBorder;
  final Color controlBorder;
  final Color selection;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color inputHint;
  final Color inputBorder;
  final Color ratingAccent;
  final Color awardSurface;
  final Color awardFill;
  final Color awardBorder;
  final Color quoteBorder;
  final Color photoFallback;
  final Color mapCanvas;
  final Color success;
  final Color error;
  final Color onError;

  /// Dims the page behind a sheet or dialog.
  final Color barrier;
  final List<Color> wheelSegments;

  static const light = AppColors._(
    primary: navy,
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFD4AF37),
    surface: Color(0xFFFFFFFF),
    background: Color(0xFFFCF9F8),
    panel: Color(0xFFF6F3F2),
    panelBorder: Color(0xFFE5E2E1),
    controlBorder: Color(0xFF918A86),
    selection: Color(0xFFEBEDF8),
    textPrimary: Color(0xFF1C1B1B),
    textSecondary: Color(0xFF454652),
    textMuted: Color(0xFF767683),
    inputHint: Color(0xFFC6C5D4),
    inputBorder: Color(0xFFE5E2E1),
    ratingAccent: Color(0xFF795A18),
    awardSurface: Color(0xFFFBF5E4),
    awardFill: Color(0xFFF6EFD9),
    awardBorder: Color(0xFFE3D5A7),
    quoteBorder: Color(0xFFCDD0E4),
    photoFallback: Color(0xFFF1ECE9),
    mapCanvas: Color(0xFFF8F6F1),
    success: Color(0xFF266044),
    error: Color(0xFF93000A),
    onError: Color(0xFFFFFFFF),
    barrier: Color(0x38000666),
    wheelSegments: [
      Color(0xFFE0E4F4),
      Color(0xFFF4EADB),
      Color(0xFFE5E9EC),
      Color(0xFFEEE3DA),
      Color(0xFFEBECF7),
      Color(0xFFF6F0E2),
    ],
  );

  /// A night-sky navy. The brand navy disappears on it, so lavender takes over
  /// the primary role.
  static const dark = AppColors._(
    primary: Color(0xFFB9BCFF),
    onPrimary: Color(0xFF00043F),
    secondary: Color(0xFFE8C95F),
    surface: Color(0xFF141831),
    background: Color(0xFF0B0E1F),
    panel: Color(0xFF1D2242),
    panelBorder: Color(0xFF2E3459),
    controlBorder: Color(0xFF7A80AB),
    selection: Color(0xFF282E57),
    textPrimary: Color(0xFFF6F3F2),
    textSecondary: Color(0xFFC3C5D6),
    textMuted: Color(0xFF9A9EBB),
    inputHint: Color(0xFF9A9EBB),
    inputBorder: Color(0xFF7A80AB),
    ratingAccent: Color(0xFFDCC48A),
    awardSurface: Color(0xFF25243A),
    awardFill: Color(0xFF2C2A3D),
    awardBorder: Color(0xFF6B6145),
    quoteBorder: Color(0xFF4A5080),
    photoFallback: Color(0xFF1D2242),
    mapCanvas: Color(0xFF10142A),
    success: Color(0xFF8FD3AE),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    barrier: Color(0x99000000),
    wheelSegments: [
      Color(0xFF30376B),
      Color(0xFF3C2F5E),
      Color(0xFF22365A),
      Color(0xFF4A3A70),
      Color(0xFF3A4480),
      Color(0xFF332A55),
    ],
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

extension AppColorsContext on BuildContext {
  AppColors get colors => AppColors.of(this);
}
