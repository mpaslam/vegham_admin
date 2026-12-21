import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/network/api_client.dart';
import 'core/routes/app_router.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/bloc/auth_event.dart';
import 'features/auth/bloc/auth_state.dart';
import 'features/auth/repository/auth_repository.dart';
import 'features/dashboard/bloc/dashboard_bloc.dart';
import 'features/dashboard/repository/dashboard_repository.dart';
import 'features/owners/bloc/owner_bloc.dart';
import 'features/owners/repository/owner_repository.dart';
import 'features/products/bloc/product_bloc.dart';
import 'features/products/repository/product_repository.dart';
import 'features/shops/bloc/shops_bloc.dart';
import 'features/shops/repository/shops_repository.dart';

void main() {
  runApp(const VeghamAdminApp());
}

class VeghamAdminApp extends StatefulWidget {
  final AuthRepository? authRepository;
  final DashboardRepository? dashboardRepository;
  final ShopsRepository? shopsRepository;
  final ProductRepository? productRepository;
  final OwnerRepository? ownerRepository;

  const VeghamAdminApp({
    super.key,
    this.authRepository,
    this.dashboardRepository,
    this.shopsRepository,
    this.productRepository,
    this.ownerRepository,
  });

  @override
  State<VeghamAdminApp> createState() => _VeghamAdminAppState();
}

class _VeghamAdminAppState extends State<VeghamAdminApp> {
  late final TokenStorage _tokenStorage;
  late final ApiClient _apiClient;
  late final AuthRepository _authRepository;
  late final DashboardRepository _dashboardRepository;
  late final ShopsRepository _shopsRepository;
  late final ProductRepository _productRepository;
  late final OwnerRepository _ownerRepository;
  late final AuthBloc _authBloc;
  late final DashboardBloc _dashboardBloc;
  late final ShopsBloc _shopsBloc;
  late final ProductBloc _productBloc;
  late final OwnerBloc _ownerBloc;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _tokenStorage = TokenStorage();
    _apiClient = ApiClient(tokenStorage: _tokenStorage);
    _authRepository =
        widget.authRepository ??
        AuthRepository(apiClient: _apiClient, tokenStorage: _tokenStorage);
    _dashboardRepository =
        widget.dashboardRepository ??
        DashboardRepository(apiClient: _apiClient);
    _shopsRepository =
        widget.shopsRepository ?? ShopsRepository(apiClient: _apiClient);
    _productRepository =
        widget.productRepository ?? ProductRepository(apiClient: _apiClient);
    _ownerRepository =
        widget.ownerRepository ?? OwnerRepository(apiClient: _apiClient);

    _authBloc = AuthBloc(repository: _authRepository)
      ..add(const AuthSessionCheckRequested());
    _dashboardBloc = DashboardBloc(repository: _dashboardRepository);
    _shopsBloc = ShopsBloc(repository: _shopsRepository);
    _productBloc = ProductBloc(repository: _productRepository);
    _ownerBloc = OwnerBloc(repository: _ownerRepository);
    _router = createAppRouter(_authBloc);
  }

  @override
  void dispose() {
    _router.dispose();
    _ownerBloc.close();
    _productBloc.close();
    _shopsBloc.close();
    _dashboardBloc.close();
    _authBloc.close();
    _apiClient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<DashboardBloc>.value(value: _dashboardBloc),
        BlocProvider<ShopsBloc>.value(value: _shopsBloc),
        BlocProvider<ProductBloc>.value(value: _productBloc),
        BlocProvider<OwnerBloc>.value(value: _ownerBloc),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'VEGHAM DELIVERY Admin',
        theme: AppTheme.lightTheme,
        routerConfig: _router,
        builder: (context, child) {
          return BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthInitial) {
                return const Scaffold(
                  backgroundColor: AppColors.background,
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              return child ?? const SizedBox.shrink();
            },
          );
        },
      ),
    );
  }
}
