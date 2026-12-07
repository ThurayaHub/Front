import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The saved light, dark or automatic choice. Automatic follows the device.
class AppThemeController extends ValueNotifier<ThemeMode> {
  AppThemeController({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage(),
      super(ThemeMode.system);

  static const storageKey = 'thuraya.preferences.theme.v1';
  final FlutterSecureStorage _storage;
  Future<void> _pendingWrite = Future.value();

  Future<void> restore() async {
    try {
      final mode = ThemeMode.values
          .asNameMap()[await _storage.read(key: storageKey)];
      if (mode != null && value == ThemeMode.system) value = mode;
    } catch (_) {
      // A fresh or unavailable store keeps following the device.
    }
  }

  Future<void> select(ThemeMode mode) {
    value = mode;
    // Serialize writes so rapid changes persist the most recent selection.
    final write = _pendingWrite.then(
      (_) => _storage.write(key: storageKey, value: mode.name),
    );
    _pendingWrite = write.catchError((Object _) {});
    return write;
  }
}

class AppThemeScope extends InheritedNotifier<AppThemeController> {
  const AppThemeScope({
    super.key,
    required AppThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppThemeController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppThemeScope>()?.notifier;
}
