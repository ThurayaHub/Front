import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/thuraya_star_badge.dart';
import 'package:thuraya/features/home/models/restaurant_search_filters.dart';
import 'package:thuraya/features/home/presentation/restaurant_search_controller.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_filter_choice.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class RestaurantFilterSheet extends StatefulWidget {
  const RestaurantFilterSheet({
    super.key,
    required this.controller,
    required this.initialFilters,
  });

  final RestaurantSearchController controller;
  final RestaurantSearchFilters initialFilters;

  @override
  State<RestaurantFilterSheet> createState() => _RestaurantFilterSheetState();
}

class _RestaurantFilterSheetState extends State<RestaurantFilterSheet> {
  late final Set<int> _prices;
  late final Set<int> _categories;
  int? _minimum;
  late bool _thurayaRated;
  late bool _thurayaStar;

  @override
  void initState() {
    super.initState();
    final filters = widget.initialFilters;
    _prices = {...filters.priceLevelIds};
    _categories = {...filters.categoryIds};
    _minimum = filters.minimumUserRating;
    _thurayaRated = filters.hasThurayaRating;
    _thurayaStar = filters.hasThurayaStar;
  }

  void _reset() => setState(() {
    _prices.clear();
    _categories.clear();
    _minimum = null;
    _thurayaRated = false;
    _thurayaStar = false;
  });

  RestaurantSearchFilters get _draft => RestaurantSearchFilters(
    searchText: widget.initialFilters.searchText,
    priceLevelIds: _prices,
    categoryIds: _categories,
    minimumUserRating: _minimum,
    hasThurayaRating: _thurayaRated,
    hasThurayaStar: _thurayaStar,
  );

