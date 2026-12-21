import 'package:equatable/equatable.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

class ProductsLoadRequested extends ProductEvent {
  final String search;
  final String availability;
  final String? category;
  final int page;
  final int limit;

  const ProductsLoadRequested({
    this.search = '',
    this.availability = 'All Products',
    this.category,
    this.page = 1,
    this.limit = 10,
  });

  @override
  List<Object?> get props => [search, availability, category, page, limit];
}

class ProductDetailsRequested extends ProductEvent {
  final String productId;

  const ProductDetailsRequested(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ProductAvailabilityUpdateRequested extends ProductEvent {
  final String productId;
  final bool isAvailable;

  const ProductAvailabilityUpdateRequested({
    required this.productId,
    required this.isAvailable,
  });

  @override
  List<Object?> get props => [productId, isAvailable];
}

class ProductDeleteRequested extends ProductEvent {
  final String productId;

  const ProductDeleteRequested(this.productId);

  @override
  List<Object?> get props => [productId];
}
