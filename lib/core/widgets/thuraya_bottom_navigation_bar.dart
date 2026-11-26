import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

enum ThurayaNavigationTab { home, trending, wheel, chooseRestaurant, account }

class ThurayaBottomNavigationBar extends StatelessWidget {
  const ThurayaBottomNavigationBar({super.key, required this.selectedTab});

  static const _heroTag = 'thuraya-navigation-dock';
  static const _dockPadding = 6.0;
  static const _bottomGap = 14.0;
  static const _duration = Duration(milliseconds: 210);

  final ThurayaNavigationTab selectedTab;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final destinations = [
      (ThurayaNavigationTab.home, Icons.map_outlined, l10n.home, 'home'),
      (
        ThurayaNavigationTab.trending,
        Icons.trending_up_rounded,
        l10n.trending,
        'trending',
      ),
      (
        ThurayaNavigationTab.wheel,
        Icons.donut_large_rounded,
        l10n.wheel,
        'wheel',
      ),
      (
        ThurayaNavigationTab.chooseRestaurant,
        Icons.restaurant_menu_rounded,
        l10n.chooseRestaurantNavigation,
        'choose-restaurant',
      ),
      (
        ThurayaNavigationTab.account,
        Icons.person_outline_rounded,
        l10n.account,
        'account',
      ),
    ];
    final surface = _DockSurface(
      key: const ValueKey('thuraya-bottom-navigation'),
      destinations: destinations,
      selectedTab: selectedTab,
      onSelect: (tab) => _selectTab(context, tab),
    );

    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Preserve the tap targets if the display has narrow side insets.
          final spareWidth =
              constraints.maxWidth -
              destinations.length * 48 -
              _dockPadding * 2;
          final horizontalGap = (spareWidth / 2).clamp(0.0, 20.0);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalGap,
              0,
              horizontalGap,
              _bottomGap,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ThurayaMotion.reduce(context)
                    ? surface
                    : Hero(
                        tag: _heroTag,
                        flightShuttleBuilder: _buildFlight,
                        child: surface,
                      ),
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _buildFlight(
    BuildContext context,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromContext,
    BuildContext toContext,
  ) {
    final from = (fromContext.widget as Hero).child as _DockSurface;
    final to = (toContext.widget as Hero).child as _DockSurface;
    return ExcludeSemantics(
      child: Directionality(
        textDirection: Directionality.of(toContext),
        child: TweenAnimationBuilder<double>(
          key: const ValueKey('thuraya-navigation-flight'),
          tween: Tween(begin: 0, end: 1),
          duration: _duration,
          curve: Curves.easeInOutCubic,
          builder: (context, progress, _) => _DockSurface(
            destinations: to.destinations,
            selectedTab: to.selectedTab,
            previousTab: from.selectedTab,
            progress: progress,
          ),
        ),
      ),
    );
  }

  Future<void> _selectTab(
    BuildContext context,
    ThurayaNavigationTab tab,
  ) async {
    if (tab == selectedTab) return;

    if (tab == ThurayaNavigationTab.account ||
        tab == ThurayaNavigationTab.wheel) {
      await AuthenticationGuard.requireAuthentication<void>(context, () async {
        if (context.mounted) _navigateToTab(context, tab);
      });
      return;
    }

    _navigateToTab(context, tab);
  }

  void _navigateToTab(BuildContext context, ThurayaNavigationTab tab) {
    if (tab == ThurayaNavigationTab.home) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    final routeName = switch (tab) {
      ThurayaNavigationTab.account => AppRouteNames.account,
      ThurayaNavigationTab.trending => AppRouteNames.trending,
      ThurayaNavigationTab.wheel => AppRouteNames.wheel,
      ThurayaNavigationTab.chooseRestaurant => AppRouteNames.chooseRestaurant,
      _ => null,
    };

    if (routeName == null) return;

    if (selectedTab == ThurayaNavigationTab.home) {
      Navigator.of(context).pushNamed(routeName);
    } else {
      Navigator.of(context).pushReplacementNamed(routeName);
    }
  }
}

typedef _Destination = (ThurayaNavigationTab, IconData, String, String);

class _DockSurface extends StatelessWidget {
  const _DockSurface({
    super.key,
    required this.destinations,
    required this.selectedTab,
    this.previousTab,
    this.progress = 1,
    this.onSelect,
  });

  static const _radius = BorderRadius.all(Radius.circular(28));
  static const _itemRadius = BorderRadius.all(Radius.circular(21));
  static const _selectionColor = Color(0xFFEBEDF8);

  final List<_Destination> destinations;
  final ThurayaNavigationTab selectedTab;
  final ThurayaNavigationTab? previousTab;
  final double progress;
  final ValueChanged<ThurayaNavigationTab>? onSelect;

  @override
  Widget build(BuildContext context) {
    final previous = previousTab ?? selectedTab;
    final position =
        previous.index + (selectedTab.index - previous.index) * progress;
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [
          BoxShadow(
            color: Color(0x171C2033),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
          BoxShadow(
            color: Color(0x081C2033),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: AppColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: _radius,
          side: BorderSide(color: Color(0xFFEAE7E7)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(
            ThurayaBottomNavigationBar._dockPadding,
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: FractionallySizedBox(
                    widthFactor: 1 / destinations.length,
                    alignment: AlignmentDirectional(
                      2 * position / (destinations.length - 1) - 1,
                      0,
                    ),
                    child: const DecoratedBox(
                      key: ValueKey('thuraya-navigation-selection'),
                      decoration: BoxDecoration(
                        color: _selectionColor,
                        borderRadius: _itemRadius,
                      ),
                    ),
                  ),
                ),
              ),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (tab, icon, label, id) in destinations)
                      Expanded(
                        child: _NavigationItem(
                          key: ValueKey('navigation-$id'),
                          icon: icon,
                          label: label,
                          isActive: tab == selectedTab,
                          emphasis: previous == selectedTab
                              ? (tab == selectedTab ? 1 : 0)
                              : (tab == selectedTab
                                    ? progress
                                    : (tab == previous ? 1 - progress : 0)),
                          onTap: onSelect == null ? null : () => onSelect!(tab),
                        ),
                      ),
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

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.emphasis,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final double emphasis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = Color.lerp(
      AppColors.textSecondary,
      AppColors.primary,
      emphasis,
    );
    return Semantics(
      selected: isActive,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: _DockSurface._itemRadius,
          splashFactory: NoSplash.splashFactory,
          highlightColor: AppColors.primary.withValues(alpha: .07),
          focusColor: AppColors.primary.withValues(alpha: .16),
          hoverColor: AppColors.primary.withValues(alpha: .04),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 23, color: foreground),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 11.5,
                      height: 1.12,
                      fontWeight: FontWeight.lerp(
                        FontWeight.w500,
                        FontWeight.w700,
                        emphasis,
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
}
