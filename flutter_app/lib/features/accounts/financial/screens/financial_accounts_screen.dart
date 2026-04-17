import 'dart:math';

import 'package:app/core/app_converters.dart';
import 'package:app/core/app_font.dart';
import 'package:app/core/app_formatters.dart';
import 'package:app/features/accounts/financial/financial_account_controller.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCard.dart';
import 'package:app/features/accounts/financial/widgets/MyAccountCash.dart';
import 'package:app/features/accounts/financial/widgets/MyAddAccountButton.dart';
import 'package:app/features/accounts/financial/widgets/MyDateDetails.dart';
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

  List<Widget> financialAccounts = [];

  Future<void> _handleGetFinancialAccounts() async {
    final response = await _financialAccountController.getFinancialAccounts();

    setState(() {
      totalBalance = 0.0;
      financialAccounts = [];

      for (var account in response) {
        totalBalance += account["balance"];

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
  }

  Future<void> _handleDeleteFinancialAccount(String id) async {
    await _financialAccountController.deleteFinancialAccounts(id: id);
    if (mounted) {
      Navigator.pop(context);
      await _handleGetFinancialAccounts();
    }
  }

  //* Account details sheet when clicked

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
                            _handleGetFinancialAccounts();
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

  @override
  void initState() {
    super.initState();
    _handleGetFinancialAccounts();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsetsGeometry.fromLTRB(15.0, 5.0, 15.0, 0),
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
                      _handleGetFinancialAccounts();
                    });
                  },
                ),
              ],
            ),

            SizedBox(height: 15.0),

            //* Account Cards
            SizedBox(
              height: 160,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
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

            //*Account History
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ACCOUNT HISTORY",
                style: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 14.0,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),

            SizedBox(height: 10.0),

            //* DateTime and details display
            MyDateDetails(dateMonth: "APRIL", dateYear: "2026"),

            SizedBox(height: 10.0),

            //* Transactions list -- MAKE IN PROGRESS

            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5.0),
              child: Slidable(
                // The endActionPane is what appears when swiping left
                endActionPane: ActionPane(
                  motion: const ScrollMotion(), // How the buttons animate in
                  children: [
                    SlidableAction(
                      onPressed: (context) => {}, //* _editCategory(id),
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      icon: Iconsax.edit_2,
                      label: 'Edit',
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    SlidableAction(
                      onPressed: (context) => {}, //* _deleteCategory(id),
                      backgroundColor: Colors.red.shade600,
                      foregroundColor: Colors.white,
                      icon: Iconsax.trash,
                      label: 'Delete',
                      borderRadius: BorderRadius.circular(16.0),
                      padding: EdgeInsets.all(5.0),
                    ),
                  ],
                ),
                child: ListTile(
                  leading: Icon(Iconsax.shopping_bag, size: 24),
                  title: Text(
                    "Groceries",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  subtitle: Text(
                    "Apr 06",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 12.0,
                      color: Colors.grey.shade900,
                    ),
                  ),
                  trailing: Text(
                    "-65.55 EUR",
                    style: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      color: Colors.red.shade600,
                      fontWeight: FontWeight.w900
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
    );
  }
}
