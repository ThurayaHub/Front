import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_elevation.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_button_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/presentation/widgets/home_venue_metadata.dart';
import 'package:thuraya/features/restaurant_details/models/restaurant_details_dto.dart';
import 'package:thuraya/features/restaurant_details/presentation/restaurant_detail_photo.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

/// The peek sheet shown when a map pin is selected: photo, name, facts, one
/// rating line, then "View details" as the single primary action.
class RestaurantMapPreviewCard extends StatelessWidget {
  const RestaurantMapPreviewCard({
    super.key,
    required this.restaurant,
    required this.isFavorite,
    required this.isUpdatingFavorite,
    required this.onTap,
    required this.onFavoriteTap,
    required this.onClose,
    this.placeType,
  });

  static const double maxWidth = 428;

  /// Height of the sheet at default text size, for camera offsets.
  static const double peekHeight =
      RestaurantPreviewSheet._chrome +
      RestaurantPreviewSheet.photoSize +
      AppSpacing.sm +
      AppSizes.buttonHeight;

  final RestaurantDetailsDto restaurant;
  final bool? isFavorite;
  final bool isUpdatingFavorite;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final VoidCallback onClose;

  /// The pin's place type, named when the cuisine is missing or "Other".
  final RestaurantMapPlaceType? placeType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final title = restaurant.localizedName(language);
    final name = restaurant.branch?.title(title, language) ?? title;
    final summary = restaurant.reviewSummary;
    final cover = orderedRestaurantPhotos(restaurant.photos).firstOrNull;
    final thuraya =
        restaurant.content?.ratings?.average ??
        _fivePointRating(summary.adminRatingAverage, summary.adminRatingCount);
    final community = _fivePointRating(
      summary.userRatingAverage,
      summary.reviewCount,
    );
    final photo = HomeVenuePhoto(
      source: cover?.url,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      imageKey: const ValueKey('restaurant-preview-image'),
      fallbackKey: const ValueKey('restaurant-preview-image-fallback'),
    );

    return RestaurantPreviewSheet(
      onOpen: onTap,
      onClose: onClose,
      tapKey: const ValueKey('restaurant-preview-card'),
      photo: Stack(
        fit: StackFit.expand,
        children: [
          if (cover == null)
            photo
          else
            RestaurantCoverHero(restaurantId: restaurant.id, child: photo),
          if (restaurant.hasThurayaStar)
            PositionedDirectional(
              top: AppSpacing.xxs + 2,
              start: AppSpacing.xxs + 2,
              child: HomeStarChip(
                key: ValueKey(
                  'restaurant-preview-thuraya-star-${restaurant.id}',
                ),
              ),
            ),
        ],
      ),
      title: name,
      details: [
        if (_facts(l10n).isNotEmpty)
          Text(
            _facts(l10n),
            key: const ValueKey('restaurant-preview-facts'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.styles.supporting.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        if (thuraya != null || community != null)
          // The two ratings may wrap onto two lines at narrow widths or
          // large text, so they are spaced apart rather than joined by a dot.
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (community != null)
                HomeVenueRating(
                  key: const ValueKey('restaurant-preview-user-rating'),
                  rating: community,
                  isThuraya: false,
                  count: summary.reviewCount,
                  starColor: context.colors.ratingAccent,
                ),
              if (thuraya != null)
                HomeVenueRating(
                  key: const ValueKey('restaurant-preview-thuraya-rating'),
                  rating: thuraya,
                  isThuraya: true,
                ),
            ],
          ),
      ],
      actions: [
        Expanded(
          child: FilledButton(
            key: const ValueKey('restaurant-preview-details'),
            onPressed: onTap,
            style: ThurayaButtonStyles.primary(context),
            child: Text(
              l10n.homeViewDetails,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        IconButton(
          key: const ValueKey('restaurant-preview-favorite'),
          tooltip: isFavorite == true
              ? l10n.removeFromFavorites
              : l10n.addToFavorites,
          onPressed: isUpdatingFavorite ? null : onFavoriteTap,
          style: _tintedCircle(context),
          icon: isUpdatingFavorite
              ? SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: context.colors.primary,
                  ),
                )
              : Icon(
                  isFavorite == true
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 22,
                ),
        ),
      ],
    );
  }

