import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/home/data/repositories/mock_home_repository.dart';
import 'features/home/presentation/controllers/home_controller.dart';
import 'features/home/presentation/screens/main_navigation_screen.dart';

class CampusLostFoundApp extends StatefulWidget {
  const CampusLostFoundApp({super.key});

  @override
  State<CampusLostFoundApp> createState() => _CampusLostFoundAppState();
}

class _CampusLostFoundAppState extends State<CampusLostFoundApp> {
  late final HomeController _homeController;

  @override
  void initState() {
    super.initState();
    // In production, repositories can be injected via Provider / Riverpod / GetIt
    final homeRepository = MockHomeRepository();
    _homeController = HomeController(repository: homeRepository);
  }

  @override
  void dispose() {
    _homeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Lost & Found',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: MainNavigationScreen(homeController: _homeController),
    );
  }
}
