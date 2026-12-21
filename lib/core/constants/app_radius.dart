import 'package:flutter/widgets.dart';

/// Corner radii. One family: controls are tighter than cards, cards are
/// tighter than sheets.
abstract final class AppRadius {
  /// Chips, small thumbnails, badges.
  static const double sm = 12;

  /// Buttons, inputs, search field, icon tiles.
  static const double md = 16;

  /// Cards and photos.
  static const double lg = 20;

  /// Bottom sheets and dialogs (top corners).
  static const double xl = 24;

  /// Fully rounded pills and circles.
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));

  /// Top corners only, for bottom sheets.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
