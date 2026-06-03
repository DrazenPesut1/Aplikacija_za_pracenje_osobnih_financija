// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'route.dart';

/// generated route for
/// [AddAccountScreen]
class AddAccountRoute extends PageRouteInfo<void> {
  const AddAccountRoute({List<PageRouteInfo>? children})
    : super(AddAccountRoute.name, initialChildren: children);

  static const String name = 'AddAccountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AddAccountScreen();
    },
  );
}

/// generated route for
/// [AnalyticsScreen]
class AnalyticsRoute extends PageRouteInfo<void> {
  const AnalyticsRoute({List<PageRouteInfo>? children})
    : super(AnalyticsRoute.name, initialChildren: children);

  static const String name = 'AnalyticsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const AnalyticsScreen();
    },
  );
}

/// generated route for
/// [CaEmailScreen2]
class CaEmailRoute2 extends PageRouteInfo<CaEmailRoute2Args> {
  CaEmailRoute2({
    Key? key,
    required String? username,
    List<PageRouteInfo>? children,
  }) : super(
         CaEmailRoute2.name,
         args: CaEmailRoute2Args(key: key, username: username),
         initialChildren: children,
       );

  static const String name = 'CaEmailRoute2';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CaEmailRoute2Args>();
      return CaEmailScreen2(key: args.key, username: args.username);
    },
  );
}

class CaEmailRoute2Args {
  const CaEmailRoute2Args({this.key, required this.username});

  final Key? key;

  final String? username;

  @override
  String toString() {
    return 'CaEmailRoute2Args{key: $key, username: $username}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CaEmailRoute2Args) return false;
    return key == other.key && username == other.username;
  }

  @override
  int get hashCode => key.hashCode ^ username.hashCode;
}

/// generated route for
/// [CaPasswordScreen3]
class CaPasswordRoute3 extends PageRouteInfo<CaPasswordRoute3Args> {
  CaPasswordRoute3({
    Key? key,
    required String? username,
    required String? email,
    List<PageRouteInfo>? children,
  }) : super(
         CaPasswordRoute3.name,
         args: CaPasswordRoute3Args(key: key, username: username, email: email),
         initialChildren: children,
       );

  static const String name = 'CaPasswordRoute3';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CaPasswordRoute3Args>();
      return CaPasswordScreen3(
        key: args.key,
        username: args.username,
        email: args.email,
      );
    },
  );
}

class CaPasswordRoute3Args {
  const CaPasswordRoute3Args({
    this.key,
    required this.username,
    required this.email,
  });

  final Key? key;

  final String? username;

  final String? email;

  @override
  String toString() {
    return 'CaPasswordRoute3Args{key: $key, username: $username, email: $email}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CaPasswordRoute3Args) return false;
    return key == other.key &&
        username == other.username &&
        email == other.email;
  }

  @override
  int get hashCode => key.hashCode ^ username.hashCode ^ email.hashCode;
}

/// generated route for
/// [CaUsernameScreen1]
class CaUsernameRoute1 extends PageRouteInfo<void> {
  const CaUsernameRoute1({List<PageRouteInfo>? children})
    : super(CaUsernameRoute1.name, initialChildren: children);

  static const String name = 'CaUsernameRoute1';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CaUsernameScreen1();
    },
  );
}

/// generated route for
/// [CategoriesScreen]
class CategoriesRoute extends PageRouteInfo<void> {
  const CategoriesRoute({List<PageRouteInfo>? children})
    : super(CategoriesRoute.name, initialChildren: children);

  static const String name = 'CategoriesRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const CategoriesScreen();
    },
  );
}

/// generated route for
/// [CategoryDetailsScreen]
class CategoryDetailsRoute extends PageRouteInfo<CategoryDetailsRouteArgs> {
  CategoryDetailsRoute({
    Key? key,
    required Map<String, dynamic> data,
    List<PageRouteInfo>? children,
  }) : super(
         CategoryDetailsRoute.name,
         args: CategoryDetailsRouteArgs(key: key, data: data),
         initialChildren: children,
       );

