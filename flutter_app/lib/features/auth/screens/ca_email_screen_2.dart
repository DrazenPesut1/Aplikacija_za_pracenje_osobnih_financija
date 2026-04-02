import 'package:app/core/app_font.dart';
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
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: GestureDetector(
            onTap: () => context.router.pop(),
            child: Icon(Icons.arrow_back_ios_new_rounded, size: 24.0, color: Theme.of(context).colorScheme.primary,),
          ),
        ),
        title: Text(
          "Create account",
          style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0, color: Theme.of(context).colorScheme.primary),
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
                //*Email and textfield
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

                Text(
                  "Enter your email",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 14.0,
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
                    hintText: "ex. john123@gmail.com",
                    hintStyle: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontFamily: AppFont.font,
                      fontSize: 12.0,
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
                MyButton(
                  text: "Continue",
                  onTap: () async {
                    if (_formKey.currentState!.validate()) {
                      context.router.push(
                        CaPasswordRoute3(
                          username: widget.username,
                          email: _emailController.text,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
