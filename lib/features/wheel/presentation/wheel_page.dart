import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_assets.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/core/widgets/thuraya_bottom_navigation_bar.dart';
import 'package:thuraya/core/widgets/thuraya_result_reveal.dart';
import 'package:thuraya/features/wheel/models/wheel_models.dart';
import 'package:thuraya/features/wheel/presentation/widgets/dynamic_wheel.dart';
import 'package:thuraya/features/wheel/presentation/widgets/wheel_options_sheet.dart';
import 'package:thuraya/features/wheel/presentation/widgets/wheel_result_reveal.dart';
import 'package:thuraya/features/wheel/presentation/wheel_controller.dart';
import 'package:thuraya/features/wheel/services/wheel_service.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class WheelPage extends StatefulWidget {
  const WheelPage({super.key, this.gateway});

  final WheelGateway? gateway;

  @override
  State<WheelPage> createState() => _WheelPageState();
}

class _WheelPageState extends State<WheelPage>
    with SingleTickerProviderStateMixin {
  late final WheelController _controller;
  late final AnimationController _spinController;
  Animation<double>? _rotationAnimation;
  double _rotation = 0;
  double? _landingRotation;
  bool _initialized = false;
  bool _spinning = false;
  bool _managing = false;

  @override
  void initState() {
    super.initState();
    _controller = WheelController(gateway: widget.gateway);
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    unawaited(precacheImage(const AssetImage(AppAssets.thurayaLogo), context));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_initialize());
    });
  }

  @override
  void dispose() {
    _spinController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    try {
      await AuthenticationGuard.requireAuthentication<void>(
        context,
        _controller.initialize,
      );
    } catch (_) {
      // Authentication and the controller supply the recovery states.
    }
  }

  Future<void> _manage() async {
    if (_spinning || _managing || _controller.isMutating) return;
    setState(() => _managing = true);
    _controller.clearError();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: context.colors.barrier,
      constraints: const BoxConstraints(maxWidth: 560),
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (_) => WheelOptionsSheet(controller: _controller),
    );
    if (!mounted) return;
    _controller.clearError();
    setState(() => _managing = false);
  }

  Future<void> _spin() async {
    if (_spinning ||
        _managing ||
        _controller.isMutating ||
        _controller.activeOptions.length < 2) {
      return;
    }
    setState(() => _spinning = true);

    WheelSpinSelection? selection;
    try {
      selection =
          await AuthenticationGuard.requireAuthentication<WheelSpinSelection?>(
            context,
            _controller.spin,
          );
    } catch (_) {
      if (mounted) setState(() => _spinning = false);
      return;
    }
    if (!mounted) return;
    if (selection == null || ModalRoute.of(context)?.isCurrent == false) {
      setState(() => _spinning = false);
      return;
    }

    final winner = selection.result.selectedOption;
    final sweep = DynamicWheel.fullTurn / _controller.activeOptions.length;
    final target =
        (-(selection.optionIndex + .5) * sweep) % DynamicWheel.fullTurn;
    if (!ThurayaMotion.reduce(context) &&
        !MediaQuery.accessibleNavigationOf(context)) {
      final remaining = (target - _rotation) % DynamicWheel.fullTurn;
      final endpoint = _rotation + 6 * DynamicWheel.fullTurn + remaining;
      setState(() {
        _landingRotation = target;
        _rotationAnimation = _spinController
            .drive(CurveTween(curve: const Cubic(.28, 0, .14, 1)))
            .drive(Tween(begin: _rotation, end: endpoint));
      });
      try {
        await _spinController.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
    }

    setState(() {
      _rotation = target;
      _landingRotation = null;
      _rotationAnimation = null;
      _spinning = false;
    });
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final action = await showThurayaResultSheet<WheelResultAction>(
      context,
      builder: (_) => WheelResultReveal(result: winner.text),
    );
    if (mounted &&
        action == WheelResultAction.spinAgain &&
        ModalRoute.of(context)?.isCurrent != false) {
      unawaited(_spin());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colors.background,
      bottomNavigationBar: const ThurayaBottomNavigationBar(
        selectedTab: ThurayaNavigationTab.wheel,
      ),
      body: SafeArea(
        key: const ValueKey('wheel-page'),
        bottom: false,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            final options = _controller.activeOptions;
            final ready = _controller.status == WheelLoadStatus.ready;
            final loading =
                _controller.status == WheelLoadStatus.idle ||
                _controller.status == WheelLoadStatus.loading;
            final canManage =
                ready && !_spinning && !_managing && !_controller.isMutating;
            return LayoutBuilder(
              builder: (context, constraints) {
                final diameter = math.min(
                  constraints.maxWidth - 2 * AppSpacing.screen,
                  (constraints.maxHeight - 284).clamp(196.0, 382.0),
                );
                final compact =
                    constraints.maxHeight < 580 ||
                    MediaQuery.textScalerOf(context).scale(16) > 20;
                final action = ready
                    ? _primaryAction(l10n, options.length, canManage)
                    : null;
                final content = SingleChildScrollView(
                  key: const ValueKey('wheel-scroll-view'),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screen,
                    AppSpacing.sm,
                    AppSpacing.screen,
                    AppSpacing.lg,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: BackButton(
                              color: context.colors.primary,
                              onPressed: Navigator.of(context).maybePop,
                            ),
                          ),
                          Text(
                            l10n.phase4WheelTitle,
                            textAlign: TextAlign.center,
                            style: context.styles.detailsTitle.copyWith(
                              fontSize: 34,
                              height: 1.13,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            ready && options.isEmpty
                                ? l10n.phase4WheelEmpty
                                : ready && options.length == 1
                                ? l10n.minimumWheelOptions
                                : l10n.phase4WheelSubtitle,
                            key: ready && options.isEmpty
                                ? const ValueKey('wheel-empty-state')
                                : null,
                            textAlign: TextAlign.center,
                            style: context.styles.screenSubtitle,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (ready && options.isNotEmpty)
                            Center(
                              child: TextButton.icon(
                                key: const ValueKey('wheel-manage-options'),
                                onPressed: canManage ? _manage : null,
                                icon: const Icon(Icons.tune_rounded, size: 19),
                                label: Text(l10n.phase4ManageOptions),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                DynamicWheel(
                                  options: [
                                    for (final option in options) option.text,
                                  ],
                                  rotation: _rotation,
                                  rotationAnimation: _rotationAnimation,
                                  landingRotation: _landingRotation,
                                  size: diameter,
                                ),
                                if (loading)
                                  Positioned(
                                    bottom: diameter * .24,
                                    child: CircularProgressIndicator(
                                      key: const ValueKey('wheel-loading'),
                                      semanticsLabel: l10n.phase4WheelLoading,
                                      constraints:
                                          const BoxConstraints.tightFor(
                                            width: 22,
                                            height: 22,
                                          ),
                                      strokeWidth: 2,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (!compact && action != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            action,
                          ],
                          if (DynamicWheel.usesNumbers(
                                options.length,
                                diameter,
                              ) ||
                              DynamicWheel.usesOnlyColors(options.length)) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              DynamicWheel.usesOnlyColors(options.length)
                                  ? l10n.phase4WheelManyOptions
                                  : l10n.phase4WheelNumbered,
                              style: context.styles.screenSubtitle,
                              textAlign: TextAlign.center,
                            ),
                          ],
                          if (_controller.error != null && !_managing) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                localizedWheelError(l10n, _controller.error),
                                textAlign: TextAlign.center,
                                style: context.styles.screenSubtitle.copyWith(
                                  color: context.colors.error,
                                ),
                              ),
                            ),
                            if (!ready)
                              Center(
                                child: TextButton(
                                  onPressed: _initialize,
                                  child: Text(l10n.retry),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
                if (!compact || action == null) return content;
                return Column(
                  children: [
                    Expanded(child: content),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      child: action,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _primaryAction(AppLocalizations l10n, int count, bool enabled) {
    final empty = count == 0;
    final requesting = _controller.isRequestingSpin;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 304),
        child: FilledButton.icon(
          key: ValueKey(empty ? 'wheel-manage-options' : 'wheel-spin-button'),
          style: ThurayaResultReveal.primaryActionStyle(context),
          onPressed: !enabled
              ? null
              : empty
              ? _manage
              : count >= 2
              ? _spin
              : null,
          icon: requesting
              ? const SizedBox.square(
                  dimension: 17,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  empty ? Icons.add_rounded : Icons.refresh_rounded,
                  size: 21,
                ),
          label: Text(
            empty
                ? l10n.addWheelOption
                : _spinning
                ? l10n.phase4WheelSpinning
                : l10n.spinWheel,
          ),
        ),
      ),
    );
  }
}
