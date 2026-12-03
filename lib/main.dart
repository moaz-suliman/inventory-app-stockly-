import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/di/injection_container.dart';
import 'package:stockly/feature/auth/data/repositories/user_repositories.dart';
import 'package:stockly/feature/auth/presintation/provider/auth_provider.dart';
import 'package:stockly/feature/home_page/represintation/provider/home_page_provider.dart';
import 'package:stockly/feature/movment/data/repositories/movment_repositories.dart';
import 'package:stockly/feature/movment/represintation/provider/movment_provider.dart';
import 'package:stockly/feature/products/data/repositories/product_repositories.dart';
import 'package:stockly/feature/products/represintation/provider/product_provider.dart';
import 'package:stockly/feature/splash_page/presintation/view/splash_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(sl<UserRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(sl<ProductRepositories>()),
        ),
        ChangeNotifierProvider(
          create: (_) => HomePageProvider(sl<ProductRepositories>()),
        ),
        ChangeNotifierProvider(
          create: (_) => MovmentProvider(sl<MovmentRepositories>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SplashScreen(),
      ),
    );
  }
}
