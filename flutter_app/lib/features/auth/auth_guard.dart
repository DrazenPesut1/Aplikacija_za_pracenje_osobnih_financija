import 'package:app/features/auth/auth_controller.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';

class AuthGuard extends AutoRouteGuard{
  final AuthController _authController;

  AuthGuard(this._authController);

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) async {
    final isAuthenticated = await _authController.isAuthenticated();

    if(isAuthenticated){
      resolver.next(true);
    } else {
      resolver.redirectUntil(SignInRoute());
    }
  }
}