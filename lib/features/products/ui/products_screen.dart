import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_theme.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../dashboard/widgets/admin_scaffold.dart';
import '../../shops/widgets/confirm_action_dialog.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../models/product_model.dart';
import '../repository/product_repository.dart';
import '../widgets/product_details_dialog.dart';
import '../widgets/product_filter_bar.dart';
import '../widgets/product_search_field.dart';
import '../widgets/product_stat_card.dart';
import '../widgets/products_table.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    context.read<ProductBloc>().add(const ProductsLoadRequested());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _loadProducts({
    required String search,
    required String availability,
    required String? category,
    int page = 1,
  }) {
    context.read<ProductBloc>().add(
      ProductsLoadRequested(
        search: search,
        availability: availability,
        category: category,
        page: page,
      ),
    );
  }

  void _onSearchChanged(String value, ProductLoaded state) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _loadProducts(
        search: value,
        availability: state.selectedAvailability,
        category: state.selectedCategory,
        page: 1,
      );
    });
  }

  Future<void> _handleToggleAvailability(ProductModel product) async {
    final nextAvailable = !product.isAvailable;
    final nextLabel = nextAvailable ? 'Available' : 'Unavailable';

    final result = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: 'Change Product Availability',
        message:
            'Mark "${product.name}" from ${product.shopName} as $nextLabel?',
        confirmLabel: 'Mark $nextLabel',
        confirmColor: nextAvailable ? AppColors.approved : AppColors.pending,
      ),
    );

    if (result != null && mounted) {
      context.read<ProductBloc>().add(
        ProductAvailabilityUpdateRequested(
          productId: product.id,
          isAvailable: nextAvailable,
        ),
      );
    }
  }

  Future<void> _handleDelete(ProductModel product) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => ConfirmActionDialog(
        title: 'Delete Product',
        message:
            'Are you sure you want to permanently delete "${product.name}" from ${product.shopName}? This action cannot be undone.',
        confirmLabel: 'Delete',
        confirmColor: AppColors.rejected,
      ),
    );

    if (result != null && mounted) {
      context.read<ProductBloc>().add(ProductDeleteRequested(product.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      headerTitle: 'Products',
      headerSubtitle: 'Admin Panel / Products Management',
      body: BlocConsumer<ProductBloc, ProductState>(
        listener: (context, state) {
          if (state is ProductDetailsLoaded) {
            showDialog<void>(
              context: context,
              builder: (_) =>
                  ProductDetailsDialog(product: state.selectedProduct),
            );
          } else if (state is ProductActionSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is ProductFailure) {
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
          if (state is ProductLoading || state is ProductInitial) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (state is ProductFailure && state.previousData == null) {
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
                      context.read<ProductBloc>().add(
                        const ProductsLoadRequested(),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final loadedState = state is ProductLoaded
              ? state
              : (state as ProductFailure).previousData!;
          final loadingProductId = state is ProductActionLoading
              ? state.actionProductId
              : null;

          return _buildContent(
            context,
            loadedState,
            loadingProductId: loadingProductId,
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ProductLoaded state, {
    String? loadingProductId,
  }) {
    final hasActiveFilters =
        state.searchQuery.trim().isNotEmpty ||
        state.selectedAvailability != 'All Products' ||
        state.selectedCategory != null;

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
                  'Products Management',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryText,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Manage products listed by registered shops across VEGHAM DELIVERY.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: loadingProductId != null
                  ? null
                  : () => _loadProducts(
                      search: state.searchQuery,
                      availability: state.selectedAvailability,
                      category: state.selectedCategory,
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
                ProductStatCard(
                  title: 'Matching Products',
                  value: '${state.pagination.total}',
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.infoBlue,
                  description: 'Total matching current filters',
                ),
                ProductStatCard(
                  title: 'Available (Page)',
                  value: '${state.availableInPage}',
                  icon: Icons.check_circle_outline,
                  color: AppColors.approved,
                  description: 'Available on page ${state.pagination.page}',
                ),
                ProductStatCard(
                  title: 'Unavailable (Page)',
                  value: '${state.unavailableInPage}',
                  icon: Icons.remove_shopping_cart_outlined,
                  color: AppColors.rejected,
                  description: 'Unavailable on page ${state.pagination.page}',
                ),
                ProductStatCard(
                  title: 'Total Categories',
                  value: '${ProductRepository.categories.length}',
                  icon: Icons.category_outlined,
                  color: AppColors.purple,
                  description: 'Supported product categories',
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
              ProductSearchField(
                controller: _searchController,
                onChanged: (value) => _onSearchChanged(value, state),
                onClear: () {
                  _searchDebounce?.cancel();
                  _searchController.clear();
                  _loadProducts(
                    search: '',
                    availability: state.selectedAvailability,
                    category: state.selectedCategory,
                    page: 1,
                  );
                },
              ),
              const SizedBox(height: 16),
              ProductFilterBar(
                selectedAvailability: state.selectedAvailability,
                selectedCategory: state.selectedCategory,
                onAvailabilityChanged: (value) {
                  _loadProducts(
                    search: _searchController.text,
                    availability: value,
                    category: state.selectedCategory,
                    page: 1,
                  );
                },
                onCategoryChanged: (value) {
                  _loadProducts(
                    search: _searchController.text,
                    availability: state.selectedAvailability,
                    category: value,
                    page: 1,
                  );
                },
                onClearFilters: () {
                  _searchDebounce?.cancel();
                  _searchController.clear();
                  _loadProducts(
                    search: '',
                    availability: 'All Products',
                    category: null,
                    page: 1,
                  );
                },
                hasActiveFilters: hasActiveFilters,
              ),
              const SizedBox(height: 22),
              Text(
                'Products (${state.products.length} of ${state.pagination.total})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 16),
              ProductsTable(
                products: state.products,
                loadingProductId: loadingProductId,
                onViewDetails: (product) {
                  context.read<ProductBloc>().add(
                    ProductDetailsRequested(product.id),
                  );
                },
                onToggleAvailability: _handleToggleAvailability,
                onDelete: _handleDelete,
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
                                  loadingProductId == null
                              ? () => _loadProducts(
                                  search: state.searchQuery,
                                  availability: state.selectedAvailability,
                                  category: state.selectedCategory,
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
                                  loadingProductId == null
                              ? () => _loadProducts(
                                  search: state.searchQuery,
                                  availability: state.selectedAvailability,
                                  category: state.selectedCategory,
                                  page: state.pagination.page + 1,
                                )
                              : null,
                          icon: const Text('Next'),
                          label: const Icon(Icons.chevron_right, size: 18),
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
