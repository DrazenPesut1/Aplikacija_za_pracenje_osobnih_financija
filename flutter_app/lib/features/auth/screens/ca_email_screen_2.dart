import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class CaEmailScreen2 extends StatefulWidget {
  final String? username;

  const CaEmailScreen2({super.key, required this.username});

  @override
  CaEmailScreen2State createState() => CaEmailScreen2State();
}

class CaEmailScreen2State extends State<CaEmailScreen2> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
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
          style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0, color: colors.onSurface),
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
                    //*Email and textfield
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
            
                    Text(
                      "Enter your email",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: colors.onSurfaceVariant,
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
                        hintText: "ex. john123@gmail.com",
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
                          borderSide: BorderSide(color: colors.primary,width: 2),
                        ),
                      ),
                    ),
                    Spacer(),
            
                    //* Button
                    MyButton(
                      text: "Continue",
                      onTap: () async {
                        if (_formKey.currentState!.validate()) {
                          context.router.push(
                            CaPasswordRoute3(
                              username: widget.username,
                              email: _emailController.text.trim(),
                            ),
                          );
                        }
                      },
                    ),
            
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
