import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum AppLanguage {
  english('en'),
  arabic('ar');

  const AppLanguage(this.code);
  final String code;

  static AppLanguage? fromCode(String? code) => switch (code) {
    'en' => english,
    'ar' => arabic,
    _ => null,
  };
}

class AppLocaleController extends ValueNotifier<Locale?> {
  AppLocaleController({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage(),
      super(null);

  static const storageKey = 'thuraya.preferences.language.v1';
  final FlutterSecureStorage _storage;
  Future<void> _pendingWrite = Future.value();

  Future<void> restore() async {
    try {
      final language = AppLanguage.fromCode(
        await _storage.read(key: storageKey),
      );
      if (language != null && value == null) value = Locale(language.code);
    } catch (_) {
      // A fresh or unavailable store leaves the supported device locale active.
    }
  }

  Future<void> select(AppLanguage language) {
    value = Locale(language.code);
    // Serialize writes so rapid toggles persist the most recent selection.
    final write = _pendingWrite.then(
      (_) => _storage.write(key: storageKey, value: language.code),
    );
    _pendingWrite = write.catchError((Object _) {});
    return write;
  }

  static Locale resolveDeviceLocale(
    List<Locale>? preferred,
    Iterable<Locale> supported,
  ) {
    for (final deviceLocale in preferred ?? const <Locale>[]) {
      for (final locale in supported) {
        if (locale.languageCode == deviceLocale.languageCode) return locale;
      }
    }
    return const Locale('en');
  }
}

class AppLocaleScope extends InheritedWidget {
  const AppLocaleScope({
    super.key,
    required this.controller,
    required super.child,
  });

  final AppLocaleController controller;

  static AppLocaleController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLocaleScope>()?.controller;

  @override
  bool updateShouldNotify(AppLocaleScope oldWidget) =>
      controller != oldWidget.controller;
}
