import 'package:app/core/app_font.dart';
import 'package:app/routes/route.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:app/core/app_breakpoints.dart'; // 👇 IMPORT YOUR BREAKPOINTS CLASS HERE

@RoutePage()
class NavBarScreen extends StatelessWidget {
  const NavBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final double screenWidth = MediaQuery.sizeOf(context).width;

    // 👇 USING YOUR CLASS METHOD NOW!
    final bool isDesktop = AppBreakpoints.isDesktop(screenWidth);

    const List<PageRouteInfo> navigationRoutes = [
      DashboardRoute(),
      CategoriesRoute(),
      AnalyticsRoute(),
      WalletRoute(),
    ];

    // 💻 DESKTOP MONITOR VIEW (Using your breakpoint logic)
    if (isDesktop) {
      return AutoTabsRouter(
        routes: navigationRoutes,
        transitionBuilder: (context, child, animation) => FadeTransition(
          opacity: animation,
          child: child,
        ),
        builder: (context, child) {
          final tabsRouter = AutoTabsRouter.of(context);
          
          return Scaffold(
            backgroundColor: colors.surfaceContainer,
            body: Row(
              children: [
                // 👇 WRAP IN A SIZEDBOX TO RE-SIZE THE EXTENDED WIDTH 👇
                SizedBox(
                  width: 170.0, 
                  child: NavigationRail(
                    extended: true, 
                    labelType: null, 
                    selectedIndex: tabsRouter.activeIndex,
                    onDestinationSelected: tabsRouter.setActiveIndex,
                    backgroundColor: colors.surfaceContainer,
                    indicatorColor: Colors.transparent,
                    selectedIconTheme: IconThemeData(color: colors.primary),
                    unselectedIconTheme: IconThemeData(color: colors.onSurfaceVariant),
                    selectedLabelTextStyle: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                      color: colors.primary,
                    ),
                    unselectedLabelTextStyle: TextStyle(
                      fontFamily: AppFont.font,
                      fontSize: 14.0,
                      color: colors.onSurfaceVariant,
                    ),
                    destinations: const [
                      NavigationRailDestination(
                        icon: Icon(Iconsax.home_2_copy),
                        selectedIcon: Icon(Iconsax.home_2),
                        label: Text("Home"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Iconsax.category_2_copy),
                        selectedIcon: Icon(Iconsax.category_2),
                        label: Text("Categories"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Iconsax.graph_copy),
                        selectedIcon: Icon(Iconsax.graph),
                        label: Text("Analytics"),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Iconsax.wallet_2_copy),
                        selectedIcon: Icon(Iconsax.wallet_2),
                        label: Text("Wallet"),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: child,
                ),
              ],
            ),
          );
        },
      );
    }

    // 📱 MOBILE DEVICE VIEW
    return AutoTabsScaffold(
      routes: navigationRoutes,
      bottomNavigationBuilder: (context, tabsRouter) {
        return SizedBox(
          height: 95.0,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
            child: Container(
              color: colors.surfaceContainer,
              child: Theme(
                data: Theme.of(context).copyWith(
                  splashColor: colors.surfaceContainerHigh.withAlpha(60),
                  highlightColor: colors.surfaceContainerHigh,
                ),
                child: BottomNavigationBar(
                  currentIndex: tabsRouter.activeIndex,
                  onTap: tabsRouter.setActiveIndex,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  showUnselectedLabels: true,
                  showSelectedLabels: true,
                  selectedItemColor: colors.primary,
                  unselectedItemColor: colors.onSurfaceVariant,
                  elevation: 0,
                  selectedLabelStyle: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 14.0,
                  ),
                  unselectedLabelStyle: TextStyle(
                    fontFamily: AppFont.font,
                    fontSize: 14.0,
                  ),
                  items: [
                    BottomNavigationBarItem(
                      icon: Icon(
                        Iconsax.home_2_copy,
                        color: colors.onSurfaceVariant,
                      ),
                      activeIcon: Icon(Iconsax.home_2, color: colors.primary),
                      label: "Home",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(
                        Iconsax.category_2_copy,
                        color: colors.onSurfaceVariant,
                      ),
                      activeIcon: Icon(
                        Iconsax.category_2,
                        color: colors.primary,
                      ),
                      label: "Categories",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(
                        Iconsax.graph_copy,
                        color: colors.onSurfaceVariant,
                      ),
                      activeIcon: Icon(Iconsax.graph, color: colors.primary),
                      label: "Analytics",
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(
                        Iconsax.wallet_2_copy,
                        color: colors.onSurfaceVariant,
                      ),
                      activeIcon: Icon(Iconsax.wallet_2, color: colors.primary),
                      label: "Wallet",
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
