import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/screens/auth_screen.dart';
import 'features/home/data/repositories/home_repository.dart';
import 'features/home/data/repositories/mock_home_repository.dart';
import 'features/home/presentation/controllers/home_controller.dart';
import 'features/home/presentation/screens/main_navigation_screen.dart';

class CampusLostFoundApp extends StatelessWidget {
  final HomeRepository? homeRepository;

  /// When false the app opens straight on the home feed (used by tests).
  final bool showAuth;

  const CampusLostFoundApp({
    super.key,
    this.homeRepository,
    this.showAuth = true,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HomeRepository>(
          create: (_) => homeRepository ?? MockHomeRepository(),
        ),
        ChangeNotifierProvider<HomeController>(
          create: (context) =>
              HomeController(repository: context.read<HomeRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Campus Lost & Found',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: showAuth ? const AuthScreen() : const MainNavigationScreen(),
      ),
    );
  }
}