  /// Cuisine · price, like the list rows. The branch's district is already
  /// part of the name.
  String _facts(AppLocalizations l10n) => homeVenueFacts(
    l10n,
    category: restaurant.categories.firstOrNull?.name,
    placeType: placeType,
    priceLevelId: restaurant.priceLevelId,
    priceLevelName: restaurant.priceLevelName,
  );

  static double? _fivePointRating(double? value, int count) =>
      value == null || count <= 0 ? null : value.clamp(0, 5).toDouble();
}

/// The shared peek-sheet frame for the loaded, loading and error states, so
/// the sheet keeps its shape while details arrive.
///
/// Swiping down closes it; swiping up opens details when [onOpen] is set.
/// Both gestures also have buttons, for screen readers and switch access.
class RestaurantPreviewSheet extends StatefulWidget {
  const RestaurantPreviewSheet({
    super.key,
    required this.onClose,
    required this.photo,
    required this.title,
    required this.details,
    required this.actions,
    this.onOpen,
    this.tapKey,
  });

  static const double photoSize = 96;

  // Handle row (8 + 4 + 12), the gap above the actions and bottom padding.
  static const double _chrome = 24 + AppSpacing.sm + AppSpacing.md;
  static const double _dismissDistance = 56;
  static const double _flingVelocity = 450;

  final VoidCallback onClose;
  final VoidCallback? onOpen;
  final Key? tapKey;
  final Widget photo;
  final String title;
  final List<Widget> details;
  final List<Widget> actions;

  @override
  State<RestaurantPreviewSheet> createState() => _RestaurantPreviewSheetState();
}

class _RestaurantPreviewSheetState extends State<RestaurantPreviewSheet> {
  double _drag = 0;

  void _onDragUpdate(DragUpdateDetails details) {
    // Follow the finger downwards; resist upwards so the sheet stays put.
    final next = _drag + details.delta.dy;
    setState(() => _drag = next > 0 ? next : next / 4);
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final drag = _drag;
    setState(() => _drag = 0);
    if (drag > RestaurantPreviewSheet._dismissDistance ||
        velocity > RestaurantPreviewSheet._flingVelocity) {
      widget.onClose();
    } else if (drag < -RestaurantPreviewSheet._dismissDistance / 4 ||
        velocity < -RestaurantPreviewSheet._flingVelocity) {
      widget.onOpen?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = MaterialLocalizations.of(context);
    final sheet = DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppElevation.floating(colors),
        border: AppElevation.floatingBorder(colors),
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: widget.tapKey,
          onTap: widget.onOpen,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsetsDirectional.only(
                      end: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colors.controlBorder.withValues(alpha: .5),
                      borderRadius: AppRadius.pillAll,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: AppRadius.mdAll,
                      child: SizedBox.square(
                        dimension: RestaurantPreviewSheet.photoSize,
                        child: widget.photo,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.styles.titleCompact.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          for (final detail in widget.details) ...[
                            const SizedBox(height: AppSpacing.xxs),
                            detail,
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('restaurant-preview-close'),
                      tooltip: l10n.closeButtonLabel,
                      onPressed: widget.onClose,
                      style: IconButton.styleFrom(
                        fixedSize: const Size.square(AppSizes.minTarget),
                        foregroundColor: colors.textSecondary,
                      ),
                      icon: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.panel,
                          shape: BoxShape.circle,
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.close_rounded, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                  child: Row(children: widget.actions),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return GestureDetector(
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      onVerticalDragCancel: () => setState(() => _drag = 0),
      child: AnimatedContainer(
        // Follow the finger while dragging; spring back when released.
        duration: _drag == 0
            ? ThurayaMotion.duration(context, ThurayaMotion.selection)
            : Duration.zero,
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _drag, 0),
        child: sheet,
      ),
    );
  }
}

/// A 48 px tinted circle for the sheet's secondary action.
ButtonStyle _tintedCircle(BuildContext context) {
  final colors = context.colors;
  return IconButton.styleFrom(
    fixedSize: const Size.square(AppSizes.iconButton),
    minimumSize: const Size.square(AppSizes.iconButton),
    backgroundColor: colors.selection,
    foregroundColor: colors.primary,
    disabledBackgroundColor: colors.selection,
    shape: const CircleBorder(),
  ).copyWith(
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? BorderSide(color: colors.primary, width: 2)
          : null,
    ),
  );
}
