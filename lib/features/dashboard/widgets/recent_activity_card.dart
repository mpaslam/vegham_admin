import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../models/dashboard_stats.dart';

class _ActivityEntry {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _ActivityEntry({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });
}

class RecentActivityCard extends StatelessWidget {
  final DashboardStats stats;

  const RecentActivityCard({super.key, required this.stats});

  List<_ActivityEntry> _buildActivities() {
    final entries = <_ActivityEntry>[];

    for (final shop in stats.recentShops.take(4)) {
      if (shop.isPending) {
        entries.add(
          _ActivityEntry(
            icon: Icons.storefront_rounded,
            color: AppColors.neonGreen,
            title: 'New Shop Registered',
            subtitle: '${shop.shopName} • ${shop.formattedCreatedAt}',
          ),
        );
      } else if (shop.isApproved) {
        entries.add(
          _ActivityEntry(
            icon: Icons.verified_rounded,
            color: AppColors.infoBlue,
            title: 'Shop Approved',
            subtitle: '${shop.shopName} • ${shop.locationLabel}',
          ),
        );
      } else {
        entries.add(
          _ActivityEntry(
            icon: Icons.cancel_rounded,
            color: AppColors.rejected,
            title: 'Shop Rejected',
            subtitle: '${shop.shopName} • ${shop.locationLabel}',
          ),
        );
      }
    }

    for (final product in stats.topProducts.take(2)) {
      entries.add(
        _ActivityEntry(
          icon: Icons.inventory_2_rounded,
          color: AppColors.pending,
          title: 'Product Listed',
          subtitle: '${product.name} • ${product.shopName}',
        ),
      );
    }

    return entries.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final activities = _buildActivities();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.go('/shops'),
                child: const Text('View All →'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No recent platform activity.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),
            )
          else
            Column(
              children: activities.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      Container(
                        height: 36,
                        width: 36,
                        decoration: BoxDecoration(
                          color: entry.color.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: entry.color.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(
                          entry.icon,
                          color: entry.color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              entry.subtitle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
