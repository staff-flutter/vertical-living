import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vertical_living/authscope.dart';
import 'package:vertical_living/bloc/loading/loading_bloc.dart';
import 'package:vertical_living/bloc/loading/loading_manager.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/onboardingscreen.dart';
import 'package:vertical_living/services/SessionpermissionService.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/core/connectivity_service.dart';
import 'package:vertical_living/services/core/session_manager.dart';
import 'package:vertical_living/splashscreen.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
import 'package:vertical_living/views/auth/common_login_page.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/widgets/loading_overlay.dart';

// ── ARCHITECTURE ─────────────────────────────────────────────────────────
// MyApp is the ONLY widget that decides which top-level screen is showing
// (splash / onboarding / login / dashboard). Everything else — the login
// page, the dashboard's session-expiry handling, the logout button — talks
// to MyApp indirectly through AuthScope.of(context).loginSuccess(role) or
// .logout(), instead of navigating directly. That's what prevents the
// "shows the old organization/login screen" bug: there used to be 3-4
// different widgets independently pushing screens onto the Navigator while
// MyApp separately rebuilt `home:` based on its own state — whichever fired
// second silently discarded whatever the other had already built.

const _hasSeenOnboardingKey = 'has_seen_onboarding';

enum _AppPhase { splash, onboarding, authGate }

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ApiService.initialize();
  await ConnectivityService.instance.initialize();
  await ProjectStageBloc.initializeStates();
  final prefs = await SharedPreferences.getInstance();
  final savedIsLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final userRoleString = prefs.getString('user_role');
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  UserRole userRole = UserRole.owner;
  if (userRoleString != null) {
    userRole = _parseRole(userRoleString);
  }

  bool isValidSession = savedIsLoggedIn;

  runApp(MyApp(isLoggedIn: isValidSession, userRole: userRole));
}