  static const String name = 'CategoryDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<CategoryDetailsRouteArgs>();
      return CategoryDetailsScreen(key: args.key, data: args.data);
    },
  );
}

class CategoryDetailsRouteArgs {
  const CategoryDetailsRouteArgs({this.key, required this.data});

  final Key? key;

  final Map<String, dynamic> data;

  @override
  String toString() {
    return 'CategoryDetailsRouteArgs{key: $key, data: $data}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CategoryDetailsRouteArgs) return false;
    return key == other.key &&
        const MapEquality<String, dynamic>().equals(data, other.data);
  }

  @override
  int get hashCode =>
      key.hashCode ^ const MapEquality<String, dynamic>().hash(data);
}

/// generated route for
/// [DashboardScreen]
class DashboardRoute extends PageRouteInfo<void> {
  const DashboardRoute({List<PageRouteInfo>? children})
    : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DashboardScreen();
    },
  );
}

/// generated route for
/// [DebtsAccountScreen]
class DebtsAccountRoute extends PageRouteInfo<void> {
  const DebtsAccountRoute({List<PageRouteInfo>? children})
    : super(DebtsAccountRoute.name, initialChildren: children);

  static const String name = 'DebtsAccountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DebtsAccountScreen();
    },
  );
}

/// generated route for
/// [EditAccountScreen]
class EditAccountRoute extends PageRouteInfo<EditAccountRouteArgs> {
  EditAccountRoute({
    Key? key,
    required Map<String, dynamic> account,
    List<PageRouteInfo>? children,
  }) : super(
         EditAccountRoute.name,
         args: EditAccountRouteArgs(key: key, account: account),
         initialChildren: children,
       );

  static const String name = 'EditAccountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EditAccountRouteArgs>();
      return EditAccountScreen(key: args.key, account: args.account);
    },
  );
}

class EditAccountRouteArgs {
  const EditAccountRouteArgs({this.key, required this.account});

  final Key? key;

  final Map<String, dynamic> account;

  @override
  String toString() {
    return 'EditAccountRouteArgs{key: $key, account: $account}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EditAccountRouteArgs) return false;
    return key == other.key &&
        const MapEquality<String, dynamic>().equals(account, other.account);
  }

  @override
  int get hashCode =>
      key.hashCode ^ const MapEquality<String, dynamic>().hash(account);
}

/// generated route for
/// [LoadingScreen]
class LoadingRoute extends PageRouteInfo<void> {
  const LoadingRoute({List<PageRouteInfo>? children})
    : super(LoadingRoute.name, initialChildren: children);

  static const String name = 'LoadingRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const LoadingScreen();
    },
  );
}

/// generated route for
/// [NavBarScreen]
class NavBarRoute extends PageRouteInfo<void> {
  const NavBarRoute({List<PageRouteInfo>? children})
    : super(NavBarRoute.name, initialChildren: children);

  static const String name = 'NavBarRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NavBarScreen();
    },
  );
}

/// generated route for
/// [NotificationSettingsScreen]
class NotificationSettingsRoute extends PageRouteInfo<void> {
  const NotificationSettingsRoute({List<PageRouteInfo>? children})
    : super(NotificationSettingsRoute.name, initialChildren: children);

  static const String name = 'NotificationSettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NotificationSettingsScreen();
    },
  );
}

/// generated route for
/// [RecurringTransactionsScreen]
class RecurringTransactionsRoute extends PageRouteInfo<void> {
  const RecurringTransactionsRoute({List<PageRouteInfo>? children})
    : super(RecurringTransactionsRoute.name, initialChildren: children);

  static const String name = 'RecurringTransactionsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const RecurringTransactionsScreen();
    },
  );
}

/// generated route for
/// [SavingsAccountScreen]
class SavingsAccountRoute extends PageRouteInfo<void> {
  const SavingsAccountRoute({List<PageRouteInfo>? children})
    : super(SavingsAccountRoute.name, initialChildren: children);

