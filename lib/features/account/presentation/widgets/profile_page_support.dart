import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

Future<bool> runProtectedProfileAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await AuthenticationGuard.requireAuthentication<void>(context, action);
  } catch (_) {
    // A repeated authorization failure leaves the app anonymous. The caller
    // exits the private area without exposing the backend error.
  }
  return context.mounted && AuthScope.read(context).isAuthenticated;
}

void leavePrivateArea(BuildContext context) {
  Navigator.of(
    context,
  ).pushNamedAndRemoveUntil(AppRouteNames.home, (_) => false);
}

class ProfilePageHeader extends StatelessWidget {
  const ProfilePageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
  });

  final String title;
  final String? subtitle;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return ProfileContentWidth(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          showBack ? AppSpacing.xs : AppSpacing.screen,
          AppSpacing.sm,
          AppSpacing.screen,
          AppSpacing.xs,
        ),
        child: Row(
          children: [
            if (showBack)
              IconButton(
                key: const ValueKey('profile-page-back'),
                tooltip: AppLocalizations.of(context).back,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back_rounded),
                color: context.colors.primary,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.start,
                      style: context.styles.detailsTitle,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      textAlign: TextAlign.start,
                      style: context.styles.detailsCaption,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileContentWidth extends StatelessWidget {
  const ProfileContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class ProfileDisclosure extends StatelessWidget {
  const ProfileDisclosure({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded,
    size: 21,
    color: context.colors.textSecondary,
  );
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.name, this.size = 56});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.selection,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: name.trim().isEmpty
                  ? Icon(
                      Icons.person_outline_rounded,
                      color: context.colors.primary,
                      size: size * .45,
                    )
                  : Text(
                      profileInitials(name),
                      style: context.styles.cardTitle.copyWith(
                        color: context.colors.primary,
                        fontSize: size * .39,
                      ),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}

class ProfileVerificationStatus extends StatelessWidget {
  const ProfileVerificationStatus({
    super.key,
    required this.verified,
    required this.label,
  });

  final bool verified;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        verified
            ? Icons.check_circle_outline_rounded
            : Icons.info_outline_rounded,
        color: verified ? context.colors.success : context.colors.textSecondary,
        size: 17,
      ),
      const SizedBox(width: 5),
      Flexible(child: Text(label, style: context.styles.homeCategory)),
    ],
  );
}

class ProfileContactText extends StatelessWidget {
  const ProfileContactText({super.key, required this.value, this.style});

  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      value,
      textDirection: TextDirection.ltr,
      textAlign: Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.left,
      style: style,
    ),
  );
}

ButtonStyle profilePrimaryButton(BuildContext context) =>
    FilledButton.styleFrom(
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      minimumSize: const Size.fromHeight(48),
      visualDensity: VisualDensity.standard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

Future<bool> showProfileConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
  Key? actionKey,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        backgroundColor: context.colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: context.styles.cardTitle),
        content: Text(message, style: context.styles.screenSubtitle),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          TextButton(
            key: actionKey,
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(actionLabel),
          ),
        ],
      ),
    ) ??
    false;

class ProfileLoadingSkeleton extends StatelessWidget {
  const ProfileLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const ValueKey('profile-loading'),
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: const [
        _SkeletonBlock(height: 176),
        SizedBox(height: AppSpacing.md),
        _SkeletonBlock(height: 68),
        SizedBox(height: AppSpacing.sm),
        _SkeletonBlock(height: 68),
        SizedBox(height: AppSpacing.sm),
        _SkeletonBlock(height: 68),
      ],
    );
  }
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(22),
      ),
    );
  }
}

class ProfileErrorState extends StatelessWidget {
  const ProfileErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      key: const ValueKey('profile-error'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              color: context.colors.primary,
              size: 44,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.profileLoadError,
              textAlign: TextAlign.center,
              style: context.styles.cardTitle,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              key: const ValueKey('profile-retry'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileEmptyState extends StatelessWidget {
  const ProfileEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onExplore,
    required this.onRefresh,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onExplore;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: context.colors.selection,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        color: context.colors.primary,
                        size: 27,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: context.styles.cardTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: context.styles.screenSubtitle,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton.icon(
                      onPressed: onExplore,
                      icon: const Icon(Icons.map_outlined),
                      label: Text(
                        AppLocalizations.of(context).exploreRestaurants,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String profileInitials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList(growable: false);
  if (parts.isEmpty) return '';
  String firstCharacter(String value) => String.fromCharCode(value.runes.first);
  if (parts.length == 1) return firstCharacter(parts.first);
  return '${firstCharacter(parts.first)}${firstCharacter(parts.last)}';
}
