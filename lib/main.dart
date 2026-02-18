

// import 'package:flutter/material.dart';
// import 'views/login_page.dart';
// import 'views/registration_page.dart';

// void main() {
//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Admin Portal',
//       theme: ThemeData(
//         primarySwatch: Colors.blue,
//         useMaterial3: true,
//       ),
//       initialRoute: '/login',
//       routes: {
//         '/login': (context) => LoginPage(),
//         '/register': (context) => RegistrationPage(),
//       },
//     );
//   }
// }

// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/views/organization_dashboard.dart';
// import 'package:vertical_living/views/role_selection_page.dart';
// import 'models/user_role.dart';
// import 'views/registration_page.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//
//   // Initialize API service with cookie support
//   ApiService.initialize();
//
//   final prefs = await SharedPreferences.getInstance();
//   final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
//   final userRoleString = prefs.getString('user_role');
//   runApp(MyApp(isLoggedIn: isLoggedIn, userRole: userRoleString));
// }
//
// class MyApp extends StatelessWidget {
//   final bool isLoggedIn;
//   final String? userRole;
//
//   const MyApp({super.key, required this.isLoggedIn, required this.userRole});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       home: isLoggedIn
//           ? RoleSelectionPage()
//           : RegistrationPage(),
//     );
//   }
//
//   UserRole _parseRole(String str) {
//     for (var role in UserRole.values) {
//       if (role.toString() == str) return role;
//     }
//     return UserRole.owner; // default fallback
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vertical_living/bloc/loading/loading_bloc.dart';
import 'package:vertical_living/bloc/loading/loading_manager.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/core/session_manager.dart';
import 'package:vertical_living/views/dashboard/organization_dashboard.dart';
import 'package:vertical_living/views/auth/common_login_page.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/widgets/loading_overlay.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ApiService.initialize();
  // Initialize ProjectStageBloc states from storage
  await ProjectStageBloc.initializeStates();
  final prefs = await SharedPreferences.getInstance();
  final savedIsLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final userRoleString = prefs.getString('user_role');
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  UserRole userRole = UserRole.owner; // default
  if (userRoleString != null) {
    userRole = _parseRole(userRoleString);
    }

  // Use saved login state - let API interceptor handle token refresh when needed
  bool isValidSession = savedIsLoggedIn;

  runApp(MyApp(
    isLoggedIn: isValidSession,
    userRole: userRole,
  ));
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

  const MyApp({
    Key? key,
    required this.isLoggedIn,
    required this.userRole,
  }) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  bool _currentIsLoggedIn = false;
  UserRole _currentUserRole = UserRole.owner;

  @override
  void initState() {
    super.initState();
    _currentIsLoggedIn = widget.isLoggedIn;
    _currentUserRole = widget.userRole;
    WidgetsBinding.instance.addObserver(this);
    }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // Check session data during lifecycle changes
    _debugSessionData(state.toString());
    
    if (state == AppLifecycleState.resumed) {
      _checkSession();
    }
  }
  
  Future<void> _debugSessionData(String context) async {
    final prefs = await SharedPreferences.getInstance();
    final savedIsLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final userRoleString = prefs.getString('user_role');
    }

  Future<void> _checkSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedIsLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final userRoleString = prefs.getString('user_role');
      
      if (!savedIsLoggedIn || userRoleString == null) {
        // No saved session, redirect to login
        _redirectToLogin();
        return;
      }
      
      final userRole = _parseRole(userRoleString);
      
      // Check if session validation is needed
      if (await SessionManager.needsValidation()) {
        print('🔐 Main: Validating session...');
        final isValidSession = await SessionManager.validateAndUpdateSession();
        
        if (!isValidSession) {
          print('🔐 Main: Session validation failed - redirecting to login');
          _redirectToLogin();
          return;
        }
        print('✅ Main: Session validation successful');
      }
      
      // Update state if needed
      if (savedIsLoggedIn != _currentIsLoggedIn || userRole != _currentUserRole) {
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentIsLoggedIn = savedIsLoggedIn;
                _currentUserRole = userRole;
              });
            }
          });
        }
      }
    } catch (e, stackTrace) {
      print('⚠️ Main: Session check failed - $e');
      _redirectToLogin();
    }
  }
  
  void _redirectToLogin() {
    if (mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _currentIsLoggedIn = false;
            _currentUserRole = UserRole.owner;
          });
        }
      });
    }
  }

  UserRole _parseRole(String roleString) {
    for (var role in UserRole.values) {
      if (role.toString().split('.').last == roleString) {
        return role;
      }
    }
    return UserRole.owner;
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) {
          final loadingBloc = LoadingBloc();
          LoadingManager.initialize(loadingBloc);
          return loadingBloc;
        }),
        BlocProvider(create: (_) => OrganizationBloc()),
        BlocProvider(create: (_) => ProjectBloc()),
        BlocProvider(create: (_) => ProjectStageBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Vertical Living',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
          // Responsive design configurations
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
        home: LoadingOverlay(
          child: _currentIsLoggedIn 
            ? OrganizationDashboardPage(userRole: _currentUserRole)
            : const CommonLoginPage(),
        ),
      ),
    );
  }
}

