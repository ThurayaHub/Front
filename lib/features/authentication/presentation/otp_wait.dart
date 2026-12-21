import 'package:thuraya/l10n/generated/app_localizations.dart';

int otpSecondsLeft(DateTime? until) {
  final ms = until?.difference(DateTime.now().toUtc()).inMilliseconds ?? 0;
  return (ms / 1000).ceil().clamp(0, 86400);
}

String _clock(int seconds) {
  String digits(int value) => value.toString().padLeft(2, '0');
  final minutes = digits(seconds ~/ 60 % 60);
  final hours = seconds >= 3600 ? '${digits(seconds ~/ 3600)}:' : '';
  // Isolate the clock from surrounding Arabic text.
  return '\u2066$hours$minutes:${digits(seconds % 60)}\u2069';
}

String otpRetryLabel(AppLocalizations l10n, int seconds) =>
    l10n.otpRetryIn(_clock(seconds));

String otpResendLabel(AppLocalizations l10n, int seconds) => seconds < 60
    ? l10n.profilePhoneResendIn(seconds)
    : l10n.otpResendAfter(_clock(seconds));
