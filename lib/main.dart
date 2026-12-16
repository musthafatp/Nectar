import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/env.dart';
import 'core/config/selected_city.dart';
import 'core/storage/local_user_store.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/cart/data/datasources/order_remote_datasource.dart';
import 'features/cart/data/repositories/order_repository_impl.dart';
import 'features/cart/domain/repositories/order_repository.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/catalog/data/datasources/product_remote_datasource.dart';
import 'features/catalog/data/repositories/product_repository_impl.dart';
import 'features/catalog/domain/repositories/product_repository.dart';
import 'features/favourites/presentation/bloc/favourites_bloc.dart';
import 'features/main_shell/presentation/cubit/navigation_cubit.dart';

/// Bootstrap + dependency wiring powered entirely by Supabase.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localStore = await LocalUserStore.init();
  SelectedCityStore.attachStore(localStore);

  final supabase = await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
  );
  final client = supabase.client;

  final authRepository = AuthRepositoryImpl(
    AuthRemoteDataSource(supabase: client),
  );
  final productRepository = ProductRepositoryImpl(
    ProductRemoteDataSource(client),
  );
  final orderRepository = OrderRepositoryImpl(
    OrderRemoteDataSource(client),
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<ProductRepository>.value(value: productRepository),
        RepositoryProvider<OrderRepository>.value(value: orderRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthBloc(authRepository)),
          BlocProvider(
            create: (_) => CartBloc(
              orderRepository,
              localStore: localStore,
              initialUserId: authRepository.currentUser?.id,
            ),
          ),
          BlocProvider(
            create: (_) => FavouritesBloc(
              localStore: localStore,
              initialUserId: authRepository.currentUser?.id,
            ),
          ),
          BlocProvider(create: (_) => NavigationCubit()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}
