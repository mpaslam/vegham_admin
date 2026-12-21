import 'package:equatable/equatable.dart';

import '../../products/models/product_model.dart';
import '../models/owner_model.dart';

abstract class OwnerState extends Equatable {
  const OwnerState();

  @override
  List<Object?> get props => [];
}

class OwnerInitial extends OwnerState {
  const OwnerInitial();
}

class OwnerLoading extends OwnerState {
  const OwnerLoading();
}

class OwnerLoaded extends OwnerState {
  final List<OwnerModel> owners;
  final PaginationInfo pagination;
  final String searchQuery;
  final String selectedStatus;

  const OwnerLoaded({
    required this.owners,
    required this.pagination,
    this.searchQuery = '',
    this.selectedStatus = 'All Owners',
  });

  int get activeInPage => owners.where((o) => o.isActive).length;
  int get inactiveInPage => owners.where((o) => !o.isActive).length;
  int get approvedShopOwnersInPage =>
      owners.where((o) => o.shopStatus == 'Approved').length;

  @override
  List<Object?> get props => [owners, pagination, searchQuery, selectedStatus];
}

class OwnerDetailsLoaded extends OwnerLoaded {
  final OwnerModel selectedOwner;

  const OwnerDetailsLoaded({
    required super.owners,
    required super.pagination,
    required super.searchQuery,
    required super.selectedStatus,
    required this.selectedOwner,
  });

  @override
  List<Object?> get props => [...super.props, selectedOwner];
}

class OwnerActionLoading extends OwnerLoaded {
  final String actionOwnerId;

  const OwnerActionLoading({
    required super.owners,
    required super.pagination,
    required super.searchQuery,
    required super.selectedStatus,
    required this.actionOwnerId,
  });

  @override
  List<Object?> get props => [...super.props, actionOwnerId];
}

class OwnerActionSuccess extends OwnerLoaded {
  final String message;

  const OwnerActionSuccess({
    required super.owners,
    required super.pagination,
    required super.searchQuery,
    required super.selectedStatus,
    required this.message,
  });

  @override
  List<Object?> get props => [...super.props, message];
}

class OwnerFailure extends OwnerState {
  final String message;
  final bool isUnauthorized;
  final bool isForbidden;
  final OwnerLoaded? previousData;

  const OwnerFailure(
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
