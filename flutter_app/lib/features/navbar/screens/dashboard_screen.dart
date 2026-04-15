import 'package:app/core/app_font.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  String username = "...";
  String email = "...";

  final _authController = AuthController();

  Future<void> _handleSignOut() async {
    final router = context.router;

    try {
      router.push(const LoadingRoute());

      await _authController.signOut();

      router.replaceAll([WelcomeRoute()]);
    } catch (error) {
      router.pop();

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _handleGetUserData() async {
    final response = await _authController.getUserData();

    if (mounted) {
      setState(() {
        username = response["username"];
        email = response["email"];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _handleGetUserData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(0),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
          child: Column(
            children: [
              //* Profile avatar
              Container(
                height: 100.0,
                width: 100.0,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.0),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                child: Center(child: Icon(Iconsax.profile_2user, size: 50)),
              ),

              SizedBox(height: 15.0),

              //* Username
              Text(
                "@$username",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 20.0,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              SizedBox(height: 5.0,),

              Text(
                email,
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 16.0,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              Spacer(),

              //* Settings button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: ListTile(
                  leading: Icon(
                    Icons.settings,
                    color: Theme.of(context).colorScheme.primary,
                    size: 24,
                  ),
                  title: Text(
                    "Settings",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 16.0,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  tileColor: Colors.grey.shade200,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(16.0),
                  ),
                ),
              ),

              //* Signout button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5.0),
                child: InkWell(
                  onTap: () async {
                    _handleSignOut();
                  },
                  child: ListTile(
                    leading: Icon(
                      Icons.logout_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 24,
                    ),
                    title: Text(
                      "Sign out",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 16.0,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    tileColor: Colors.grey.shade200,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(16.0),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return Padding(
              padding: const EdgeInsets.only(left: 15.0),
              child: IconButton(
                icon: Icon(
                  Iconsax.menu_1,
                  size: 24.0,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
            );
          },
        ),
        title: Text(
          "April 2026",
          style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Text(
          "Home Screen.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
