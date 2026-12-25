import 'package:flutter/material.dart';

/// Reading text. Covers Arabic and Latin in one design.
const String bodyFamily = 'IBM Plex Sans Arabic';

/// Titles and prices only.
const String displayFamily = 'Alexandria';

/// The one place where text styles are made. Large bold text uses the display
/// face, everything else the reading face.
TextStyle appFont({
  Color? color,
  double fontSize = 14,
  FontWeight fontWeight = FontWeight.w400,
  double? height,
  TextDecoration? decoration,
}) {
  final display = fontSize >= 17 && fontWeight.index >= FontWeight.w600.index;
  return TextStyle(
    fontFamily: display ? displayFamily : bodyFamily,
    color: color,
    fontSize: fontSize,
    fontWeight: fontWeight,
    height: height ?? (display ? 1.35 : 1.45),
    decoration: decoration,
    leadingDistribution: TextLeadingDistribution.even,
  );
}
