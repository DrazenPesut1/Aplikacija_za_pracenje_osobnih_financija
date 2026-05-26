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
    final colors = Theme.of(context).colorScheme;

    return AutoTabsScaffold(
      routes: const [
        DashboardRoute(),
        CategoriesRoute(),
        AnalyticsRoute(),
        WalletRoute(),
      ],
      bottomNavigationBuilder: (context, tabsRouter) {
        return SizedBox(
          height:
              95.0,
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20.0),
              topRight: Radius.circular(20.0),
            ),
            child: Container(
              color: colors
                  .surfaceContainer,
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
                    fontSize:
                        14.0,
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
