import 'package:flutter/material.dart';

/// The Thuraya palette for one brightness. Read it with `context.colors`.
final class AppColors {
  const AppColors._({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.surface,
    required this.surfaceRaised,
    required this.background,
    required this.panel,
    required this.panelBorder,
    required this.controlBorder,
    required this.selection,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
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
    required this.shadow,
    required this.wheelSegments,
  });

  /// The brand navy. Use [primary] unless the background stays the same in
  /// both themes.
  static const Color navy = Color(0xFF000666);

  final Color primary;
  final Color onPrimary;

  /// Gold, reserved for the Thuraya Star.
  final Color secondary;

  /// Cards and list rows.
  final Color surface;

  /// Sheets, dialogs and controls that float over the map or photos.
  final Color surfaceRaised;
  final Color background;
  final Color panel;
  final Color panelBorder;
  final Color controlBorder;
  final Color selection;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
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

  /// Dims the page behind a sheet or dialog. Neutral, never tinted.
  final Color barrier;

  /// Colour of floating shadows. Use `AppElevation.floating`.
  final Color shadow;
  final List<Color> wheelSegments;

  static const light = AppColors._(
    primary: navy,
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFD4AF37),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    background: Color(0xFFF7F3EE),
    panel: Color(0xFFF1ECE6),
    panelBorder: Color(0xFFE6E0D9),
    controlBorder: Color(0xFF857E79),
    selection: Color(0xFFEBEDF8),
    textPrimary: Color(0xFF1C1B1B),
    textSecondary: Color(0xFF454652),
    textMuted: Color(0xFF686875),
    inputBorder: Color(0xFFE6E0D9),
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
    barrier: Color(0x5926201D),
    shadow: Color(0x1A26201D),
    wheelSegments: [
      Color(0xFFE0E4F4),
      Color(0xFFF4EADB),
      Color(0xFFE5E9EC),
      Color(0xFFEEE3DA),
      Color(0xFFEBECF7),
      Color(0xFFF6F0E2),
    ],
  );

  /// A warm night. Each layer (background, surface, surfaceRaised) steps up
  /// clearly. The brand navy disappears on it, so lavender takes over the
  /// primary role.
  static const dark = AppColors._(
    primary: Color(0xFFB9BCFF),
    onPrimary: Color(0xFF00043F),
    secondary: Color(0xFFE8C95F),
    surface: Color(0xFF1B1D2F),
    surfaceRaised: Color(0xFF282A40),
    background: Color(0xFF0A0B14),
    panel: Color(0xFF232538),
    panelBorder: Color(0xFF34374F),
    controlBorder: Color(0xFF7F85B0),
    selection: Color(0xFF303459),
    textPrimary: Color(0xFFF6F3F2),
    textSecondary: Color(0xFFC3C5D6),
    textMuted: Color(0xFFA3A5BC),
    inputBorder: Color(0xFF7F85B0),
    ratingAccent: Color(0xFFDCC48A),
    awardSurface: Color(0xFF25243A),
    awardFill: Color(0xFF2C2A3D),
    awardBorder: Color(0xFF6B6145),
    quoteBorder: Color(0xFF4A5080),
    photoFallback: Color(0xFF232538),
    mapCanvas: Color(0xFF0D1021),
    success: Color(0xFF8FD3AE),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    barrier: Color(0x99000000),
    shadow: Color(0x66000000),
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
