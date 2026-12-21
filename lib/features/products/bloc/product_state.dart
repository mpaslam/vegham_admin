import 'package:equatable/equatable.dart';

import '../models/product_model.dart';

abstract class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductLoaded extends ProductState {
  final List<ProductModel> products;
  final PaginationInfo pagination;
  final String searchQuery;
  final String selectedAvailability;
  final String? selectedCategory;

  const ProductLoaded({
    required this.products,
    required this.pagination,
    this.searchQuery = '',
    this.selectedAvailability = 'All Products',
    this.selectedCategory,
  });

  int get availableInPage => products.where((p) => p.isAvailable).length;
  int get unavailableInPage => products.where((p) => !p.isAvailable).length;

  @override
  List<Object?> get props => [
    products,
    pagination,
    searchQuery,
    selectedAvailability,
    selectedCategory,
  ];
}

class ProductDetailsLoaded extends ProductLoaded {
  final ProductModel selectedProduct;

  const ProductDetailsLoaded({
    required super.products,
    required super.pagination,
    required super.searchQuery,
    required super.selectedAvailability,
    required super.selectedCategory,
    required this.selectedProduct,
  });

  @override
  List<Object?> get props => [...super.props, selectedProduct];
}

class ProductActionLoading extends ProductLoaded {
  final String actionProductId;

  const ProductActionLoading({
    required super.products,
    required super.pagination,
    required super.searchQuery,
    required super.selectedAvailability,
    required super.selectedCategory,
    required this.actionProductId,
  });

  @override
  List<Object?> get props => [...super.props, actionProductId];
}

class ProductActionSuccess extends ProductLoaded {
  final String message;

  const ProductActionSuccess({
    required super.products,
    required super.pagination,
    required super.searchQuery,
    required super.selectedAvailability,
    required super.selectedCategory,
    required this.message,
  });

  @override
  List<Object?> get props => [...super.props, message];
}

class ProductFailure extends ProductState {
  final String message;
  final bool isUnauthorized;
  final bool isForbidden;
  final ProductLoaded? previousData;

  const ProductFailure(
    this.message, {
    this.isUnauthorized = false,
    this.isForbidden = false,
    this.previousData,
  });

  @override
  List<Object?> get props => [
    message,
    isUnauthorized,
    isForbidden,
    previousData,
  ];
}
