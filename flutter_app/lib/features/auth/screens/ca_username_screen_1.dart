import 'package:app/core/app_font.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class CaUsernameScreen1 extends StatefulWidget {
  const CaUsernameScreen1({super.key});

  @override
  CaUsernameScreen1State createState() => CaUsernameScreen1State();
}

class CaUsernameScreen1State extends State<CaUsernameScreen1> {
  final _usernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _usernameController.dispose();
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
          style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0, color: Theme.of(context).colorScheme.onSurface),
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
                    //*Username and textfield
                    Text(
                      "Username",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold,
                        color: colors.onSurface,
                      ),
                    ),
            
                    const SizedBox(height: 10.0),
            
                    Text(
                      "Enter your username",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
            
                    const SizedBox(height: 10.0),
            
                    TextFormField(
                      controller: _usernameController,
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter your username";
                        } else if (value.length < 3) {
                          return "Username has to be at least 3 characters long!";
                        } else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        hintText: "ex. john123",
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
                          borderSide: BorderSide(color: colors.primary,width: 2.0),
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
                            CaEmailRoute2(username: _usernameController.text.trim()),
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
