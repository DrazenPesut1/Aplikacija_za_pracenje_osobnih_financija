import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class CaPasswordScreen3 extends StatefulWidget {
  final String? username;
  final String? email;

  const CaPasswordScreen3({
    super.key,
    required this.username,
    required this.email,
  });

  @override
  CaPasswordScreen3State createState() => CaPasswordScreen3State();
}

class CaPasswordScreen3State extends State<CaPasswordScreen3> {
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  final authController = AuthController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateAccount() async {
    if (_formKey.currentState!.validate()) {
      final router = context.router;

      try {
        router.push(const LoadingRoute());

        await authController.createAccount(
          email: widget.email!.trim(),
          password: _passwordController.text.trim(),
          username: widget.username!.trim(),
        );

        router.replaceAll([const NavBarRoute()]);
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
              content: Text(
                error.toString(),
                style: TextStyle(
                  fontFamily: AppFont.font,
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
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
          "Create account",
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
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 24.0,
                    ),
                    //*Password and textfield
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
            
                    Text(
                      "Create your password",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
            
                    const SizedBox(height: 10.0),
            
                    TextFormField(
                      controller: _passwordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 8) {
                          return 'Passwords has to be at least 8 characters long!';
                        }
                        return null;
                      },
                      keyboardType: TextInputType.text,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: "min. 8 characters",
                        hintStyle: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontFamily: AppFont.font,
                          fontSize: 12.0,
                        ),
                        filled: true,
                        fillColor: colors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(color: colors.primary ,width: 2.0),
                        ),
                      ),
                    ),
            
                    const SizedBox(height: 16.0),
            
                    //* Confirm password
                    Text(
                      "Confirm your password",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
            
                    const SizedBox(height: 10.0),
            
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: true,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match!';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: "re-enter password",
                        hintStyle: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontFamily: AppFont.font,
                          fontSize: 12.0,
                        ),
                        filled: true,
                        fillColor: colors.surfaceContainer,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          borderSide: BorderSide(color: colors.primary ,width: 2),
                        ),
                      ),
                    ),
            
                    Spacer(),
            
                    //* Button
                    MyButton(text: "Continue", onTap: _handleCreateAccount),
            
                    const SizedBox(
                      height: 24.0,
                    )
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
