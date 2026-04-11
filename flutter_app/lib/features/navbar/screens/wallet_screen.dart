import 'package:app/core/app_font.dart';
import 'package:app/features/accounts/financial/screens/financial_accounts_screen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class WalletScreen extends StatefulWidget {
const WalletScreen({ super.key });

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin{
  late final TabController _tabController;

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
        title: Text('April 2026', style: TextStyle(fontFamily: AppFont.font, fontSize: 20.0, color: Theme.of(context).colorScheme.primary),),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0),
            color: Theme.of(context).colorScheme.primary 
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorPadding: EdgeInsetsGeometry.symmetric(horizontal: 15.0),
          dividerColor: Colors.transparent,
          labelColor: Theme.of(context).colorScheme.surface,
          labelStyle: TextStyle(fontFamily: AppFont.font, fontSize: 16.0),
          unselectedLabelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelStyle: TextStyle(fontFamily: AppFont.font, fontSize: 16.0),
          overlayColor: WidgetStateProperty.all(Colors.transparent),
          tabs: const [
            Tab(text: 'Financial'),
            Tab(text: 'Savings'),
            Tab(text: 'Debts'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          FinancialAccountsScreen(),
          Center(child: Text('Week content')),
          Center(child: Text('Month content')),
        ],
      ),
    );
  }
}