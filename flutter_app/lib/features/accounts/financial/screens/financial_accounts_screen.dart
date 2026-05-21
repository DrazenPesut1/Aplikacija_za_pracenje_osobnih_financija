// ignore_for_file: non_constant_identifier_names

import 'dart:math';

import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCard.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCash.dart';
import 'package:app/features/accounts/financial/widgets/MyAddAccountButton.dart';
import 'package:app/core/widgets/MyDateDetails.dart';
import 'package:app/features/transactions/enums/TransactionPeriod.dart';
import 'package:app/features/transactions/transactions_controller.dart';
import 'package:app/features/transactions/widgets/MyTransaction.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class FinancialAccountsScreen extends StatefulWidget {
  const FinancialAccountsScreen({super.key});

  @override
  FinancialAccountsScreenState createState() => FinancialAccountsScreenState();
}

class FinancialAccountsScreenState extends State<FinancialAccountsScreen> {
  double totalBalance = 0;
  final _pageIndicatorController = PageController();
  final _financialAccountController = FinancialAccountController();
  final _transactionsController = TransactionsController();

  List<Map<String, dynamic>> _transactions = [];
  bool _isLoading = false;

  List<Widget> financialAccounts = [];
  late List<dynamic> account_ids = [];

  //* Financial Accounts Methods

  Future<void> _handleGetFinancialAccounts(int value) async {
    final response = await _financialAccountController.getFinancialAccounts();
    debugPrint(response.toString());

    setState(() {
      financialAccounts = [];
      account_ids = [];

      for (var account in response) {
        account_ids.add(account["id"]);

        if (account["account_type"] == "card") {
          financialAccounts.add(
            InkWell(
              onTap: () => _showAccountDetails(account),
              child: MyAccountCard(
                accountName: account["name"],
                accountBalance: account["balance"],
                accountIcon: AppConverters.brandIconFromString(account["icon"]),
                lastFourDigits: account["last_four_digits"],
                accountColor: AppConverters.hexToColor(account["color"]),
              ),
            ),
          );
        } else {
          financialAccounts.add(
            InkWell(
              onTap: () => _showAccountDetails(account),
              child: MyAccountCash(
                accountName: account["name"],
                accountBalance: account["balance"],
                accountIcon: AppConverters.brandIconFromString(account["icon"]),
                accountColor: AppConverters.hexToColor(account["color"]),
              ),
            ),
          );
        }
      }
    });
    if (account_ids.isNotEmpty) {
      _handleGetTransactions(account_id: account_ids[value]);
    }
  }

  Future<void> _handleDeleteFinancialAccount(String id) async {
    await _financialAccountController.deleteFinancialAccounts(id: id);
    if (mounted) {
      Navigator.pop(context);
      await _handleGetFinancialAccounts(0);
    }
  }

  void _showAccountDetails(Map<String, dynamic> account) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SizedBox(
        height: 550,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 20),
              account["account_type"] == "card"
                  ? MyAccountCard(
                      accountName: account["name"],
                      accountBalance: account["balance"],
                      accountIcon: AppConverters.brandIconFromString(
                        account["icon"],
                      ),
                      lastFourDigits: account["last_four_digits"] ?? "0000",
                      accountColor: AppConverters.hexToColor(account["color"]),
                    )
                  : MyAccountCash(
                      accountName: account["name"],
                      accountBalance: account["balance"],
                      accountIcon: AppConverters.brandIconFromString(
                        account["icon"],
                      ),
                      accountColor: AppConverters.hexToColor(account["color"]),
                    ),
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50.0),
                      color: Colors.grey.shade600,
                    ),
                    child: Icon(
                      Iconsax.money_add,
                      size: 25,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      context.router
                          .push(EditAccountRoute(account: account))
                          .then((_) {
                            _handleGetFinancialAccounts(account["id"]);
                          });
                    },
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: Colors.grey.shade600,
                      ),
                      child: Icon(
                        Iconsax.card_edit,
                        size: 25,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      await _handleDeleteFinancialAccount(account["id"]);
                    },
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50.0),
                        color: Colors.red.shade600,
                      ),
                      child: Icon(Iconsax.trash, size: 25, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  //* Transactions Methods

  Future<void> _handleGetTransactions({required String account_id}) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _transactionsController.getTransactionsByAccount(
        accountId: account_id,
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

  Future<void> _handleGetTotalBalance({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final response = await _transactionsController.getFinancialSummary(
      startDate: startDate,
      endDate: endDate,
    );

    setState(() {
      totalBalance = response["total_balance"].toDouble();
    });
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
    _handleGetFinancialAccounts(0);
    _handleGetTotalBalance(startDate: DateTime.now(), endDate: DateTime.now());
  }

  //! WIDGET BUILD

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        //* Sliver 1 - everything above Account History
        SliverPadding(
          padding: EdgeInsetsGeometry.fromLTRB(15.0, 5.0, 15.0, 0),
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

                SizedBox(height: 20.0),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "YOUR ASSETS",
                      style: TextStyle(
                        fontFamily: AppFont.font,
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    MyAddAccountButton(
                      onTap: () {
                        context.router.push(AddAccountRoute()).then((_) {
                          _handleGetFinancialAccounts(0);
                        });
                      },
                    ),
                  ],
                ),

                SizedBox(height: 15.0),

                //* Account Cards
                SizedBox(
                  height: 180,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(
                        dragDevices: {
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.touch,
                        },
                      ),
                      child: PageView(
                        scrollDirection: Axis.horizontal,
                        controller: _pageIndicatorController,
                        onPageChanged: (int index) {
                          if (index < account_ids.length) {
                            final selectedAccountId = account_ids[index];

                            _handleGetTransactions(
                              account_id: selectedAccountId,
                            );
                          }
                        },
                        children: financialAccounts.isEmpty
                            ? [Center(child: Text("No assets"))]
                            : financialAccounts,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 10.0),

                //* Page indicator
                if (financialAccounts.length > 1)
                  SmoothPageIndicator(
                    controller: _pageIndicatorController,
                    count: financialAccounts.length,
                    effect: ExpandingDotsEffect(
                      expansionFactor: 3,
                      dotHeight: 12.0,
                      dotWidth: 12.0,
                      activeDotColor: Theme.of(context).colorScheme.secondary,
                      dotColor: Theme.of(context).colorScheme.primary,
                    ),
                  ),

                SizedBox(height: 20.0),
              ],
            ),
          ),
        ),

        //* Sliver 2 - Account History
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
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Account History",
                        style: TextStyle(
                          fontFamily: AppFont.font,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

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
                padding: EdgeInsets.fromLTRB(15.0, 10.0, 15.0, 10),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final transaction = _transactions[index];
                    final currentDateTime = DateTime.parse(
                      transaction["date"],
                    ).toLocal();

                    //* MyDateDetails header logic
                    bool showDateHeader = false;
                    int transactionsCount = 0;

                    if (index == 0 ||
                        _isDifferentDay(
                          currentDateTime,
                          _transactions[index - 1]["date"],
                        )) {
                      showDateHeader = true;

                      for (int i = index; i < _transactions.length; i++) {
                        DateTime.parse(_transactions[i]["date"]).toLocal();
                        if (!_isDifferentDay(
                          currentDateTime,
                          _transactions[i]["date"],
                        )) {
                          transactionsCount++;
                        } else {
                          break;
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
                                onPressed: (_) {
                                  context.router.push(
                                    TransactionDetailsRoute(data: transaction),
                                  );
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
                            categoryIcon: AppConverters.categoryIconFromString(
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
