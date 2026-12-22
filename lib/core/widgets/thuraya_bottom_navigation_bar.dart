import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_radius.dart';
import 'package:thuraya/core/constants/app_sizes.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/routing/app_route_names.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_elevation.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

enum ThurayaNavigationTab { home, trending, wheel, chooseRestaurant, account }

class ThurayaBottomNavigationBar extends StatelessWidget {
  const ThurayaBottomNavigationBar({super.key, required this.selectedTab});

  static const _heroTag = 'thuraya-navigation-dock';
  static const _dockPadding = AppSpacing.xs;

  /// The dock sits this far above the screen edge, or on the safe-area edge
  /// when the device inset is larger (the two are not added together).
  static const _minimumBottomGap = AppSpacing.sm;
  static const _duration = ThurayaMotion.surface;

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
        Icons.pie_chart_outline_rounded,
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
      minimum: const EdgeInsets.only(bottom: _minimumBottomGap),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Preserve the tap targets if the display has narrow side insets.
          final spareWidth =
              constraints.maxWidth -
              destinations.length * AppSizes.minTarget -
              _dockPadding * 2;
          final horizontalGap = (spareWidth / 2).clamp(0.0, 20.0);
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalGap),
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

  // The item radius is the dock radius minus the dock padding, so the
  // selection pill sits concentric with the dock.
  static const _radius = BorderRadius.all(Radius.circular(AppRadius.xl));
  static const _itemRadius = AppRadius.mdAll;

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
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: _radius,
        boxShadow: AppElevation.floating(colors),
      ),
      child: Material(
        color: colors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: _radius,
          // Kept in both themes: it separates the dock from white cards in
          // light mode and stands in for the missing shadow in dark mode.
          side: BorderSide(color: colors.panelBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(
            ThurayaBottomNavigationBar._dockPadding,
          ),
          // Measured outside IntrinsicHeight, which cannot hold a LayoutBuilder.
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: FractionallySizedBox(
                      widthFactor: 1 / destinations.length,
                      alignment: AlignmentDirectional(
                        2 * position / (destinations.length - 1) - 1,
                        0,
                      ),
                      child: DecoratedBox(
                        key: const ValueKey('thuraya-navigation-selection'),
                        decoration: BoxDecoration(
                          color: colors.selection,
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
                            onTap: onSelect == null
                                ? null
                                : () => onSelect!(tab),
                            labelWidth:
                                constraints.maxWidth / destinations.length -
                                _NavigationItem.horizontalPadding * 2,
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
    );
  }
}

class _NavigationItem extends StatefulWidget {
  const _NavigationItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.emphasis,
    required this.onTap,
    required this.labelWidth,
  });

  // 2 px sides leave the most room for long labels to wrap.
  static const horizontalPadding = 2.0;

  final IconData icon;
  final String label;
  final bool isActive;
  final double emphasis;
  final VoidCallback? onTap;

  /// The width a label can use, for keeping each word on one line.
  final double labelWidth;

  @override
  State<_NavigationItem> createState() => _NavigationItemState();
}

class _NavigationItemState extends State<_NavigationItem> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = Color.lerp(
      colors.textSecondary,
      colors.primary,
      widget.emphasis,
    );
    final labelStyle = context.styles.caption.copyWith(
      color: foreground,
      fontWeight: FontWeight.lerp(
        FontWeight.w500,
        FontWeight.w700,
        widget.emphasis,
      ),
    );
    return Semantics(
      selected: widget.isActive,
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onFocusChange: (focused) => setState(() => _focused = focused),
          borderRadius: _DockSurface._itemRadius,
          splashFactory: NoSplash.splashFactory,
          highlightColor: colors.primary.withValues(alpha: .07),
          focusColor: colors.primary.withValues(alpha: .08),
          hoverColor: colors.primary.withValues(alpha: .04),
          child: Container(
            // A visible ring for keyboard and switch-access focus.
            foregroundDecoration: _focused
                ? BoxDecoration(
                    borderRadius: _DockSurface._itemRadius,
                    border: Border.all(color: colors.primary, width: 2),
                  )
                : null,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(
              horizontal: _NavigationItem.horizontalPadding,
              vertical: AppSpacing.xxs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 24, color: foreground),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  widget.label,
                  textAlign: TextAlign.center,
                  textScaler: _labelScaler(context, labelStyle),
                  style: labelStyle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Labels follow the system text size and may wrap between words, but a
  // word never breaks: the scale shrinks until the widest word fits.
  TextScaler _labelScaler(BuildContext context, TextStyle labelStyle) {
    // Text merges its style over the inherited one, including letter spacing.
    final style = DefaultTextStyle.of(context).style.merge(labelStyle);
    final scaler = MediaQuery.textScalerOf(context);
    final fontSize = style.fontSize ?? 12;
    final scale = scaler.scale(fontSize) / fontSize;
    final words = widget.label.split(RegExp(r'\s+'));
    var widest = 0.0;
    for (final word in words) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: Directionality.of(context),
        textScaler: TextScaler.linear(scale),
        maxLines: 1,
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    // A pixel of slack keeps rounding from wrapping a word that just fits.
    final available = widget.labelWidth - 1;
    if (widest <= available || widest == 0) return scaler;
    // Never below the default size, or below a smaller size the user chose.
    final floor = scale < 1 ? scale : 1.0;
    return TextScaler.linear((scale * available / widest).clamp(floor, scale));
  }
}
