import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_elevation.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_button_styles.dart';

/// Whether a state is a problem (a failed load) or simply nothing to show.
enum HomeStateTone { neutral, error }

/// A compact tinted pill: the secondary action used by Home states and
/// "Explore this map area".
ButtonStyle homePillButtonStyle(BuildContext context) =>
    ThurayaButtonStyles.secondary(context).copyWith(
      minimumSize: const WidgetStatePropertyAll(
        Size(AppSizes.minTarget, AppSizes.minTarget),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(context.styles.supportingStrong),
    );

/// The one look for Home's empty and error states: an icon in a tinted
/// circle, a title, an optional hint and an optional tinted action.
///
/// Inline (lists) it is centred on the page; [floating] (over the map) it is
/// a raised card like the preview sheet.
class HomeStateMessage extends StatelessWidget {
  const HomeStateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionKey,
    this.tone = HomeStateTone.neutral,
    this.floating = false,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final Key? actionKey;
  final HomeStateTone tone;
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final error = tone == HomeStateTone.error;
    final accent = error ? colors.error : colors.primary;
    final circle = floating ? 40.0 : 56.0;
    final badge = ExcludeSemantics(
      child: Container(
        width: circle,
        height: circle,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: error ? colors.error.withValues(alpha: .12) : colors.selection,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: floating ? 20 : 26, color: accent),
      ),
    );
    final align = floating ? TextAlign.start : TextAlign.center;
    final text = <Widget>[
      Text(
        title,
        textAlign: align,
        style: context.styles.titleCompact.copyWith(color: colors.textPrimary),
      ),
      if (message != null) ...[
        const SizedBox(height: AppSpacing.xxs),
        Text(
          message!,
          textAlign: align,
          style: context.styles.supporting.copyWith(
            color: colors.textSecondary,
          ),
        ),
      ],
      if (actionLabel != null && onAction != null) ...[
        const SizedBox(height: AppSpacing.sm),
        actionIcon == null
            ? FilledButton(
                key: actionKey,
                style: homePillButtonStyle(context),
                onPressed: onAction,
                child: Text(actionLabel!),
              )
            : FilledButton.icon(
                key: actionKey,
                style: homePillButtonStyle(context),
                onPressed: onAction,
                icon: Icon(actionIcon, size: 18),
                label: Text(actionLabel!),
              ),
      ],
    ];

    if (!floating) {
      return Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              badge,
              const SizedBox(height: AppSpacing.sm),
              ...text,
            ],
          ),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceRaised,
          borderRadius: AppRadius.lgAll,
          boxShadow: AppElevation.floating(colors),
          border: AppElevation.floatingBorder(colors),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              badge,
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.xxs),
                    ...text,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
