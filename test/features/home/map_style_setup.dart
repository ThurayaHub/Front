import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/features/home/presentation/widgets/thuraya_map.dart';
import 'package:thuraya/features/home/services/thuraya_map_style_loader.dart';

/// Prepares the Arabic light map style before a file's tests run.
///
/// On Android (the test default) the style is prepared from the asset, which
/// reads outside a widget test's fake clock. `setUpAll` runs on the real
/// clock and fills the loader's cache, so the map then mounts synchronously.
void prepareArabicMapStyle() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await ThurayaMapStyleLoader.loadForCurrentPlatform(
      styleAsset: ThurayaMap.customStyleAsset,
    );
  });
}
