import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_state.dart';
import 'dashboard_header.dart';
import 'dashboard_sidebar.dart';

class AdminScaffold extends StatelessWidget {
  final String headerTitle;
  final String headerSubtitle;
  final Widget body;

  const AdminScaffold({
    super.key,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.body,
  });

  static const _routes = [
    '/dashboard',
    '/shops',
    '/products',
    '/owners',
    '/settings',
  ];

  int _selectedIndex(String path) {
    if (path.startsWith('/shops')) return 1;
    if (path.startsWith('/products')) return 2;
    if (path.startsWith('/owners')) return 3;
    if (path.startsWith('/settings')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1024;
    final isTablet = width >= 600 && width < 1024;
    final isPhone = width < 600;
    final currentPath = GoRouterState.of(context).uri.path;
    final selectedIdx = _selectedIndex(currentPath);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: isDesktop
          ? null
          : const Drawer(width: 250, child: DashboardSidebar(isDrawer: true)),
      bottomNavigationBar: isPhone
          ? _MobileBottomNav(
              selectedIndex: selectedIdx,
              onDestinationSelected: (idx) => context.go(_routes[idx]),
            )
          : null,
      body: Builder(
        builder: (scaffoldContext) {
          return Row(
            children: [
              if (isDesktop)
                const DashboardSidebar()
              else if (isTablet)
                _TabletNavRail(
                  selectedIndex: selectedIdx,
                  onDestinationSelected: (idx) => context.go(_routes[idx]),
                ),
              Expanded(
                child: Column(
                  children: [
                    DashboardHeader(
                      title: headerTitle,
                      subtitle: headerSubtitle,
                      onMenuPressed: isDesktop
                          ? null
                          : () => Scaffold.of(scaffoldContext).openDrawer(),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(
                          isDesktop
                              ? 24
                              : isTablet
                              ? 20
                              : 14,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1400),
                            child: body,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TabletNavRail extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _TabletNavRail({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, dashState) {
        final pendingCount =
            dashState is DashboardLoaded ? dashState.stats.pendingShops : 0;

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.sidebarSurface,
            border: Border(right: BorderSide(color: AppColors.border)),
          ),
          child: NavigationRail(
            backgroundColor: AppColors.sidebarSurface,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            labelType: NavigationRailLabelType.all,
            indicatorColor: AppColors.lightGreen,
            selectedIconTheme: const IconThemeData(
              color: AppColors.neonGreen,
              size: 22,
            ),
            unselectedIconTheme: const IconThemeData(
              color: AppColors.secondaryText,
              size: 21,
            ),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelTextStyle: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 11,
            ),
            leading: Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 20),
              child: Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.neonGreen, AppColors.primaryGreen],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.eco_rounded,
                  color: Color(0xFF05130A),
                  size: 20,
                ),
              ),
            ),
            destinations: [
              const NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: Text('Dashboard'),
              ),
              NavigationRailDestination(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  backgroundColor: AppColors.rejected,
                  child: const Icon(Icons.storefront_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  backgroundColor: AppColors.rejected,
                  child: const Icon(Icons.storefront_rounded),
                ),
                label: const Text('Shops'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2_rounded),
                label: Text('Products'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people_alt_rounded),
                label: Text('Owners'),
              ),
              const NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: Text('Settings'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _MobileBottomNav({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, dashState) {
        final pendingCount =
            dashState is DashboardLoaded ? dashState.stats.pendingShops : 0;

        return Container(
          decoration: const BoxDecoration(
            color: AppColors.sidebarSurface,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: NavigationBar(
            height: 64,
            backgroundColor: AppColors.sidebarSurface,
            indicatorColor: AppColors.lightGreen,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined, color: AppColors.secondaryText),
                selectedIcon: Icon(
                  Icons.home_rounded,
                  color: AppColors.neonGreen,
                ),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  backgroundColor: AppColors.rejected,
                  child: const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.secondaryText,
                  ),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  backgroundColor: AppColors.rejected,
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: AppColors.neonGreen,
                  ),
                ),
                label: 'Shops',
              ),
              const NavigationDestination(
                icon: Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.secondaryText,
                ),
                selectedIcon: Icon(
                  Icons.inventory_2_rounded,
                  color: AppColors.neonGreen,
                ),
                label: 'Products',
              ),
              const NavigationDestination(
                icon: Icon(
                  Icons.people_outline,
                  color: AppColors.secondaryText,
                ),
                selectedIcon: Icon(
                  Icons.people_alt_rounded,
                  color: AppColors.neonGreen,
                ),
                label: 'Owners',
              ),
              const NavigationDestination(
                icon: Icon(
                  Icons.settings_outlined,
                  color: AppColors.secondaryText,
                ),
                selectedIcon: Icon(
                  Icons.settings_rounded,
                  color: AppColors.neonGreen,
                ),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
