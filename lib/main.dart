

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
// import 'package:vertical_living/services/api_service_auth.dart';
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
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/services/api_service_auth.dart';
import 'package:vertical_living/views/organization_dashboard.dart';
import 'package:vertical_living/views/registration_page.dart';
import 'package:vertical_living/models/user_role.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ApiService.initialize();

  final prefs = await SharedPreferences.getInstance();
  final savedIsLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final userRoleString = prefs.getString('user_role');
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  UserRole userRole = UserRole.owner; // default
  if (userRoleString != null) {
    userRole = _parseRole(userRoleString);
  }

  // Attempt refresh token login and auth check with API


  bool isValidSession = false;
  if (savedIsLoggedIn) {
    final refreshResult = await ApiService.refreshToken(userRole);
    if (refreshResult.success) {
      // Use role-specific authentication check
      ApiResponse<Map<String, dynamic>> authResult;
      switch (userRole) {
        case UserRole.cto:
          authResult = await ApiService.isAuthenticatedCTO();
          break;
        case UserRole.staff:
          authResult = await ApiService.isAuthenticatedStaff();
          break;
        case UserRole.worker:
          authResult = await ApiService.isAuthenticatedWorker();
          break;
        case UserRole.client:
          authResult = await ApiService.isAuthenticatedClient();
          break;
        default:
          authResult = await ApiService.isAuthenticated();
      }
      isValidSession = authResult.success && authResult.data?['isauthenticated'] == true;
    }
  }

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

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final UserRole userRole;

  const MyApp({
    Key? key,
    required this.isLoggedIn,
    required this.userRole,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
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
        home: isLoggedIn
            ? OrganizationDashboardPage(userRole: userRole)
            : RegistrationPage(),
      ),
    );
  }
}