  static const String name = 'SavingsAccountRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SavingsAccountScreen();
    },
  );
}

/// generated route for
/// [SignInScreen]
class SignInRoute extends PageRouteInfo<void> {
  const SignInRoute({List<PageRouteInfo>? children})
    : super(SignInRoute.name, initialChildren: children);

  static const String name = 'SignInRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SignInScreen();
    },
  );
}

/// generated route for
/// [TransactionDetailsScreen]
class TransactionDetailsRoute
    extends PageRouteInfo<TransactionDetailsRouteArgs> {
  TransactionDetailsRoute({
    Key? key,
    required Map<String, dynamic> data,
    List<PageRouteInfo>? children,
  }) : super(
         TransactionDetailsRoute.name,
         args: TransactionDetailsRouteArgs(key: key, data: data),
         initialChildren: children,
       );

  static const String name = 'TransactionDetailsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TransactionDetailsRouteArgs>();
      return TransactionDetailsScreen(key: args.key, data: args.data);
    },
  );
}

class TransactionDetailsRouteArgs {
  const TransactionDetailsRouteArgs({this.key, required this.data});

  final Key? key;

  final Map<String, dynamic> data;

  @override
  String toString() {
    return 'TransactionDetailsRouteArgs{key: $key, data: $data}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TransactionDetailsRouteArgs) return false;
    return key == other.key &&
        const MapEquality<String, dynamic>().equals(data, other.data);
  }

  @override
  int get hashCode =>
      key.hashCode ^ const MapEquality<String, dynamic>().hash(data);
}

/// generated route for
/// [TransferFundsScreen]
class TransferFundsRoute extends PageRouteInfo<TransferFundsRouteArgs> {
  TransferFundsRoute({
    Key? key,
    required Map<String, dynamic> fromAccount,
    required List<dynamic> allAccounts,
    List<PageRouteInfo>? children,
  }) : super(
         TransferFundsRoute.name,
         args: TransferFundsRouteArgs(
           key: key,
           fromAccount: fromAccount,
           allAccounts: allAccounts,
         ),
         initialChildren: children,
       );

  static const String name = 'TransferFundsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<TransferFundsRouteArgs>();
      return TransferFundsScreen(
        key: args.key,
        fromAccount: args.fromAccount,
        allAccounts: args.allAccounts,
      );
    },
  );
}

class TransferFundsRouteArgs {
  const TransferFundsRouteArgs({
    this.key,
    required this.fromAccount,
    required this.allAccounts,
  });

  final Key? key;

  final Map<String, dynamic> fromAccount;

  final List<dynamic> allAccounts;

  @override
  String toString() {
    return 'TransferFundsRouteArgs{key: $key, fromAccount: $fromAccount, allAccounts: $allAccounts}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! TransferFundsRouteArgs) return false;
    return key == other.key &&
        const MapEquality<String, dynamic>().equals(
          fromAccount,
          other.fromAccount,
        ) &&
        const ListEquality<dynamic>().equals(allAccounts, other.allAccounts);
  }

  @override
  int get hashCode =>
      key.hashCode ^
      const MapEquality<String, dynamic>().hash(fromAccount) ^
      const ListEquality<dynamic>().hash(allAccounts);
}

/// generated route for
/// [WalletScreen]
class WalletRoute extends PageRouteInfo<void> {
  const WalletRoute({List<PageRouteInfo>? children})
    : super(WalletRoute.name, initialChildren: children);

  static const String name = 'WalletRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const WalletScreen();
    },
  );
}

/// generated route for
/// [WelcomeScreen]
class WelcomeRoute extends PageRouteInfo<void> {
  const WelcomeRoute({List<PageRouteInfo>? children})
    : super(WelcomeRoute.name, initialChildren: children);

  static const String name = 'WelcomeRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const WelcomeScreen();
    },
  );
}
