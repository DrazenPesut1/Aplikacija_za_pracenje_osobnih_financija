import 'package:app/core/app_font.dart';
import 'package:app/features/accounts/debts/screens/debts_account_screen.dart';
import 'package:app/features/accounts/financial/screens/financial_accounts_screen.dart';
import 'package:app/features/accounts/savings/screens/savings_account_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class WalletScreen extends StatefulWidget {
const WalletScreen({ super.key });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin, AutoRouteAwareStateMixin{
  late final TabController _tabController;

  int _refreshKey = 0;
  

  @override
  void didChangeTabRoute(TabPageRoute previousRoute) {
    setState(() {
      _refreshKey++;
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Wallet', style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0, color: Theme.of(context).colorScheme.primary),),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color:
                    Colors.grey.shade900, // Or use Theme.of(context).cardColor
                borderRadius: BorderRadius.circular(25),
              ),
              child: TabBar(
                controller: _tabController,
                // The Indicator: Removed horizontal padding so it fits the container better
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: Theme.of(context).colorScheme.primary,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                indicatorPadding: const EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                labelColor:
                    Theme.of(context).colorScheme.surface, // Dark text on bright primary looks sharp
                unselectedLabelColor: Colors.grey.shade500,

                labelStyle: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 15.0,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: TextStyle(
                  fontFamily: AppFont.font,
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                ),
                overlayColor: WidgetStateProperty.all(Colors.transparent),
                tabs: const [
                  Tab(text: 'Financial'),
                  Tab(text: 'Savings'),
                  Tab(text: "Debts",)
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          FinancialAccountsScreen(key: ValueKey(_refreshKey),),
          SavingsAccountScreen(),
          DebtsAccountScreen(),
        ],
      ),
    );
  }
}