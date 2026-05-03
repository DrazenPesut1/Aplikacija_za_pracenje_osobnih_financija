import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/widgets/my_action_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/financial/widgets/MyDateDetails.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/features/transactions/enums/TransactionPeriod.dart';
import 'package:app/features/transactions/transactions_controller.dart';
import 'package:app/features/transactions/widgets/AddTransactionModal.dart';
import 'package:app/features/transactions/widgets/CalendarModal.dart';
import 'package:app/features/transactions/widgets/MyTransaction.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  String username = "...";
  String email = "...";

  double totalBalance = 1892.55;
  double totalExpenses = 650.44;
  double totalIncome = 1300;

  TransactionPeriod _selectedPeriod = TransactionPeriod.month;
  List<DateTime?> _selectedRange = [];

  List<Map<String, dynamic>> _transactions = [];

  final _authController = AuthController();
  final _transactionsController = TransactionsController();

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

  void _showAddTransactionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24.0),
          topRight: Radius.circular(24.0),
        ),
      ),
      builder: (context) => AddTransactionModal(),
    ).then((_) => {_handleGetTransactions()});
  }

  void _showCalendarModal(BuildContext context) async {
    final Map<String, dynamic>?
    result = await showGeneralDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: true,
      barrierLabel: "DateFilterModal",
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, -1),
            end: const Offset(0, 0),
          ).animate(CurvedAnimation(parent: anim1, curve: Curves.easeOutCubic)),
          child: Align(
            alignment: Alignment.topCenter,
            child: Material(
              elevation: 8,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
              clipBehavior: Clip.antiAlias,
              child: Container(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + kToolbarHeight,
                  left: 20,
                  right: 20,
                  bottom: 20,
                ),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: CalendarModal(
                  initialPeriod: _selectedPeriod,
                  initialRange: _selectedRange,
                ),
              ),
            ),
          ),
        );
      },
    );

    if (result != null) {
      setState(() {
        _selectedPeriod = result['period'];
        _selectedRange = result['range'];
      });

      // Optional: Call your function to refresh the Chart and List
      // _updateFinanceData();
    }
  }

  String _getFormattedRange() {
    if (_selectedRange.length < 2 || _selectedRange[1] == null) {
      return AppFormatters.date(_selectedRange[0]!);
    }

    return "${AppFormatters.date(_selectedRange[0]!)} - ${AppFormatters.date(_selectedRange[1]!)}";
  }


  //* Filter Previous Date
  void _filterRangePrevious() {
    if (_selectedPeriod == TransactionPeriod.today) {
      setState(() {
        _selectedPeriod = TransactionPeriod.yesterday;
        _selectedRange = [
          _selectedRange[0]!.subtract(const Duration(days: 1)),
          null,
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.yesterday) {
      setState(() {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0]!.subtract(const Duration(days: 1)),
          null,
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.week) {
      setState(() {
        _selectedPeriod = TransactionPeriod.week;
        _selectedRange = [
          _selectedRange[0]!.subtract(const Duration(days: 7)),
          _selectedRange[1]!.subtract(const Duration(days: 7)),
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.month) {
      setState(() {
        _selectedPeriod = TransactionPeriod.month;
        _selectedRange = [
          DateTime(_selectedRange[0]!.year, _selectedRange[0]!.month - 1, 1),
          DateTime(_selectedRange[0]!.year, _selectedRange[0]!.month, 0),
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.year){
      setState(() {
        _selectedPeriod = TransactionPeriod.year;
        _selectedRange = [
          DateTime(_selectedRange[0]!.year - 1, 1, 1),
          DateTime(_selectedRange[0]!.year - 1, 12, 31),
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.custom){
      late Duration gap;

      if (_selectedRange[1] != null){
        gap = _selectedRange[0]!.difference(_selectedRange[1]!);
      } else {
        gap = const Duration(days: 1);
      }

      setState(() {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0]!.subtract(gap),
          _selectedRange[1] != null ? _selectedRange[1]!.subtract(gap) : _selectedRange[1] = null,
        ];
      });
    }
  }

  //* Filter Next Date
  void _filterRangeNext() {
    if (_selectedPeriod == TransactionPeriod.today) {
      setState(() {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0]!.add(const Duration(days: 1)),
          null,
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.yesterday) {
      setState(() {
        _selectedPeriod = TransactionPeriod.today;
        _selectedRange = [
          _selectedRange[0]!.add(const Duration(days: 1)),
          null,
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.week) {
      setState(() {
        _selectedPeriod = TransactionPeriod.week;
        _selectedRange = [
          _selectedRange[0]!.add(const Duration(days: 7)),
          _selectedRange[1]!.add(const Duration(days: 7)),
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.month) {
      setState(() {
        _selectedPeriod = TransactionPeriod.month;
        _selectedRange = [
          DateTime(_selectedRange[0]!.year, _selectedRange[0]!.month + 1, 1),
          DateTime(_selectedRange[0]!.year, _selectedRange[0]!.month + 2, 0),
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.year){
      setState(() {
        _selectedPeriod = TransactionPeriod.year;
        _selectedRange = [
          DateTime(_selectedRange[0]!.year + 1, 1, 1),
          DateTime(_selectedRange[0]!.year + 1, 12, 31),
        ];
      });
    } else if (_selectedPeriod == TransactionPeriod.custom){
      late Duration gap;

      if (_selectedRange[1] != null){
        gap = _selectedRange[0]!.difference(_selectedRange[1]!);
      } else {
        gap = const Duration(days: 1);
      }

      setState(() {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0]!.add(gap),
          _selectedRange[1] != null ? _selectedRange[1]!.add(gap) : _selectedRange[1] = null,
        ];
      });
    }
  }

  Future<void> _handleGetTransactions() async {
    final response = await _transactionsController.getTransactions();

    setState(() {
      _transactions = response;
    });
  }

  Future<void> _handleDeleteTransaction({required String id}) async {
    await _transactionsController.deleteTransaction(id: id);
  }

  @override
  void initState() {
    super.initState();
    _handleGetUserData();
    _handleGetTransactions();

    final now = DateTime.now();
    _selectedRange = [DateTime(now.year, now.month, 1), now];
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

              SizedBox(height: 5.0),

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
          "Dashboard",
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showCalendarModal(context),
            icon: Icon(
              Iconsax.calendar,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
            padding: const EdgeInsets.only(right: 15.0),
          ),
          IconButton(
            onPressed: () {},
            icon: Icon(
              Iconsax.notification_copy,
              color: Theme.of(context).colorScheme.primary,
              size: 24,
            ),
            padding: const EdgeInsets.only(right: 15.0),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(40),
          child: Padding(
            padding: const EdgeInsets.only(
              bottom: 10.0,
              right: 15.0,
              left: 15.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _filterRangePrevious,
                  icon: Icon(Iconsax.arrow_left_3),
                  iconSize: 20,
                ),
                Text(
                  _getFormattedRange(),
                  style: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 16.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _filterRangeNext,
                  icon: Icon(Iconsax.arrow_right_2),
                  iconSize: 20,
                ),
              ],
            ),
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          //* Sliver 1 - everything above transactions list
          SliverPadding(
            padding: EdgeInsetsGeometry.all(15),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  //* Total balance display
                  ListTile(
                    tileColor: Theme.of(context).colorScheme.primary,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(16.0),
                    ),
                    title: Text(
                      "Total balance",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 12.0,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                    subtitle: Text(
                      AppFormatters.currency(totalBalance),
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 28.0,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ),

                  SizedBox(height: 10),

                  //* Total income and expenses display
                  Row(
                    children: [
                      //* Expenses (Spent)
                      Expanded(
                        child: ListTile(
                          tileColor: Theme.of(context).colorScheme.primary,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(16.0),
                          ),
                          title: Row(
                            children: [
                              Icon(
                                Iconsax.arrow_up_1,
                                size: 24,
                                color: Colors.red.shade600,
                              ),
                              SizedBox(width: 5),
                              Text(
                                "Total spent",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontSize: 12.0,
                                  color: Theme.of(context).colorScheme.surface,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            AppFormatters.currency(totalExpenses),
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.surface,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(width: 10),

                      //* Total income
                      Expanded(
                        child: ListTile(
                          tileColor: Theme.of(context).colorScheme.primary,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 5,
                            horizontal: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadiusGeometry.circular(16.0),
                          ),
                          title: Row(
                            children: [
                              Icon(
                                Iconsax.arrow_down,
                                size: 24,
                                color: Colors.green.shade600,
                              ),
                              SizedBox(width: 5),
                              Text(
                                "Total income",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontSize: 12.0,
                                  color: Theme.of(context).colorScheme.surface,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            AppFormatters.currency(totalIncome),
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              fontSize: 16.0,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.surface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  //TODO CASH FLOW GRAPH
                  SizedBox(height: 20),

                  //* Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      //* Add transaction
                      MyActionButton(
                        onTap: () => _showAddTransactionModal(context),
                        icon: Iconsax.add_circle,
                        label: "Transaction",
                      ),

                      //* Transfer money
                      MyActionButton(
                        onTap: () {},
                        icon: Iconsax.arrow_swap_horizontal,
                        label: "Transfer",
                      ),

                      //* Scan receipt
                      IconButton(
                        onPressed: () {},
                        icon: Icon(
                          Iconsax.scan_barcode,
                          size: 28,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),

                      //* Recurring transaction
                      IconButton(
                        onPressed: () {},
                        icon: Icon(
                          Iconsax.activity,
                          size: 28,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          //* Sliver 2 - Recent Transactions
          SliverPadding(
            padding: EdgeInsetsGeometry.symmetric(horizontal: 15.0),
            sliver: SliverPersistentHeader(
              pinned: true, // This is the magic line
              delegate: _SliverHeaderDelegate(
                child: Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: Column(
                    children: [
                      const SizedBox(height: 10.0),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Recent Activity",
                          style: TextStyle(
                            fontFamily: AppFont.font,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10.0),

                      MyDateDetails(
                        dateMonth: "Apr",
                        dateDay: "08",
                        dateYear: "2026",
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          //* Sliver 3 - Transactions list
          _transactions.isEmpty
              ? const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text("No transactions")),
                )
              : SliverPadding(
                  padding: EdgeInsetsGeometry.symmetric(horizontal: 15.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final transaction = _transactions[index];
                      return Column(
                        children: [
                          Slidable(
                            endActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) {},
                                  backgroundColor: Colors.green.shade600,
                                  foregroundColor: Colors.white,
                                  icon: Iconsax.more,
                                  label: 'Details',
                                  borderRadius: BorderRadius.circular(16.0),
                                  padding: EdgeInsets.zero,
                                ),
                                SlidableAction(
                                  onPressed: (_) async {
                                    await _handleDeleteTransaction(
                                      id: transaction["id"],
                                    );
                                    setState(() {
                                      _transactions.removeAt(index);
                                    });
                                  },
                                  backgroundColor: Colors.red.shade600,
                                  foregroundColor: Colors.white,
                                  icon: Iconsax.trash,
                                  label: 'Delete',
                                  borderRadius: BorderRadius.circular(16.0),
                                  padding: EdgeInsets.zero,
                                ),
                              ],
                            ),
                            child: MyTransaction(
                              amount: transaction["amount"],
                              date: transaction["date"].split("T")[0],
                              time: transaction["date"]
                                  .split("T")[1]
                                  .substring(0, 5),
                              categoryName: transaction["category_name"],
                              categoryType: transaction["category_type"],
                              categoryIcon:
                                  AppConverters.categoryIconFromString(
                                    transaction["category_icon"],
                                  ),
                              accountName: transaction["account_name"],
                            ),
                          ),

                          if (index != _transactions.length - 1)
                            const SizedBox(height: 12),
                        ],
                      );
                    }, childCount: _transactions.length),
                  ),
                ),
        ],
      ),
    );
  }
}

class _SliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _SliverHeaderDelegate({required this.child});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return child;
  }

  @override
  double get maxExtent => 80.0; // The height of your "Recent Activity" bar

  @override
  double get minExtent => 80.0; // Same as max to keep it a constant size

  @override
  bool shouldRebuild(covariant _SliverHeaderDelegate oldDelegate) {
    return false;
  }
}
