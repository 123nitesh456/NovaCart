import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

abstract final class Responsive {
  static const double maxContentWidth = 1100;
  static const double gutter = 16;

  /// Side padding that keeps content centred on tablets and desktops.
  static double sidePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return math.max(gutter, (width - maxContentWidth) / 2);
  }

  /// Product card height, growing with the user's font-size setting.
  static double productCardHeight(BuildContext context) =>
      160 + MediaQuery.textScalerOf(context).scale(125);

  static SliverGridDelegate productGridDelegate(BuildContext context) =>
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        mainAxisExtent: productCardHeight(context),
      );
}
