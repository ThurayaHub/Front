import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_elevation.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/theme/thuraya_button_styles.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/presentation/restaurant_search_controller.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class HomeSearchBar extends StatefulWidget {
  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.onChanged,
    required this.onFocusChanged,
    required this.onOpen,
    required this.onClose,
    required this.onClear,
    required this.isSearchOpen,
    required this.activeFilterCount,
    required this.onFilters,
  });

  final TextEditingController controller;
  final VoidCallback onSearch;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool> onFocusChanged;
  final VoidCallback onOpen;
  final VoidCallback onClose;
  final VoidCallback onClear;
  final bool isSearchOpen;
  final int activeFilterCount;
  final VoidCallback onFilters;

  @override
  State<HomeSearchBar> createState() => _HomeSearchBarState();
}

class _HomeSearchBarState extends State<HomeSearchBar> {
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _focus = FocusNode()..addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() {});
    widget.onFocusChanged(_focus.hasFocus);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final border = BorderRadius.circular(HomeDesign.searchRadius);
    final hasFilters = widget.activeFilterCount > 0;
    return Row(
      children: [
        if (widget.isSearchOpen)
          IconButton(
            key: const ValueKey('home-search-close'),
            tooltip: l10n.closeSearch,
            onPressed: widget.onClose,
            icon: const BackButtonIcon(),
          ),
        Expanded(
          child: AnimatedContainer(
            key: const ValueKey('home-search-bar'),
            duration: ThurayaMotion.duration(context, ThurayaMotion.feedback),
            padding: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: context.colors.surfaceRaised,
              borderRadius: border,
              boxShadow: AppElevation.floating(context.colors),
              border: Border.all(
                // Dark mode has no shadow, so a hairline lifts the bar.
                color: _focus.hasFocus
                    ? context.colors.primary
                    : identical(context.colors, AppColors.dark)
                    ? context.colors.panelBorder
                    : Colors.transparent,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: border,
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('home-search-submit'),
                    tooltip: l10n.searchRestaurant,
                    onPressed: () {
                      if (widget.controller.text.trim().isEmpty) {
                        _focus.requestFocus();
                        widget.onOpen();
                      } else {
                        widget.onSearch();
                      }
                    },
                    // The brand mark leads the closed search bar; while
                    // searching, the magnifier makes the submit action clear.
                    icon: widget.isSearchOpen
                        ? Icon(
                            Icons.search_rounded,
                            size: 22,
                            color: context.colors.textPrimary,
                          )
                        : ThurayaLogo(
                            key: const ValueKey('home-brand-logo'),
                            width: 28,
                            height: 28,
                            semanticLabel: null,
                          ),
                  ),
                  Expanded(
                    child: TextField(
                      key: const ValueKey('home-search-input'),
                      controller: widget.controller,
                      focusNode: _focus,
                      textAlign: TextAlign.start,
                      textInputAction: TextInputAction.search,
                      onTap: widget.onOpen,
                      onChanged: widget.onChanged,
                      onSubmitted: (_) => widget.onSearch(),
                      onTapOutside: (_) => _focus.unfocus(),
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(fontSize: 15),
                      decoration: InputDecoration(
                        filled: false,
                        hintText: l10n.homeSearchHint,
                        hintStyle: TextStyle(
                          color: context.colors.textSecondary,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        isDense: true,
                      ),
                    ),
                  ),
                  if (widget.isSearchOpen && widget.controller.text.isNotEmpty)
                    IconButton(
                      key: const ValueKey('home-search-clear'),
                      tooltip: l10n.discoveryClearQuery,
                      onPressed: () {
                        widget.onClear();
                        _focus.requestFocus();
                      },
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  IconButton(
                    key: const ValueKey('home-filter'),
                    tooltip: l10n.filterRestaurants,
                    onPressed: widget.onFilters,
                    isSelected: hasFilters,
                    style: IconButton.styleFrom(
                      foregroundColor: hasFilters
                          ? context.colors.primary
                          : context.colors.textSecondary,
                    ),
                    icon: Badge(
                      backgroundColor: context.colors.selection,
                      textColor: context.colors.primary,
                      isLabelVisible: hasFilters,
                      label: Text(
                        '${widget.activeFilterCount}',
                        key: const ValueKey('home-filter-badge'),
                      ),
                      child: const Icon(Icons.tune_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class HomeResultsToolbar extends StatelessWidget {
  const HomeResultsToolbar({
    super.key,
    required this.count,
    required this.showCount,
    required this.listSelected,
    required this.onViewChanged,
    this.partialCount = false,
  });

  final int count;
  final bool showCount;
  final bool listSelected;
  final ValueChanged<RestaurantResultsView> onViewChanged;
  final bool partialCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final showLabels =
            constraints.maxWidth >= 280 &&
            MediaQuery.textScalerOf(context).scale(13) <= 16.5;
        return Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(3, 4, 10, 4),
                child: showCount
                    ? Text(
                        partialCount
                            ? l10n.discoveryLoadedCount(count)
                            : l10n.restaurantResultsCount(count),
                        key: const ValueKey('restaurant-result-count'),
                        style: TextStyle(
                          color: context.colors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.25,
                        ),
                      )
                    : null,
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  top: 8,
                  bottom: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.panel,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ViewOption(
                      key: const ValueKey('results-map-view'),
                      label: l10n.mapView,
                      icon: Icons.map_outlined,
                      selected: !listSelected,
                      showLabel: showLabels,
                      onTap: () => onViewChanged(RestaurantResultsView.map),
                    ),
                    _ViewOption(
                      key: const ValueKey('results-list-view'),
                      label: l10n.listView,
                      icon: Icons.format_list_bulleted_rounded,
                      selected: listSelected,
                      showLabel: showLabels,
                      onTap: () => onViewChanged(RestaurantResultsView.list),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _ViewOption extends StatelessWidget {
  const _ViewOption({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? context.colors.primary
        : context.colors.textSecondary;
    final radius = BorderRadius.circular(99);
    return Semantics(
      selected: selected,
      child: Tooltip(
        message: showLabel ? '' : label,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: HomeDesign.target,
                minWidth: HomeDesign.target,
              ),
              child: Center(
                heightFactor: 1,
                child: AnimatedContainer(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 9,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  duration: ThurayaMotion.duration(
                    context,
                    ThurayaMotion.selection,
                  ),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    color: selected
                        ? context.colors.selection
                        : Colors.transparent,
                    borderRadius: radius,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 16, color: foreground),
                      if (showLabel) ...[
                        const SizedBox(width: AppSpacing.xxs),
                        Text(
                          label,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 12,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The single floating Map/List switch above the dock. It shows the view the
/// user can switch to, so its key names that destination view.
class HomeViewToggleButton extends StatelessWidget {
  const HomeViewToggleButton({
    super.key,
    required this.listSelected,
    required this.onViewChanged,
  });

  final bool listSelected;
  final ValueChanged<RestaurantResultsView> onViewChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final target = listSelected
        ? RestaurantResultsView.map
        : RestaurantResultsView.list;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.minTarget),
        boxShadow: AppElevation.floating(context.colors),
      ),
      child: FilledButton.icon(
        key: ValueKey(listSelected ? 'results-map-view' : 'results-list-view'),
        onPressed: () => onViewChanged(target),
        style: ThurayaButtonStyles.primary(context).copyWith(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTarget * 2, AppSizes.minTarget),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
          ),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: WidgetStatePropertyAll(context.styles.bodyStrong),
        ),
        icon: Icon(
          listSelected
              ? Icons.map_outlined
              : Icons.format_list_bulleted_rounded,
          size: 20,
        ),
        label: Text(listSelected ? l10n.mapView : l10n.listView),
      ),
    );
  }
}

class HomeActiveFilters extends StatelessWidget {
  const HomeActiveFilters({
    super.key,
    required this.controller,
    required this.onApply,
    required this.onClearAll,
    this.showQuery = true,
  });

  final RestaurantSearchController controller;
  final ValueChanged<RestaurantSearchFilters> onApply;
  final VoidCallback onClearAll;
  final bool showQuery;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = controller.filters;
    final minimum = filters.minimumUserRating;
    return SizedBox(
      height: (MediaQuery.textScalerOf(context).scale(14) + 22).clamp(
        48.0,
        double.infinity,
      ),
      child: ListView(
        key: const ValueKey('active-filter-strip'),
        scrollDirection: Axis.horizontal,
        children: [
          if (showQuery && filters.hasSearchText)
            _ActiveChip(
              label: filters.searchText.trim(),
              onDeleted: () => onApply(filters.copyWith(searchText: '')),
            ),
          for (final id in filters.priceLevelIds)
            _ActiveChip(
              key: ValueKey('active-price-$id'),
              label: HomeDesign.priceSymbol(
                controller.priceLevelById(id)?.name ?? '',
              ),
              ltr: true,
              onDeleted: () => onApply(
                filters.copyWith(
                  priceLevelIds: {...filters.priceLevelIds}..remove(id),
                ),
              ),
            ),
          for (final id in filters.categoryIds)
            _ActiveChip(
              key: ValueKey('active-category-$id'),
              label: HomeDesign.categoryLabel(
                l10n,
                controller.categoryById(id)?.name ?? '',
              ),
              onDeleted: () => onApply(
                filters.copyWith(
                  categoryIds: {...filters.categoryIds}..remove(id),
                ),
              ),
            ),
          if (minimum != null)
            _ActiveChip(
              label: minimum == 5 ? '5' : '$minimum+',
              avatar: Icon(
                Icons.star_rounded,
                color: context.colors.ratingAccent,
                size: 17,
              ),
              ltr: true,
              onDeleted: () =>
                  onApply(filters.copyWith(minimumUserRating: null)),
            ),
          if (filters.hasThurayaRating)
            _ActiveChip(
              label: l10n.hasThurayaRatingFilter,
              onDeleted: () =>
                  onApply(filters.copyWith(hasThurayaRating: false)),
            ),
          if (filters.hasThurayaStar)
            _ActiveChip(
              label: l10n.thurayaStar,
              avatar: const ThurayaStarBadge(
                hasThurayaStar: true,
                variant: ThurayaStarBadgeVariant.iconOnly,
                size: 18,
              ),
              onDeleted: () => onApply(filters.copyWith(hasThurayaStar: false)),
            ),
          Center(
            child: TextButton(
              key: const ValueKey('active-filters-clear-all'),
              onPressed: onClearAll,
              child: Text(l10n.clearAll),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveChip extends StatelessWidget {
  const _ActiveChip({
    super.key,
    required this.label,
    required this.onDeleted,
    this.avatar,
    this.ltr = false,
  });

  final String label;
  final Widget? avatar;
  final VoidCallback onDeleted;
  final bool ltr;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 6),
    child: Center(
      child: InputChip(
        avatar: avatar,
        backgroundColor: context.colors.surface,
        side: BorderSide(color: context.colors.panelBorder),
        deleteIconColor: context.colors.textSecondary,
        deleteIcon: const Icon(Icons.close_rounded, size: 17),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 210),
          child: Text(
            label,
            textDirection: ltr ? TextDirection.ltr : null,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, color: context.colors.textSecondary),
          ),
        ),
        onDeleted: onDeleted,
      ),
    ),
  );
}

class HomeResultsFeedback extends StatelessWidget {
  const HomeResultsFeedback({
    super.key,
    required this.controller,
    required this.onClear,
    this.clearLabel,
    this.top = 12,
  });

  final RestaurantSearchController controller;
  final VoidCallback onClear;
  final String? clearLabel;
  final double top;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = controller.hasSearchError;
    final empty = controller.results.isEmpty;
    if (!error &&
        (!empty ||
            controller.isLoading ||
            controller.hasMore ||
            !controller.hasCurrentResults)) {
      return const SizedBox.shrink();
    }
    void retry() => controller.search(force: true);
    final action = controller.needsZoom
        ? null
        : error
        ? retry
        : (controller.filters.isActive || controller.isAreaSearch
              ? onClear
              : null);
    return PositionedDirectional(
      top: top,
      start: AppSpacing.md,
      end: AppSpacing.md,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Material(
            color: context.colors.surface,
            elevation: 2,
            shadowColor: HomeDesign.shadow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HomeDesign.cardRadius),
              side: BorderSide(color: context.colors.panelBorder),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Icon(
                      controller.needsZoom
                          ? Icons.zoom_in_rounded
                          : error
                          ? Icons.wifi_off_rounded
                          : Icons.search_off_rounded,
                      color: context.colors.textSecondary,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.needsZoom
                              ? l10n.branchZoomIn
                              : error
                              ? l10n.searchResultsError
                              : l10n.noSearchResultsTitle,
                          style: context.styles.homeCardTitle.copyWith(
                            fontSize: 16,
                          ),
                        ),
                        if (!error)
                          Text(
                            l10n.noSearchResultsSubtitle,
                            style: context.styles.homeCategory,
                          ),
                        if (action != null)
                          TextButton(
                            onPressed: action,
                            child: Text(
                              error
                                  ? l10n.retry
                                  : clearLabel ?? l10n.clearFilters,
                            ),
                          ),
                      ],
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
}
