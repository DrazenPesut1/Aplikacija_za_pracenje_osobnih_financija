import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  final _formKey = GlobalKey<FormState>();

  final authController = AuthController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  //* Sign in to account
  Future<void> _handleSignIn() async {
    if (_formKey.currentState!.validate()) {
      final router = context.router;

      try {
        router.push(const LoadingRoute());

        await authController.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        router.replaceAll([NavBarRoute()]);
      } catch (error) {
        router.pop();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              elevation: 1.0,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
              behavior: SnackBarBehavior.floating,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.0),
              ),
              content: SizedBox(
                height: 40.0,
                child: Center(
                  child: Text(
                    "Invalid username or password",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
          icon: Icon(Icons.arrow_back, size: 24.0, color: colors.onSurface),
          onPressed: () {
            context.router.pop();
          },
        ),
        title: Text(
          "Sign In",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 20.0,
            color: colors.onSurface,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.edgePadding,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24.0),

                    //*Email
                    Text(
                      "Email",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 10.0),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your email";
                        } else if (!value.contains('@')) {
                          return "Please enter a valid email address!";
                        } else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Iconsax.sms,
                          size: 20.0,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        filled: true,
                        fillColor: colors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide.none,
                        ),

                        // The active/clicked state
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(
                            color: colors.primary,
                            width: 2.0,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16.0),

                    //*Password
                    Text(
                      "Password",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 10.0),

                    TextFormField(
                      controller: _passwordController,
                      keyboardType: TextInputType.text,
                      obscureText: _obscurePassword ? true : false,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 8) {
                          return 'Passwords has to be at least 8 characters long!';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        prefixIcon: Icon(
                          Iconsax.lock,
                          size: 20.0,
                          color: colors.onSurfaceVariant,
                        ),
                        suffixIcon: IconButton(
                          icon: _obscurePassword
                              ? Icon(
                                  Iconsax.eye_slash,
                                  size: 20.0,
                                  color: colors.onSurfaceVariant,
                                )
                              : Icon(
                                  Iconsax.eye,
                                  size: 20.0,
                                  color: colors.onSurfaceVariant,
                                ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: colors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(
                            color: colors.primary,
                            width: 2.0,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18.0),

                    //* Create New Account
                    Align(
                      alignment: Alignment.center,
                      child: InkWell(
                        onTap: () =>
                            context.router.push(const CaUsernameRoute1()),
                        child: Text(
                          "Create new account",
                          style: TextStyle(
                            fontFamily: AppFont.font,
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),

                    Spacer(),

                    //* Button
                    MyButton(text: "Sign In", onTap: _handleSignIn),

                    const SizedBox(height: 24.0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
