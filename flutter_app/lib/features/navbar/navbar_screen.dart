import 'package:app/core/app_font.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

@RoutePage()
class NavBarScreen extends StatelessWidget {
  const NavBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsScaffold(
      routes: const [
        DashboardRoute(),
        CategoriesRoute(),
        AnalyticsRoute(),
        WalletRoute(),
      ],
      bottomNavigationBuilder: (context, tabsRouter) {
        return BottomNavigationBar(
          currentIndex: tabsRouter.activeIndex,
          onTap: tabsRouter.setActiveIndex,
          showUnselectedLabels: true,
          showSelectedLabels: true,
          selectedLabelStyle: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 12.0,
            fontWeight: FontWeight.w600
          ),
          unselectedLabelStyle: TextStyle(
            fontFamily: AppFont.font,
            fontSize: 12.0,
          ),
          selectedItemColor: Theme.of(context).colorScheme.primary,
          unselectedItemColor: Theme.of(context).colorScheme.primary,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                Iconsax.home_2_copy,
                color: Theme.of(context).colorScheme.primary,
              ),
              activeIcon: Icon(
                Iconsax.home_2,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Iconsax.category_2_copy,
                color: Theme.of(context).colorScheme.primary,
              ),
              activeIcon: Icon(
                Iconsax.category_2,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: "Categories",
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Iconsax.graph_copy,
                color: Theme.of(context).colorScheme.primary,
              ),
              activeIcon: Icon(
                Iconsax.graph,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: "Analytics",
            ),
            BottomNavigationBarItem(
              icon: Icon(
                Iconsax.wallet_2_copy,
                color: Theme.of(context).colorScheme.primary,
              ),
              activeIcon: Icon(
                Iconsax.wallet_2,
                color: Theme.of(context).colorScheme.primary,
              ),
              label: "Wallet",
            ),
          ],
        );
      },
    );
  }
}
