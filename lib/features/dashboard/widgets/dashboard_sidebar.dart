import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_state.dart';

class DashboardSidebar extends StatelessWidget {
  final bool isDrawer;

  const DashboardSidebar({super.key, this.isDrawer = false});

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;

    return Material(
      color: AppColors.surface,
      child: Container(
        width: 250,
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Container(
                      height: 42,
                      width: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_shipping_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VEGHAM DELIVERY',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Admin Panel',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'MAIN MENU',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _menuItem(
                        context,
                        icon: Icons.dashboard_outlined,
                        title: 'Dashboard',
                        route: '/dashboard',
                        selected:
                            currentPath == '/dashboard' || currentPath == '/',
                      ),
                      _menuItem(
                        context,
                        icon: Icons.storefront_outlined,
                        title: 'Shops',
                        route: '/shops',
                        selected: currentPath.startsWith('/shops'),
                      ),
                      _menuItem(
                        context,
                        icon: Icons.inventory_2_outlined,
                        title: 'Products',
                        route: '/products',
                        selected: currentPath.startsWith('/products'),
                      ),
                      _menuItem(
                        context,
                        icon: Icons.people_outline,
                        title: 'Owners',
                        route: '/owners',
                        selected: currentPath.startsWith('/owners'),
                      ),
                      _menuItem(
                        context,
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        route: '/settings',
                        selected: currentPath.startsWith('/settings'),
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
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.lightGreen,
                          child: Icon(
                            Icons.person_outline,
                            color: AppColors.darkGreen,
                            size: 20,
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
              const SizedBox(height: 12),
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
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: ListTile(
        tileColor: selected ? AppColors.lightGreen : Colors.transparent,
        leading: Icon(
          icon,
          color: selected ? AppColors.darkGreen : AppColors.secondaryText,
          size: 21,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.darkGreen : AppColors.primaryText,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        dense: true,
        onTap: () {
          if (isDrawer) {
            Navigator.of(context).pop();
          }
          context.go(route);
        },
      ),
    );
  }

  Widget _logoutItem(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: const Icon(
          Icons.logout_outlined,
          color: AppColors.rejected,
          size: 20,
        ),
        title: const Text(
          'Logout',
          style: TextStyle(
            fontSize: 14,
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
