import 'package:app/core/app_font.dart';
import 'package:app/features/accounts/debts/screens/debts_account_screen.dart';
import 'package:app/features/accounts/financial/screens/financial_accounts_screen.dart';
import 'package:app/features/accounts/savings/screens/savings_account_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin, AutoRouteAwareStateMixin {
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
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Wallet',
          style: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 20.0,
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 15),
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(25.0),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: colors.primary,
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicatorPadding: const EdgeInsets.all(4),
                    dividerColor: Colors.transparent,
                    labelColor: colors.onSurface,
                    unselectedLabelColor: colors.onSurfaceVariant,
                    labelStyle: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                    tabs: const [
                      Tab(text: 'Financial'),
                      Tab(text: 'Savings'),
                      Tab(text: "Debts"),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: TabBarView(
            controller: _tabController,
            children: [
              FinancialAccountsScreen(key: ValueKey(_refreshKey)),
              SavingsAccountScreen(),
              DebtsAccountScreen(),
            ],
          ),
        ),
      ),
    );
  }
}
