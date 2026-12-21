import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../dashboard/bloc/dashboard_bloc.dart';
import '../../dashboard/bloc/dashboard_event.dart';
import '../../dashboard/widgets/admin_scaffold.dart';
import '../../dashboard/widgets/shop_filter_tabs.dart';
import '../../dashboard/widgets/summary_card.dart';
import '../bloc/shops_bloc.dart';
import '../bloc/shops_event.dart';
import '../bloc/shops_state.dart';
import '../models/shop_model.dart';
import '../widgets/confirm_action_dialog.dart';
import '../widgets/shop_details_dialog.dart';
import '../widgets/shops_data_table.dart';

class ShopsScreen extends StatefulWidget {
  const ShopsScreen({super.key});

  @override
  State<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends State<ShopsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ShopsBloc>();
    if (bloc.state is ShopsInitial) {
      bloc.add(const ShopsRequested());
    } else {
      bloc.add(const ShopsRefreshed());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      headerTitle: 'Shops',
      headerSubtitle: 'Admin Panel / Shop Management',
      body: BlocConsumer<ShopsBloc, ShopsState>(
        listener: (context, state) {
          if (state is ShopActionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
            context.read<DashboardBloc>().add(const DashboardStatsRefreshed());
          } else if (state is ShopsFailure) {
            if (state.isUnauthorized) {
              context.read<AuthBloc>().add(const AuthLogoutRequested());
            } else if (state.previousData != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.rejected,
                  ),
                );
            }
          }
        },
        builder: (context, state) {
          if (state is ShopsLoading || state is ShopsInitial) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is ShopsFailure && state.previousData == null) {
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
                      context.read<ShopsBloc>().add(const ShopsRequested());
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final loadedState = state is ShopsLoaded
              ? state
              : (state as ShopsFailure).previousData!;
          final loadingShopId = state is ShopActionLoading
              ? state.actionShopId
              : null;

          return _buildContent(
            context,
            loadedState,
            loadingShopId: loadingShopId,
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ShopsLoaded state, {
    String? loadingShopId,
  }) {
    if (_searchController.text != state.searchQuery) {
      _searchController.value = TextEditingValue(
        text: state.searchQuery,
        selection: TextSelection.collapsed(offset: state.searchQuery.length),
      );
    }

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
                  'Shop Management',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Manage registered shops and review shop applications.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: loadingShopId != null
                  ? null
                  : () {
                      context.read<ShopsBloc>().add(const ShopsRefreshed());
                    },
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Refresh'),
            ),
          ],
        ),
        const SizedBox(height: 24),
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
                  title: 'Total Shops',
                  value: '${state.totalCount}',
                  icon: Icons.storefront_outlined,
                  accentColor: AppColors.infoBlue,
                ),
                SummaryCard(
                  title: 'Pending',
                  value: '${state.pendingCount}',
                  icon: Icons.pending_actions,
                  accentColor: AppColors.pending,
                ),
                SummaryCard(
                  title: 'Approved',
                  value: '${state.approvedCount}',
                  icon: Icons.verified_outlined,
                  accentColor: AppColors.approved,
                ),
                SummaryCard(
                  title: 'Rejected',
                  value: '${state.rejectedCount}',
                  icon: Icons.cancel_outlined,
                  accentColor: AppColors.rejected,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 760;
                  final searchField = TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search shops by name, owner or location...',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppColors.secondaryText,
                        size: 20,
                      ),
                      suffixIcon: state.searchQuery.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                context.read<ShopsBloc>().add(
                                  const ShopsSearchChanged(''),
                                );
                              },
                              icon: const Icon(
                                Icons.close,
                                color: AppColors.secondaryText,
                                size: 18,
                              ),
                              tooltip: 'Clear search',
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      context.read<ShopsBloc>().add(ShopsSearchChanged(value));
                    },
                  );

                  final filterTabs = ShopFilterTabs(
                    selectedStatus: state.selectedStatus,
                    onChanged: (status) {
                      context.read<ShopsBloc>().add(ShopsFilterChanged(status));
                    },
                  );

                  if (isWide) {
                    return Row(
                      children: [
                        Expanded(flex: 3, child: searchField),
                        const SizedBox(width: 16),
                        filterTabs,
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      searchField,
                      const SizedBox(height: 14),
                      filterTabs,
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              Text(
                'Shops (${state.filteredShops.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 16),
              ShopsDataTable(
                shops: state.filteredShops,
                loadingShopId: loadingShopId,
                onViewDetails: (shop) {
                  showDialog<void>(
                    context: context,
                    builder: (_) => ShopDetailsDialog(shop: shop),
                  );
                },
                onApprove: (shop) => _handleApprove(context, shop),
                onReject: (shop) => _handleReject(context, shop),
                onToggleActive: (shop) => _handleToggleActive(context, shop),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _handleApprove(BuildContext context, ShopModel shop) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: 'Approve Shop',
        message: 'Are you sure you want to approve "${shop.shopName}"?',
        confirmLabel: 'Approve',
        confirmColor: AppColors.approved,
      ),
    );

    if (result != null && context.mounted) {
      context.read<ShopsBloc>().add(ShopApproved(shop.id));
    }
  }

  Future<void> _handleReject(BuildContext context, ShopModel shop) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: 'Reject Shop',
        message: 'Please provide a reason for rejecting "${shop.shopName}".',
        confirmLabel: 'Reject',
        confirmColor: AppColors.rejected,
        requireReason: true,
        reasonHint: 'e.g., Missing trade license or invalid address',
      ),
    );

    if (reason != null && context.mounted) {
      context.read<ShopsBloc>().add(
        ShopRejected(shopId: shop.id, reason: reason),
      );
    }
  }

  Future<void> _handleToggleActive(BuildContext context, ShopModel shop) async {
    final nextActive = !shop.isActive;
    final actionLabel = nextActive ? 'Activate' : 'Deactivate';
    final result = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: '$actionLabel Shop',
        message:
            'Are you sure you want to ${actionLabel.toLowerCase()} "${shop.shopName}"?',
        confirmLabel: actionLabel,
        confirmColor: nextActive ? AppColors.approved : AppColors.pending,
      ),
    );

    if (result != null && context.mounted) {
      context.read<ShopsBloc>().add(
        ShopActiveStatusChanged(shopId: shop.id, isActive: nextActive),
      );
    }
  }
}
