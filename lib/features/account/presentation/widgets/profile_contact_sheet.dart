import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/theme/thuraya_motion.dart';
import 'package:thuraya/features/account/models/profile_models.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/features/authentication/presentation/otp_wait.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

Future<T?> showProfileSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      enableDrag: false,
      barrierColor: context.colors.barrier,
      sheetAnimationStyle: ThurayaMotion.reduce(context)
          ? AnimationStyle.noAnimation
          : null,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: const BoxConstraints(maxWidth: 560),
      builder: builder,
    );

class ProfileSheetLayout extends StatelessWidget {
  const ProfileSheetLayout({
    super.key,
    required this.title,
    this.busy = false,
    this.icon,
    required this.child,
  });

  final String title;
  final bool busy;
  final IconData? icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 14, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 23, color: context.colors.primary),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: context.styles.cardTitle),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: busy ? null : () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close_rounded,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: child,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

int profileSecondsRemaining(DateTime? time) {
  final milliseconds =
      time?.difference(DateTime.now().toUtc()).inMilliseconds ?? 0;
  return (milliseconds / 1000).ceil().clamp(0, 3600);
}

class ProfileContactSheet extends StatefulWidget {
  const ProfileContactSheet({
    super.key,
    required this.changes,
    required this.pending,
    required this.initial,
    required this.onResend,
    this.retryAfterSeconds,
    this.deletingAccount = false,
    this.onCheckEmail,
    this.onVerifyPhone,
  }) : assert((onCheckEmail == null) != (onVerifyPhone == null));

  final Listenable changes;
  final PendingContactChangeDto? Function() pending;
  final PendingContactChangeDto initial;
  final Future<String?> Function() onResend;
  final int? Function()? retryAfterSeconds;
  final bool deletingAccount;
  final Future<String?> Function()? onCheckEmail;
  final Future<String?> Function(String code)? onVerifyPhone;

  @override
  State<ProfileContactSheet> createState() => _ProfileContactSheetState();
}

class _ProfileContactSheetState extends State<ProfileContactSheet> {
  final _code = TextEditingController();
  final _form = GlobalKey<FormState>();
  late final Timer _timer;
  bool _busy = false;
  String? _error;
  String? _feedback;
  DateTime? _retrySend;
  DateTime? _retryVerify;

