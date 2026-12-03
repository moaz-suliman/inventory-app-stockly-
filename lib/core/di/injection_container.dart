import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:stockly/feature/auth/data/repositories/user_repositories.dart';
import 'package:stockly/feature/auth/data/repositories/user_repositories_implementation.dart';
import 'package:stockly/feature/movment/data/repositories/movment_repositories.dart';
import 'package:stockly/feature/movment/data/repositories/movment_repositories_implementation.dart';
import 'package:stockly/feature/products/data/repositories/product_repositories.dart';
import 'package:stockly/feature/products/data/repositories/product_repositories_impl.dart';

import '../services/api_service.dart';
import '../services/storage_service.dart';

final GetIt sl = GetIt.instance;

void setupDependencies() {
  sl.registerLazySingleton<http.Client>(() => http.Client());

  sl.registerLazySingleton<StorageService>(
    () => StorageService(const FlutterSecureStorage()),
  );

  sl.registerLazySingleton<ApiService>(
    () => ApiService(sl<http.Client>(), sl<StorageService>()),
  );

  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoriesImplementation(
      sl<ApiService>(),
      sl<StorageService>(),
    ),
  );

  sl.registerLazySingleton<ProductRepositories>(
    () => ProductRepositoriesImpl(sl<ApiService>()),
  );

  sl.registerLazySingleton<MovmentRepositories>(
    () => MovmentRepositoriesImplementation(sl<ApiService>()),
  );
}