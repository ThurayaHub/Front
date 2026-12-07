import 'package:flutter/material.dart';
import 'package:thuraya/core/auth/authentication_guard.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/wheel/models/wheel_models.dart';
import 'package:thuraya/features/wheel/presentation/widgets/dynamic_wheel.dart';
import 'package:thuraya/features/wheel/presentation/wheel_controller.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

String localizedWheelError(AppLocalizations l10n, WheelErrorKind? error) =>
    switch (error) {
      WheelErrorKind.badRequest => l10n.wheelBadRequestError,
      WheelErrorKind.forbidden => l10n.wheelForbiddenError,
      WheelErrorKind.notFound => l10n.wheelNotFoundError,
      WheelErrorKind.invalidResponse => l10n.wheelInvalidResponseError,
      _ => l10n.wheelNetworkError,
    };

class WheelOptionsSheet extends StatefulWidget {
  const WheelOptionsSheet({super.key, required this.controller});

  final WheelController controller;

  @override
  State<WheelOptionsSheet> createState() => _WheelOptionsSheetState();
}

class _WheelOptionsSheetState extends State<WheelOptionsSheet> {
  final _input = TextEditingController();
  String? _validation;

  WheelController get _controller => widget.controller;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_controller.isMutating) return;
    final l10n = AppLocalizations.of(context);
    final text = _input.text.trim();
    if (text.isEmpty) {
      setState(() => _validation = l10n.enterWheelOption);
      return;
    }
    if (_controller.activeOptions.any(
      (option) => option.text.toLowerCase() == text.toLowerCase(),
    )) {
      setState(() => _validation = l10n.duplicateWheelOption);
      return;
    }
    setState(() => _validation = null);
    try {
      final added = await AuthenticationGuard.requireAuthentication<bool>(
        context,
        () => _controller.addOption(text),
      );
      if (!mounted || added != true) return;
      _input.clear();
      FocusScope.of(context).unfocus();
    } catch (_) {
      // The localized message in the sheet stays visible for retry.
    }
  }

  Future<void> _remove(WheelOptionDto option) async {
    if (_controller.isMutating) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(l10n.phase4RemoveTitle),
        content: Text(option.text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            key: const ValueKey('wheel-confirm-remove'),
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.removeWheelOption),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      await AuthenticationGuard.requireAuthentication<bool>(
        context,
        () => _controller.removeOption(option.id),
      );
    } catch (_) {
      // The controller retains the option when a delete fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final numbers = MaterialLocalizations.of(context);
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final options = _controller.activeOptions;
        final busy = _controller.isMutating;
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) => ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * .9,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 32,
                        height: 4,
                        decoration: BoxDecoration(
                          color: context.colors.panelBorder,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        20,
                        8,
                        10,
                        4,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.phase4ManageOptions,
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
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          TextField(
                            key: const ValueKey('wheel-option-input'),
                            controller: _input,
                            readOnly: busy,
                            maxLength: 40,
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _add(),
                            onChanged: (_) {
                              if (_validation != null) {
                                setState(() => _validation = null);
                              }
                            },
                            decoration: InputDecoration(
                              labelText: l10n.phase4OptionName,
                              errorText: _validation,
                              counterText: '',
                              filled: true,
                              fillColor: context.colors.background,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: context.colors.inputBorder,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FilledButton.icon(
                              key: const ValueKey('wheel-add-option'),
                              onPressed: busy ? null : _add,
                              icon: _controller.isAdding
                                  ? const SizedBox.square(
                                      dimension: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.add_rounded, size: 20),
                              label: Text(l10n.addWheelOption),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 48),
                                visualDensity: VisualDensity.standard,
                                tapTargetSize: MaterialTapTargetSize.padded,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          if (_controller.error != null) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                localizedWheelError(l10n, _controller.error),
                                style: context.styles.screenSubtitle.copyWith(
                                  color: context.colors.error,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          if (options.isEmpty)
                            Text(
                              l10n.phase4WheelEmpty,
                              style: context.styles.screenSubtitle,
                            )
                          else ...[
                            Text(
                              l10n.phase4SavedOptions,
                              style: context.styles.homeCardTitle,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            for (final (index, option) in options.indexed)
                              ListTile(
                                key: ValueKey('wheel-option-${option.id}'),
                                contentPadding: EdgeInsets.zero,
                                minLeadingWidth: 34,
                                horizontalTitleGap: 10,
                                minVerticalPadding: 8,
                                leading: ExcludeSemantics(
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: DynamicWheel.optionColor(
                                        context.colors,
                                        index,
                                        options.length,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      numbers.formatDecimal(index + 1),
                                      style: TextStyle(
                                        color: context.colors.primary,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  option.text,
                                  style: context.styles.screenSubtitle.copyWith(
                                    color: context.colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing:
                                    _controller.removingOptionIds.contains(
                                      option.id,
                                    )
                                    ? const SizedBox.square(
                                        dimension: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : IconButton(
                                        tooltip: l10n.removeWheelOption,
                                        constraints:
                                            const BoxConstraints.tightFor(
                                              width: 48,
                                              height: 48,
                                            ),
                                        onPressed: busy
                                            ? null
                                            : () => _remove(option),
                                        icon: const Icon(
                                          Icons.delete_outline_rounded,
                                        ),
                                        color: context.colors.textSecondary,
                                      ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
