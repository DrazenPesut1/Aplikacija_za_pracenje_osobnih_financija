import 'package:flutter/material.dart';
import 'app_breakpoints.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobileBody;
  final Widget desktopBody;
  final Widget? tabletBody;

  const ResponsiveLayout({
    super.key,
    required this.mobileBody,
    required this.desktopBody,
    this.tabletBody,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > AppBreakpoints.tabletMax) {
          return desktopBody;
        } else if (constraints.maxWidth > AppBreakpoints.mobileMax) {
          return tabletBody ?? desktopBody;
        } else {
          return mobileBody;
        }
      },
    );
  }
}