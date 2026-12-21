import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';

/// The three button kinds plus icon buttons and chips, from the approved
/// "Riyadh evening" direction (`docs/design-guide.md`, section 2).
///
/// Opt-in: pass a style to the widget that should use it. Phase 7 promotes
/// these to app-wide component themes once every screen has moved over.
///
/// - [primary] → `FilledButton`. At most one per screen.
/// - [secondary] → `FilledButton` (tinted).
/// - [tertiary] → `TextButton`, for minor actions.
/// - [iconCircle] → `IconButton`, 48 px circle over the map or photos.
/// - [chips] → wrap chips in `ChipTheme(data: ThurayaButtonStyles.chips(context))`.
abstract final class ThurayaButtonStyles {
  static ButtonStyle primary(BuildContext context) {
    final colors = context.colors;
    return _base(context).copyWith(
      backgroundColor: _resolve(
        enabled: colors.primary,
        disabled: colors.panel,
      ),
      foregroundColor: _resolve(
        enabled: colors.onPrimary,
        disabled: colors.textMuted,
      ),
      overlayColor: _overlay(colors.onPrimary),
      // An inner ring in the label colour stays visible on the filled button.
      side: _focusRing(colors.onPrimary),
    );
  }

  static ButtonStyle secondary(BuildContext context) {
    final colors = context.colors;
    return _base(context).copyWith(
      backgroundColor: _resolve(
        enabled: colors.selection,
        disabled: colors.panel,
      ),
      foregroundColor: _resolve(
        enabled: colors.primary,
        disabled: colors.textMuted,
      ),
      overlayColor: _overlay(colors.primary),
      side: _focusRing(colors.primary),
    );
  }

  static ButtonStyle tertiary(BuildContext context) {
    final colors = context.colors;
    return ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(AppSizes.minTarget, AppSizes.minTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
      ),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      textStyle: WidgetStatePropertyAll(context.styles.bodyStrong),
      foregroundColor: _resolve(
        enabled: colors.primary,
        disabled: colors.textMuted,
      ),
      overlayColor: _overlay(colors.primary),
      side: _focusRing(colors.primary),
    );
  }

  static ButtonStyle iconCircle(BuildContext context) {
    final colors = context.colors;
    final isDark = identical(colors, AppColors.dark);
    return ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size.square(AppSizes.iconButton)),
      minimumSize: const WidgetStatePropertyAll(
        Size.square(AppSizes.iconButton),
      ),
      shape: const WidgetStatePropertyAll(CircleBorder()),
      backgroundColor: WidgetStatePropertyAll(colors.surfaceRaised),
      foregroundColor: _resolve(
        enabled: colors.textPrimary,
        disabled: colors.textMuted,
      ),
      overlayColor: _overlay(colors.primary),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: colors.primary, width: 2);
        }
        // Dark mode has no floating shadow, so a hairline separates the
        // button from the map or photo behind it.
        return isDark ? BorderSide(color: colors.panelBorder) : null;
      }),
      elevation: WidgetStatePropertyAll(isDark ? 0 : 2),
      shadowColor: WidgetStatePropertyAll(
        isDark ? Colors.transparent : colors.shadow.withValues(alpha: .35),
      ),
    );
  }

  /// Pills. Unselected: `panel` fill. Selected: `primary` fill with a
  /// check mark, so selection never relies on colour alone.
  static ChipThemeData chips(BuildContext context) {
    final colors = context.colors;
    return ChipThemeData(
      showCheckmark: true,
      checkmarkColor: colors.onPrimary,
      color: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return colors.panel;
        if (states.contains(WidgetState.selected)) return colors.primary;
        return colors.panel;
      }),
      labelStyle: context.styles.supportingStrong.copyWith(
        color: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.textMuted;
          if (states.contains(WidgetState.selected)) return colors.onPrimary;
          return colors.textPrimary;
        }),
      ),
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: colors.controlBorder, width: 2);
        }
        return BorderSide.none;
      }),
      shape: const StadiumBorder(),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
    );
  }

  static ButtonStyle _base(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(
      Size(AppSizes.minTarget, AppSizes.buttonHeight),
    ),
    padding: const WidgetStatePropertyAll(
      EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.lg),
    ),
    shape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
    ),
    textStyle: WidgetStatePropertyAll(context.styles.buttonLabel),
    elevation: const WidgetStatePropertyAll(0),
  );

  static WidgetStateProperty<Color> _resolve({
    required Color enabled,
    required Color disabled,
  }) => WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.disabled) ? disabled : enabled,
  );

  static WidgetStateProperty<Color?> _overlay(Color base) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return base.withValues(alpha: .12);
        }
        if (states.contains(WidgetState.hovered)) {
          return base.withValues(alpha: .08);
        }
        if (states.contains(WidgetState.focused)) {
          return base.withValues(alpha: .12);
        }
        return null;
      });

  static WidgetStateProperty<BorderSide?> _focusRing(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.focused)
            ? BorderSide(color: color, width: 2)
            : null,
      );
}
