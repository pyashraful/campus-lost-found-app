import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/auth/presentation/screens/auth_screen.dart';
import 'features/home/data/repositories/api_home_repository.dart';
import 'features/home/data/repositories/home_repository.dart';
import 'features/home/data/repositories/mock_home_repository.dart';
import 'features/home/presentation/controllers/home_controller.dart';
import 'features/home/presentation/screens/main_navigation_screen.dart';
import 'features/my_reports/data/repositories/api_claims_repository.dart';
import 'features/my_reports/data/repositories/claims_repository.dart';
import 'features/my_reports/presentation/controllers/my_reports_controller.dart';
import 'features/profile/data/repositories/api_profile_repository.dart';
import 'features/profile/data/repositories/profile_repository.dart';
import 'features/profile/presentation/controllers/profile_controller.dart';

class CampusLostFoundApp extends StatelessWidget {
  /// Supplying a repository (tests) runs the app on in-memory data instead of
  /// the backend.
  final HomeRepository? homeRepository;

  /// When false the app opens straight on the home feed using the in-memory
  /// mock repositories (used by tests and offline demos).
  final bool showAuth;

  const CampusLostFoundApp({
    super.key,
    this.homeRepository,
    this.showAuth = true,
  });

  bool get _useMocks => !showAuth || homeRepository != null;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Lost & Found',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _useMocks
          ? _DataScope(
              homeRepository: homeRepository ?? MockHomeRepository(),
              profileRepository: MockProfileRepository(),
              claimsRepositoryFor: (home) =>
                  MockClaimsRepository(homeRepository: home),
              child: const MainNavigationScreen(),
            )
          : const _BackendRoot(),
    );
  }
}

/// Opens the local store, restores any saved session, then shows either the
/// login screen or the signed-in app.
class _BackendRoot extends StatefulWidget {
  const _BackendRoot();

  @override
  State<_BackendRoot> createState() => _BackendRootState();
}

class _BackendRootState extends State<_BackendRoot> {
  late final ApiClient _api = ApiClient();
  AuthController? _auth;
  LocalStore? _store;

  // Built once per signed-in user, not on every auth notification.
  String? _scopeUserId;
  ApiHomeRepository? _home;
  ApiProfileRepository? _profile;
  ApiClaimsRepository? _claims;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final store = await LocalStore.open();
    final auth = AuthController(
      repository: AuthRepository(_api),
      api: _api,
      store: store,
    );
    if (!mounted) return;
    setState(() {
      _store = store;
      _auth = auth;
    });
    await auth.restore();
  }

  @override
  void dispose() {
    _auth?.dispose();
    _api.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = _auth;
    final store = _store;
    if (auth == null || store == null) return const _Splash();

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _api),
        ChangeNotifierProvider<AuthController>.value(value: auth),
      ],
      child: Consumer<AuthController>(
        builder: (context, auth, _) {
          switch (auth.status) {
            case AuthStatus.unknown:
              return const _Splash();
            case AuthStatus.signedOut:
              return const AuthScreen();
            case AuthStatus.signedIn:
              final userId = auth.user!.id;
              if (_scopeUserId != userId) {
                _scopeUserId = userId;
                _home = ApiHomeRepository(
                  api: _api,
                  store: store,
                  userId: userId,
                );
                _profile = ApiProfileRepository(api: _api, store: store);
                _claims = ApiClaimsRepository(
                  api: _api,
                  bookmarks: () => store.bookmarks(userId),
                );
              }
              return _DataScope(
                // A new user gets fresh repositories and controllers.
                key: ValueKey(userId),
                homeRepository: _home!,
                profileRepository: _profile!,
                claimsRepositoryFor: (_) => _claims!,
                child: const MainNavigationScreen(),
              );
          }
        },
      ),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Repositories and the controllers that depend on the signed-in user.
class _DataScope extends StatelessWidget {
  final HomeRepository homeRepository;
  final ProfileRepository profileRepository;
  final ClaimsRepository Function(HomeRepository) claimsRepositoryFor;
  final Widget child;

  const _DataScope({
    super.key,
    required this.homeRepository,
    required this.profileRepository,
    required this.claimsRepositoryFor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HomeRepository>.value(value: homeRepository),
        ChangeNotifierProvider<HomeController>(
          create: (context) =>
              HomeController(repository: context.read<HomeRepository>()),
        ),
        Provider<ProfileRepository>.value(value: profileRepository),
        Provider<ClaimsRepository>(
          create: (context) =>
              claimsRepositoryFor(context.read<HomeRepository>()),
        ),
        ChangeNotifierProvider<ProfileController>(
          create: (context) =>
              ProfileController(repository: context.read<ProfileRepository>()),
        ),
        ChangeNotifierProvider<MyReportsController>(
          create: (context) => MyReportsController(
            homeRepository: context.read<HomeRepository>(),
            claimsRepository: context.read<ClaimsRepository>(),
          ),
        ),
      ],
      child: child,
    );
  }
}
