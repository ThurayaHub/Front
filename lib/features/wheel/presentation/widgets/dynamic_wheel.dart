import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:thuraya/core/theme/app_colors.dart';
import 'package:thuraya/core/theme/app_text_styles.dart';
import 'package:thuraya/core/widgets/thuraya_logo.dart';

class DynamicWheel extends StatelessWidget {
  const DynamicWheel({
    super.key,
    required this.options,
    required this.rotation,
    this.rotationAnimation,
    this.landingRotation,
    this.size = 320,
  });

  final List<String> options;
  final double rotation;
  final Animation<double>? rotationAnimation;
  final double? landingRotation;
  final double size;

  static const fullTurn = 2 * math.pi;
  static const _wordLimit = 10;
  static const _numberLimit = 36;
  static bool usesNumbers(int count, double diameter) =>
      count > (diameter < 280 ? 8 : _wordLimit) && count <= _numberLimit;
  static bool usesOnlyColors(int count) => count > _numberLimit;

  static Color optionColor(AppColors colors, int index, int count) {
    final segments = colors.wheelSegments;
    final slot = index % segments.length;
    return segments[count > 1 && index == count - 1 && slot == 0 ? 1 : slot];
  }

  @override
  Widget build(BuildContext context) {
    final numbers = MaterialLocalizations.of(context);
    final direction = Directionality.of(context);
    final indexed = usesNumbers(options.length, size);
    final unlabeled = usesOnlyColors(options.length);
    final labels = [
      for (var index = 0; index < options.length; index++)
        if (indexed) numbers.formatDecimal(index + 1) else options[index],
    ];
    Widget diskFor(double readingRotation) => RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _WheelPainter(
            colors: context.colors,
            labels: labels,
            showLabels: !unlabeled,
            numbered: indexed,
            direction: direction,
            readingRotation: readingRotation,
          ),
        ),
      ),
    );
    final disk = diskFor(rotation);
    final landingDisk = landingRotation == null || unlabeled
        ? disk
        : diskFor(landingRotation!);
    final animation = rotationAnimation;
    return Semantics(
      image: true,
      label: options.join(direction == TextDirection.rtl ? '، ' : ', '),
      child: SizedBox(
        key: ValueKey('wheel-option-count-${options.length}'),
        width: size,
        height: size + 10,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.surface,
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x161C1B1B),
                      blurRadius: 26,
                      offset: Offset(0, 12),
                    ),
                    BoxShadow(
                      color: Color(0x08000666),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: animation == null
                    ? Transform.rotate(angle: rotation, child: disk)
                    : AnimatedBuilder(
                        animation: animation,
                        child: disk,
                        builder: (_, child) => Transform.rotate(
                          angle: animation.value,
                          // Orient the labels for the landing while the wheel
                          // is already moving quickly.
                          child: animation.value - rotation >= fullTurn
                              ? landingDisk
                              : child,
                        ),
                      ),
              ),
            ),
            Positioned(
              top: 10,
              width: size,
              height: size,
              child: Center(
                child: Container(
                  width: size * .205,
                  height: size * .205,
                  padding: EdgeInsets.all(size * .038),
                  decoration: BoxDecoration(
                    color: context.colors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: context.colors.panelBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000666),
                        blurRadius: 12,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const ThurayaLogo(semanticLabel: null),
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: CustomPaint(
                size: const Size(24, 32),
                painter: _PointerPainter(context.colors),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.colors);

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(5, 3)
      ..quadraticBezierTo(12, 0, 19, 3)
      ..quadraticBezierTo(23, 5, 21, 10)
      ..lineTo(14, 26)
      ..quadraticBezierTo(12, 30, 10, 26)
      ..lineTo(3, 10)
      ..quadraticBezierTo(1, 5, 5, 3)
      ..close();
    canvas.drawShadow(path, const Color(0x40000666), 3, false);
    canvas.drawPath(path, Paint()..color = colors.primary);
    canvas.drawPath(
      path,
      Paint()
        ..color = colors.surface
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) =>
      colors != oldDelegate.colors;
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({
    required this.colors,
    required this.labels,
    required this.numbered,
    required this.showLabels,
    required this.direction,
    required this.readingRotation,
  });

  final AppColors colors;
  final List<String> labels;
  final bool numbered;
  final bool showLabels;
  final TextDirection direction;
  final double readingRotation;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rim = size.width / 2;
    final radius = rim - 9;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint();
    canvas.drawCircle(center, rim - .5, paint..color = colors.surface);
    canvas.drawCircle(center, radius, paint..color = colors.panel);

    final sweep = labels.isEmpty ? 0.0 : DynamicWheel.fullTurn / labels.length;
    if (labels.length == 1) {
      canvas.drawCircle(
        center,
        radius,
        paint..color = DynamicWheel.optionColor(colors, 0, 1),
      );
    }
    for (var index = 0; labels.length > 1 && index < labels.length; index++) {
      final start = -math.pi / 2 + index * sweep;
      final wedge = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(bounds, start, sweep, false)
        ..close();
      canvas.drawPath(
        wedge,
        paint..color = DynamicWheel.optionColor(colors, index, labels.length),
      );
      final edge = center + Offset(math.cos(start), math.sin(start)) * radius;
      canvas.drawLine(
        center,
        edge,
        paint
          ..color = colors.surface
          ..strokeWidth = 1.5,
      );
    }
    if (showLabels) {
      for (var index = 0; index < labels.length; index++) {
        _paintLabel(
          canvas,
          center,
          radius,
          -math.pi / 2 + (index + .5) * sweep,
          labels[index],
        );
      }
    }
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, rim - .75, paint..color = colors.panelBorder);
    canvas.drawCircle(center, radius + .5, paint..color = colors.panelBorder);
  }

  void _paintLabel(
    Canvas canvas,
    Offset center,
    double radius,
    double angle,
    String label,
  ) {
    final fontSize = numbered
        ? (labels.length > 24 ? 11.0 : 13.0)
        : (radius < 130 ? 13.0 : 15.0);
    final painter =
        TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              color: colors.primary,
              fontFamily: AppTextStyles.fontFamily,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              height: 1.07,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: direction,
          maxLines: numbered ? 1 : 2,
          ellipsis: '…',
        )..layout(
          maxWidth:
              radius *
              (numbered
                  ? .27
                  : labels.length > 6
                  ? .43
                  : .57),
        );
    canvas.save();
    final distance = radius * (numbered ? .83 : .65);
    canvas.translate(
      center.dx + math.cos(angle) * distance,
      center.dy + math.sin(angle) * distance,
    );
    if (numbered) {
      canvas.rotate(-readingRotation);
    } else if (labels.length > 1) {
      final tangent = angle + math.pi / 2;
      final flipped = math.cos(tangent + readingRotation) < 0;
      canvas.rotate(tangent + (flipped ? math.pi : 0));
    }
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
    painter.dispose();
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) =>
      colors != oldDelegate.colors ||
      numbered != oldDelegate.numbered ||
      showLabels != oldDelegate.showLabels ||
      direction != oldDelegate.direction ||
      readingRotation != oldDelegate.readingRotation ||
      !listEquals(labels, oldDelegate.labels);
}
