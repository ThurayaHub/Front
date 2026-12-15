import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

enum LegalDocument { privacy, terms }

class LegalDocumentPage extends StatelessWidget {
  const LegalDocumentPage({super.key, required this.document});

  final LegalDocument document;

  static const _email = 'thuraya.rd@gmail.com';
  static final _complaints = Uri.parse(
    'https://dgp.sdaia.gov.sa/wps/portal/pdp/services/ReportsComplaints/',
  );

  Future<void> _openLink(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // A device without a mail or browser app can still copy the destination.
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).legalLinkUnavailable),
        content: SelectableText(
          uri.scheme == 'mailto' ? _email : uri.toString(),
          textDirection: TextDirection.ltr,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final privacy = document == LegalDocument.privacy;
    final sections = privacy
        ? [
            (l10n.privacyBrowsingTitle, l10n.privacyBrowsing),
            (l10n.privacyAccountTitle, l10n.privacyAccount),
            (l10n.privacyPublicTitle, l10n.privacyPublic),
            (l10n.privacyFeaturesTitle, l10n.privacyFeatures),
            (l10n.privacyBasisTitle, l10n.privacyBasis),
            (l10n.privacySharingTitle, l10n.privacySharing),
            (l10n.privacyStorageTitle, l10n.privacyStorage),
            (l10n.privacyRightsTitle, l10n.privacyRights(_email)),
          ]
        : [
            (l10n.termsUseTitle, l10n.termsUse),
            (l10n.termsAccountTitle, l10n.termsAccount),
            (l10n.termsChoiceTitle, l10n.termsChoice),
            (l10n.termsReviewsTitle, l10n.termsReviews),
            (l10n.termsCommunityTitle, l10n.termsCommunity),
            (l10n.termsReportingTitle, l10n.termsReporting(_email)),
            (l10n.termsContentTitle, l10n.termsContent),
            (l10n.termsEnforcementTitle, l10n.termsEnforcement(_email)),
            (l10n.termsVenuesTitle, l10n.termsVenues),
            (l10n.termsChangesTitle, l10n.termsChanges),
          ];

    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIntro(context, privacy ? l10n.privacyIntro : l10n.termsIntro),
          const SizedBox(height: AppSpacing.lg),
          for (final (title, body) in sections) ...[
            Semantics(
              header: true,
              child: Text(
                title,
                style: context.styles.cardTitle.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(body, style: context.styles.detailsBody),
            Divider(height: AppSpacing.xl, color: context.colors.panelBorder),
          ],
          if (privacy)
            TextButton.icon(
              onPressed: () => _openLink(context, _complaints),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.privacyComplaint),
            )
          else
            TextButton.icon(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRouteNames.privacyPolicy),
              icon: const Icon(Icons.privacy_tip_outlined),
              label: Text(l10n.privacyPolicy),
            ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            ProfilePageHeader(
              title: privacy ? l10n.privacyPolicy : l10n.termsAndConditions,
            ),
            Expanded(
              child: ProfileContentWidth(child: SelectionArea(child: content)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntro(BuildContext context, String intro) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: context.colors.panelBorder),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(intro, style: context.styles.detailsBody),
          const SizedBox(height: AppSpacing.xs),
          TextButton.icon(
            onPressed: () =>
                _openLink(context, Uri(scheme: 'mailto', path: _email)),
            icon: const Icon(Icons.mail_outline_rounded),
            label: const Text(_email, textDirection: TextDirection.ltr),
          ),
        ],
      ),
    ),
  );
}
