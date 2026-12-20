import 'package:flutter/material.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/restaurant_image.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';
import 'package:thuraya/core/widgets/thuraya_result_reveal.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/choose_restaurant/models/choose_restaurant_dto.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/restaurant_details/presentation/restaurant_detail_photo.dart';
import 'package:thuraya/features/restaurant_details/services/restaurant_external_actions.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class ChooseRestaurantResult extends StatefulWidget {
  const ChooseRestaurantResult({super.key, required this.recommendation});

  final ChooseRestaurantRecommendation recommendation;

  @override
  State<ChooseRestaurantResult> createState() => _ChooseRestaurantResultState();
}

class _ChooseRestaurantResultState extends State<ChooseRestaurantResult> {
  bool _directionsFailed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final selection = widget.recommendation.selection;
    final details = widget.recommendation.details;
    final localizedDetailsName = details?.localizedName(language).trim() ?? '';
    final title = localizedDetailsName.isEmpty
        ? selection.localizedName(language)
        : localizedDetailsName;
    final name = selection.branch?.title(title, language) ?? title;
    final cover = details == null
        ? null
        : orderedRestaurantPhotos(details.photos).firstOrNull;
    final community =
        details?.reviewSummary.userRatingAverage ?? selection.userRatingAverage;
    final reviewCount =
        details?.reviewSummary.reviewCount ?? selection.reviewCount;
    // The category average replaces both older Thuraya scores.
    final average = details?.content?.ratings?.average;
    final admin = average ?? details?.reviewSummary.adminRatingAverage;
    final editorial = average == null
        ? details?.thurayaReviewSummary.averageRating
        : null;
    final categories =
        (details != null && details.categories.isNotEmpty
                ? details.categories
                : selection.categories)
            .where((category) => category.name.trim().isNotEmpty)
            .map((category) => HomeDesign.categoryLabel(l10n, category.name))
            .toSet();
    final price = (details?.priceLevelName ?? selection.priceLevelName ?? '')
        .trim();
    final neighborhood = details?.localizedNeighborhood(language).trim() ?? '';
    final area = neighborhood.isEmpty
        ? selection.localizedNeighborhood(language)
        : neighborhood;
    final address = (details?.address.trim().isNotEmpty ?? false)
        ? details!.address.trim()
        : selection.address.trim();
    final maps =
        RestaurantExternalActions.directionsUri(
          mapsUrl: details?.googleMapsUrl ?? selection.googleMapsUrl,
          latitude: details?.latitude ?? selection.latitude,
          longitude: details?.longitude ?? selection.longitude,
          requireUsableLocation: true,
        ) ??
        RestaurantExternalActions.directionsUri(
          mapsUrl: selection.googleMapsUrl,
          latitude: selection.latitude,
          longitude: selection.longitude,
          requireUsableLocation: true,
        );
    final separator = language == 'ar' ? '، ' : ' · ';
    final descriptors = [
      if (categories.isNotEmpty)
        categories.join(language == 'ar' ? '، ' : ', '),
      if (price.isNotEmpty) HomeDesign.priceLabel(l10n, price),
    ];

    return Column(
      key: const ValueKey('choose-result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.recommendationTitle,
                style: context.styles.screenSubtitle.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('choose-result-close'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => Navigator.pop(context),
              icon: Icon(
                Icons.close_rounded,
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 1.82,
            child: RestaurantImage(
              source: cover?.url ?? selection.mainPhotoUrl,
              cacheWidth: 960,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              fallback: Semantics(
                key: const ValueKey('choose-photo-fallback'),
                image: true,
                label: l10n.noPhotosAvailable,
                child: ColoredBox(
                  color: context.colors.panel,
                  child: const Center(
                    child: ThurayaLogo(
                      width: 45,
                      height: 54,
                      semanticLabel: null,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Semantics(
          header: true,
          child: Text(
            name,
            style: context.styles.detailsTitle.copyWith(height: 1.16),
          ),
        ),
        if (descriptors.isNotEmpty) ...[
          const SizedBox(height: 5),
          Text(
            descriptors.join(separator),
            style: context.styles.screenSubtitle,
          ),
        ],
        if (area.isNotEmpty || address.isNotEmpty) ...[
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  color: context.colors.textSecondary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  area.isNotEmpty ? area : address,
                  style: context.styles.homeCategory,
                ),
              ),
            ],
          ),
        ],
        if (details?.hasThurayaStar ?? selection.hasThurayaStar) ...[
          const SizedBox(height: 10),
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: ThurayaStarBadge(hasThurayaStar: true, size: 23),
          ),
        ],
        if (reviewCount > 0 || editorial != null || admin != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              if (reviewCount > 0)
                _ResultMetric(
                  label: l10n.communityRating,
                  value: [
                    if (community != null)
                      l10n.detailsRatingValue(community.toStringAsFixed(1)),
                    l10n.detailsReviewCount(reviewCount),
                  ].join(separator),
                ),
              if (editorial != null)
                _ResultMetric(
                  label: l10n.thurayaReviewLabel,
                  value: '${editorial.toStringAsFixed(1)} ${l10n.outOfTen}',
                )
              else if (admin != null)
                _ResultMetric(
                  label: l10n.thurayaRatingLabel,
                  value: l10n.detailsRatingValue(admin.toStringAsFixed(1)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        FilledButton(
          key: const ValueKey('choose-view-restaurant'),
          style: ThurayaResultReveal.primaryActionStyle(context),
          onPressed: () => Navigator.of(context).pushNamed(
            AppRouteNames.restaurantDetailsFor(
              selection.id,
              branchId: selection.branch?.id,
            ),
            arguments: details ?? selection.id,
          ),
          child: Text(l10n.phase4ViewDetails),
        ),
        const SizedBox(height: 3),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            if (maps != null)
              TextButton.icon(
                key: const ValueKey('choose-result-directions'),
                icon: const Icon(Icons.directions_outlined, size: 19),
                label: Text(l10n.directions),
                onPressed: () => _openDirections(maps),
              ),
            TextButton.icon(
              key: const ValueKey('choose-again'),
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: Text(l10n.phase4ChooseAgain),
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
        if (_directionsFailed)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.directionsUnavailable,
              textAlign: TextAlign.center,
              style: context.styles.homeCategory.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openDirections(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // The platform may not have an external maps handler.
    }
    if (mounted) setState(() => _directionsFailed = !opened);
  }
}

class _ResultMetric extends StatelessWidget {
  const _ResultMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: context.styles.homeCategory.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      Text(value, style: context.styles.homeCategory),
    ],
  );
}
