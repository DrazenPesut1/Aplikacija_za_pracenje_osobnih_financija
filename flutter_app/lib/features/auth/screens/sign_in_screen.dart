import 'package:app/core/app_font.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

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
            SnackBar(content: Text("Invalid username or password")),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: GestureDetector(
            onTap: () => context.router.pop(),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 24.0,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        title: Text(
          "Sign In",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 20.0,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                //*Email
                Text(
                  "Email",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(height: 10.0),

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
                      Icons.alternate_email_outlined,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade300,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide(width: 1),
                    ),
                  ),
                ),

                SizedBox(height: 10.0),

                //*Password
                Text(
                  "Password",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(height: 10.0),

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
                      Icons.password_outlined,
                      size: 20,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    suffixIcon: IconButton(
                      icon: _obscurePassword ? Icon( 
                        Icons.visibility_off_outlined,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ) : Icon( 
                        Icons.visibility_outlined,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade300,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: BorderSide(width: 1),
                    ),
                  ),
                ),
                Spacer(),

                //* Button
                MyButton(text: "Sign In", onTap: _handleSignIn),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
