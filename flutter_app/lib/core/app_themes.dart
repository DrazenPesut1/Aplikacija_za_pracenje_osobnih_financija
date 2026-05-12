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

ThemeData darkMode = ThemeData(brightness: Brightness.dark);

class IndicatorColors {
  static final Color positiveFlowColor = Colors.green.shade600;
  static final Color negativeFlowColor = Colors.red.shade600;
}
