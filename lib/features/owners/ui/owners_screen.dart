import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../dashboard/widgets/admin_scaffold.dart';
import '../../shops/widgets/confirm_action_dialog.dart';
import '../bloc/owner_bloc.dart';
import '../bloc/owner_event.dart';
import '../bloc/owner_state.dart';
import '../models/owner_model.dart';
import '../widgets/owner_details_dialog.dart';
import '../widgets/owner_filter_bar.dart';
import '../widgets/owner_search_field.dart';
import '../widgets/owner_stat_card.dart';
import '../widgets/owners_table.dart';

class OwnersScreen extends StatefulWidget {
  const OwnersScreen({super.key});

  @override
  State<OwnersScreen> createState() => _OwnersScreenState();
}

class _OwnersScreenState extends State<OwnersScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    context.read<OwnerBloc>().add(const OwnersLoadRequested());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadOwners({
    required String search,
    required String status,
    int page = 1,
  }) {
    context.read<OwnerBloc>().add(
      OwnersLoadRequested(search: search, status: status, page: page),
    );
  }

  void _onSearchChanged(String value, OwnerLoaded state) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _loadOwners(search: value, status: state.selectedStatus, page: 1);
    });
  }

  void _handleViewShop(OwnerModel owner) {
    if (!owner.hasShop) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('No shop is associated with ${owner.name}.'),
            duration: const Duration(seconds: 2),
          ),
        );
      return;
    }
    context.go('/shops');
  }

  Future<void> _handleToggleAccountStatus(OwnerModel owner) async {
    final nextActive = !owner.isActive;
    final actionLabel = nextActive ? 'Activate' : 'Deactivate';

    final result = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: '$actionLabel Owner Account',
        message:
            'Are you sure you want to ${actionLabel.toLowerCase()} "${owner.name}"\'s account?',
        confirmLabel: actionLabel,
        confirmColor: nextActive ? AppColors.approved : AppColors.rejected,
      ),
    );

    if (result != null && mounted) {
      context.read<OwnerBloc>().add(
        OwnerStatusUpdateRequested(ownerId: owner.id, isActive: nextActive),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      headerTitle: 'Owners',
      headerSubtitle: 'Admin Panel / Owners Management',
      body: BlocConsumer<OwnerBloc, OwnerState>(
        listener: (context, state) {
          if (state is OwnerDetailsLoaded) {
            final owner = state.selectedOwner;
            showDialog<void>(
              context: context,
              builder: (_) => OwnerDetailsDialog(
                owner: owner,
                onViewShop: owner.hasShop ? () => _handleViewShop(owner) : null,
              ),
            );
          } else if (state is OwnerActionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is OwnerFailure) {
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
          if (state is OwnerLoading || state is OwnerInitial) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is OwnerFailure && state.previousData == null) {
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
                      context.read<OwnerBloc>().add(
                        const OwnersLoadRequested(),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final loadedState = state is OwnerLoaded
              ? state
              : (state as OwnerFailure).previousData!;
          final loadingOwnerId = state is OwnerActionLoading
              ? state.actionOwnerId
              : null;

          return _buildContent(
            context,
            loadedState,
            loadingOwnerId: loadingOwnerId,
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    OwnerLoaded state, {
    String? loadingOwnerId,
  }) {
    final hasActiveFilters =
        state.searchQuery.trim().isNotEmpty ||
        state.selectedStatus != 'All Owners';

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
                  'Owners Management',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Manage registered shop owners and monitor their accounts.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: loadingOwnerId != null
                  ? null
                  : () => _loadOwners(
                      search: state.searchQuery,
                      status: state.selectedStatus,
                      page: state.pagination.page,
                    ),
              icon: const Icon(Icons.refresh, size: 17),
              label: const Text('Refresh'),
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
                OwnerStatCard(
                  title: 'Matching Owners',
                  value: '${state.pagination.total}',
                  icon: Icons.people_outline,
                  color: AppColors.infoBlue,
                  description: 'Total matching current filters',
                ),
                OwnerStatCard(
                  title: 'Active (Page)',
                  value: '${state.activeInPage}',
                  icon: Icons.verified_user_outlined,
                  color: AppColors.approved,
                  description: 'Active on page ${state.pagination.page}',
                ),
                OwnerStatCard(
                  title: 'Inactive (Page)',
                  value: '${state.inactiveInPage}',
                  icon: Icons.person_off_outlined,
                  color: AppColors.rejected,
                  description: 'Inactive on page ${state.pagination.page}',
                ),
                OwnerStatCard(
                  title: 'Approved Shops (Page)',
                  value: '${state.approvedShopOwnersInPage}',
                  icon: Icons.storefront_outlined,
                  color: AppColors.purple,
                  description: 'Owners with approved shops',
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
                  final searchField = OwnerSearchField(
                    controller: _searchController,
                    onChanged: (value) => _onSearchChanged(value, state),
                    onClear: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      _loadOwners(
                        search: '',
                        status: state.selectedStatus,
                        page: 1,
                      );
                    },
                  );

                  final filterBar = OwnerFilterBar(
                    selectedStatus: state.selectedStatus,
                    onStatusChanged: (status) {
                      _loadOwners(
                        search: _searchController.text,
                        status: status,
                        page: 1,
                      );
                    },
                    onClearFilters: () {
                      _searchDebounce?.cancel();
                      _searchController.clear();
                      _loadOwners(search: '', status: 'All Owners', page: 1);
                    },
                    hasActiveFilters: hasActiveFilters,
                  );

                  if (isWide) {
                    return Row(
                      children: [
                        Expanded(flex: 3, child: searchField),
                        const SizedBox(width: 16),
                        Flexible(flex: 2, child: filterBar),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      searchField,
                      const SizedBox(height: 14),
                      filterBar,
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              Text(
                'Owners (${state.owners.length} of ${state.pagination.total})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 16),
              OwnersTable(
                owners: state.owners,
                loadingOwnerId: loadingOwnerId,
                onViewDetails: (owner) {
                  context.read<OwnerBloc>().add(
                    OwnerDetailsRequested(owner.id),
                  );
                },
                onViewShop: _handleViewShop,
                onToggleAccountStatus: _handleToggleAccountStatus,
              ),
              if (state.pagination.totalPages > 1) ...[
                const SizedBox(height: 18),
                const Divider(height: 1),
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    Text(
                      'Page ${state.pagination.page} of ${state.pagination.totalPages}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton.icon(
                          onPressed:
                              state.pagination.hasPrevPage &&
                                  loadingOwnerId == null
                              ? () => _loadOwners(
                                  search: state.searchQuery,
                                  status: state.selectedStatus,
                                  page: state.pagination.page - 1,
                                )
                              : null,
                          icon: const Icon(Icons.chevron_left, size: 18),
                          label: const Text('Previous'),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed:
                              state.pagination.hasNextPage &&
                                  loadingOwnerId == null
                              ? () => _loadOwners(
                                  search: state.searchQuery,
                                  status: state.selectedStatus,
                                  page: state.pagination.page + 1,
                                )
                              : null,
                          icon: const Icon(Icons.chevron_right, size: 18),
                          label: const Text('Next'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
