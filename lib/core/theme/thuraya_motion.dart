import 'package:flutter/material.dart';

abstract final class ThurayaMotion {
  static const feedback = Duration(milliseconds: 120);
  static const selection = Duration(milliseconds: 180);
  static const surface = Duration(milliseconds: 240);

  static bool reduce(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context) ||
      View.of(context).platformDispatcher.accessibilityFeatures.reduceMotion;

  static Duration duration(BuildContext context, Duration normal) =>
      reduce(context) ? Duration.zero : normal;
}
