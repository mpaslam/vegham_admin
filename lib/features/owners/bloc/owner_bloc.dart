import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../models/owner_model.dart';
import '../repository/owner_repository.dart';
import 'owner_event.dart';
import 'owner_state.dart';

class OwnerBloc extends Bloc<OwnerEvent, OwnerState> {
  final OwnerRepository repository;

  OwnerBloc({required this.repository}) : super(const OwnerInitial()) {
    on<OwnersLoadRequested>(_onLoadRequested);
    on<OwnerDetailsRequested>(_onDetailsRequested);
    on<OwnerStatusUpdateRequested>(_onStatusUpdateRequested);
  }

  OwnerLoaded? get _currentLoaded {
    final current = state;
    if (current is OwnerLoaded) return current;
    if (current is OwnerFailure) return current.previousData;
    return null;
  }

  String? _mapStatusParam(String label) {
    switch (label) {
      case 'Active':
        return 'active';
      case 'Inactive':
        return 'inactive';
      default:
        return null;
    }
  }

  Future<void> _onLoadRequested(
    OwnersLoadRequested event,
    Emitter<OwnerState> emit,
  ) async {
    emit(const OwnerLoading());
    try {
      final result = await repository.getOwners(
        search: event.search,
        status: _mapStatusParam(event.status),
        page: event.page,
        limit: event.limit,
      );
      emit(
        OwnerLoaded(
          owners: result.owners,
          pagination: result.pagination,
          searchQuery: event.search,
          selectedStatus: event.status,
        ),
      );
    } on ApiException catch (e) {
      emit(
        OwnerFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          isForbidden: e.statusCode == 403,
        ),
      );
    } catch (_) {
      emit(const OwnerFailure('Failed to load owners.'));
    }
  }

  Future<void> _onDetailsRequested(
    OwnerDetailsRequested event,
    Emitter<OwnerState> emit,
  ) async {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      OwnerActionLoading(
        owners: prev.owners,
        pagination: prev.pagination,
        searchQuery: prev.searchQuery,
        selectedStatus: prev.selectedStatus,
        actionOwnerId: event.ownerId,
      ),
    );

    try {
      final owner = await repository.getOwnerById(event.ownerId);
      emit(
        OwnerDetailsLoaded(
          owners: prev.owners,
          pagination: prev.pagination,
          searchQuery: prev.searchQuery,
          selectedStatus: prev.selectedStatus,
          selectedOwner: owner,
        ),
      );
    } on ApiException catch (e) {
      emit(
        OwnerFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          isForbidden: e.statusCode == 403,
          previousData: prev,
        ),
      );
    } catch (_) {
      emit(OwnerFailure('Failed to load owner details.', previousData: prev));
    }
  }

  Future<void> _onStatusUpdateRequested(
    OwnerStatusUpdateRequested event,
    Emitter<OwnerState> emit,
  ) async {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      OwnerActionLoading(
        owners: prev.owners,
        pagination: prev.pagination,
        searchQuery: prev.searchQuery,
        selectedStatus: prev.selectedStatus,
        actionOwnerId: event.ownerId,
      ),
    );

    try {
      await repository.updateOwnerStatus(
        ownerId: event.ownerId,
        isActive: event.isActive,
      );

      var targetPage = prev.pagination.page;
      OwnersPageResult result = await repository.getOwners(
        search: prev.searchQuery,
        status: _mapStatusParam(prev.selectedStatus),
        page: targetPage,
        limit: prev.pagination.limit,
      );

      if (result.owners.isEmpty && targetPage > 1) {
        targetPage -= 1;
        result = await repository.getOwners(
          search: prev.searchQuery,
          status: _mapStatusParam(prev.selectedStatus),
          page: targetPage,
          limit: prev.pagination.limit,
        );
      }

      emit(
        OwnerActionSuccess(
          owners: result.owners,
          pagination: result.pagination,
          searchQuery: prev.searchQuery,
          selectedStatus: prev.selectedStatus,
          message: event.isActive
              ? 'Owner account activated successfully.'
              : 'Owner account deactivated successfully.',
        ),
      );
    } on ApiException catch (e) {
      emit(
        OwnerFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          isForbidden: e.statusCode == 403,
          previousData: prev,
        ),
      );
    } catch (_) {
      emit(OwnerFailure('Failed to update owner status.', previousData: prev));
    }
  }
}
