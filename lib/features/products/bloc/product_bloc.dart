import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../models/product_model.dart';
import '../repository/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository repository;

  ProductBloc({required this.repository}) : super(const ProductInitial()) {
    on<ProductsLoadRequested>(_onLoadRequested);
    on<ProductDetailsRequested>(_onDetailsRequested);
    on<ProductAvailabilityUpdateRequested>(_onAvailabilityUpdateRequested);
    on<ProductDeleteRequested>(_onDeleteRequested);
  }

  ProductLoaded? get _currentLoaded {
    final current = state;
    if (current is ProductLoaded) return current;
    if (current is ProductFailure) return current.previousData;
    return null;
  }

  String? _mapAvailabilityParam(String label) {
    switch (label) {
      case 'Available':
        return 'available';
      case 'Unavailable':
        return 'unavailable';
      default:
        return null;
    }
  }

  Future<void> _onLoadRequested(
    ProductsLoadRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    try {
      final result = await repository.getProducts(
        search: event.search,
        availability: _mapAvailabilityParam(event.availability),
        category: event.category,
        page: event.page,
        limit: event.limit,
      );
      emit(
        ProductLoaded(
          products: result.products,
          pagination: result.pagination,
          searchQuery: event.search,
          selectedAvailability: event.availability,
          selectedCategory: event.category,
        ),
      );
    } on ApiException catch (e) {
      emit(
        ProductFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          isForbidden: e.statusCode == 403,
        ),
      );
    } catch (_) {
      emit(const ProductFailure('Failed to load products.'));
    }
  }

  Future<void> _onDetailsRequested(
    ProductDetailsRequested event,
    Emitter<ProductState> emit,
  ) async {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      ProductActionLoading(
        products: prev.products,
        pagination: prev.pagination,
        searchQuery: prev.searchQuery,
        selectedAvailability: prev.selectedAvailability,
        selectedCategory: prev.selectedCategory,
        actionProductId: event.productId,
      ),
    );

    try {
      final product = await repository.getProductById(event.productId);
      emit(
        ProductDetailsLoaded(
          products: prev.products,
          pagination: prev.pagination,
          searchQuery: prev.searchQuery,
          selectedAvailability: prev.selectedAvailability,
          selectedCategory: prev.selectedCategory,
          selectedProduct: product,
        ),
      );
    } on ApiException catch (e) {
      emit(
        ProductFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          isForbidden: e.statusCode == 403,
          previousData: prev,
        ),
      );
    } catch (_) {
      emit(
        ProductFailure('Failed to load product details.', previousData: prev),
      );
    }
  }

  Future<void> _onAvailabilityUpdateRequested(
    ProductAvailabilityUpdateRequested event,
    Emitter<ProductState> emit,
  ) async {
    await _performMutation(
      emit,
      productId: event.productId,
      action: () => repository.updateProductAvailability(
        productId: event.productId,
        isAvailable: event.isAvailable,
      ),
      successMessage: event.isAvailable
          ? 'Product marked as Available.'
          : 'Product marked as Unavailable.',
    );
  }

  Future<void> _onDeleteRequested(
    ProductDeleteRequested event,
    Emitter<ProductState> emit,
  ) async {
    await _performMutation(
      emit,
      productId: event.productId,
      action: () => repository.deleteProduct(event.productId),
      successMessage: 'Product deleted successfully.',
    );
  }

  Future<void> _performMutation(
    Emitter<ProductState> emit, {
    required String productId,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      ProductActionLoading(
        products: prev.products,
        pagination: prev.pagination,
        searchQuery: prev.searchQuery,
        selectedAvailability: prev.selectedAvailability,
        selectedCategory: prev.selectedCategory,
        actionProductId: productId,
      ),
    );

    try {
      await action();

      var targetPage = prev.pagination.page;
      ProductsPageResult result = await repository.getProducts(
        search: prev.searchQuery,
        availability: _mapAvailabilityParam(prev.selectedAvailability),
        category: prev.selectedCategory,
        page: targetPage,
        limit: prev.pagination.limit,
      );

      // If deleting the last item on a page > 1, step back one page
      if (result.products.isEmpty && targetPage > 1) {
        targetPage -= 1;
        result = await repository.getProducts(
          search: prev.searchQuery,
          availability: _mapAvailabilityParam(prev.selectedAvailability),
          category: prev.selectedCategory,
          page: targetPage,
          limit: prev.pagination.limit,
        );
      }

      emit(
        ProductActionSuccess(
          products: result.products,
          pagination: result.pagination,
          searchQuery: prev.searchQuery,
          selectedAvailability: prev.selectedAvailability,
          selectedCategory: prev.selectedCategory,
          message: successMessage,
        ),
      );
    } on ApiException catch (e) {
      emit(
        ProductFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          isForbidden: e.statusCode == 403,
          previousData: prev,
        ),
      );
    } catch (_) {
      emit(
        ProductFailure('Action failed. Please try again.', previousData: prev),
      );
    }
  }
}
