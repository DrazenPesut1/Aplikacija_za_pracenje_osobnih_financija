import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        const SizedBox(height: 200.0, width: 200.0),
        Positioned(
          top: 0,
          right: 0,
          child: Container(
            height: 50.0,
            width: 50.0,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: colors.onSurfaceVariant, width: 2.0),
                top: BorderSide(color: colors.onSurfaceVariant, width: 2.0),
              ),
            ),
          ),
        ),

        Positioned(
          bottom: 0,
          left: 0,
          child: Container(
            height: 50.0,
            width: 50.0,
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: colors.onSurfaceVariant, width: 2.0),
                bottom: BorderSide(color: colors.onSurfaceVariant, width: 2.0),
              ),
            ),
          ),
        ),

        Positioned.fill(
          child: Align(
            alignment: Alignment.center,
            child: Container(
              height: 130.0,
              width: 130.0,
              decoration: BoxDecoration(
                border: Border.all(width: 1.0, color: colors.onSurfaceVariant),
                borderRadius: BorderRadius.circular(75.0),
              ),
            ),
          ),
        ),

        Positioned.fill(
          child: Align(
            alignment: Alignment.center,
            child: Container(
              height: 85.0,
              width: 85.0,
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: BorderRadius.circular(45.0),
              ),
              child: Center(
                child: Icon(
                  Iconsax.wallet,
                  size: 38.0,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