  bool get _phone => widget.onVerifyPhone != null;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final value = widget.pending();
      if (value != null &&
          (_retrySend != null ||
              _retryVerify != null ||
              value.resendAvailableAtUtc != null ||
              value.expiresAtUtc.isAfter(DateTime.now().toUtc()))) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(
    Future<String?> Function() action, {
    required bool closeOnSuccess,
  }) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _feedback = null;
    });
    final error = await action();
    if (!mounted) return;
    final seconds = _phone && error != null
        ? widget.retryAfterSeconds?.call()
        : null;
    setState(() {
      _busy = false;
      _error = seconds == null ? error : null;
      if (seconds != null) {
        final retry = DateTime.now().toUtc().add(Duration(seconds: seconds));
        if (closeOnSuccess) {
          _retryVerify = retry;
        } else {
          _retrySend = retry;
        }
      } else if (error == null && !closeOnSuccess) {
        _retrySend = null;
      }
    });
    if (error != null) return;
    if (closeOnSuccess) {
      Navigator.pop(context, true);
    } else {
      _code.clear();
      final l10n = AppLocalizations.of(context);
      setState(
        () => _feedback = widget.deletingAccount
            ? l10n.otpSent
            : _phone
            ? l10n.phoneCodeSent
            : l10n.emailChangeRequested,
      );
    }
  }

  void _verifyPhone() {
    if (otpSecondsLeft(_retryVerify) > 0 ||
        _form.currentState?.validate() != true) {
      return;
    }
    unawaited(
      _run(
        () => widget.onVerifyPhone!(_code.text.trim()),
        closeOnSuccess: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.changes,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final pending = widget.pending() ?? widget.initial;
      final seconds = _phone
          ? otpSecondsLeft(_retrySend ?? pending.resendAvailableAtUtc)
          : profileSecondsRemaining(pending.resendAvailableAtUtc);
      final verifyWait = otpSecondsLeft(_retryVerify);
      final expired = !pending.expiresAtUtc.isAfter(DateTime.now().toUtc());
      final message =
          _error ??
          (expired
              ? (_phone
                    ? l10n.profilePhoneCodeExpired
                    : l10n.profileEmailLinkExpired)
              : null);
      return ProfileSheetLayout(
        title: widget.deletingAccount
            ? l10n.confirmDeletion
            : _phone
            ? l10n.profilePhoneSheetTitle
            : l10n.profileEmailSheetTitle,
        icon: _phone ? Icons.sms_outlined : Icons.mark_email_unread_outlined,
        busy: _busy,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.deletingAccount
                  ? l10n.deletionCodeHint
                  : _phone
                  ? l10n.profilePhoneSheetHint
                  : l10n.profileEmailSheetHint,
              style: context.styles.screenSubtitle,
            ),
            const SizedBox(height: AppSpacing.xs),
            ProfileContactText(
              value: pending.value,
              style: context.styles.homeCardTitle,
            ),
            if (_phone) ...[
              const SizedBox(height: AppSpacing.md),
              Form(
                key: _form,
                child: TextFormField(
                  key: const ValueKey('profile-phone-code'),
                  controller: _code,
                  enabled: !_busy && !expired,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: widget.deletingAccount
                      ? null
                      : (_) => _verifyPhone(),
                  validator: (value) =>
                      RegExp(r'^\d{4,8}$').hasMatch(value?.trim() ?? '')
                      ? null
                      : l10n.invalidOtp,
                  decoration: InputDecoration(labelText: l10n.otpLabel),
                ),
              ),
            ],
            if (message != null || _feedback != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                liveRegion: true,
                child: Text(
                  message ?? _feedback!,
                  style: context.styles.homeCategory.copyWith(
                    color: message == null
                        ? context.colors.textSecondary
                        : context.colors.error,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: ValueKey(
                widget.deletingAccount
                    ? 'confirm-delete-account'
                    : _phone
                    ? 'profile-verify-phone'
                    : 'profile-check-email',
              ),
              style: widget.deletingAccount
                  ? profilePrimaryButton(context).copyWith(
                      backgroundColor: WidgetStatePropertyAll(
                        context.colors.error,
                      ),
                      foregroundColor: WidgetStatePropertyAll(
                        context.colors.onError,
                      ),
                    )
                  : profilePrimaryButton(context),
              onPressed: _busy || (_phone && expired) || verifyWait > 0
                  ? null
                  : _phone
                  ? _verifyPhone
                  : () => _run(widget.onCheckEmail!, closeOnSuccess: true),
              child: _busy
                  ? const SizedBox.square(
                      dimension: 19,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      verifyWait > 0
                          ? otpRetryLabel(l10n, verifyWait)
                          : widget.deletingAccount
                          ? l10n.deletePermanently
                          : _phone
                          ? l10n.verifyCode
                          : l10n.profileCheckEmail,
                    ),
            ),
            const SizedBox(height: 4),
            TextButton(
              key: const ValueKey('profile-resend-verification'),
              onPressed: _busy || seconds > 0
                  ? null
                  : () => _run(widget.onResend, closeOnSuccess: false),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 48),
                visualDensity: VisualDensity.standard,
              ),
              child: Text(
                seconds > 0
                    ? (_phone
                          ? otpResendLabel(l10n, seconds)
                          : l10n.resendVerificationEmailIn(seconds))
                    : (_phone ? l10n.resendCode : l10n.resendVerificationEmail),
              ),
            ),
          ],
        ),
      );
    },
  );
}
