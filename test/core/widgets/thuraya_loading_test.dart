import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/constants/app_assets.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/widgets/thuraya_loading_indicator.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';
import 'package:thuraya/features/startup/presentation/thuraya_startup_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('light and dark artwork have identical silhouettes', () async {
    Future<(int, int, ByteData)> decode(String path) async {
      final data = await rootBundle.load(path);
      final codec = await ui.instantiateImageCodec(Uint8List.sublistView(data));
      addTearDown(codec.dispose);
      final image = (await codec.getNextFrame()).image;
      addTearDown(image.dispose);
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      return (image.width, image.height, rgba!);
    }

    for (final (lightPath, darkPath) in [
      (AppAssets.thurayaLogo, AppAssets.thurayaLogoDark),
      (
        '${AppAssets.branding}/thuraya_splash_logo.png',
        '${AppAssets.branding}/thuraya_splash_logo_dark.png',
      ),
    ]) {
      final (width, height, light) = await decode(lightPath);
      final (darkWidth, darkHeight, dark) = await decode(darkPath);
      expect((darkWidth, darkHeight), (width, height), reason: darkPath);
      // The palette may change, but every pixel must retain its opacity.
      for (var i = 3; i < light.lengthInBytes; i += 4) {
        if (light.getUint8(i) != dark.getUint8(i)) {
          fail('$darkPath has a different silhouette at pixel ${i ~/ 4}');
        }
      }
    }
  });

  testWidgets('ThurayaLogo uses the shared official branding asset', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ThurayaLogo(width: 120))),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as AssetImage).assetName, AppAssets.thurayaLogo);
    expect(image.fit, BoxFit.contain);
    expect(image.width, 120);
  });

  testWidgets('logo follows theme changes without moving or recoloring', (
    tester,
  ) async {
    Future<void> showLogo(Brightness brightness) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: brightness),
          themeAnimationDuration: Duration.zero,
          home: const Center(child: ThurayaLogo(width: 38, height: 44)),
        ),
      );
      await tester.pumpAndSettle();
    }

    final image = find.byType(Image);
    await showLogo(Brightness.light);
    final bounds = tester.getRect(image);
    await showLogo(Brightness.dark);
    final dark = tester.widget<Image>(image);
    expect(dark.image, const AssetImage(AppAssets.thurayaLogoDark));
    expect(dark.semanticLabel, 'Thuraya');
    expect(dark.fit, BoxFit.contain);
    expect(dark.color, isNull);
    expect(find.byType(ColorFiltered), findsNothing);
    expect(tester.getRect(image), bounds);

    await showLogo(Brightness.light);
    expect(
      tester.widget<Image>(image).image,
      const AssetImage(AppAssets.thurayaLogo),
    );
    expect(tester.getRect(image), bounds);
  });

  testWidgets('loading indicator uses subtle fade and scale transitions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ThurayaLoadingIndicator())),
    );

    final indicator = find.byType(ThurayaLoadingIndicator);
    final fadeTransition = find.descendant(
      of: indicator,
      matching: find.byType(FadeTransition),
    );
    final scaleTransition = find.descendant(
      of: indicator,
      matching: find.byType(ScaleTransition),
    );

    expect(fadeTransition, findsOneWidget);
    expect(scaleTransition, findsOneWidget);
    expect(find.byType(ThurayaLogo), findsOneWidget);

    final initialScale = tester
        .widget<ScaleTransition>(scaleTransition)
        .scale
        .value;
    await tester.pump(const Duration(milliseconds: 900));
    final animatedScale = tester
        .widget<ScaleTransition>(scaleTransition)
        .scale
        .value;

    expect(animatedScale, greaterThan(initialScale));
  });

  testWidgets('loading indicator respects reduced-motion preferences', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: ThurayaLoadingIndicator()),
        ),
      ),
    );

    final indicator = find.byType(ThurayaLoadingIndicator);
    expect(find.byType(ThurayaLogo), findsOneWidget);
    expect(
      find.descendant(of: indicator, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    expect(
      find.descendant(of: indicator, matching: find.byType(ScaleTransition)),
      findsNothing,
    );
  });

  testWidgets('startup screen uses the branded full-page presentation', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ThurayaStartupScreen()));

    final scaffold = tester.widget<Scaffold>(
      find.byKey(const ValueKey('thuraya-startup-screen')),
    );
    expect(scaffold.backgroundColor, AppColors.light.background);
    expect(find.byType(ThurayaLoadingIndicator), findsOneWidget);
  });
}
