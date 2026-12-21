import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_exception.dart';
import '../models/shop_model.dart';
import '../repository/shops_repository.dart';
import 'shops_event.dart';
import 'shops_state.dart';

class ShopsBloc extends Bloc<ShopsEvent, ShopsState> {
  final ShopsRepository repository;

  ShopsBloc({required this.repository}) : super(const ShopsInitial()) {
    on<ShopsRequested>(_onShopsRequested);
    on<ShopsRefreshed>(_onShopsRefreshed);
    on<ShopsFilterChanged>(_onFilterChanged);
    on<ShopsSearchChanged>(_onSearchChanged);
    on<ShopApproved>(_onShopApproved);
    on<ShopRejected>(_onShopRejected);
    on<ShopActiveStatusChanged>(_onShopActiveStatusChanged);
  }

  ShopsLoaded? get _currentLoaded {
    final current = state;
    if (current is ShopsLoaded) return current;
    if (current is ShopsFailure) return current.previousData;
    return null;
  }

  Future<void> _onShopsRequested(
    ShopsRequested event,
    Emitter<ShopsState> emit,
  ) async {
    emit(const ShopsLoading());
    await _fetchAndEmit(emit, selectedStatus: 'All', searchQuery: '');
  }

  Future<void> _onShopsRefreshed(
    ShopsRefreshed event,
    Emitter<ShopsState> emit,
  ) async {
    final prev = _currentLoaded;
    await _fetchAndEmit(
      emit,
      selectedStatus: prev?.selectedStatus ?? 'All',
      searchQuery: prev?.searchQuery ?? '',
    );
  }

  void _onFilterChanged(ShopsFilterChanged event, Emitter<ShopsState> emit) {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      ShopsLoaded(
        allShops: prev.allShops,
        filteredShops: _applyFilters(
          prev.allShops,
          status: event.status,
          query: prev.searchQuery,
        ),
        selectedStatus: event.status,
        searchQuery: prev.searchQuery,
      ),
    );
  }

  void _onSearchChanged(ShopsSearchChanged event, Emitter<ShopsState> emit) {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      ShopsLoaded(
        allShops: prev.allShops,
        filteredShops: _applyFilters(
          prev.allShops,
          status: prev.selectedStatus,
          query: event.query,
        ),
        selectedStatus: prev.selectedStatus,
        searchQuery: event.query,
      ),
    );
  }

  Future<void> _onShopApproved(
    ShopApproved event,
    Emitter<ShopsState> emit,
  ) async {
    await _performAction(
      emit,
      shopId: event.shopId,
      action: () => repository.approveShop(event.shopId),
      successMessage: 'Shop approved successfully.',
    );
  }

  Future<void> _onShopRejected(
    ShopRejected event,
    Emitter<ShopsState> emit,
  ) async {
    await _performAction(
      emit,
      shopId: event.shopId,
      action: () =>
          repository.rejectShop(shopId: event.shopId, reason: event.reason),
      successMessage: 'Shop rejected successfully.',
    );
  }

  Future<void> _onShopActiveStatusChanged(
    ShopActiveStatusChanged event,
    Emitter<ShopsState> emit,
  ) async {
    await _performAction(
      emit,
      shopId: event.shopId,
      action: () => repository.updateShopActiveStatus(
        shopId: event.shopId,
        isActive: event.isActive,
      ),
      successMessage: event.isActive
          ? 'Shop activated successfully.'
          : 'Shop deactivated successfully.',
    );
  }

  Future<void> _performAction(
    Emitter<ShopsState> emit, {
    required String shopId,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    final prev = _currentLoaded;
    if (prev == null) return;

    emit(
      ShopActionLoading(
        allShops: prev.allShops,
        filteredShops: prev.filteredShops,
        selectedStatus: prev.selectedStatus,
        searchQuery: prev.searchQuery,
        actionShopId: shopId,
      ),
    );

    try {
      await action();
      final refreshed = await repository.getShops();
      final filtered = _applyFilters(
        refreshed,
        status: prev.selectedStatus,
        query: prev.searchQuery,
      );

      emit(
        ShopActionSuccess(
          allShops: refreshed,
          filteredShops: filtered,
          selectedStatus: prev.selectedStatus,
          searchQuery: prev.searchQuery,
          message: successMessage,
        ),
      );
    } on ApiException catch (e) {
      emit(
        ShopsFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          previousData: prev,
        ),
      );
    } catch (_) {
      emit(
        ShopsFailure('Action failed. Please try again.', previousData: prev),
      );
    }
  }

  Future<void> _fetchAndEmit(
    Emitter<ShopsState> emit, {
    required String selectedStatus,
    required String searchQuery,
  }) async {
    try {
      final shops = await repository.getShops();
      emit(
        ShopsLoaded(
          allShops: shops,
          filteredShops: _applyFilters(
            shops,
            status: selectedStatus,
            query: searchQuery,
          ),
          selectedStatus: selectedStatus,
          searchQuery: searchQuery,
        ),
      );
    } on ApiException catch (e) {
      emit(
        ShopsFailure(
          e.message,
          isUnauthorized: e.statusCode == 401,
          previousData: _currentLoaded,
        ),
      );
    } catch (_) {
      emit(ShopsFailure('Failed to load shops.', previousData: _currentLoaded));
    }
  }

  List<ShopModel> _applyFilters(
    List<ShopModel> shops, {
    required String status,
    required String query,
  }) {
    final normalizedStatus = status.toLowerCase();
    final trimmedQuery = query.trim().toLowerCase();

    return shops.where((shop) {
      final matchesStatus =
          normalizedStatus == 'all' ||
          shop.normalizedStatus == normalizedStatus;
      if (!matchesStatus) return false;

      if (trimmedQuery.isEmpty) return true;

      return shop.shopName.toLowerCase().contains(trimmedQuery) ||
          shop.ownerName.toLowerCase().contains(trimmedQuery) ||
          shop.email.toLowerCase().contains(trimmedQuery) ||
          shop.phone.toLowerCase().contains(trimmedQuery) ||
          shop.category.toLowerCase().contains(trimmedQuery) ||
          shop.address.toLowerCase().contains(trimmedQuery) ||
          shop.deliveryZone.toLowerCase().contains(trimmedQuery);
    }).toList();
  }
}
