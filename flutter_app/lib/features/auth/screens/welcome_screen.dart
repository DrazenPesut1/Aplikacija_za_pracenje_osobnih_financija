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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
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
                    "myEWallet",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 36.0,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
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
        ),
      ),
    );
  }
}