  void _setSelected(Set<int> values, int id, bool selected) {
    setState(() {
      if (selected) {
        values.add(id);
      } else {
        values.remove(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = _draft;
    return AnimatedPadding(
      duration: ThurayaMotion.duration(context, ThurayaMotion.selection),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 620,
              maxHeight: constraints.maxHeight * .94,
            ),
            child: Material(
              key: const ValueKey('restaurant-filter-sheet'),
              color: context.colors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(HomeDesign.sheetRadius),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 12, 2),
                    child: Column(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: context.colors.panelBorder,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const SizedBox(width: 28, height: 4),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  l10n.searchFiltersTitle,
                                  style: context.styles.screenTitle.copyWith(
                                    color: context.colors.textPrimary,
                                    fontSize: 22,
                                  ),
                                ),
                              ),
                            ),
                            if (draft.hasFilters)
                              Semantics(
                                label:
                                    '${l10n.activeFilters}: ${draft.activeFilterCount}',
                                excludeSemantics: true,
                                child: Badge(
                                  label: Text('${draft.activeFilterCount}'),
                                  backgroundColor: context.colors.selection,
                                  textColor: context.colors.primary,
                                ),
                              ),
                            TextButton(
                              key: const ValueKey('filter-clear-all'),
                              onPressed: draft.hasFilters ? _reset : null,
                              style: TextButton.styleFrom(
                                foregroundColor: context.colors.textSecondary,
                                minimumSize: const Size(48, 48),
                              ),
                              child: Text(l10n.homeFilterReset),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      key: const ValueKey('restaurant-filter-scroll'),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        0,
                        20,
                        4,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ListenableBuilder(
                            listenable: widget.controller,
                            builder: (context, _) => _buildLookups(context),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _SectionHeading(title: l10n.ratingFilter),
                          const SizedBox(height: AppSpacing.xxs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            children: [
                              for (var rating = 1; rating <= 5; rating++)
                                Semantics(
                                  label: l10n.homeMinimumRatingOption(rating),
                                  child: RestaurantFilterChoice(
                                    key: ValueKey('filter-rating-$rating'),
                                    selected: _minimum == rating,
                                    label: Text(
                                      rating == 5 ? '5' : '$rating+',
                                      textDirection: TextDirection.ltr,
                                    ),
                                    onSelected: (selected) => setState(
                                      () => _minimum = selected ? rating : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          SwitchListTile(
                            key: const ValueKey('filter-thuraya-rating'),
                            value: _thurayaRated,
                            onChanged: (value) =>
                                setState(() => _thurayaRated = value),
                            contentPadding: EdgeInsets.zero,
                            activeTrackColor: context.colors.primary,
                            activeThumbColor: context.colors.surface,
                            inactiveTrackColor: context.colors.surface,
                            inactiveThumbColor: context.colors.textSecondary,
                            trackOutlineColor: _switchOutline(context.colors),
                            title: Text(
                              l10n.hasThurayaRatingFilter,
                              style: context.styles.homeCategory,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Material(
                            color: context.colors.awardSurface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                HomeDesign.controlRadius,
                              ),
                              side: BorderSide(
                                color: context.colors.secondary.withValues(
                                  alpha: .32,
                                ),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: SwitchListTile(
                              key: const ValueKey('filter-thuraya-star'),
                              value: _thurayaStar,
                              onChanged: (value) =>
                                  setState(() => _thurayaStar = value),
                              contentPadding:
                                  const EdgeInsetsDirectional.fromSTEB(
                                    12,
                                    2,
                                    12,
                                    2,
                                  ),
                              activeTrackColor: context.colors.primary,
                              activeThumbColor: context.colors.surface,
                              inactiveTrackColor: context.colors.surface,
                              inactiveThumbColor: context.colors.textSecondary,
                              trackOutlineColor: _switchOutline(context.colors),
                              secondary: const ExcludeSemantics(
                                child: ThurayaStarBadge(
                                  hasThurayaStar: true,
                                  variant: ThurayaStarBadgeVariant.iconOnly,
                                  size: 27,
                                ),
                              ),
                              title: Text(
                                l10n.thurayaStar,
                                style: context.styles.homeCardTitle.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Text(
                                l10n.homeAwardHint,
                                style: context.styles.homeCategory,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        12,
                        20,
                        12,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ListenableBuilder(
                          listenable: widget.controller,
                          builder: (context, _) {
                            final controller = widget.controller;
                            final hasCount =
                                controller.hasCurrentResults &&
                                !controller.hasMore &&
                                !controller.isLoading &&
                                !controller.hasSearchError &&
                                draft == controller.filters;
                            return FilledButton(
                              key: const ValueKey('filter-show-results'),
                              onPressed: () =>
                                  Navigator.of(context).pop(_draft),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    HomeDesign.controlRadius,
                                  ),
                                ),
                              ),
                              child: Text(
                                hasCount
                                    ? l10n.homeShowResultsCount(
                                        controller.results.length,
                                      )
                                    : l10n.showResults,
                                textAlign: TextAlign.center,
                              ),
                            );
                          },
                        ),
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

  Widget _buildLookups(BuildContext context) {
    final controller = widget.controller;
    final l10n = AppLocalizations.of(context);
    if (controller.isLoadingLookups && controller.priceLevels.isEmpty) {
      return const LinearProgressIndicator(minHeight: 2);
    }
    if (controller.hasLookupError && controller.priceLevels.isEmpty) {
      return Row(
        children: [
          Icon(Icons.info_outline_rounded, color: context.colors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: Text(l10n.filterOptionsError)),
          TextButton(
            onPressed: controller.loadLookups,
            child: Text(l10n.retry),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeading(title: l10n.priceFilter),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final price in controller.priceLevels)
              Tooltip(
                message: HomeDesign.priceLabel(l10n, price.name),
                child: RestaurantFilterChoice(
                  key: ValueKey('filter-price-${price.id}'),
                  selected: _prices.contains(price.id),
                  label: Text(
                    HomeDesign.priceSymbol(price.name),
                    textDirection: TextDirection.ltr,
                  ),
                  onSelected: (value) => _setSelected(_prices, price.id, value),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _SectionHeading(title: l10n.categoryFilter),
        const SizedBox(height: AppSpacing.xxs),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final category in controller.categories)
              RestaurantFilterChoice(
                key: ValueKey('filter-category-${category.id}'),
                selected: _categories.contains(category.id),
                label: Text(HomeDesign.categoryLabel(l10n, category.name)),
                onSelected: (value) =>
                    _setSelected(_categories, category.id, value),
              ),
          ],
        ),
      ],
    );
  }
}

WidgetStateProperty<Color?> _switchOutline(AppColors colors) =>
    WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.primary
          : colors.controlBorder,
    );

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: context.styles.homeCardTitle.copyWith(fontSize: 16),
    ),
  );
}