UserRole _parseRole(String roleString) {
  for (var role in UserRole.values) {
    if (role.toString().split('.').last == roleString) {
      return role;
    }
  }
  return UserRole.owner;
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  final UserRole userRole;

  const MyApp({Key? key, required this.isLoggedIn, required this.userRole})
    : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  _AppPhase _phase = _AppPhase.splash;
  bool _currentIsLoggedIn = false;
  UserRole _currentUserRole = UserRole.owner;

  @override
  void initState() {
    super.initState();
    _currentIsLoggedIn = widget.isLoggedIn;
    _currentUserRole = widget.userRole;
    WidgetsBinding.instance.addObserver(this);
    if (_currentIsLoggedIn) {
      SessionPermissions.instance.restoreFromPrefs();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state == AppLifecycleState.resumed) {
      _checkSession();
    }
  }

  // Only catches "session went invalid while the dashboard was already
  // showing" (expired token, logged out elsewhere). Must NOT drive the
  // false -> true transition — that's _onLoginSuccess's job only.
  Future<void> _checkSession() async {
    if (_phase != _AppPhase.authGate || !_currentIsLoggedIn) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIsLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final userRoleString = prefs.getString('user_role');

      if (!savedIsLoggedIn || userRoleString == null) {
        _onLogout();
        return;
      }

      if (await SessionManager.needsValidation()) {
        debugPrint('🔐 Main: Validating session...');
        final isValidSession = await SessionManager.validateAndUpdateSession();
        if (!isValidSession) {
          debugPrint(
            '🔐 Main: Session validation failed - redirecting to login',
          );
          _onLogout();
          return;
        }
        debugPrint('✅ Main: Session validation successful');
      }

      SessionPermissions.instance.restoreFromPrefs();
    } catch (e) {
      debugPrint('⚠️ Main: Session check failed - $e');
      _onLogout();
    }
  }

  // Splash always plays once on cold start, then routes to onboarding
  // (first launch only) or straight to the auth gate.
  Future<void> _onSplashComplete() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool(_hasSeenOnboardingKey) ?? false;
    if (!mounted) return;
    setState(() {
      _phase = hasSeenOnboarding ? _AppPhase.authGate : _AppPhase.onboarding;
    });
  }

  Future<void> _onOnboardingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hasSeenOnboardingKey, true);
    if (!mounted) return;
    setState(() => _phase = _AppPhase.authGate);
  }

  // Exposed via AuthScope — called by CommonLoginPage on LoginSuccess.
  // void _onLoginSuccess(UserRole role) {
  //   setState(() {
  //     _currentIsLoggedIn = true;
  //     _currentUserRole = role;
  //     _phase = _AppPhase.authGate;
  //   });
  // }
  // Exposed via AuthScope — called by CommonLoginPage on LoginSuccess.
  void _onLoginSuccess(UserRole role) {
    setState(() {
      _currentIsLoggedIn = true;
      _currentUserRole = role;
      _phase = _AppPhase.authGate;
    });

    // Force-reset the Navigator stack, mirroring _onLogout. Necessary because
    // once _onLogout has pushed a static CommonLoginPage route via
    // navigatorKey, that pushed route becomes the Navigator's actual current
    // route and stops being reactive to `home:` — so a bare setState here no
    // longer has any visible effect once a logout has happened at least once.
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => OrganizationDashboardPage(userRole: role),
      ),
      (route) => false,
    );
  }

  // Exposed via AuthScope — called by the logout button and by
  // OrganizationDashboardView on a 401/session-expired error, and by
  // _checkSession above. This is the ONLY place that flips true -> false.
  // Exposed via AuthScope — called by the logout button and by
  // OrganizationDashboardView on a 401/session-expired error, and by
  // _checkSession above. This is the ONLY place that flips true -> false.
  void _onLogout() {
    SessionPermissions.instance.clear();

    // Force-reset the Navigator stack. Necessary because
    // OrganizationDashboardView._navigateToDetails uses
    // Navigator.pushReplacement to reach OrganizationDetailsPage — once that
    // runs, the pushed route becomes the Navigator's actual first route, and
    // simply changing `home:` on a later MyApp rebuild no longer has any
    // effect on it (Flutter only consults `home:` when the Navigator builds
    // its very first route, not on every parent rebuild). popUntil(isFirst)
    // is also a no-op here, since the pushed route already IS first.
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const CommonLoginPage()),
      (route) => false,
    );

    if (mounted) {
      setState(() {
        _currentIsLoggedIn = false;
        _currentUserRole = UserRole.owner;
        _phase = _AppPhase.authGate;
      });
    }
  }

  Widget _buildHome() {
    switch (_phase) {
      case _AppPhase.splash:
        return SplashScreen(onComplete: _onSplashComplete);
      case _AppPhase.onboarding:
        return OnboardingScreen(onComplete: _onOnboardingComplete);
      case _AppPhase.authGate:
        return _currentIsLoggedIn
            ? OrganizationDashboardPage(userRole: _currentUserRole)
            : const CommonLoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) {
            final loadingBloc = LoadingBloc();
            LoadingManager.initialize(loadingBloc);
            return loadingBloc;
          },
        ),
        BlocProvider(create: (_) => OrganizationBloc()),
        BlocProvider(create: (_) => ProjectBloc()),
        BlocProvider(create: (_) => ProjectStageBloc()),
      ],
      child: AuthScope(
        loginSuccess: _onLoginSuccess,
        logout: _onLogout,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Vertical Living',
          theme: ThemeData(
            primarySwatch: Colors.blue,
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2563EB),
            ),
            visualDensity: VisualDensity.adaptivePlatformDensity,
            appBarTheme: const AppBarTheme(
              centerTitle: false,
              elevation: 1,
              backgroundColor: Colors.white,
              foregroundColor: Color(0xFF1F2937),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          builder: (context, child) {
            return StreamBuilder<bool>(
              stream: ConnectivityService.instance.connectionChangeStream,
              initialData: ConnectivityService.instance.isOnline,
              builder: (context, snapshot) {
                final isOnline = snapshot.data ?? true;
                return Column(
                  children: [
                    Expanded(child: child ?? const SizedBox()),
                    if (!isOnline)
                      Material(
                        color: Colors.red,
                        child: SafeArea(
                          top: false,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: const Text(
                              'No Internet Connection',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
          navigatorKey: navigatorKey,
          home: LoadingOverlay(child: _buildHome()),
        ),
      ),
    );
  }
}
