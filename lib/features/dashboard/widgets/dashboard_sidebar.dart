import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_state.dart';

class DashboardSidebar extends StatelessWidget {
  final bool isDrawer;

  const DashboardSidebar({super.key, this.isDrawer = false});

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;

    return Material(
      color: AppColors.sidebarSurface,
      child: Container(
        width: 250,
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.neonGreen, AppColors.primaryGreen],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.neonGreen.withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: Color(0xFF05130A),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VEGHAM',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryText,
                              letterSpacing: 1.0,
                              height: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'DELIVERY',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.neonGreen,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Expanded(
                child: SingleChildScrollView(
                  child: BlocBuilder<DashboardBloc, DashboardState>(
                    builder: (context, dashState) {
                      final pendingCount = dashState is DashboardLoaded
                          ? dashState.stats.pendingShops
                          : 0;

                      return Column(
                        children: [
                          _menuItem(
                            context,
                            icon: Icons.home_rounded,
                            title: 'Dashboard',
                            route: '/dashboard',
                            selected:
                                currentPath == '/dashboard' ||
                                currentPath == '/',
                          ),
                          _menuItem(
                            context,
                            icon: Icons.storefront_rounded,
                            title: 'Shops',
                            route: '/shops',
                            selected: currentPath.startsWith('/shops'),
                            badgeCount: pendingCount,
                          ),
                          _menuItem(
                            context,
                            icon: Icons.inventory_2_rounded,
                            title: 'Products',
                            route: '/products',
                            selected: currentPath.startsWith('/products'),
                          ),
                          _menuItem(
                            context,
                            icon: Icons.people_alt_rounded,
                            title: 'Shop Owners',
                            route: '/owners',
                            selected: currentPath.startsWith('/owners'),
                          ),
                          _menuItem(
                            context,
                            icon: Icons.settings_rounded,
                            title: 'Settings',
                            route: '/settings',
                            selected: currentPath.startsWith('/settings'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF142E1D), Color(0xFF0E2115)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.borderBright),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Grow Together\nwith VEGHAM',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Fresh. Fast. Reliable.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 30,
                        child: ElevatedButton(
                          onPressed: () {
                            if (isDrawer) Navigator.of(context).pop();
                            context.go('/shops');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.neonGreen,
                            foregroundColor: const Color(0xFF05130A),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Manage Shops →'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  final user = state is AuthAuthenticated ? state.user : null;
                  final displayName = user?.name ?? 'Administrator';
                  final displaySubtitle = (user?.email.isNotEmpty ?? false)
                      ? user!.email
                      : 'Super Admin';

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 17,
                          backgroundColor: AppColors.lightGreen,
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.neonGreen,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                displaySubtitle,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.secondaryText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              _logoutItem(context),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 2, 18, 12),
                child: Text(
                  '© 2026 VEGHAM DELIVERY\nAll rights reserved.',
                  style: TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
    required bool selected,
    int badgeCount = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (isDrawer) {
            Navigator.of(context).pop();
          }
          context.go(route);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF1F422B), Color(0xFF152D1E)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? Border.all(color: AppColors.borderBright)
                : null,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? AppColors.neonGreen : AppColors.secondaryText,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.primaryText
                        : AppColors.secondaryText,
                  ),
                ),
              ),
              if (badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.rejected,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoutItem(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: ListTile(
        leading: const Icon(
          Icons.logout_outlined,
          color: AppColors.rejected,
          size: 19,
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.rejected,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        dense: true,
        onTap: () {
          if (isDrawer) {
            Navigator.of(context).pop();
          }
          context.read<AuthBloc>().add(const AuthLogoutRequested());
        },
      ),
    );
  }
}
