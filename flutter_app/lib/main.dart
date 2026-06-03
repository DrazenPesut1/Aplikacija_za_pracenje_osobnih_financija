import 'package:app/features/notifications/notifications_service.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:app/routes/route.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'core/app_themes.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final authController = AuthController();
  await NotificationsService().initNotifications();

  runApp(MyApp(authController: authController));
}

class MyApp extends StatelessWidget {
  final AuthController authController;
  final AppRouter _appRouter;

  MyApp({super.key, required this.authController}) 
      : _appRouter = AppRouter(authController);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: lightMode, 
          darkTheme: darkMode,
          themeMode: currentMode,
          routerConfig: _appRouter.config(
            navigatorObservers: () => [AutoRouteObserver()],
          ),
        );
      },
    );
  }
}