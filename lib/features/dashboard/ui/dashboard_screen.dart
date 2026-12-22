import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../shops/bloc/shops_bloc.dart';
import '../../shops/bloc/shops_state.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../models/dashboard_stats.dart';
import '../widgets/admin_scaffold.dart';
import '../widgets/dashboard_hero_banner.dart';
import '../widgets/dashboard_stat_card.dart';
import '../widgets/featured_products_card.dart';
import '../widgets/platform_overview_chart.dart';
import '../widgets/quick_actions_card.dart';
import '../widgets/recent_activity_card.dart';
import '../widgets/recent_shops_table.dart';
import '../widgets/shop_approval_requests_card.dart';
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
      body: BlocListener<ShopsBloc, ShopsState>(
        listener: (context, shopsState) {
          if (shopsState is ShopActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(shopsState.message)),
            );
            context.read<DashboardBloc>().add(const DashboardStatsRefreshed());
          } else if (shopsState is ShopsFailure) {
            if (shopsState.isUnauthorized) {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(shopsState.message),
                  backgroundColor: AppColors.rejected,
                ),
              );
            }
          }
        },
        child: BlocConsumer<DashboardBloc, DashboardState>(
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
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
      ),
    );
  }

  Widget _buildContent(BuildContext context, DashboardStats stats) {
    final activeRate = stats.totalShops > 0
        ? ((stats.activeShops / stats.totalShops) * 100).round()
        : 0;
    final availableRate = stats.totalProducts > 0
        ? ((stats.availableProducts / stats.totalProducts) * 100).round()
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DashboardHeroBanner(stats: stats),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 16,
          runSpacing: 12,
          children: [
            const Text(
              'Dashboard Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryText,
              ),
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
                        size: 15,
                        color: AppColors.neonGreen,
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
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 1000
                ? 4
                : width >= 560
                ? 2
                : 1;
            final aspectRatio = columns == 1
                ? 2.8
                : columns == 2
                ? 2.35
                : 2.05;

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
                  icon: Icons.storefront_rounded,
                  color: AppColors.neonGreen,
                  trendText: '↑ $activeRate% active',
                  description: 'Registered on platform',
                  onTap: () => context.go('/shops'),
                ),
                DashboardStatCard(
                  title: 'Pending Shops',
                  value: '${stats.pendingShops}',
                  icon: Icons.pending_actions_rounded,
                  color: AppColors.pending,
                  trendText: stats.pendingShops > 0 ? 'Needs review' : 'Clear',
                  description: 'Awaiting verification',
                  onTap: () => context.go('/shops'),
                ),
                DashboardStatCard(
                  title: 'Approved Shops',
                  value: '${stats.approvedShops}',
                  icon: Icons.verified_rounded,
                  color: AppColors.infoBlue,
                  trendText: '${stats.activeShops} live',
                  description: 'Verified & approved',
                  onTap: () => context.go('/shops'),
                ),
                DashboardStatCard(
                  title: 'Total Products',
                  value: '${stats.totalProducts}',
                  icon: Icons.inventory_2_rounded,
                  color: AppColors.purple,
                  trendText: '$availableRate% in stock',
                  description: 'Listed across shops',
                  onTap: () => context.go('/products'),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 980) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: PlatformOverviewChart(stats: stats),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 4,
                    child: RecentActivityCard(stats: stats),
                  ),
                ],
              );
            }
            return Column(
              children: [
                PlatformOverviewChart(stats: stats),
                const SizedBox(height: 16),
                RecentActivityCard(stats: stats),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 1060) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 4,
                      child: ShopApprovalRequestsCard(
                        recentShops: stats.recentShops,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 4,
                      child: FeaturedProductsCard(stats: stats),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: QuickActionsCard(stats: stats),
                    ),
                  ],
                ),
              );
            }
            if (constraints.maxWidth >= 680) {
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ShopApprovalRequestsCard(
                          recentShops: stats.recentShops,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(child: FeaturedProductsCard(stats: stats)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  QuickActionsCard(stats: stats),
                ],
              );
            }
            return Column(
              children: [
                ShopApprovalRequestsCard(recentShops: stats.recentShops),
                const SizedBox(height: 16),
                FeaturedProductsCard(stats: stats),
                const SizedBox(height: 16),
                QuickActionsCard(stats: stats),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        const Text(
          'Shop Summary',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryText,
          ),
        ),
        const SizedBox(height: 12),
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
                : 2.3;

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
        const SizedBox(height: 24),
        RecentShopsTable(shops: stats.recentShops),
        const SizedBox(height: 16),
      ],
    );
  }
}
