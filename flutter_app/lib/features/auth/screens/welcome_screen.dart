import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/app_logo.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/core/widgets/my_button_reversed.dart';
import 'package:flutter/material.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';

@RoutePage()
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
          child: Column(
            children: [
              const SizedBox(height: 48.0),

              //* App icon art
              AppLogo(),

              const SizedBox(height: 64.0),

              //* Welcome text / App Title
              Text(
                "Walleto",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 36.0,
                  letterSpacing: -0.5,
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(height: 16.0),

              //* Description (subtitle) text
              Text(
                "Master your financial landscape with\nprecision drafting and editorial clarity",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 15.0,
                  height: 1.5,
                  color: colors.onSurfaceVariant,
                ),
              ),

              const Spacer(),

              //* Action Section
              MyButton(
                text: "Create account",
                onTap: () => context.router.push(const CaUsernameRoute1()),
              ),

              const SizedBox(height: 12.0),

              MyButtonReversed(
                text: "Sign in",
                onTap: () => context.router.push(const SignInRoute()),
              ),

              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }
}
