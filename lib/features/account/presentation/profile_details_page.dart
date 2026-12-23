import 'dart:async';

import 'package:flutter/material.dart';
import 'package:thuraya/features/restaurant_reviews/presentation/moderation_page.dart';
import 'package:flutter/services.dart';
import 'package:thuraya/core/auth/auth_scope.dart';
import 'package:thuraya/core/constants/app_spacing.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/features/account/models/profile_models.dart';
import 'package:thuraya/features/account/presentation/profile_controllers.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_contact_sheet.dart';
import 'package:thuraya/features/account/presentation/widgets/profile_page_support.dart';
import 'package:thuraya/features/authentication/presentation/otp_wait.dart';
import 'package:thuraya/l10n/generated/app_localizations.dart';

class ProfileDetailsPage extends StatefulWidget {
  const ProfileDetailsPage({super.key, this.controller});

  final ProfileDetailsController? controller;

  @override
  State<ProfileDetailsPage> createState() => _ProfileDetailsPageState();
}

class _ProfileDetailsPageState extends State<ProfileDetailsPage>
    with WidgetsBindingObserver {
  late final ProfileDetailsController _controller;
  late final Timer _timer;
  bool _hadActiveDeadline = false;
  bool _requestingDeletion = false;

  bool get _busy =>
      _requestingDeletion ||
      _controller.mutationStatus == ProfileMutationStatus.saving ||
      _controller.verificationRequestStatus ==
          EmailVerificationRequestStatus.sending ||
      _controller.status == ProfileLoadStatus.loading;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = widget.controller ?? ProfileDetailsController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final profile = _controller.profile;
      final active = [
        profile?.emailVerificationResendAvailableAtUtc,
        profile?.pendingEmailChange?.expiresAtUtc,
        profile?.pendingPhoneChange?.expiresAtUtc,
      ].any((deadline) => deadline?.isAfter(DateTime.now().toUtc()) ?? false);
      if (active || _hadActiveDeadline) setState(() {});
      _hadActiveDeadline = active;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer.cancel();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        mounted &&
        !_busy &&
        _controller.profile != null) {
      unawaited(_load(refresh: true));
    }
  }

  Future<void> _load({bool refresh = false}) async {
    final authenticated = await runProtectedProfileAction(
      context,
      () => _controller.load(refresh: refresh),
    );
    if (!mounted) return;
    if (!authenticated) {
      leavePrivateArea(context);
      return;
    }
    final profile = _controller.profile;
    if (_controller.status == ProfileLoadStatus.ready && profile != null) {
      await _cacheProfile(profile);
    }
  }

  Future<void> _cacheProfile(UserProfileDto profile) =>
      AuthScope.read(context).updateCachedUser(
        name: profile.name,
        email: profile.email,
        phoneNumber: profile.phoneNumber,
      );

  Future<bool> _runMutation(Future<bool> Function() action) async {
    var saved = false;
    final authenticated = await runProtectedProfileAction(context, () async {
      saved = await action();
    });
    if (mounted && !authenticated) leavePrivateArea(context);
    return authenticated && saved;
  }

  void _message(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _manageAccount() async {
    final l10n = AppLocalizations.of(context);
    final proceed = await showProfileSheet<bool>(
      context,
      (sheet) => ProfileSheetLayout(
        title: l10n.manageAccount,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.block_outlined),
              title: Text(l10n.modBlocked),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(sheet, false),
            ),
            const Divider(),
            Text(l10n.deleteAccount, style: context.styles.homeCardTitle),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.deletionWarning, style: context.styles.screenSubtitle),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('request-deletion-code'),
              style: profilePrimaryButton(context),
              onPressed: () => Navigator.pop(sheet, true),
              child: Text(l10n.sendDeletionCode),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheet),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
    if (!mounted || proceed == null) return;
    if (!proceed) {
      await Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const ModerationPage()));
      return;
    }

    late DeletionChallenge current;
    int? retryAfter;
    Future<String?> run({String? code}) async {
      retryAfter = null;
      try {
        if (code == null) {
          current = await _controller.requestDeletion();
        } else {
          await _controller.deleteAccount(current.challenge, code);
        }
        return null;
      } on AuthenticationRequiredException {
        if (mounted) leavePrivateArea(context);
        return l10n.deletionFailed;
      } on ApiException catch (error) {
        retryAfter = error.retryAfterSeconds;
        return switch (error.statusCode) {
          400 => l10n.profilePhoneCodeInvalid,
          409 => l10n.deletionSupport,
          429 => l10n.otpTooManyRequests,
          _ => code == null ? l10n.otpUnavailable : l10n.deletionFailed,
        };
      } catch (_) {
        return code == null ? l10n.otpUnavailable : l10n.deletionFailed;
      }
    }

    setState(() => _requestingDeletion = true);
    final error = await run();
    if (!mounted) return;
    setState(() => _requestingDeletion = false);
    if (error != null) {
      _message(error);
      return;
    }
    final deleted = await showProfileSheet<bool>(
      context,
      (_) => ProfileContactSheet(
        deletingAccount: true,
        changes: _controller,
        initial: current.verification,
        pending: () => current.verification,
        retryAfterSeconds: () => retryAfter,
        onResend: () => run(),
        onVerifyPhone: (code) => run(code: code),
      ),
    );
    if (!mounted || deleted != true) return;
    try {
      await AuthScope.read(context).clearSession();
    } catch (_) {
      // The server has deleted the account and the in-memory session is clear.
      // Leave the private screen even if secure storage is unavailable.
    }
    if (!mounted) return;
    _message(l10n.accountDeleted);
    leavePrivateArea(context);
  }

  Future<void> _editName() async {
    final l10n = AppLocalizations.of(context);
    final initial = _controller.profile!.name;
    final name = await _editText(
      title: l10n.editNameTitle,
      label: l10n.nameLabel,
      submit: l10n.saveChanges,
      initial: initial,
      validator: (value) => value.isEmpty ? l10n.nameRequired : null,
    );
    if (!mounted || name == null || name == initial) return;
    final saved = await _runMutation(() => _controller.updateName(name));
    if (!mounted) return;
    if (saved) await _cacheProfile(_controller.profile!);
    _message(saved ? l10n.profileUpdateSuccess : l10n.profileUpdateFailed);
  }

  Future<void> _changeContact({required bool phone}) async {
    final l10n = AppLocalizations.of(context);
    final profile = _controller.profile!;
    final current = phone ? profile.phoneNumber : profile.email;
    final pending = phone
        ? profile.pendingPhoneChange
        : profile.pendingEmailChange;
    final value = await _editText(
      title: phone ? l10n.editPhoneTitle : l10n.editEmailTitle,
      label: phone ? l10n.phoneLabel : l10n.emailLabel,
      submit: phone ? l10n.profileSendPhoneCode : l10n.profileSendEmailLink,
      initial: pending?.value ?? current ?? '',
      keyboardType: phone ? TextInputType.phone : TextInputType.emailAddress,
      inputFormatters: phone
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))]
          : null,
      autofill: phone ? AutofillHints.telephoneNumber : AutofillHints.email,
      validator: (value) => phone
          ? (RegExp(r'^(05\d{8}|\+9665\d{8})$').hasMatch(value)
                ? null
                : l10n.invalidSaudiPhone)
          : (RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
                ? null
                : l10n.invalidEmail),
    );
    if (!mounted || value == null) return;
    final normalized = phone ? _canonicalPhone(value) : value.toLowerCase();
    if (pending?.value.toLowerCase() == normalized) {
      await _openContact(phone: phone);
      return;
    }
    if (!phone && current?.trim().toLowerCase() == normalized) {
      if (!profile.isEmailVerified) await _verifyExistingEmail();
      return;
    }
    if (phone &&
        current != null &&
        _canonicalPhone(current) == normalized &&
        profile.isPhoneVerified) {
      return;
    }
    final saved = await _runMutation(
      () => phone
          ? _controller.requestPhoneChange(value)
          : _controller.requestEmailChange(value),
    );
    if (!mounted) return;
    if (saved) {
      await _openContact(phone: phone);
    } else {
      _message(_contactError(AppLocalizations.of(context), phone: phone));
    }
  }

  String _canonicalPhone(String value) =>
      value.startsWith('05') ? '+966${value.substring(1)}' : value;

  Future<void> _verifyExistingEmail() async {
    if (_busy) return;
    final remaining = profileSecondsRemaining(
      _controller.profile?.emailVerificationResendAvailableAtUtc,
    );
    if (remaining > 0) {
      _message(
        AppLocalizations.of(context).resendVerificationEmailIn(remaining),
      );
      return;
    }
    final authenticated = await runProtectedProfileAction(
      context,
      _controller.requestEmailVerification,
    );
    if (!mounted) return;
    if (!authenticated) {
      leavePrivateArea(context);
      return;
    }
    final l10n = AppLocalizations.of(context);
    _message(switch (_controller.verificationRequestStatus) {
      EmailVerificationRequestStatus.sent => l10n.verificationEmailSent,
      _ =>
        _controller.verificationRequestFailure ==
                EmailVerificationRequestFailure.rateLimited
            ? l10n.verificationEmailRateLimited
            : l10n.verificationEmailRequestFailed,
    });
  }

  Future<void> _openContact({required bool phone}) async {
    PendingContactChangeDto? pending() => phone
        ? _controller.profile?.pendingPhoneChange
        : _controller.profile?.pendingEmailChange;
    final initial = pending();
    if (initial == null) return;

    final verified = await showProfileSheet<bool>(
      context,
      (_) => ProfileContactSheet(
        key: ValueKey(phone ? 'profile-phone-sheet' : 'profile-email-sheet'),
        changes: _controller,
        pending: pending,
        initial: initial,
        retryAfterSeconds: () => _controller.mutationError?.retryAfterSeconds,
        onResend: () async {
          final target = pending()?.value ?? initial.value;
          final saved = await _runMutation(
            () => phone
                ? _controller.requestPhoneChange(target)
                : _controller.requestEmailChange(target),
          );
          return saved || !mounted
              ? null
              : _contactError(AppLocalizations.of(context), phone: phone);
        },
        onCheckEmail: phone
            ? null
            : () async {
                await _load(refresh: true);
                if (!mounted) return null;
                final profile = _controller.profile;
                final l10n = AppLocalizations.of(context);
                if (_controller.status == ProfileLoadStatus.error) {
                  return l10n.profileLoadError;
                }
                return profile?.isEmailVerified == true &&
                        profile?.email?.toLowerCase() ==
                            initial.value.toLowerCase() &&
                        profile?.pendingEmailChange == null
                    ? null
                    : l10n.profileEmailNotConfirmed;
              },
        onVerifyPhone: !phone
            ? null
            : (code) async {
                final saved = await _runMutation(
                  () => _controller.verifyPhoneChange(code),
                );
                if (!mounted) return null;
                final profile = _controller.profile;
                final l10n = AppLocalizations.of(context);
                if (saved &&
                    profile != null &&
                    profile.isPhoneVerified &&
                    profile.pendingPhoneChange == null) {
                  await _cacheProfile(profile);
                  return null;
                }
                return _contactError(l10n, phone: true, verifyingPhone: true);
              },
      ),
    );
    if (verified == true && mounted) {
      final l10n = AppLocalizations.of(context);
      _message(phone ? l10n.phoneVerified : l10n.accountEmailVerified);
    }
  }

  String _contactError(
    AppLocalizations l10n, {
    required bool phone,
    bool verifyingPhone = false,
  }) {
    final error = _controller.mutationError;
    final errors = error?.errors ?? const <String>[];
    if (error?.statusCode == 429) {
      final seconds = error?.retryAfterSeconds;
      if (phone && seconds != null) return otpRetryLabel(l10n, seconds);
      return phone
          ? l10n.otpTooManyRequests
          : l10n.verificationEmailRateLimited;
    }
    if (error?.statusCode == 409 ||
        errors.any((value) => value.toLowerCase().contains('already'))) {
      return l10n.profileContactInUse;
    }
    if (verifyingPhone) {
      if (errors.any((value) => value.toLowerCase().contains('expired')) ||
          _controller.profile?.pendingPhoneChange?.expiresAtUtc.isBefore(
                DateTime.now().toUtc(),
              ) ==
              true) {
        return l10n.profilePhoneCodeExpired;
      }
      if (error?.statusCode == 400) return l10n.profilePhoneCodeInvalid;
      return l10n.otpUnavailable;
    }
    return l10n.profileContactUnavailable;
  }

  Future<void> _cancelChange(bool phone) async {
    final saved = await _runMutation(
      phone ? _controller.cancelPhoneChange : _controller.cancelEmailChange,
    );
    if (mounted) {
      final l10n = AppLocalizations.of(context);
      _message(saved ? l10n.profileUpdateSuccess : l10n.profileUpdateFailed);
    }
  }

  Future<String?> _editText({
    required String title,
    required String label,
    required String submit,
    required String initial,
    required String? Function(String) validator,
    TextInputType? keyboardType,
    Iterable<TextInputFormatter>? inputFormatters,
    String? autofill,
  }) {
    final form = GlobalKey<FormState>();
    var value = initial;
    return showProfileSheet<String>(context, (context) {
      void save() {
        if (form.currentState?.validate() == true) {
          Navigator.pop(context, value.trim());
        }
      }

      return ProfileSheetLayout(
        title: title,
        child: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('profile-edit-input'),
                initialValue: initial,
                autofocus: true,
                keyboardType: keyboardType,
                textDirection: keyboardType != null ? TextDirection.ltr : null,
                textInputAction: TextInputAction.done,
                autofillHints: [autofill ?? AutofillHints.name],
                inputFormatters: inputFormatters?.toList(),
                onChanged: (text) => value = text,
                validator: (text) => validator(text?.trim() ?? ''),
                onFieldSubmitted: (_) => save(),
                decoration: InputDecoration(labelText: label),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                key: const ValueKey('profile-edit-save'),
                style: profilePrimaryButton(context),
                onPressed: save,
                child: Text(submit),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const ValueKey('profile-details-page'),
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: Column(
          children: [
            ProfilePageHeader(title: l10n.profileDetailsTitle),
            Expanded(
              child: ProfileContentWidth(
                child: ListenableBuilder(
                  listenable: _controller,
                  builder: (context, _) {
                    final profile = _controller.profile;
                    if (profile == null) {
                      return _controller.status == ProfileLoadStatus.error
                          ? ProfileErrorState(onRetry: _load)
                          : const ProfileLoadingSkeleton();
                    }
                    return _details(l10n, profile);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(AppLocalizations l10n, UserProfileDto profile) {
    final seconds = profileSecondsRemaining(
      profile.emailVerificationResendAvailableAtUtc,
    );
    final hasEmail = profile.email?.trim().isNotEmpty ?? false;
    final hasPhone = profile.phoneNumber?.trim().isNotEmpty ?? false;
    return RefreshIndicator(
      onRefresh: () => _busy ? Future.value() : _load(refresh: true),
      child: ListView(
        key: const ValueKey('profile-details-content'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          if (_busy) ...[
            const SizedBox(height: AppSpacing.sm),
            LinearProgressIndicator(
              minHeight: 2,
              semanticsLabel: l10n.profileSaving,
            ),
          ],
          if (_controller.status == ProfileLoadStatus.error) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.profileLoadError,
              style: context.styles.homeCategory.copyWith(
                color: context.colors.error,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => _load(refresh: true),
                child: Text(l10n.retry),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Material(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(18),
            child: _ProfileField(
              icon: Icons.person_outline_rounded,
              label: l10n.nameLabel,
              value: profile.name,
              supporting: l10n.memberSince(profile.createdAtUtc.toLocal().year),
              editKey: const ValueKey('profile-edit-name'),
              onEdit: _busy ? null : _editName,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            header: true,
            child: Text(
              l10n.profileContactsTitle,
              style: context.styles.homeCardTitle,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Material(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(18),
            child: Column(
              children: [
                _ProfileField(
                  icon: Icons.mail_outline_rounded,
                  label: l10n.emailLabel,
                  value: hasEmail ? profile.email!.trim() : l10n.notAdded,
                  contact: hasEmail,
                  verified: hasEmail ? profile.isEmailVerified : null,
                  editKey: const ValueKey('profile-edit-email'),
                  onEdit: _busy ? null : () => _changeContact(phone: false),
                ),
                Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: context.colors.panelBorder,
                ),
                _ProfileField(
                  icon: Icons.phone_outlined,
                  label: l10n.phoneLabel,
                  value: hasPhone ? profile.phoneNumber!.trim() : l10n.notAdded,
                  contact: hasPhone,
                  verified: hasPhone ? profile.isPhoneVerified : null,
                  editKey: const ValueKey('profile-edit-phone'),
                  onEdit: _busy ? null : () => _changeContact(phone: true),
                ),
              ],
            ),
          ),
          if (hasEmail &&
              !profile.isEmailVerified &&
              profile.pendingEmailChange == null) ...[
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              key: const ValueKey('verify-email-button'),
              style: profilePrimaryButton(context),
              onPressed: _busy || seconds > 0 ? null : _verifyExistingEmail,
              icon: const Icon(Icons.mark_email_read_outlined),
              label: Text(
                seconds > 0
                    ? l10n.resendVerificationEmailIn(seconds)
                    : profile.emailVerificationResendAvailableAtUtc == null
                    ? l10n.verifyEmail
                    : l10n.resendVerificationEmail,
              ),
            ),
          ],
          if (profile.pendingEmailChange case final pending?) ...[
            const SizedBox(height: AppSpacing.md),
            _PendingContact(
              pending: pending,
              phone: false,
              onOpen: _busy ? null : () => _openContact(phone: false),
              onCancel: _busy ? null : () => _cancelChange(false),
            ),
          ],
          if (profile.pendingPhoneChange case final pending?) ...[
            const SizedBox(height: AppSpacing.md),
            _PendingContact(
              pending: pending,
              phone: true,
              onOpen: _busy ? null : () => _openContact(phone: true),
              onCancel: _busy ? null : () => _cancelChange(true),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Material(
            color: context.colors.surface,
            borderRadius: BorderRadius.circular(18),
            child: ListTile(
              key: const ValueKey('manage-account'),
              leading: Icon(
                Icons.manage_accounts_outlined,
                color: context.colors.primary,
              ),
              title: Text(
                l10n.manageAccount,
                style: context.styles.homeCardTitle,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: _busy ? null : _manageAccount,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.icon,
    required this.label,
    required this.value,
    this.supporting,
    this.contact = false,
    this.verified,
    required this.editKey,
    this.onEdit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? supporting;
  final bool contact;
  final bool? verified;
  final Key editKey;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 5, 10),
      child: Row(
        children: [
          Icon(icon, size: 21, color: context.colors.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.styles.homeCategory),
                const SizedBox(height: 2),
                if (contact)
                  ProfileContactText(
                    value: value,
                    style: context.styles.homeCardTitle,
                  )
                else
                  Text(value, style: context.styles.homeCardTitle),
                if (supporting != null)
                  Text(supporting!, style: context.styles.homeCategory),
                if (verified != null) ...[
                  const SizedBox(height: 4),
                  ProfileVerificationStatus(
                    verified: verified!,
                    label: verified!
                        ? l10n.profileVerifiedStatus
                        : l10n.profileNeedsVerification,
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            key: editKey,
            tooltip: '${l10n.editProfileField} · $label',
            onPressed: onEdit,
            icon: Icon(
              Icons.edit_outlined,
              size: 20,
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingContact extends StatelessWidget {
  const _PendingContact({
    required this.pending,
    required this.phone,
    this.onOpen,
    this.onCancel,
  });

  final PendingContactChangeDto pending;
  final bool phone;
  final VoidCallback? onOpen;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expired = !pending.expiresAtUtc.isAfter(DateTime.now().toUtc());
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.selection,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              phone ? l10n.pendingPhoneTitle : l10n.pendingEmailTitle,
              style: context.styles.homeCardTitle,
            ),
            ProfileContactText(
              value: pending.value,
              style: context.styles.screenSubtitle,
            ),
            if (expired)
              Text(
                phone
                    ? l10n.profilePhoneCodeExpired
                    : l10n.profileEmailLinkExpired,
                style: context.styles.homeCategory.copyWith(
                  color: context.colors.error,
                ),
              ),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                TextButton(
                  key: ValueKey(
                    phone ? 'profile-open-phone' : 'profile-open-email',
                  ),
                  onPressed: onOpen,
                  child: Text(
                    phone
                        ? (expired ? l10n.resendCode : l10n.verifyCode)
                        : l10n.profileEmailSheetTitle,
                  ),
                ),
                TextButton(onPressed: onCancel, child: Text(l10n.cancelChange)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
