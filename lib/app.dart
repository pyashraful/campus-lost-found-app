import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/storage/local_store.dart';
import 'core/theme/app_theme.dart';
import 'features/notifications/data/notifications_repository.dart';
import 'features/notifications/presentation/notifications_controller.dart';
import 'features/review/data/review_repository.dart';
import 'features/staff/data/staff_repository.dart';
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

/// The shared MaterialApp. [builder] wraps the *navigator*, so anything it
/// provides is visible to every pushed screen (report form, item details...),
/// not just the first one.
MaterialApp _buildMaterialApp({
  required Widget home,
  TransitionBuilder? builder,
}) {
  return MaterialApp(
    title: 'Campus Lost & Found',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.lightTheme,
    builder: builder,
    home: home,
  );
}

class CampusLostFoundApp extends StatefulWidget {
  /// Supplying a repository (tests) runs the app on in-memory data instead of
  /// the backend.
  final HomeRepository? homeRepository;

  /// When false the app opens straight on the home feed using the in-memory
  /// mock repositories (used by tests and offline demos).
  final bool showAuth;

  /// Lets tests talk to a fake server instead of the real backend.
  final ApiClient? apiClient;

  const CampusLostFoundApp({
    super.key,
    this.homeRepository,
    this.showAuth = true,
    this.apiClient,
  });

  @override
  State<CampusLostFoundApp> createState() => _CampusLostFoundAppState();
}

class _CampusLostFoundAppState extends State<CampusLostFoundApp> {
  bool get _useMocks => !widget.showAuth || widget.homeRepository != null;

  // Offline/demo repositories are created once, not on every rebuild.
  late final HomeRepository _mockHome =
      widget.homeRepository ?? MockHomeRepository();
  late final ProfileRepository _mockProfile = MockProfileRepository();
  late final ClaimsRepository _mockClaims = MockClaimsRepository(
    homeRepository: _mockHome,
  );

  @override
  Widget build(BuildContext context) {
    if (!_useMocks) return _BackendApp(apiClient: widget.apiClient);
    return _buildMaterialApp(
      builder: (context, child) => _DataScope(
        homeRepository: _mockHome,
        profileRepository: _mockProfile,
        claimsRepository: _mockClaims,
        child: child!,
      ),
      home: const MainNavigationScreen(),
    );
  }
}

/// Opens the local store, restores any saved session, and builds the app on
/// top of an [AuthController].
class _BackendApp extends StatefulWidget {
  final ApiClient? apiClient;

  const _BackendApp({this.apiClient});

  @override
  State<_BackendApp> createState() => _BackendAppState();
}

class _BackendAppState extends State<_BackendApp> {
  late final ApiClient _api = widget.apiClient ?? ApiClient();
  AuthController? _auth;
  LocalStore? _store;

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
    if (auth == null || store == null) {
      return _buildMaterialApp(home: const _Splash());
    }

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: _api),
        ChangeNotifierProvider<AuthController>.value(value: auth),
      ],
      child: _buildMaterialApp(
        // Signed in: wrap the navigator so all screens share the user's data.
        builder: (context, child) => Consumer<AuthController>(
          builder: (context, auth, _) {
            final user = auth.user;
            if (auth.status != AuthStatus.signedIn || user == null) {
              return child!;
            }
            return _UserScope(
              key: ValueKey(user.id),
              api: _api,
              store: store,
              userId: user.id,
              child: child!,
            );
          },
        ),
        home: const _AuthGate(),
      ),
    );
  }
}

/// Chooses the first screen from the session state.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthController, AuthStatus>((a) => a.status);
    switch (status) {
      case AuthStatus.unknown:
        return const _Splash();
      case AuthStatus.signedOut:
        return const AuthScreen();
      case AuthStatus.signedIn:
        return const MainNavigationScreen();
    }
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

/// Repositories for one signed-in user. Rebuilt (via its key) for a new user.
class _UserScope extends StatefulWidget {
  final ApiClient api;
  final LocalStore store;
  final String userId;
  final Widget child;

  const _UserScope({
    super.key,
    required this.api,
    required this.store,
    required this.userId,
    required this.child,
  });

  @override
  State<_UserScope> createState() => _UserScopeState();
}

class _UserScopeState extends State<_UserScope> {
  late final ApiHomeRepository _home = ApiHomeRepository(
    api: widget.api,
    store: widget.store,
    userId: widget.userId,
  );
  late final ApiProfileRepository _profile = ApiProfileRepository(
    api: widget.api,
    store: widget.store,
  );
  late final ApiClaimsRepository _claims = ApiClaimsRepository(
    api: widget.api,
    bookmarks: () => widget.store.bookmarks(widget.userId),
  );
  late final ReviewRepository _review = ReviewRepository(widget.api);
  late final StaffRepository _staff = StaffRepository(widget.api);
  late final NotificationsRepository _notifications = NotificationsRepository(
    widget.api,
  );

  @override
  Widget build(BuildContext context) => _DataScope(
    homeRepository: _home,
    profileRepository: _profile,
    claimsRepository: _claims,
    reviewRepository: _review,
    staffRepository: _staff,
    notificationsRepository: _notifications,
    child: widget.child,
  );
}

/// Repositories and the controllers that depend on them.
class _DataScope extends StatelessWidget {
  final HomeRepository homeRepository;
  final ProfileRepository profileRepository;
  final ClaimsRepository claimsRepository;

  /// Server-only features; null in the offline demo.
  final ReviewRepository? reviewRepository;
  final StaffRepository? staffRepository;
  final NotificationsRepository? notificationsRepository;
  final Widget child;

  const _DataScope({
    required this.homeRepository,
    required this.profileRepository,
    required this.claimsRepository,
    this.reviewRepository,
    this.staffRepository,
    this.notificationsRepository,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<HomeRepository>.value(value: homeRepository),
        Provider<ProfileRepository>.value(value: profileRepository),
        Provider<ClaimsRepository>.value(value: claimsRepository),
        Provider<ReviewRepository?>.value(value: reviewRepository),
        Provider<StaffRepository?>.value(value: staffRepository),
        ChangeNotifierProvider<NotificationsController>(
          create: (_) =>
              NotificationsController(repository: notificationsRepository),
        ),
        ChangeNotifierProvider<HomeController>(
          create: (_) => HomeController(repository: homeRepository),
        ),
        ChangeNotifierProvider<ProfileController>(
          create: (_) => ProfileController(repository: profileRepository),
        ),
        ChangeNotifierProvider<MyReportsController>(
          create: (_) => MyReportsController(
            homeRepository: homeRepository,
            claimsRepository: claimsRepository,
          ),
        ),
      ],
      child: child,
    );
  }
}
