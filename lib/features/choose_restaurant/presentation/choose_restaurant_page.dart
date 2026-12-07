import 'dart:async';

import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_assets.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/core/widgets/thuraya_result_reveal.dart';
import 'package:thuraya/features/choose_restaurant/models/restaurant_lookup.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_controller.dart';
import 'package:thuraya/features/choose_restaurant/presentation/choose_restaurant_result.dart';
import 'package:thuraya/features/home/presentation/widgets/home_design.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_filter_choice.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ChooseRestaurantPage extends StatefulWidget {
  const ChooseRestaurantPage({super.key, this.controller});

  final ChooseRestaurantController? controller;

  @override
  State<ChooseRestaurantPage> createState() => _ChooseRestaurantPageState();
}

class _ChooseRestaurantPageState extends State<ChooseRestaurantPage> {
  late final ChooseRestaurantController _controller;
  final _preferencesScroll = ScrollController();
  bool _presenting = false;
  bool _logoPrepared = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ChooseRestaurantController();
    unawaited(_controller.initialize());
    _controller.addListener(_onSelectionChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_logoPrepared) return;
    _logoPrepared = true;
    unawaited(precacheImage(const AssetImage(AppAssets.thurayaLogo), context));
  }

  @override
  void dispose() {
    _controller.removeListener(_onSelectionChanged);
    if (widget.controller == null) _controller.dispose();
    _preferencesScroll.dispose();
    super.dispose();
  }

  void _onSelectionChanged() {
    final status = _controller.recommendationStatus;
    if (status == RecommendationStatus.noMatch ||
        status == RecommendationStatus.error) {
      if (_preferencesScroll.hasClients && _preferencesScroll.offset > 0) {
        if (ThurayaMotion.reduce(context)) {
          _preferencesScroll.jumpTo(0);
        } else {
          unawaited(
            _preferencesScroll.animateTo(
              0,
              duration: ThurayaMotion.surface,
              curve: Curves.easeOutCubic,
            ),
          );
        }
      }
      return;
    }
    if (_presenting || status != RecommendationStatus.success) {
      return;
    }
    if (ModalRoute.of(context)?.isCurrent == false) return;
    _presenting = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_showResult());
    });
  }

  void _request() {
    if (_presenting) return;
    FocusScope.of(context).unfocus();
    unawaited(_controller.requestRecommendation());
  }

  Future<void> _showResult() async {
    if (ModalRoute.of(context)?.isCurrent == false) {
      _presenting = false;
      _controller.dismissRecommendation();
      return;
    }
    final result = _controller.recommendation;
    if (result == null) {
      _presenting = false;
      return;
    }
    final chooseAgain = await showThurayaResultSheet<bool>(
      context,
      builder: (_) => ThurayaResultReveal(
        isReady: true,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => ChooseRestaurantResult(
            recommendation: _controller.recommendation ?? result,
          ),
        ),
      ),
    );
    if (!mounted) return;
    _presenting = false;
    _controller.dismissRecommendation();
    if (chooseAgain == true && ModalRoute.of(context)?.isCurrent != false) {
      _request();
    }
  }

  Future<void> _showNeighborhoods() async {
    _controller.updateNeighborhoodQuery('');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: context.colors.barrier,
      backgroundColor: context.colors.surface,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => _NeighborhoodSheet(controller: _controller),
    );
    if (mounted) _controller.updateNeighborhoodQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const ValueKey('choose-restaurant-page'),
      backgroundColor: context.colors.background,
      bottomNavigationBar: const ThurayaBottomNavigationBar(
        selectedTab: ThurayaNavigationTab.chooseRestaurant,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 14, top: 8),
                child: BackButton(
                  color: context.colors.primary,
                  onPressed: Navigator.of(context).maybePop,
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => switch (_controller.lookupStatus) {
                  ChooseLookupStatus.idle ||
                  ChooseLookupStatus.loading => Center(
                    key: const ValueKey('choose-lookups-loading'),
                    child: CircularProgressIndicator(
                      semanticsLabel: l10n.phase4PickerLoading,
                    ),
                  ),
                  ChooseLookupStatus.error => Center(
                    key: const ValueKey('choose-lookups-error'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.screen),
                      child: _PickerNotice(
                        icon: Icons.cloud_off_outlined,
                        message: l10n.chooseLookupError,
                        action: l10n.retry,
                        onAction: _controller.initialize,
                      ),
                    ),
                  ),
                  ChooseLookupStatus.ready => _buildPreferences(context, l10n),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferences(BuildContext context, AppLocalizations l10n) {
    final status = _controller.recommendationStatus;
    final loading = status == RecommendationStatus.loading;
    final editingEnabled = !loading && status != RecommendationStatus.success;
    final selected = _controller.neighborhoods
        .where((item) => _controller.selectedNeighborhoodIds.contains(item.id))
        .map((item) => _neighborhoodLabel(context, item))
        .join(l10n.localeName.startsWith('ar') ? '، ' : ', ');
    final hasPreferences =
        _controller.selectedPriceLevelIds.isNotEmpty ||
        _controller.selectedCategoryIds.isNotEmpty ||
        _controller.selectedNeighborhoodIds.isNotEmpty;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                key: const ValueKey('choose-preferences'),
                controller: _preferencesScroll,
                padding: const EdgeInsetsDirectional.fromSTEB(22, 12, 22, 20),
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.chooseRestaurant,
                      style: context.styles.detailsTitle.copyWith(
                        fontSize: 34,
                        height: 1.13,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.phase4PickerIntro,
                    style: context.styles.screenSubtitle,
                  ),
                  if (status == RecommendationStatus.noMatch) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _PickerNotice(
                      key: const ValueKey('choose-no-match'),
                      icon: Icons.search_off_rounded,
                      message: l10n.noMatchTitle,
                      detail: l10n.noMatchSubtitle,
                      action: hasPreferences
                          ? l10n.phase4ResetPreferences
                          : null,
                      onAction: hasPreferences
                          ? _controller.resetPreferences
                          : null,
                    ),
                  ],
                  if (status == RecommendationStatus.error) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _PickerNotice(
                      key: const ValueKey('choose-request-error'),
                      icon: Icons.cloud_off_outlined,
                      message: l10n.chooseRequestError,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  if (_controller.categories.isNotEmpty) ...[
                    _PreferenceHeading(
                      icon: Icons.restaurant_menu_rounded,
                      label: l10n.cuisines,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 0,
                      children: [
                        for (final item in _controller.categories)
                          RestaurantFilterChoice(
                            key: ValueKey('choose-category-${item.id}'),
                            selected: _controller.selectedCategoryIds.contains(
                              item.id,
                            ),
                            label: Text(
                              HomeDesign.categoryLabel(l10n, item.name),
                            ),
                            onSelected: editingEnabled
                                ? (_) => _controller.toggleCategory(item.id)
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (_controller.priceLevels.isNotEmpty) ...[
                    _PreferenceHeading(
                      icon: Icons.payments_outlined,
                      label: l10n.price,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 5,
                      runSpacing: 0,
                      children: [
                        for (final item in _controller.priceLevels)
                          RestaurantFilterChoice(
                            key: ValueKey('choose-price-${item.id}'),
                            selected: _controller.selectedPriceLevelIds
                                .contains(item.id),
                            label: Text(HomeDesign.priceLabel(l10n, item.name)),
                            onSelected: editingEnabled
                                ? (_) => _controller.togglePriceLevel(item.id)
                                : null,
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  if (_controller.neighborhoods.isNotEmpty) ...[
                    _PreferenceHeading(
                      icon: Icons.location_on_outlined,
                      label: l10n.restaurantLocation,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Material(
                      color: context.colors.surface,
                      shape: RoundedRectangleBorder(
                        side: BorderSide(color: context.colors.inputBorder),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        key: const ValueKey('choose-neighborhoods'),
                        title: Text(
                          selected.isEmpty ? l10n.allNeighborhoods : selected,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.styles.screenSubtitle.copyWith(
                            color: selected.isEmpty
                                ? context.colors.textSecondary
                                : context.colors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: context.colors.textSecondary,
                        ),
                        onTap: editingEnabled ? _showNeighborhoods : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(22, 8, 22, 8),
              child: FilledButton.icon(
                key: const ValueKey('choose-submit'),
                onPressed: editingEnabled ? _request : null,
                style: ThurayaResultReveal.primaryActionStyle(context),
                icon: loading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.restaurant_rounded, size: 20),
                label: Text(
                  loading
                      ? l10n.phase4PickerSelecting
                      : status == RecommendationStatus.error
                      ? l10n.retry
                      : l10n.chooseRestaurant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _neighborhoodLabel(BuildContext context, NeighborhoodLookupDto item) {
  final arabic = Localizations.localeOf(context).languageCode == 'ar';
  final local = (arabic ? item.nameAr : item.nameEn).trim();
  return local.isNotEmpty ? local : (arabic ? item.nameEn : item.nameAr).trim();
}

class _PreferenceHeading extends StatelessWidget {
  const _PreferenceHeading({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Row(
      children: [
        Icon(icon, size: 20, color: context.colors.primary),
        const SizedBox(width: 9),
        Flexible(child: Text(label, style: context.styles.homeCardTitle)),
      ],
    ),
  );
}

class _PickerNotice extends StatelessWidget {
  const _PickerNotice({
    super.key,
    required this.icon,
    required this.message,
    this.detail,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? detail;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colors.panel,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: context.colors.primary, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: context.styles.homeCardTitle.copyWith(fontSize: 16),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 4),
                  Text(detail!, style: context.styles.homeCategory),
                ],
                if (action != null)
                  TextButton(onPressed: onAction, child: Text(action!)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _NeighborhoodSheet extends StatelessWidget {
  const _NeighborhoodSheet({required this.controller});

  final ChooseRestaurantController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: constraints.maxHeight * .84,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.phase4Neighborhoods,
                          style: context.styles.cardTitle,
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
                  child: TextField(
                    key: const ValueKey('choose-neighborhood-search'),
                    textInputAction: TextInputAction.search,
                    onChanged: controller.updateNeighborhoodQuery,
                    decoration: InputDecoration(
                      hintText: l10n.searchNeighborhood,
                      hintStyle: context.styles.homeCategory,
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: context.colors.background,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: context.colors.inputBorder,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final items = controller.filteredNeighborhoods;
                      return ListView.builder(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: 1 + (items.isEmpty ? 1 : items.length),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return CheckboxListTile(
                              title: Text(l10n.allNeighborhoods),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              value: controller.selectedNeighborhoodIds.isEmpty,
                              onChanged: (_) =>
                                  controller.useAllNeighborhoods(),
                            );
                          }
                          if (items.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(AppSpacing.screen),
                              child: Text(
                                l10n.noNeighborhoodResults,
                                style: context.styles.screenSubtitle,
                              ),
                            );
                          }
                          final item = items[index - 1];
                          return CheckboxListTile(
                            key: ValueKey('choose-neighborhood-${item.id}'),
                            title: Text(_neighborhoodLabel(context, item)),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            value: controller.selectedNeighborhoodIds.contains(
                              item.id,
                            ),
                            onChanged: (_) =>
                                controller.toggleNeighborhood(item.id),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
                  child: FilledButton(
                    key: const ValueKey('choose-neighborhood-done'),
                    style: ThurayaResultReveal.primaryActionStyle(context),
                    onPressed: () => Navigator.pop(context),
                    child: Text(l10n.wheelDismissResult),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
