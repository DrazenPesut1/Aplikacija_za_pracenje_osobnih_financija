import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
  brightness: Brightness.light,
  colorScheme: ColorScheme.light(
    surface: Color.fromRGBO(251, 249, 248, 1),
    primary: Color.fromRGBO(95, 94, 94, 1),
    secondary: Color.fromRGBO(231, 206, 170, 1),
  ),

  appBarTheme: const AppBarTheme(
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: Color.fromRGBO(251, 249, 248, 1),
  ),
);

ThemeData darkMode = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.grey.shade900,

  colorScheme: ColorScheme.dark(
    //Cards
    surfaceContainer: Colors.grey.shade800,
    surfaceContainerHigh: Colors.grey.shade700,

    //Text
    onSurface: Colors.white,
    onSurfaceVariant: Colors.grey.shade500,

    //Brand
    primary: Colors.blue.shade600,
    primaryContainer: Colors.blue.shade400,
  ),

  appBarTheme: AppBarTheme(
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: Colors.grey.shade900,
  ),
);

class IndicatorColors {
  static final Color positiveFlowColor = Colors.green.shade600;
  static final Color negativeFlowColor = Colors.red.shade600;
}
