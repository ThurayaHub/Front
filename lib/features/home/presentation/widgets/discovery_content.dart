import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_elevation.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_button_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/models/restaurant_map_marker.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/presentation/restaurant_search_controller.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_search_result_card.dart';
import 'package:thuraya/features/home/services/current_location_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class DiscoveryLanding extends StatelessWidget {
  const DiscoveryLanding({
    super.key,
    required this.controller,
    required this.recent,
    required this.onRecent,
    required this.onRemoveRecent,
    required this.onClearRecent,
    required this.onApply,
    required this.onArea,
  });

  final RestaurantSearchController controller;
  final List<String> recent;
  final ValueChanged<String> onRecent;
  final ValueChanged<String> onRemoveRecent;
  final VoidCallback onClearRecent;
  final ValueChanged<RestaurantSearchFilters> onApply;
  final VoidCallback onArea;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _DiscoveryWidth(
      child: ListView(
        key: const PageStorageKey('discovery-landing'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xl,
        ),
        children: [
          if (recent.isNotEmpty) ...[
            Row(
              children: [
                Expanded(child: _Heading(l10n.discoveryRecent)),
                TextButton(
                  onPressed: onClearRecent,
                  child: Text(l10n.clearAll),
                ),
              ],
            ),
            for (final query in recent)
              Row(
                key: ValueKey(('discovery-recent', query)),
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => onRecent(query),
                      borderRadius: AppRadius.smAll,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                          horizontal: AppSpacing.xxs,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.history_rounded,
                              size: 20,
                              color: context.colors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                query,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.styles.body.copyWith(
                                  color: context.colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.discoveryRemoveRecent,
                    onPressed: () => onRemoveRecent(query),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
          ],
          _Heading(l10n.discoveryExplore),
          const SizedBox(height: AppSpacing.xs),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = MediaQuery.textScalerOf(context).scale(15) > 21;
              final width = compact
                  ? constraints.maxWidth
                  : (constraints.maxWidth - AppSpacing.xs) / 2;
              return Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: width,
                    child: _DiscoveryTile(
                      key: const ValueKey('discovery-thuraya-star'),
                      tint: context.colors.awardSurface,
                      icon: const ThurayaStarBadge(
                        hasThurayaStar: true,
                        size: 24,
                        variant: ThurayaStarBadgeVariant.iconOnly,
                      ),
                      title: l10n.thurayaStar,
                      onTap: () => onApply(
                        controller.filters.copyWith(hasThurayaStar: true),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _DiscoveryTile(
                      key: const ValueKey('discovery-highly-rated'),
                      tint: context.colors.selection,
                      icon: Icon(
                        Icons.star_rounded,
                        size: 22,
                        color: context.colors.primary,
                      ),
                      title: l10n.discoveryHighlyRated,
                      onTap: () => onApply(
                        controller.filters.copyWith(minimumUserRating: 4),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          if (controller.canSearchThisArea) ...[
            const SizedBox(height: AppSpacing.sm),
            // A compact pill, so it doesn't outweigh the shortcuts above.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FilledButton.icon(
                key: const ValueKey('discovery-browse-area'),
                style: ThurayaButtonStyles.secondary(context).copyWith(
                  minimumSize: const WidgetStatePropertyAll(
                    Size(AppSizes.minTarget, AppSizes.minTarget),
                  ),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  ),
                  shape: const WidgetStatePropertyAll(StadiumBorder()),
                  textStyle: WidgetStatePropertyAll(
                    context.styles.supportingStrong,
                  ),
                ),
                onPressed: onArea,
                icon: const Icon(Icons.location_searching_rounded, size: 18),
                label: Text(l10n.discoveryBrowseArea),
              ),
            ),
          ],
          if (controller.categories.isNotEmpty ||
              controller.isLoadingLookups ||
              controller.hasLookupError) ...[
            const SizedBox(height: AppSpacing.lg),
            _Heading(l10n.discoveryCuisines),
            const SizedBox(height: AppSpacing.xs),
            if (controller.categories.isNotEmpty)
              Wrap(
                spacing: AppSpacing.xs,
                // Each chip's 48 px tap area already adds 8 px between rows.
                runSpacing: 0,
                children: [
                  // "Other" is the least useful filter, so it goes last and
                  // quieter.
                  for (final category in [
                    ...controller.categories.where((c) => !_isOther(c.name)),
                    ...controller.categories.where((c) => _isOther(c.name)),
                  ])
                    OutlinedButton(
                      key: ValueKey('discovery-category-${category.id}'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(AppSizes.minTarget, 40),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        side: BorderSide(color: context.colors.panelBorder),
                        backgroundColor: context.colors.surfaceRaised,
                        foregroundColor: _isOther(category.name)
                            ? context.colors.textSecondary
                            : context.colors.textPrimary,
                        textStyle: context.styles.supportingStrong,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => onApply(
                        controller.filters.copyWith(categoryIds: {category.id}),
                      ),
                      child: Text(
                        HomeDesign.categoryLabel(l10n, category.name),
                      ),
                    ),
                ],
              )
            else if (controller.hasLookupError)
              _DiscoveryNotice(
                title: l10n.filterOptionsError,
                action: l10n.retry,
                onAction: controller.loadLookups,
              )
            else
              LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: context.colors.panel,
              ),
          ],
        ],
      ),
    );
  }
}

class DiscoveryScope extends StatelessWidget {
  const DiscoveryScope({
    super.key,
    required this.isArea,
    required this.regionName,
    required this.onCity,
  });

  final bool isArea;
  final String regionName;
  final VoidCallback onCity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        const SizedBox(width: AppSpacing.xxs),
        Icon(
          isArea
              ? Icons.location_searching_rounded
              : Icons.location_on_outlined,
          size: 15,
          color: context.colors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Text(
              isArea
                  ? l10n.discoveryCurrentArea
                  : l10n.discoveryCityScope(regionName),
              style: context.styles.detailsCaption,
            ),
          ),
        ),
        if (isArea)
          Flexible(
            child: TextButton(
              key: const ValueKey('search-city-scope'),
              onPressed: onCity,
              child: Text(
                l10n.discoveryCityAction(regionName),
                textAlign: TextAlign.end,
              ),
            ),
          ),
      ],
    );
  }
}

