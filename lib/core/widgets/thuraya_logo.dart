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

  static AssetImage imageOf(BuildContext context) =>
      Theme.brightnessOf(context) == Brightness.dark
      ? const AssetImage(AppAssets.thurayaLogoDark)
      : const AssetImage(AppAssets.thurayaLogo);

  @override
  Widget build(BuildContext context) {
    return Image(
      image: imageOf(context),
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
