import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Window width from which the plan shows the task form next to the list instead of pushing it.
const twoPaneWidth = 1200.0;

/// Widest a single column of content (focus, statistics) gets; wider windows centre it.
const contentMaxWidth = 720.0;

/// Padding for a scrollable of [width] that keeps its content centred and at most [contentMaxWidth] wide, so the
/// margins still scroll.
EdgeInsets centeredContentPadding(double width, {double padding = 16}) {
  return EdgeInsets.symmetric(horizontal: math.max(padding, (width - contentMaxWidth) / 2), vertical: padding);
}

/// How much the user's text size enlarges normal body text (1 = not at all).
double textScaleOf(BuildContext context) => MediaQuery.textScalerOf(context).scale(16) / 16;
