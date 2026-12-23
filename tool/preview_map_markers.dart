// flutter test tool/preview_map_markers.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_images.dart';
import 'package:thuraya/features/home/presentation/widgets/restaurant_marker_layer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('renders the cached Thuraya marker atlas for visual review', () async {
    final images = await RestaurantMarkerImages.load();
    final decoded = <String, ui.Image>{};
    for (final entry in images.entries) {
      final codec = await ui.instantiateImageCodec(entry.value);
      decoded[entry.key] = (await codec.getNextFrame()).image;
      codec.dispose();
    }
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(2);
    canvas.drawColor(const Color(0xFFF8F6F1), BlendMode.src);
    var index = 0;
    // The sprites are drawn from generated artwork, one per name.
    for (final name in RestaurantMarkerImages.artwork(AppColors.light).keys) {
      final origin = Offset(54 + index % 5 * 156.0, 24 + index ~/ 5 * 132.0);
      final selected = name.contains('selected');
      _image(
        canvas,
        decoded[name]!,
        origin,
        Size.square(64 * (selected ? RestaurantMarkerLayer.selectedScale : 1)),
      );
      _label(
        canvas,
        name.replaceFirst('thuraya-', '').replaceAll('-', '\n'),
        origin + const Offset(-8, 66),
      );
      index++;
    }
    for (var i = 0; i < 5; i++) {
      final count = ['2', '19', '100', '1000', '10001'][i];
      final origin = Offset(54 + i * 156.0, 315);
      _image(
        canvas,
        decoded[i.isEven
            ? RestaurantMarkerImages.cluster
            : RestaurantMarkerImages.clusterWithStar]!,
        origin,
        Size.square(64 * const [1.0, 1.08, 1.16, 1.24, 1.24][i]),
      );
      final scale = (33 / (count.length * RestaurantMarkerImages.digitWidth))
          .clamp(0.0, 1.0);
      final digitSize = Size(
        RestaurantMarkerImages.digitWidth * scale,
        RestaurantMarkerImages.digitHeight * scale,
      );
      final center = 32 * const [1.0, 1.08, 1.16, 1.24, 1.24][i];
      for (var j = 0; j < count.length; j++) {
        _image(
          canvas,
          decoded['${RestaurantMarkerImages.digitPrefix}${count[j]}']!,
          origin +
              Offset(
                center -
                    count.length * digitSize.width / 2 +
                    j * digitSize.width,
                center - digitSize.height / 2,
              ),
          digitSize,
        );
      }
      _label(canvas, count, origin + const Offset(20, 84));
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(1536, 870);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory('build').create(recursive: true);
    await File(
      'build/map_markers_preview.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
    picture.dispose();
    for (final image in decoded.values) {
      image.dispose();
    }
  });
}

void _image(Canvas canvas, ui.Image image, Offset offset, Size size) =>
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      offset & size,
      Paint()..filterQuality = FilterQuality.high,
    );
void _label(Canvas canvas, String text, Offset offset) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontFamily: 'IBM Plex Sans Arabic',
        fontSize: 11,
        color: Colors.black,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, offset);
  painter.dispose();
}