class DiscoveryMapActions extends StatelessWidget {
  const DiscoveryMapActions({
    super.key,
    required this.controller,
    required this.onArea,
  });

  final RestaurantSearchController controller;
  final VoidCallback onArea;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Floating pills, like the search bar and the Map/List button.
    final colors = context.colors;
    final actionStyle = FilledButton.styleFrom(
      backgroundColor: colors.surfaceRaised,
      foregroundColor: colors.primary,
      disabledBackgroundColor: colors.surfaceRaised,
      minimumSize: const Size(AppSizes.minTarget, AppSizes.minTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      visualDensity: VisualDensity.standard,
      textStyle: context.styles.supportingStrong,
      elevation: 0,
      shape: const StadiumBorder(),
    );
    Widget floating(Widget child) => DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.pillAll,
        boxShadow: AppElevation.floating(colors),
        border: AppElevation.floatingBorder(colors),
      ),
      child: child,
    );
    return PositionedDirectional(
      top: 52,
      start: AppSpacing.md,
      end: AppSpacing.md,
      child: Center(
        child: Wrap(
          spacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            if (controller.canSearchThisArea)
              floating(
                FilledButton.icon(
                  key: const ValueKey('search-this-area'),
                  style: actionStyle,
                  onPressed: controller.isLoading ? null : onArea,
                  icon: const Icon(Icons.location_searching_rounded, size: 18),
                  label: Text(l10n.discoverySearchArea),
                ),
              ),
            if (controller.hasMore && !controller.isLoadingMore)
              floating(
                FilledButton(
                  style: actionStyle,
                  onPressed: controller.loadMore,
                  child: Text(
                    controller.hasMoreError
                        ? l10n.retry
                        : l10n.discoveryMorePins,
                  ),
                ),
              ),
            if (controller.isLoadingMore)
              floating(
                Container(
                  width: AppSizes.minTarget,
                  height: AppSizes.minTarget,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: colors.surfaceRaised,
                    shape: BoxShape.circle,
                  ),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class DiscoveryResults extends StatelessWidget {
  final CurrentCoordinates? origin;
  const DiscoveryResults({
    this.origin,
    super.key,
    required this.controller,
    required this.scrollController,
    required this.onVenue,
    required this.onClearFilters,
    required this.onCity,
    required this.onClearQuery,
  });

  final RestaurantSearchController controller;
  final ScrollController scrollController;
  final ValueChanged<RestaurantMapMarker> onVenue;
  final VoidCallback onClearFilters;
  final VoidCallback onCity;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = controller.results;
    final newSearch =
        controller.isLoading &&
        (items.isEmpty || !controller.hasCurrentResults);
    final footer = controller.hasMore || controller.hasMoreError;
    final hasList =
        !newSearch &&
        (items.isNotEmpty || footer) &&
        !controller.hasSearchError;
    return _DiscoveryWidth(
      child: ListView.builder(
        key: const PageStorageKey('restaurant-results-list'),
        controller: scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          // Room for the floating Map/List button above the dock.
          AppSpacing.lg +
              HomeDesign.mapControlsInset +
              HomeDesign.target +
              MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: hasList ? items.length + (footer ? 1 : 0) : 1,
        itemBuilder: (context, index) {
          if (newSearch) return const _ResultPlaceholders();
          if (controller.hasSearchError) {
            return _DiscoveryNotice(
              key: const ValueKey('restaurant-search-error'),
              icon: Icons.cloud_off_outlined,
              title: l10n.discoveryError,
              action: l10n.retry,
              onAction: () => controller.search(force: true),
            );
          }
          if (!hasList) {
            if (!controller.hasCurrentResults) return const SizedBox.shrink();
            return _DiscoveryNotice(
              key: const ValueKey('restaurant-search-empty'),
              icon: Icons.search_off_rounded,
              title: controller.filters.hasFilters
                  ? l10n.discoveryNoFilteredResults
                  : l10n.discoveryNoResults,
              action: controller.isAreaSearch
                  ? l10n.discoveryBroadenArea
                  : controller.filters.hasFilters
                  ? l10n.discoveryResetFilters
                  : controller.filters.hasSearchText
                  ? l10n.discoveryClearQuery
                  : null,
              onAction: controller.isAreaSearch
                  ? onCity
                  : controller.filters.hasFilters
                  ? onClearFilters
                  : controller.filters.hasSearchText
                  ? onClearQuery
                  : null,
            );
          }
          if (index == items.length) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Center(
                child: controller.isLoadingMore
                    ? SizedBox.square(
                        dimension: 26,
                        child: CircularProgressIndicator(
                          key: const ValueKey('restaurant-more-loading'),
                          strokeWidth: 2,
                          semanticsLabel: l10n.discoveryLoading,
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (controller.hasMoreError)
                            Text(
                              l10n.discoveryMoreError,
                              textAlign: TextAlign.center,
                              style: context.styles.detailsCaption,
                            ),
                          TextButton(
                            key: const ValueKey('restaurant-load-more'),
                            onPressed: controller.loadMore,
                            child: Text(
                              controller.hasMoreError
                                  ? l10n.retry
                                  : l10n.discoveryLoadMore,
                            ),
                          ),
                        ],
                      ),
              ),
            );
          }
          final venue = items[index];
          return Padding(
            key: ValueKey(venue.markerId),
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: RestaurantSearchResultCard(
              distance: origin == null
                  ? null
                  : l10n.branchDistance(
                      origin!.distanceKm(venue.latitude, venue.longitude)!,
                    ),
              restaurant: venue,
              query: controller.filters.searchText,
              onTap: () => onVenue(venue),
            ),
          );
        },
      ),
    );
  }
}

class _DiscoveryWidth extends StatelessWidget {
  const _DiscoveryWidth({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.background,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 690),
        child: child,
      ),
    ),
  );
}

