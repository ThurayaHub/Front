import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/moderation_page.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/features/account/models/profile_models.dart';
import 'package:thuraya/features/account/presentation/profile_controllers.dart';
import 'package:thuraya/features/account/presentation/widgets/account_language_selector.dart';
import 'package:thuraya/features/account/presentation/widgets/account_theme_selector.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key, this.controller});

  final AccountSummaryController? controller;

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late final AccountSummaryController _controller;
  bool _confirmingLogout = false;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AccountSummaryController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  Future<void> _load({bool refresh = false}) async {
    final authenticated = await runProtectedProfileAction(
      context,
      () => _controller.load(refresh: refresh),
    );
    if (!authenticated && mounted && !_isLoggingOut) leavePrivateArea(context);
  }

  Future<void> _openDetails() async {
    await Navigator.of(context).pushNamed(AppRouteNames.profileDetails);
    if (mounted) await _load(refresh: true);
  }

  Future<void> _logout() async {
    if (_isLoggingOut || _confirmingLogout) return;
    _confirmingLogout = true;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showProfileConfirmation(
      context,
      title: l10n.accountLogoutTitle,
      message: l10n.accountLogoutBody,
      actionLabel: l10n.logout,
      actionKey: const ValueKey('account-confirm-logout'),
    );
    _confirmingLogout = false;
    if (!mounted || !confirmed) return;

    setState(() => _isLoggingOut = true);
    try {
      await AuthScope.read(context).logout();
    } catch (_) {
      // Logout still clears the local session if server revocation fails.
    }
    if (mounted) {
      _controller.clear();
      leavePrivateArea(context);
    }
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const ValueKey('account-page'),
      backgroundColor: context.colors.background,
      bottomNavigationBar: const ThurayaBottomNavigationBar(
        selectedTab: ThurayaNavigationTab.account,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ProfilePageHeader(title: l10n.account, showBack: false),
            Expanded(
              child: ProfileContentWidth(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final summary = _controller.summary;
                    final status = _controller.status;
                    return RefreshIndicator(
                      onRefresh: () => _load(refresh: true),
                      child: ListView(
                        key: const ValueKey('account-content'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        children: [
                          if (summary != null) ...[
                            _AccountIdentity(
                              summary: summary,
                              onEdit: _openDetails,
                            ),
                            const SizedBox(height: AppSpacing.xl),
                          ] else if (status == ProfileLoadStatus.error) ...[
                            ProfileErrorState(onRetry: _load),
                            const SizedBox(height: AppSpacing.lg),
                          ] else ...[
                            const Padding(
                              padding: EdgeInsets.all(AppSpacing.md),
                              child: LinearProgressIndicator(minHeight: 2),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          if (!_isLoggingOut) ...[
                            Material(
                              color: context.colors.surface,
                              borderRadius: BorderRadius.circular(20),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  _AccountLink(
                                    key: const ValueKey('account-details'),
                                    icon: Icons.person_outline_rounded,
                                    title: l10n.profileDetailsTitle,
                                    onTap: _openDetails,
                                  ),
                                  if (kIsWeb &&
                                      AuthScope.watch(context).user?.role ==
                                          'Admin') ...[
                                    const _MenuDivider(),
                                    _AccountLink(
                                      icon: Icons.admin_panel_settings_outlined,
                                      title: l10n.modQueue,
                                      onTap: () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              const ModerationPage(admin: true),
                                        ),
                                      ),
                                    ),
                                  ],
                                  const _MenuDivider(),
                                  _AccountLink(
                                    key: const ValueKey('account-favorites'),
                                    icon: Icons.favorite_border_rounded,
                                    title: l10n.myFavorites,
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRouteNames.profileFavorites),
                                  ),
                                  const _MenuDivider(),
                                  _AccountLink(
                                    key: const ValueKey('account-reviews'),
                                    icon: Icons.chat_bubble_outline_rounded,
                                    title: l10n.myReviews,
                                    subtitle:
                                        summary != null &&
                                            summary.reviewCount > 0
                                        ? l10n.reviewsWritten(
                                            summary.reviewCount,
                                          )
                                        : null,
                                    onTap: () async {
                                      await Navigator.of(
                                        context,
                                      ).pushNamed(AppRouteNames.profileReviews);
                                      if (mounted) await _load(refresh: true);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            const AccountLanguageSelector(),
                            const SizedBox(height: AppSpacing.sm),
                            const AccountThemeSelector(),
                            const SizedBox(height: AppSpacing.lg),
                            Material(
                              color: context.colors.surface,
                              borderRadius: BorderRadius.circular(20),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  _AccountLink(
                                    key: const ValueKey(
                                      'account-privacy-policy',
                                    ),
                                    icon: Icons.privacy_tip_outlined,
                                    title: l10n.privacyPolicy,
                                    onTap: () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRouteNames.privacyPolicy),
                                  ),
                                  const _MenuDivider(),
                                  _AccountLink(
                                    key: const ValueKey(
                                      'account-terms-and-conditions',
                                    ),
                                    icon: Icons.description_outlined,
                                    title: l10n.termsAndConditions,
                                    onTap: () =>
                                        Navigator.of(context).pushNamed(
                                          AppRouteNames.termsAndConditions,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              key: const ValueKey('account-logout'),
                              onPressed: _isLoggingOut ? null : _logout,
                              icon: _isLoggingOut
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.logout_rounded, size: 20),
                              label: Text(
                                _isLoggingOut ? l10n.loggingOut : l10n.logout,
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: context.colors.error,
                                minimumSize: const Size(0, 48),
                                visualDensity: VisualDensity.standard,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountIdentity extends StatelessWidget {
  const _AccountIdentity({required this.summary, required this.onEdit});

  final ProfileSummaryDto summary;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      key: const ValueKey('account-summary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileAvatar(name: summary.name, size: 64),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  summary.name,
                  style: context.styles.detailsTitle.copyWith(height: 1.15),
                ),
              ),
              if (summary.email?.trim().isNotEmpty == true) ...[
                const SizedBox(height: 5),
                ProfileVerificationStatus(
                  verified: summary.isEmailVerified,
                  label: summary.isEmailVerified
                      ? l10n.accountEmailVerified
                      : l10n.accountEmailUnverified,
                ),
              ],
              TextButton(
                key: const ValueKey('account-edit-profile'),
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.primary,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 48),
                  visualDensity: VisualDensity.standard,
                  alignment: AlignmentDirectional.centerStart,
                ),
                child: Text(l10n.accountEditProfile),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountLink extends StatelessWidget {
  const _AccountLink({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
    minTileHeight: 58,
    leading: Icon(icon, size: 22, color: context.colors.primary),
    title: Text(title, style: context.styles.homeCardTitle),
    subtitle: subtitle == null
        ? null
        : Text(subtitle!, style: context.styles.homeCategory),
    trailing: const ProfileDisclosure(),
    onTap: onTap,
  );
}

class _MenuDivider extends StatelessWidget {
  const _MenuDivider();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 50),
    child: Divider(height: 1, color: context.colors.panelBorder),
  );
}
