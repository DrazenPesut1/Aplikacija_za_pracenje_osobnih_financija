// ignore_for_file: non_constant_identifier_names

import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_themes.dart';
import 'package:app/features/drawer_actions/monthly_budgets/budgets_controller.dart';
import 'package:app/features/drawer_actions/monthly_budgets/screens/set_monthly_budget_screen.dart';
import 'package:app/features/drawer_actions/widgets/MyDrawerButton.dart';
import 'package:app/core/widgets/my_action_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/core/widgets/MyDateDetails.dart';
import 'package:app/features/auth/auth_controller.dart';
import 'package:app/features/categories/categories_controller.dart';
import 'package:app/features/transactions/enums/TransactionPeriod.dart';
import 'package:app/features/transactions/transactions_controller.dart';
import 'package:app/features/transactions/widgets/AddTransactionModal.dart';
import 'package:app/features/transactions/widgets/CalendarModal.dart';
import 'package:app/features/transactions/widgets/MyTransaction.dart';
import 'package:app/features/transactions/widgets/NetFlowLineChart.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:intl/intl.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

@RoutePage()
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  int _dashboardRefreshCounter = 0;

  String username = "...";
  String email = "...";

  double totalBalance = 0.0;
  double totalExpenses = 0.0;
  double currentMonthlyExpenses = 0.0;
  double totalIncome = 0.0;
  double monthlyBudget = 0.0;

  TransactionPeriod _selectedPeriod = TransactionPeriod.month;
  List<DateTime> _selectedRange = [];

  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = false;

  final _authController = AuthController();
  final _transactionsController = TransactionsController();
  final _budgetsController = BudgetsController();

  void refreshDashboard() {
    setState(() {
      _dashboardRefreshCounter++; // Increments the value to change the key
    });
  }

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
    ).then(
      (_) => {
        _handleGetTransactions(
          start_date: _selectedRange[0],
          end_date: _selectedRange[1],
        ),

        _resetDashBoardData(),
      },
    );
  }

  Future<void> _showCalendarModal(BuildContext context) async {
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

      await _handleGetTransactions(
        start_date: _selectedRange[0],
        end_date: _selectedRange[1],
      );

      await _handleGetFinancialSummary(
        startDate: _selectedRange[0],
        endDate: _selectedRange[1],
      );
    }
  }

  String _getFormattedRange() {
    String start = AppFormatters.date(_selectedRange[0]);

    if (_selectedRange.length > 1) {
      String end = AppFormatters.date(_selectedRange[1]);
      return "$start - $end";
    }

    return "$start - $start";
  }

  //* Filter Previous Date
  Future<void> _filterRangePrevious() async {
    if (_isLoading) return;

    setState(() {
      if (_selectedPeriod == TransactionPeriod.today) {
        _selectedPeriod = TransactionPeriod.yesterday;
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 1)),
          _selectedRange[0].subtract(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.yesterday) {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 1)),
          _selectedRange[0].subtract(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.week) {
        _selectedRange = [
          _selectedRange[0].subtract(const Duration(days: 8)),
          _selectedRange[1].subtract(const Duration(days: 8)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.month) {
        _selectedRange = [
          DateTime(_selectedRange[0].year, _selectedRange[0].month - 1, 1),
          DateTime(_selectedRange[0].year, _selectedRange[0].month, 0),
        ];
      } else if (_selectedPeriod == TransactionPeriod.year) {
        _selectedRange = [
          DateTime(_selectedRange[0].year - 1, 1, 1),
          DateTime(_selectedRange[0].year - 1, 12, 31),
        ];
      } else if (_selectedPeriod == TransactionPeriod.custom) {
        final int daySpan =
            _selectedRange[1].difference(_selectedRange[0]).inDays + 1;
        final Duration offset = Duration(days: daySpan);

        _selectedRange = [
          _selectedRange[0].subtract(offset),
          _selectedRange[1].subtract(offset),
        ];
      }
    });

    await _handleGetTransactions(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
    );

    await _handleGetFinancialSummary(
      startDate: _selectedRange[0],
      endDate: _selectedRange[1],
    );
  }

  //* Filter Next Date
  Future<void> _filterRangeNext() async {
    if (_isLoading) return;

    setState(() {
      if (_selectedPeriod == TransactionPeriod.today) {
        _selectedPeriod = TransactionPeriod.custom;
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 1)),
          _selectedRange[0].add(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.yesterday) {
        _selectedPeriod = TransactionPeriod.today;
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 1)),
          _selectedRange[0].add(const Duration(days: 1)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.week) {
        _selectedRange = [
          _selectedRange[0].add(const Duration(days: 8)),
          _selectedRange[1].add(const Duration(days: 8)),
        ];
      } else if (_selectedPeriod == TransactionPeriod.month) {
        _selectedRange = [
          DateTime(_selectedRange[0].year, _selectedRange[0].month + 1, 1),
          DateTime(_selectedRange[0].year, _selectedRange[0].month + 2, 0),
        ];
      } else if (_selectedPeriod == TransactionPeriod.year) {
        _selectedRange = [
          DateTime(_selectedRange[0].year + 1, 1, 1),
          DateTime(_selectedRange[0].year + 1, 12, 31),
        ];
      } else if (_selectedPeriod == TransactionPeriod.custom) {
        final int daySpan =
            _selectedRange[1].difference(_selectedRange[0]).inDays + 1;
        final Duration offset = Duration(days: daySpan);

        _selectedRange = [
          _selectedRange[0].add(offset),
          _selectedRange[1].add(offset),
        ];
      }
    });

    await _handleGetTransactions(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
    );

    await _handleGetFinancialSummary(
      startDate: _selectedRange[0],
      endDate: _selectedRange[1],
    );
  }

  Future<void> _handleGetTransactions({
    required DateTime start_date,
    required DateTime end_date,
  }) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _transactionsController.getTransactionsByCategory(
        startDate: start_date,
        endDate: end_date,
      );

      if (mounted) {
        setState(() {
          _transactions = response;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleDeleteTransaction({required String id}) async {
    await _transactionsController.deleteTransaction(id: id);
  }

  Future<void> _handleGetFinancialSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _transactionsController.getFinancialSummary(
      startDate: startDate,
      endDate: endDate,
    );

    setState(() {
      totalBalance = response["total_balance"].toDouble();
      totalExpenses = response["total_expenses"].toDouble();
      totalIncome = response["total_income"].toDouble();
    });
  }

  Future<void> _handleGetMonthlyBudget({required DateTime month}) async {
    final data = await _budgetsController.getMonthlyBudget(month: month);

    if (mounted) {
      setState(() {
        monthlyBudget = data["limit"];
        currentMonthlyExpenses = data["total_spent"];
      });
    }
  }

  Future<void> _resetDashBoardData() async {
    await _handleGetFinancialSummary(
      startDate: _selectedRange[0],
      endDate: _selectedRange[1],
    );
    await _handleGetMonthlyBudget(month: DateTime.now());
  }

  bool _isDifferentDay(DateTime current, String otherDateStr) {
    final other = DateTime.parse(otherDateStr).toLocal();
    return current.year != other.year ||
        current.month != other.month ||
        current.day != other.day;
  }

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    _selectedRange = [DateTime(now.year, now.month, 1), now];

    _handleGetUserData();
    _handleGetTransactions(
      start_date: _selectedRange[0],
      end_date: _selectedRange[1],
    );
    _resetDashBoardData();
  }

  @override
  Widget build(BuildContext context) {
    double percentage = 0.0;

    if (monthlyBudget > 0.0) {
      percentage = (currentMonthlyExpenses / monthlyBudget).clamp(0.0, 1.0);
    }

    int textPercentage = (percentage * 100).round();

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

              const SizedBox(height: 5.0),

              Text(
                email,
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 16.0,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),

              const SizedBox(height: 20),

              //* Set Monthly Budget
              SetMonthlyBudgetScreen(
                onBudgetChanged: () async {
                  await _handleGetMonthlyBudget(month: DateTime.now());
                },
              ),

              //* Recurring Transactions
              MyDrawerButton(
                label: "Recurring Transactions",
                icon: Iconsax.calendar_tick,
                onTap: (){
                  context.router.push(const RecurringTransactionsRoute());
                },
              ),

              //* Export Data to .csv file
              MyDrawerButton(
                label: "Export To .csv File",
                icon: Iconsax.chart_1,
                onTap: () {},
              ),

              Spacer(),

              //* Settings button
              MyDrawerButton(
                label: "Settings",
                icon: Iconsax.setting_2,
                onTap: () {},
              ),

              //* Signout button
              MyDrawerButton(
                label: "Sign out",
                icon: Iconsax.logout,
                onTap: () async {
                  await _handleSignOut();
                },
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
          //* Sliver 1 - everything above Transactions List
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

                  const SizedBox(height: 10),

                  //* Monthly budget progress bar
                  Container(
                    height: 100,
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Monthly Budget",
                              style: TextStyle(
                                fontFamily: AppFont.font,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.surface,
                              ),
                            ),
                            Text(
                              "${AppFormatters.currency(currentMonthlyExpenses)} / ${AppFormatters.currency(monthlyBudget)}",
                              style: TextStyle(
                                fontFamily: AppFont.font,
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.surface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12.0),
                        Row(
                          children: [
                            Expanded(
                              child: LinearPercentIndicator(
                                animation: true,
                                lineHeight: 30.0,
                                animationDuration: 800,
                                percent: percentage,
                                barRadius: const Radius.circular(10.0),
                                progressColor: Colors.blue.shade300,
                                backgroundColor: Colors.grey.shade200,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Text(
                                "$textPercentage%",
                                style: TextStyle(
                                  fontFamily: AppFont.font,
                                  fontSize: 14,
                                  color: Theme.of(context).colorScheme.surface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  //* Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      //* Add transaction
                      MyActionButton(
                        onTap: () => _showAddTransactionModal(context),
                        icon: Iconsax.add_circle,
                        label: "Transaction",
                        color: Theme.of(context).colorScheme.primary,
                      ),

                      //* Transfer money
                      MyActionButton(
                        onTap: () {},
                        icon: Iconsax.arrow_swap_horizontal,
                        label: "Transfer",
                        color: Theme.of(context).colorScheme.primary,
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
              pinned: true,
              delegate: _SliverHeaderDelegate(
                child: Container(
                  color: Theme.of(context).colorScheme.surface,
                  child: Column(
                    children: [
                      const SizedBox(height: 10.0),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Recent Activity",
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            "View All",
                            style: TextStyle(
                              fontFamily: AppFont.font,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          //* Sliver 3 - Transactions list
          _isLoading
              ? const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              : _transactions.isEmpty
              ? const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text("No transactions")),
                )
              : SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 15.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final transaction = _transactions[index];
                      final currentDateTime = DateTime.parse(
                        transaction["date"],
                      ).toLocal();

                      //* MyDateDetails header logic
                      bool showDateHeader = false;
                      int transactionsCount = 0; // The count we want to find

                      if (index == 0 ||
                          _isDifferentDay(
                            currentDateTime,
                            _transactions[index - 1]["date"],
                          )) {
                        showDateHeader = true;

                        // COUNTING LOGIC: Loop forward from the current index
                        for (int i = index; i < _transactions.length; i++) {
                          DateTime.parse(_transactions[i]["date"]).toLocal();
                          if (!_isDifferentDay(
                            currentDateTime,
                            _transactions[i]["date"],
                          )) {
                            transactionsCount++;
                          } else {
                            break; // Stop counting once we hit a different day
                          }
                        }
                      }

                      return Column(
                        children: [
                          if (showDateHeader) ...[
                            const SizedBox(height: 10),
                            MyDateDetails(
                              date: currentDateTime,
                              transactionCount: transactionsCount,
                            ),
                            const SizedBox(height: 15),
                          ],

                          Slidable(
                            endActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              children: [
                                SlidableAction(
                                  onPressed: (_) async {
                                    final didUpdate = await context.router.push(
                                      TransactionDetailsRoute(
                                        data: transaction,
                                      ),
                                    );

                                    if (didUpdate == true && mounted) {
                                      _resetDashBoardData();
                                      _handleGetTransactions(
                                        start_date: _selectedRange[0],
                                        end_date: _selectedRange[1],
                                      );
                                    }
                                  },
                                  backgroundColor: Colors.green.shade600,
                                  foregroundColor: Colors.white,
                                  icon: Iconsax.more,
                                  label: 'Details',
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                SlidableAction(
                                  onPressed: (_) async {
                                    await _handleDeleteTransaction(
                                      id: transaction["id"],
                                    );
                                    setState(() {
                                      _transactions.removeAt(index);
                                    });
                                    _resetDashBoardData();
                                  },
                                  backgroundColor: Colors.red.shade600,
                                  foregroundColor: Colors.white,
                                  icon: Iconsax.trash,
                                  label: 'Delete',
                                  borderRadius: BorderRadius.circular(16.0),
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

                          //* Spacing between items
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
  double get maxExtent => 40.0;

  @override
  double get minExtent => 40.0;

  @override
  bool shouldRebuild(covariant _SliverHeaderDelegate oldDelegate) {
    return false;
  }
}
