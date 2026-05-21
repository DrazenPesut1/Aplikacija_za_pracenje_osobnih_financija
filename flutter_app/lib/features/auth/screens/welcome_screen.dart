import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:flutter/material.dart';
import 'package:app/core/app_themes.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:styled_divider/styled_divider.dart';

@RoutePage()
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsetsGeometry.fromLTRB(25.0, 25.0, 25.0, 25),
            child: Column(
              children: [
                //* App icon art
                Stack(
                  children: [
                    SizedBox(height: 200.0, width: 200.0),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        height: 50.0,
                        width: 50.0,
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3.0,
                            ),
                            top: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3.0,
                            ),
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
                            left: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3.0,
                            ),
                            bottom: BorderSide(
                              color: Theme.of(context).colorScheme.primary,
                              width: 3.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: AlignmentGeometry.center,
                        child: Container(
                          height: 140.0,
                          width: 140.0,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 0.3,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            borderRadius: BorderRadius.circular(70.0),
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.center,
                        child: Container(
                          height: 80.0,
                          width: 80.0,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(40.0),
                          ),
                          child: Center(
                            child: Icon(
                              Iconsax.wallet,
                              size: 40.0,
                              color: Theme.of(context).colorScheme.surface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 25.0),

                //* Welcome text
                Text(
                  "Welcome to",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 24.0,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text(
                  "APP_NAME",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 28.0,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.secondary,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        offset: Offset(2, 2), // x, y position of shadow
                        blurRadius: 1.0, // how blurry the shadow is
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 25.0),

                //* Description (subtitle) text
                Text(
                  "Master your financial landscape with\nprecision drafting and editorial clarity",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 14.0,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(height: 25.0),

                //* Create account & sign in button
                MyButton(
                  text: "Create account",
                  onTap: () => context.router.push(const CaUsernameRoute1()),
                ),

                SizedBox(height: 10.0),

                MyButton(
                  text: "Sign in",
                  onTap: () => context.router.push(const SignInRoute()),
                ),

                SizedBox(height: 25.0),

                //* Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        thickness: 2.0,
                        color: Theme.of(context).colorScheme.primary,
                        indent: 10.0,
                        endIndent: 10.0,
                      ),
                    ),
                    Text(
                      " or continue with ",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        thickness: 2.0,
                        color: Theme.of(context).colorScheme.primary,
                        indent: 10.0,
                        endIndent: 10.0,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 25.0),

                //* Alernate authentication
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 55.0,
                      width: 55.0,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Center(
                        child: FaIcon(FontAwesomeIcons.google, size: 25.0),
                      ),
                    ),
                    SizedBox(width: 20.0),
                    Container(
                      height: 55.0,
                      width: 55.0,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Center(child: FaIcon(FontAwesomeIcons.facebook, size: 25.0)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
