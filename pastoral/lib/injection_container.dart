import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Auth
import 'package:pastoral/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:pastoral/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:pastoral/features/auth/domain/repositories/auth_repository.dart';
import 'package:pastoral/features/auth/domain/usecases/login_usecase.dart';
import 'package:pastoral/features/auth/domain/usecases/register_usecase.dart';
import 'package:pastoral/features/auth/presentation/bloc/auth_bloc.dart';

// Livestock
import 'package:pastoral/features/livestock/data/datasources/livestock_remote_data_source.dart';
import 'package:pastoral/features/livestock/data/repositories/livestock_repository_impl.dart';
import 'package:pastoral/features/livestock/domain/repositories/livestock_repository.dart';
import 'package:pastoral/features/livestock/domain/usecases/livestock_usecases.dart';
import 'package:pastoral/features/livestock/presentation/bloc/livestock_bloc.dart';

// Market
import 'package:pastoral/features/market/data/datasources/market_remote_data_source.dart';
import 'package:pastoral/features/market/data/repositories/market_repository_impl.dart';
import 'package:pastoral/features/market/domain/repositories/market_repository.dart';
import 'package:pastoral/features/market/domain/usecases/market_usecases.dart';
import 'package:pastoral/features/market/presentation/bloc/market_bloc.dart';

// Delivery
import 'package:pastoral/features/delivery/data/datasources/delivery_remote_data_source.dart';
import 'package:pastoral/features/delivery/data/repositories/delivery_repository_impl.dart';
import 'package:pastoral/features/delivery/domain/repositories/delivery_repository.dart';
import 'package:pastoral/features/delivery/domain/usecases/delivery_usecases.dart';
import 'package:pastoral/features/delivery/presentation/bloc/delivery_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  final supabaseClient = Supabase.instance.client;

  // =========================
  // Features - Auth
  // =========================
  sl.registerFactory(() => AuthBloc(loginUseCase: sl(), registerUseCase: sl()));
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => SupabaseAuthDataSource(client: supabaseClient),
  );

  // =========================
  // Features - Livestock
  // =========================
  sl.registerFactory(
    () => LivestockBloc(
      getLivestockUseCase: sl(),
      addLivestockUseCase: sl(),
      updateHealthUseCase: sl(),
      logFeedingUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetLivestockForUserUseCase(sl()));
  sl.registerLazySingleton(() => AddLivestockUseCase(sl()));
  sl.registerLazySingleton(() => UpdateHealthUseCase(sl()));
  sl.registerLazySingleton(() => LogFeedingUseCase(sl()));
  sl.registerLazySingleton<LivestockRepository>(
    () => LivestockRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LivestockRemoteDataSource>(
    () => SupabaseLivestockDataSource(client: supabaseClient),
  );

  // =========================
  // Features - Market
  // =========================
  sl.registerFactory(
    () => MarketBloc(getNearbyProductsUseCase: sl(), listProductUseCase: sl()),
  );
  sl.registerLazySingleton(() => GetNearbyProductsUseCase(sl()));
  sl.registerLazySingleton(() => ListProductUseCase(sl()));
  sl.registerLazySingleton(() => GetProductsBySellerUseCase(sl()));
  sl.registerLazySingleton<MarketRepository>(
    () => MarketRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MarketRemoteDataSource>(
    () => SupabaseMarketDataSource(client: supabaseClient),
  );

  // =========================
  // Features - Delivery
  // =========================
  sl.registerFactory(
    () => DeliveryBloc(
      createOrderUseCase: sl(),
      getOrdersForUserUseCase: sl(),
      updateOrderStatusUseCase: sl(),
    ),
  );
  sl.registerLazySingleton(() => CreateOrderUseCase(sl()));
  sl.registerLazySingleton(() => GetOrdersForUserUseCase(sl()));
  sl.registerLazySingleton(() => UpdateOrderStatusUseCase(sl()));
  sl.registerLazySingleton<DeliveryRepository>(
    () => DeliveryRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<DeliveryRemoteDataSource>(
    () => SupabaseDeliveryDataSource(client: supabaseClient),
  );
}
