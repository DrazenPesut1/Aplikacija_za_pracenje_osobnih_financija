import 'package:app/core/app_font.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  final authController = AuthController();

  Future<void> _handleSignOut() async {
    final router = context.router;

    try {
      router.push(const LoadingRoute());

      await authController.signOut();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 10.0),
          child: GestureDetector(
            onTap: _handleSignOut,
            child: Icon(Icons.exit_to_app, size: 24.0),
          ),
        ),
        title: Text(
          "some username",
          style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Text(
          "You have entered an account successfully.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
