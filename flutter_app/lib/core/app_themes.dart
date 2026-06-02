import 'package:flutter/material.dart';

ThemeData lightMode = ThemeData(
  brightness: Brightness.light,

  scaffoldBackgroundColor: Colors.grey.shade300,
  colorScheme: ColorScheme.light(

    surfaceContainer: Colors.grey.shade200,
    surfaceContainerHigh: Colors.grey.shade100,
    
    onSurface: Colors.black,
    onSurfaceVariant: Colors.grey.shade500,

    primary: Colors.blue.shade600
  ),

  appBarTheme: AppBarTheme(
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    backgroundColor: Colors.blue.shade600,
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

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);
