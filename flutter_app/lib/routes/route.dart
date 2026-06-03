import 'package:app/features/accounts/debts/screens/debts_account_screen.dart';
import 'package:app/features/accounts/financial/screens/add_account_screen.dart';
import 'package:app/features/accounts/financial/screens/edit_account_screen.dart';
import 'package:app/features/accounts/financial/screens/transfer_funds_screen.dart';
import 'package:app/features/accounts/savings/screens/savings_account_screen.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/features/auth/auth_guard.dart';
import 'package:app/features/auth/screens/ca_email_screen_2.dart';
import 'package:app/features/auth/screens/ca_password_screen_3.dart';
import 'package:app/features/auth/screens/ca_username_screen_1.dart';
import 'package:app/features/auth/screens/loading_screen.dart';
import 'package:app/features/categories/screens/category_details_screen.dart';
import 'package:app/features/drawer_actions/recurring_transactions/screens/recurring_transactions_screen.dart';
import 'package:app/features/navbar/screens/analytics_screen.dart';
import 'package:app/features/navbar/screens/categories_screen.dart';
import 'package:app/features/navbar/screens/dashboard_screen.dart';
import 'package:app/features/navbar/screens/wallet_screen.dart';
import 'package:app/features/navbar/navbar_screen.dart';
import 'package:app/features/notifications/screens/notification_settings_screen.dart';
import 'package:app/features/transactions/screens/transaction_details_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:app/features/auth/screens/welcome_screen.dart';
import 'package:app/features/auth/screens/sign_in_screen.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';

part 'route.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  final AuthController _authController;

  AppRouter(this._authController);

  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: WelcomeRoute.page, initial: true),
    AutoRoute(page: CaUsernameRoute1.page),
    AutoRoute(page: CaEmailRoute2.page),
    AutoRoute(page: CaPasswordRoute3.page),
    AutoRoute(page: LoadingRoute.page),
    AutoRoute(page: SignInRoute.page),
    AutoRoute(page: AddAccountRoute.page),
    AutoRoute(page: EditAccountRoute.page),
    AutoRoute(page: TransferFundsRoute.page),
    AutoRoute(page: SavingsAccountRoute.page),
    AutoRoute(page: DebtsAccountRoute.page),
    AutoRoute(
      page: NavBarRoute.page,
      guards: [AuthGuard(_authController)],
      children: [
        AutoRoute(page: DashboardRoute.page, initial: true),
        AutoRoute(page: CategoriesRoute.page),
        AutoRoute(page: AnalyticsRoute.page),
        AutoRoute(page: WalletRoute.page),
      ],
    ),
    AutoRoute(page: TransactionDetailsRoute.page),
    AutoRoute(page: CategoryDetailsRoute.page),
    AutoRoute(page: RecurringTransactionsRoute.page),
    AutoRoute(page: NotificationSettingsRoute.page)
  ];
}
