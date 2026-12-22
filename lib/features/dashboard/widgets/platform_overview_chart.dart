import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/dashboard_stats.dart';

enum _ChartFilter { all, shops, products }

class _ChartMetric {
  final String label;
  final int value;
  final String detail;
  final Color color;

  const _ChartMetric({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });
}

class PlatformOverviewChart extends StatefulWidget {
  final DashboardStats stats;

  const PlatformOverviewChart({super.key, required this.stats});

  @override
  State<PlatformOverviewChart> createState() => _PlatformOverviewChartState();
}

class _PlatformOverviewChartState extends State<PlatformOverviewChart> {
  _ChartFilter _filter = _ChartFilter.all;
  int? _hoveredIndex;
  int _selectedIndex = 0;

  List<_ChartMetric> _buildMetrics() {
    final s = widget.stats;
    switch (_filter) {
      case _ChartFilter.all:
        return [
          _ChartMetric(
            label: 'Total Shops',
            value: s.totalShops,
            detail: 'Registered Shops',
            color: AppColors.neonGreen,
          ),
          _ChartMetric(
            label: 'Approved',
            value: s.approvedShops,
            detail: 'Verified Shops',
            color: AppColors.primaryGreen,
          ),
          _ChartMetric(
            label: 'Active',
            value: s.activeShops,
            detail: 'Live & Selling',
            color: AppColors.infoBlue,
          ),
          _ChartMetric(
            label: 'Pending',
            value: s.pendingShops,
            detail: 'Awaiting Review',
            color: AppColors.pending,
          ),
          _ChartMetric(
            label: 'Products',
            value: s.totalProducts,
            detail: 'Total Catalog Items',
            color: AppColors.purple,
          ),
          _ChartMetric(
            label: 'Available',
            value: s.availableProducts,
            detail: 'In-Stock Products',
            color: AppColors.neonGreen,
          ),
        ];
      case _ChartFilter.shops:
        return [
          _ChartMetric(
            label: 'Total',
            value: s.totalShops,
            detail: 'All Shops',
            color: AppColors.neonGreen,
          ),
          _ChartMetric(
            label: 'Approved',
            value: s.approvedShops,
            detail: 'Approved Shops',
            color: AppColors.primaryGreen,
          ),
          _ChartMetric(
            label: 'Active',
            value: s.activeShops,
            detail: 'Active Shops',
            color: AppColors.infoBlue,
          ),
          _ChartMetric(
            label: 'Pending',
            value: s.pendingShops,
            detail: 'Pending Review',
            color: AppColors.pending,
          ),
          _ChartMetric(
            label: 'Inactive',
            value: s.inactiveShops,
            detail: 'Paused Shops',
            color: AppColors.secondaryText,
          ),
          _ChartMetric(
            label: 'Rejected',
            value: s.rejectedShops,
            detail: 'Rejected Shops',
            color: AppColors.rejected,
          ),
        ];
      case _ChartFilter.products:
        return [
          _ChartMetric(
            label: 'Total',
            value: s.totalProducts,
            detail: 'Total Products',
            color: AppColors.neonGreen,
          ),
          _ChartMetric(
            label: 'Available',
            value: s.availableProducts,
            detail: 'Available for Order',
            color: AppColors.primaryGreen,
          ),
          _ChartMetric(
            label: 'Unavailable',
            value: s.unavailableProducts,
            detail: 'Out of Stock / Hidden',
            color: AppColors.rejected,
          ),
          _ChartMetric(
            label: 'Active Shops',
            value: s.activeShops,
            detail: 'Shops with Live Catalog',
            color: AppColors.infoBlue,
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _buildMetrics();
    final activeIndex = (_hoveredIndex ?? _selectedIndex).clamp(
      0,
      metrics.length - 1,
    );
    final activeMetric = metrics[activeIndex];
    final maxVal = metrics.fold<int>(0, (m, e) => math.max(m, e.value));
    final step = math.max(1, (maxVal / 4).ceil());
    final axisMax = step * 4;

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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        color: AppColors.neonGreen,
                        size: 22,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Platform Overview',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: activeMetric.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${activeMetric.detail}: ${activeMetric.value}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _filterPill('All Metrics', _ChartFilter.all),
                    _filterPill('Shops', _ChartFilter.shops),
                    _filterPill('Products', _ChartFilter.products),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 210,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Y-axis scale
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 28),
                  child: SizedBox(
                    width: 30,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(5, (i) {
                        final tickValue = axisMax - (i * step);
                        return Text(
                          '$tickValue',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.secondaryText,
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Bars + Horizontal Grid Lines
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        top: 24,
                        bottom: 28,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(5, (_) {
                            return Container(
                              height: 1,
                              color: AppColors.border.withValues(alpha: 0.65),
                            );
                          }),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(metrics.length, (index) {
                          final metric = metrics[index];
                          final isActive = index == activeIndex;
                          final ratio = axisMax > 0
                              ? (metric.value / axisMax).clamp(0.0, 1.0)
                              : 0.0;

                          return Expanded(
                            child: MouseRegion(
                              onEnter: (_) =>
                                  setState(() => _hoveredIndex = index),
                              onExit: (_) =>
                                  setState(() => _hoveredIndex = null),
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () =>
                                    setState(() => _selectedIndex = index),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${metric.value}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: isActive
                                              ? FontWeight.bold
                                              : FontWeight.w600,
                                          color: isActive
                                              ? AppColors.primaryText
                                              : AppColors.secondaryText,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Expanded(
                                        child: LayoutBuilder(
                                          builder: (context, barConstraints) {
                                            final maxBarHeight =
                                                barConstraints.maxHeight;
                                            final barHeight = metric.value == 0
                                                ? 4.0
                                                : math.max(
                                                    10.0,
                                                    maxBarHeight * ratio,
                                                  );

                                            return Stack(
                                              alignment: Alignment.bottomCenter,
                                              children: [
                                                // Subtle background track
                                                Container(
                                                  width: 34,
                                                  height: maxBarHeight,
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .surfaceElevated
                                                        .withValues(
                                                          alpha: 0.35,
                                                        ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                ),
                                                // Glowing value bar
                                                AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 260,
                                                  ),
                                                  curve: Curves.easeOutCubic,
                                                  width: 34,
                                                  height: barHeight,
                                                  decoration: BoxDecoration(
                                                    gradient: LinearGradient(
                                                      colors: [
                                                        metric.color,
                                                        metric.color.withValues(
                                                          alpha: 0.35,
                                                        ),
                                                      ],
                                                      begin:
                                                          Alignment.topCenter,
                                                      end: Alignment
                                                          .bottomCenter,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                    border: isActive
                                                        ? Border.all(
                                                            color: Colors.white
                                                                .withValues(
                                                                  alpha: 0.65,
                                                                ),
                                                            width: 1.2,
                                                          )
                                                        : null,
                                                    boxShadow: isActive
                                                        ? [
                                                            BoxShadow(
                                                              color: metric
                                                                  .color
                                                                  .withValues(
                                                                    alpha: 0.38,
                                                                  ),
                                                              blurRadius: 14,
                                                              offset:
                                                                  const Offset(
                                                                    0,
                                                                    4,
                                                                  ),
                                                            ),
                                                          ]
                                                        : null,
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      SizedBox(
                                        height: 20,
                                        child: Text(
                                          metric.label,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: isActive
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                            color: isActive
                                                ? metric.color
                                                : AppColors.secondaryText,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterPill(String label, _ChartFilter filter) {
    final selected = _filter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filter = filter;
          _selectedIndex = 0;
          _hoveredIndex = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.neonGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? const Color(0xFF05130A)
                : AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}
