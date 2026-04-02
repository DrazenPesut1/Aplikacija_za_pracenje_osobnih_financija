import 'package:app/core/app_font.dart';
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
                //*Username and textfield
                Text(
                  "Username",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(height: 10.0),

                Text(
                  "Enter your username",
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 14.0,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                SizedBox(height: 10.0),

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
                        CaEmailRoute2(username: _usernameController.text),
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