/// A shortcut card: the icon in a tinted circle, then the label.
class _DiscoveryTile extends StatelessWidget {
  const _DiscoveryTile({
    super.key,
    required this.tint,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final Color tint;
  final Widget icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceRaised,
      borderRadius: AppRadius.mdAll,
      border: Border.all(color: context.colors.panelBorder),
    ),
    child: Material(
      type: MaterialType.transparency,
      borderRadius: AppRadius.mdAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: tint,
                      shape: BoxShape.circle,
                    ),
                    child: icon,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    title,
                    style: context.styles.supportingStrong.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

bool _isOther(String name) => name.trim().toLowerCase() == 'other';

class _Heading extends StatelessWidget {
  const _Heading(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: context.styles.titleCompact.copyWith(
        color: context.colors.textPrimary,
      ),
    ),
  );
}

class _DiscoveryNotice extends StatelessWidget {
  const _DiscoveryNotice({
    super.key,
    this.icon,
    required this.title,
    this.action,
    this.onAction,
  });

  final IconData? icon;
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.xl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 32, color: context.colors.primary),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          title,
          textAlign: TextAlign.center,
          style: context.styles.detailsMetadata,
        ),
        if (action != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

class _ResultPlaceholders extends StatelessWidget {
  const _ResultPlaceholders();

  @override
  Widget build(BuildContext context) => Semantics(
    key: const ValueKey('restaurant-search-loading'),
    liveRegion: true,
    label: AppLocalizations.of(context).discoveryLoading,
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: .55, end: 1),
      duration: ThurayaMotion.duration(context, ThurayaMotion.feedback),
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: Column(
        children: [
          for (var index = 0; index < 3; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              // Same frame as RestaurantSearchResultCard, so rows don't jump
              // when results arrive.
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.surfaceRaised,
                  borderRadius: AppRadius.lgAll,
                  border: Border.all(color: context.colors.panelBorder),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Row(
                    children: [
                      Container(
                        width: RestaurantSearchResultCard.photoSize,
                        height: RestaurantSearchResultCard.photoSize,
                        decoration: BoxDecoration(
                          color: context.colors.panel,
                          borderRadius: AppRadius.smAll,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FractionallySizedBox(
                              widthFactor: .75,
                              child: _SkeletonLine(height: 14),
                            ),
                            SizedBox(height: AppSpacing.sm),
                            FractionallySizedBox(
                              widthFactor: .55,
                              child: _SkeletonLine(height: 8),
                            ),
                            SizedBox(height: AppSpacing.xs),
                            FractionallySizedBox(
                              widthFactor: .65,
                              child: _SkeletonLine(height: 8),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: context.colors.panel,
      borderRadius: BorderRadius.circular(8),
    ),
  );
}
