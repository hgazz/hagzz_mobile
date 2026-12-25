import 'package:bookit/core/design/app_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Colours of the app. Lemon marks the one action to take on a screen and the
/// selected choice; court colours come from [SportVisual].
abstract final class Palette {
  static const lemon = Color(0xFFAAF448);
  static const lemonSoft = Color(0xFFE9FBD0);
  static const ink = Color(0xFF1A1A1A);
  static const inkSoft = Color(0xFF5C625E);
  static const chalk = Color(0xFFF2F2F2);
  static const paper = Colors.white;
  static const line = Color(0xFFE0E3E0);
  static const danger = Color(0xFFB3261E);
  static const dangerSoft = Color(0xFFFBEAE8);

  /// Readable green for text on a light background (lemon is too light).
  static const leaf = Color(0xFF3D6B00);
}

abstract final class Gap {
  static const page = 16.0;
  static const section = 28.0;
}

abstract final class Corner {
  static const card = 20.0;
  static const control = 14.0;
  static const chip = 10.0;
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: Palette.lemon,
    onPrimary: Palette.ink,
    primaryContainer: Palette.lemonSoft,
    onPrimaryContainer: Palette.ink,
    secondary: Palette.ink,
    onSecondary: Palette.paper,
    error: Palette.danger,
    onError: Palette.paper,
    surface: Palette.paper,
    onSurface: Palette.ink,
    onSurfaceVariant: Palette.inkSoft,
    outline: Palette.line,
    outlineVariant: Palette.line,
    surfaceTint: Colors.transparent,
  );
  final button = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.control));
  final label = appFont(fontSize: 16, fontWeight: FontWeight.w600);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: bodyFamily,
    scaffoldBackgroundColor: Palette.chalk,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.chalk,
      foregroundColor: Palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: appFont(
          fontSize: 20, fontWeight: FontWeight.w700, color: Palette.ink),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Palette.lemon,
        foregroundColor: Palette.ink,
        disabledBackgroundColor: Palette.line,
        disabledForegroundColor: Palette.inkSoft,
        minimumSize: const Size(64, 52),
        shape: button,
        textStyle: label,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Palette.ink,
        minimumSize: const Size(64, 52),
        side: const BorderSide(color: Palette.ink),
        shape: button,
        textStyle: label,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Palette.ink,
        textStyle: appFont(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Palette.paper,
      elevation: 0,
      height: 64,
      indicatorColor: Palette.lemon,
      labelTextStyle: WidgetStateProperty.resolveWith((states) => appFont(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w400,
            color: Palette.ink,
          )),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            size: 24,
            color: Palette.ink,
            fill: states.contains(WidgetState.selected) ? 1 : 0,
          )),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.paper,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      clipBehavior: Clip.antiAlias,
    ),
    dialogTheme: const DialogThemeData(backgroundColor: Palette.paper),
    dividerTheme:
        const DividerThemeData(color: Palette.line, thickness: 1, space: 1),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: Palette.ink),
    tabBarTheme: TabBarThemeData(
        labelStyle: appFont(fontSize: 14, fontWeight: FontWeight.w600)),
  );
}
