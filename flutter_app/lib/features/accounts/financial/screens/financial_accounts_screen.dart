// ignore_for_file: non_constant_identifier_names
import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/core/app_sizes.dart';
import 'package:app/core/widgets/my_action_button.dart';
import 'package:app/core/widgets/my_button.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCard.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCash.dart';
import 'package:app/features/accounts/financial/widgets/MyAddAccountButton.dart';
import 'package:app/core/widgets/MyDateDetails.dart';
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
  final _pageIndicatorController = PageController();
  int _currentAccountIndex = 0; // <-- Track the currently active index

  List<Map<String, dynamic>> _transactions = [];
  List<dynamic> _accountsData =
      []; // <-- Store raw data here instead of widgets

  bool _isAccountsLoading = false; // <-- Separate loading for accounts
  bool _isTransactionsLoading = false; // <-- Separate loading for transactions

  final _financialAccountController = FinancialAccountController();
  final _transactionsController = TransactionsController();

  //* Financial Accounts Methods

  Future<void> _handleGetFinancialAccounts({int targetIndex = 0}) async {
    setState(() {
      _isAccountsLoading = true;
    });

    try {
      final response = await _financialAccountController.getFinancialAccounts();
      debugPrint(response.toString());

      if (mounted) {
        setState(() {
          _accountsData = response;
          _currentAccountIndex = targetIndex.clamp(
            0,
            _accountsData.isEmpty ? 0 : _accountsData.length - 1,
          );
        });

        if (_accountsData.isNotEmpty) {
          _handleGetTransactions(
            account_id: _accountsData[_currentAccountIndex]["id"],
          );
        }
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isAccountsLoading = false;
        });
      }
    }
  }

  Future<void> _handleDeleteFinancialAccount(String id) async {
    await _financialAccountController.deleteFinancialAccounts(id: id);
    if (mounted) {
      Navigator.pop(context);
      await _handleGetFinancialAccounts(targetIndex: 0);
    }
  }

  void _showAccountDetails(Map<String, dynamic> account) {
    final Color optimalTextColor =
        AppConverters.hexToColor(account["color"]).computeLuminance() < 0.5
        ? Colors.white
        : Colors.black;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SizedBox(
        height: 500,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.edgePadding,
            vertical: 20.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              account["account_type"] == "card"
                  ? MyAccountCard(
                      accountName: account["name"],
                      accountBalance: account["balance"],
                      accountIcon: AppConverters.brandIconFromString(
                        account["icon"],
                      ),
                      lastFourDigits: account["last_four_digits"] ?? "0000",
                      accountColor: AppConverters.hexToColor(account["color"]),
                      textColor: optimalTextColor,
                    )
                  : MyAccountCash(
                      accountName: account["name"],
                      accountBalance: account["balance"],
                      accountIcon: AppConverters.brandIconFromString(
                        account["icon"],
                      ),
                      accountColor: AppConverters.hexToColor(account["color"]),
                      textColor: optimalTextColor,
                    ),
              const SizedBox(height: 20),

              //* Account Actions
              Container(
                height: 135,
                padding: const EdgeInsets.all(AppSizes.edgePadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    MyActionButton(
                      onTap: () {
                        // Dismiss the action sheet prior to routing
                        Navigator.pop(context);
                        
                        // Push full page screen and reload data upon back action confirmation
                        context.router.push(
                          TransferFundsRoute(
                            fromAccount: account,
                            allAccounts: _accountsData,
                          ),
                        ).then((hasChanged) {
                          if (hasChanged == true) {
                            _handleGetFinancialAccounts(targetIndex: _currentAccountIndex);
                          }
                        });
                      },
                      icon: Iconsax.arrange_square,
                      label: "Transfer",
                      color: Colors.blue.shade600,
                    ),
                    MyActionButton(
                      onTap: () {
                        Navigator.pop(context);
                        context.router
                            .push(EditAccountRoute(account: account))
                            .then((_) {
                              // Refresh, but remember our current swiped index position!
                              _handleGetFinancialAccounts(
                                targetIndex: _currentAccountIndex,
                              );
                            });
                      },
                      icon: Iconsax.card_edit,
                      label: "Edit",
                      color: Colors.green.shade600,
                    ),
                    MyActionButton(
                      onTap: () async {
                        await _handleDeleteFinancialAccount(account["id"]);
                      },

                      icon: Iconsax.card_slash,
                      label: "Delete",
                      color: Colors.red.shade600,
                    ),
                  ],
                ),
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
      _isTransactionsLoading =
          true; // <-- Do not flag the whole screen loading state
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
          _isTransactionsLoading = false;
        });
      }
    }
  }

  Future<void> _handleDeleteTransaction({required String id}) async {
    await _transactionsController.deleteTransaction(id: id);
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
    _handleGetFinancialAccounts(targetIndex: 0);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final List<Widget> calculatedAccountWidgets = _accountsData.map((account) {
      final Color optimalTextColor =
          AppConverters.hexToColor(account["color"]).computeLuminance() < 0.5
          ? Colors.white
          : Colors.black;

      return InkWell(
        onTap: () => _showAccountDetails(account),
        child: account["account_type"] == "card"
            ? MyAccountCard(
                accountName: account["name"],
                accountBalance: account["balance"],
                accountIcon: AppConverters.brandIconFromString(account["icon"]),
                lastFourDigits: account["last_four_digits"],
                accountColor: AppConverters.hexToColor(account["color"]),
                textColor: optimalTextColor,
              )
            : MyAccountCash(
                accountName: account["name"],
                accountBalance: account["balance"],
                accountIcon: AppConverters.brandIconFromString(account["icon"]),
                accountColor: AppConverters.hexToColor(account["color"]),
                textColor: optimalTextColor,
              ),
      );
    }).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
              sliver: SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 5.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "YOUR ACCOUNTS",
                          style: TextStyle(
                            fontFamily: AppFont.font,
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            color: colors.onSurface,
                          ),
                        ),
                        MyAddAccountButton(
                          onTap: () {
                            context.router.push(AddAccountRoute()).then((_) {
                              _handleGetFinancialAccounts(
                                targetIndex: _currentAccountIndex,
                              );
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
        
                    //* Account Cards Container
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0),
                        color: colors.surfaceContainer,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 10,
                        ),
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
                              if (index < _accountsData.length) {
                                setState(() {
                                  _currentAccountIndex = index;
                                });
                                _handleGetTransactions(
                                  account_id: _accountsData[index]["id"],
                                );
                              }
                            },
                            children: _isAccountsLoading
                                ? [
                                    const Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 32.0,
                                        ),
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  ]
                                : calculatedAccountWidgets.isEmpty
                                ? [
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Iconsax.cards,
                                            color: colors.onSurfaceVariant,
                                            size: 48,
                                          ),
                                          const SizedBox(height: 5.0),
                                          Text(
                                            "Added accounts will be shown here.",
                                            style: TextStyle(
                                              fontFamily: AppFont.font,
                                              fontSize: 14.0,
                                              color: colors.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ]
                                : calculatedAccountWidgets,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10.0),
        
                    //* Page indicator
                    if (calculatedAccountWidgets.length > 1)
                      SmoothPageIndicator(
                        controller: _pageIndicatorController,
                        count: calculatedAccountWidgets.length,
                        effect: ExpandingDotsEffect(
                          expansionFactor: 3,
                          dotHeight: 12.0,
                          dotWidth: 12.0,
                          activeDotColor: colors.primary,
                          dotColor: colors.surfaceContainer,
                        ),
                      ),
                    const SizedBox(height: 20.0),
                  ],
                ),
              ),
            ),
        
            //* Account History Section
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
              sliver: SliverPersistentHeader(
                pinned: true,
                delegate: _SliverHeaderDelegate(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Column(
                      children: [
                        const SizedBox(height: 10.0),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "ACCOUNT HISTORY",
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
        
            // Independent Transaction Loader
            _isTransactionsLoading
                ? const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _transactions.isEmpty
                ? SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        "No transactions",
                        style: TextStyle(
                          fontSize: 14.0,
                          fontFamily: AppFont.font,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: AppSizes.edgePadding),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final transaction = _transactions[index];
                        final currentDateTime = DateTime.parse(
                          transaction["date"],
                        ).toLocal();
        
                        bool showDateHeader = false;
                        int transactionsCount = 0;
        
                        if (index == 0 ||
                            _isDifferentDay(
                              currentDateTime,
                              _transactions[index - 1]["date"],
                            )) {
                          showDateHeader = true;
                          for (int i = index; i < _transactions.length; i++) {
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
                            if (index != _transactions.length - 1)
                              const SizedBox(height: 12),
                          ],
                        );
                      }, childCount: _transactions.length),
                    ),
                  ),
          ],
        ),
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
  ) => child;

  @override
  double get maxExtent => 56.0;
  @override
  double get minExtent => 56.0;
  @override
  bool shouldRebuild(covariant _SliverHeaderDelegate oldDelegate) => false;
}
