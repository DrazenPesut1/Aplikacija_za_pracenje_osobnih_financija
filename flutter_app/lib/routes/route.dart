import 'package:app/features/navbar_screens/dashboard_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:app/features/auth/screens/welcome_screen.dart';
import 'package:app/features/auth/screens/create_account_screen.dart';
import 'package:app/features/auth/screens/sign_in_screen.dart';
import 'package:flutter/material.dart';

part 'route.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: WelcomeRoute.page, initial: true),
    AutoRoute(page: CreateAccountRoute.page),
    AutoRoute(page: SignInRoute.page),
    AutoRoute(page: DashboardRoute.page)
  ];
}