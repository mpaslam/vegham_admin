import 'package:equatable/equatable.dart';

import '../models/shop_model.dart';

abstract class ShopsState extends Equatable {
  const ShopsState();

  @override
  List<Object?> get props => [];
}

class ShopsInitial extends ShopsState {
  const ShopsInitial();
}

class ShopsLoading extends ShopsState {
  const ShopsLoading();
}

class ShopsLoaded extends ShopsState {
  final List<ShopModel> allShops;
  final List<ShopModel> filteredShops;
  final String selectedStatus;
  final String searchQuery;

  const ShopsLoaded({
    required this.allShops,
    required this.filteredShops,
    this.selectedStatus = 'All',
    this.searchQuery = '',
  });

  int get totalCount => allShops.length;
  int get pendingCount => allShops.where((s) => s.isPending).length;
  int get approvedCount => allShops.where((s) => s.isApproved).length;
  int get rejectedCount => allShops.where((s) => s.isRejected).length;

  ShopsLoaded copyWith({
    List<ShopModel>? allShops,
    List<ShopModel>? filteredShops,
    String? selectedStatus,
    String? searchQuery,
  }) {
    return ShopsLoaded(
      allShops: allShops ?? this.allShops,
      filteredShops: filteredShops ?? this.filteredShops,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
    allShops,
    filteredShops,
    selectedStatus,
    searchQuery,
  ];
}

class ShopActionLoading extends ShopsLoaded {
  final String actionShopId;

  const ShopActionLoading({
    required super.allShops,
    required super.filteredShops,
    required super.selectedStatus,
    required super.searchQuery,
    required this.actionShopId,
  });

  @override
  List<Object?> get props => [...super.props, actionShopId];
}

class ShopActionSuccess extends ShopsLoaded {
  final String message;

  const ShopActionSuccess({
    required super.allShops,
    required super.filteredShops,
    required super.selectedStatus,
    required super.searchQuery,
    required this.message,
  });

  @override
  List<Object?> get props => [...super.props, message];
}

class ShopsFailure extends ShopsState {
  final String message;
  final bool isUnauthorized;
  final ShopsLoaded? previousData;

  const ShopsFailure(
    this.message, {
    this.isUnauthorized = false,
    this.previousData,
  });

  @override
  List<Object?> get props => [message, isUnauthorized, previousData];
}
