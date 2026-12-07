import 'package:flutter/material.dart';
import 'package:thuraya/core/constants/app_assets.dart';

class ThurayaLogo extends StatelessWidget {
  const ThurayaLogo({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.semanticLabel = 'Thuraya',
  });

  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;

  // Turns the navy mark lavender on the dark theme and keeps its gold.
  static const _onDark = ColorFilter.matrix([
    .1, 0, -.4815, 0, 242.8, //
    0, .08, 0, 0, 187, //
    0, 0, 2.05, 0, 8.7, //
    0, 0, 0, 1, 0, //
  ]);

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      AppAssets.thurayaLogo,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    return Theme.of(context).brightness == Brightness.dark
        ? ColorFiltered(colorFilter: _onDark, child: logo)
        : logo;
  }
}
