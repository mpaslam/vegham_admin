import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../models/dashboard_stats.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/recent_shops_table.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<DashboardBloc>();
    if (bloc.state is DashboardInitial) {
      bloc.add(const DashboardStatsRequested());
    } else {
      bloc.add(const DashboardStatsRefreshed());
    }
  }

  String _formattedToday() {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      headerTitle: 'Dashboard',
      headerSubtitle: 'Admin Panel / Dashboard Overview',
      body: BlocConsumer<DashboardBloc, DashboardState>(
        listener: (context, state) {
          if (state is DashboardFailure && state.isUnauthorized) {
            context.read<AuthBloc>().add(const AuthLogoutRequested());
          }
        },
        builder: (context, state) {
          if (state is DashboardLoading || state is DashboardInitial) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is DashboardFailure) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 42,
                    color: AppColors.rejected,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    state.message,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<DashboardBloc>().add(
                        const DashboardStatsRequested(),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final stats = (state as DashboardLoaded).stats;
          return _buildContent(context, stats);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dashboard Overview',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Monitor your delivery platform and manage your shops.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 16,
                        color: AppColors.darkGreen,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formattedToday(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    context.read<DashboardBloc>().add(
                      const DashboardStatsRefreshed(),
                    );
                  },
                  icon: const Icon(Icons.refresh, size: 17),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 1000
                ? 4
                : width >= 560
                ? 2
                : 1;
            final aspectRatio = columns == 1
                ? 2.2
                : columns == 2
                ? 1.9
                : 1.65;

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: aspectRatio,
              children: [
                DashboardStatCard(
                  title: 'Total Shops',
                  value: '${stats.totalShops}',
                  icon: Icons.storefront_outlined,
                  color: AppColors.infoBlue,
                  description: 'Registered on platform',
                ),
                DashboardStatCard(
                  title: 'Pending Shops',
                  value: '${stats.pendingShops}',
                  icon: Icons.pending_actions,
                  color: AppColors.pending,
                  description: 'Awaiting verification',
                ),
                DashboardStatCard(
                  title: 'Approved Shops',
                  value: '${stats.approvedShops}',
                  icon: Icons.verified_outlined,
                  color: AppColors.approved,
                  description: 'Verified & approved',
                ),
                DashboardStatCard(
                  title: 'Total Products',
                  value: '${stats.totalProducts}',
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.purple,
                  description: 'Listed across shops',
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        const Text(
          'Shop Summary',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 900
                ? 4
                : width >= 520
                ? 2
                : 1;
            final aspectRatio = columns == 1
                ? 3.2
                : columns == 2
                ? 2.6
                : 2.25;

            return GridView.count(
              crossAxisCount: columns,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: aspectRatio,
              children: [
                SummaryCard(
                  title: 'Active Shops',
                  value: '${stats.activeShops}',
                  icon: Icons.check_circle_outline,
                  accentColor: AppColors.approved,
                ),
                SummaryCard(
                  title: 'Inactive Shops',
                  value: '${stats.inactiveShops}',
                  icon: Icons.pause_circle_outline,
                  accentColor: AppColors.secondaryText,
                ),
                SummaryCard(
                  title: 'Rejected Shops',
                  value: '${stats.rejectedShops}',
                  icon: Icons.cancel_outlined,
                  accentColor: AppColors.rejected,
                ),
                SummaryCard(
                  title: 'Available Products',
                  value: '${stats.availableProducts}',
                  icon: Icons.shopping_bag_outlined,
                  accentColor: AppColors.infoBlue,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 28),
        RecentShopsTable(shops: stats.recentShops),
        const SizedBox(height: 16),
      ],
    );
  }
}
