// // import 'dart:convert';
// // import 'package:equatable/equatable.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:shared_preferences/shared_preferences.dart';

// // import 'package:vertical_living/models/user_role.dart';
// // import 'package:vertical_living/services/core/api_service_auth.dart';
// // import 'package:vertical_living/utils/error_helper.dart';

// // /// ----- EVENT CLASSES -----
// // abstract class LoginEvent extends Equatable {
// //   const LoginEvent();

// //   @override
// //   List<Object?> get props => [];
// // }

// // class LoginSubmitted extends LoginEvent {
// //   final String email;
// //   final String password;
// //   final String role; // 'owner', 'cto', 'staff', 'worker', 'client'

// //   const LoginSubmitted({
// //     required this.email,
// //     required this.password,
// //     required this.role,
// //   });

// //   @override
// //   List<Object?> get props => [email, password, role];
// // }

// // class LoginReset extends LoginEvent {}

// // /// ----- STATE CLASSES -----
// // abstract class LoginState extends Equatable {
// //   const LoginState();

// //   @override
// //   List<Object?> get props => [];
// // }

// // class LoginInitial extends LoginState {}

// // class LoginLoading extends LoginState {}

// // class LoginSuccess extends LoginState {
// //   final String message;

// //   const LoginSuccess({required this.message});

// //   @override
// //   List<Object?> get props => [message];
// // }

// // class LoginFailure extends LoginState {
// //   final String error;
// //   const LoginFailure({required this.error});

// //   @override
// //   List<Object?> get props => [error];
// // }

// // /// ----- BLOC CLASS -----
// // class LoginBloc extends Bloc<LoginEvent, LoginState> {
// //   final ApiService apiService = ApiService();

// //   // Maintain role state
// //   UserRole? currentRole;

// //   LoginBloc() : super(LoginInitial()) {
// //     on<LoginSubmitted>(_onLoginSubmitted);
// //     on<LoginReset>(_onLoginReset);
// //   }

// //   Future<void> _onLoginSubmitted(
// //       LoginSubmitted event,
// //       Emitter<LoginState> emit,
// //       ) async {
// //     emit(LoginLoading());
// //     try {
// //       // Sanitize email
// //       String email = event.email.trim();
// //       if (email.startsWith('mailto:')) {
// //         email = email.substring(7);
// //       }

// //       // Determine role
// //       switch (event.role.toLowerCase()) {
// //         case 'owner':
// //           currentRole = UserRole.owner; // Assuming enum or string
// //           break;
// //         case 'cto':
// //           currentRole = UserRole.cto;
// //           break;
// //         case 'staff':
// //           currentRole = UserRole.staff;
// //           break;
// //         case 'worker':
// //           currentRole = UserRole.worker;
// //           break;
// //         case 'client':
// //           currentRole = UserRole.client;
// //           break;
// //         default:
// //           currentRole = UserRole.owner;
// //       }

// //       // Call API based on role
// //       late ApiResponse<Map<String, dynamic>> response;

// //       switch (currentRole) {
// //         case UserRole.owner:
// //           response = await apiService.loginOwner(email: email, password: event.password);
// //           break;
// //         case UserRole.cto:
// //           response = await apiService.loginCTO(email: email, password: event.password);
// //           break;
// //         case UserRole.staff:
// //           response = await apiService.loginStaff(email: email, password: event.password);
// //           break;
// //         case UserRole.worker:
// //           response = await apiService.loginWorker(email: email, password: event.password);
// //           break;
// //         case UserRole.client:
// //           response = await apiService.loginClient(email: email, password: event.password);
// //           break;
// //         default:
// //           await apiService.loginOwner(
// //             email: email,
// //             password: event.password,
// //           );
// //       }

// //       // Process response
// //       if (response.success) {
// //         // Save session data locally
// //         final prefs = await SharedPreferences.getInstance();
// //         await prefs.setBool('is_logged_in', true);
// //         await prefs.setString('user_role', currentRole.toString().split('.').last);
// //         // Also save the user data if available - handle different response structures
// //         if (response.data != null) {
// //           // Handle different user ID fields based on role
// //           String? userId;
// //           if (response.data!['userId'] != null) {
// //             userId = response.data!['userId'].toString();
// //           } else if (response.data!['staffId'] != null) {
// //             userId = response.data!['staffId'].toString();
// //           } else if (response.data!['ctoId'] != null) {
// //             userId = response.data!['ctoId'].toString();
// //           } else if (response.data!['workerId'] != null) {
// //             userId = response.data!['workerId'].toString();
// //           } else if (response.data!['clientId'] != null) {
// //             userId = response.data!['clientId'].toString();
// //           }

// //           if (userId != null) {
// //             await prefs.setString('user_id', userId);
// //             }

// //           // Save the entire data object as user_data
// //           await prefs.setString('user_data', jsonEncode(response.data!));
// //           }

// //         // Save token from response root level
// //         if (response.data != null && response.data!.containsKey('token')) {
// //           await prefs.setString('token', response.data!['token']);
// //           }

// //         // Verify the data was saved
// //         final savedLogin = prefs.getBool('is_logged_in') ?? false;
// //         final savedRole = prefs.getString('user_role');
// //         emit(LoginSuccess(message: response.message));
// //       } else {
// //         final userFriendlyError = ErrorHelper.getLoginError(response.message, response.statusCode);
// //         emit(LoginFailure(error: userFriendlyError));
// //       }
// //     } catch (e) {
// //       final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
// //       emit(LoginFailure(error: userFriendlyError));
// //     }
// //   }

// //   void _onLoginReset(LoginReset event, Emitter<LoginState> emit) {
// //     emit(LoginInitial());
// //   }

// //   void setRole(UserRole role) {
// //     currentRole = role;
// //   }

// //   static Future<void> logout() async {
// //     try {
// //       final prefs = await SharedPreferences.getInstance();

// //       // Clear all stored authentication data
// //       await prefs.remove('is_logged_in');
// //       await prefs.remove('user_role');
// //       await prefs.remove('token');
// //       await prefs.remove('user_data');
// //       await prefs.remove('user_id');

// //       // Clear cookies
// //       final apiService = ApiService();
// //       await apiService.logout();
// //     } catch (e) {
// //       // Handle logout error silently
// //     }
// //   }
// // }
// import 'dart:convert';
// import 'package:equatable/equatable.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/error_helper.dart';

// // ─── EVENTS ───────────────────────────────────────────────────────────────────

// abstract class LoginEvent extends Equatable {
//   const LoginEvent();
//   @override
//   List<Object?> get props => [];
// }

// class LoginSubmitted extends LoginEvent {
//   final String email;
//   final String password;
//   // ── role removed: unified API returns role in the response ──

//   const LoginSubmitted({required this.email, required this.password});

//   @override
//   List<Object?> get props => [email, password];
// }

// class LoginReset extends LoginEvent {}

// // ─── STATES ───────────────────────────────────────────────────────────────────

// abstract class LoginState extends Equatable {
//   const LoginState();
//   @override
//   List<Object?> get props => [];
// }

// class LoginInitial extends LoginState {}

// class LoginLoading extends LoginState {}

// class LoginSuccess extends LoginState {
//   final String message;
//   final UserRole role; // resolved from API response

//   const LoginSuccess({required this.message, required this.role});

//   @override
//   List<Object?> get props => [message, role];
// }

// class LoginFailure extends LoginState {
//   final String error;
//   const LoginFailure({required this.error});

//   @override
//   List<Object?> get props => [error];
// }

// // ─── BLOC ─────────────────────────────────────────────────────────────────────

// class LoginBloc extends Bloc<LoginEvent, LoginState> {
//   final ApiService apiService = ApiService();

//   LoginBloc() : super(LoginInitial()) {
//     on<LoginSubmitted>(_onLoginSubmitted);
//     on<LoginReset>(_onLoginReset);
//   }

//   Future<void> _onLoginSubmitted(
//     LoginSubmitted event,
//     Emitter<LoginState> emit,
//   ) async {
//     emit(LoginLoading());
//     try {
//       // Sanitize email
//       String email = event.email.trim();
//       if (email.startsWith('mailto:')) email = email.substring(7);

//       // ── Single unified login call — no role switch needed ──
//       final response = await apiService.login(
//         email: email,
//         password: event.password,
//       );

//       if (response.success && response.data != null) {
//         final data = response.data!;

//         // ── Resolve UserRole from the response ──
//         final roleStr = (data['role'] as String? ?? '').toLowerCase();
//         final UserRole resolvedRole = _parseRole(roleStr);

//         // ── Persist session ──
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setBool('is_logged_in', true);
//         await prefs.setString('user_role', roleStr);
//         await prefs.setString('user_data', jsonEncode(data));

//         // Unified ID field — backend returns userId/staffId/etc.
//         final String? userId = _extractUserId(data);
//         if (userId != null) await prefs.setString('user_id', userId);

//         if (data.containsKey('token')) {
//           await prefs.setString('token', data['token'].toString());
//         }

//         emit(LoginSuccess(message: response.message, role: resolvedRole));
//       } else {
//         final userFriendlyError = ErrorHelper.getLoginError(
//           response.message,
//           response.statusCode,
//         );
//         emit(LoginFailure(error: userFriendlyError));
//       }
//     } catch (e) {
//       emit(
//         LoginFailure(
//           error: ErrorHelper.getUserFriendlyError(e.toString(), null),
//         ),
//       );
//     }
//   }

//   void _onLoginReset(LoginReset event, Emitter<LoginState> emit) {
//     emit(LoginInitial());
//   }

//   // ── helpers ────────────────────────────────────────────────────────────────

//   UserRole _parseRole(String role) {
//     switch (role) {
//       case 'cto':
//         return UserRole.cto;
//       case 'staff':
//         return UserRole.staff;
//       case 'worker':
//         return UserRole.worker;
//       case 'client':
//         return UserRole.client;
//       case 'owner':
//       default:
//         return UserRole.owner;
//     }
//   }

//   String? _extractUserId(Map<String, dynamic> data) {
//     for (final key in ['userId', 'staffId', 'CTOId', 'workerId', 'clientId']) {
//       if (data[key] != null) return data[key].toString();
//     }
//     return null;
//   }

//   static Future<void> logout() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove('is_logged_in');
//       await prefs.remove('user_role');
//       await prefs.remove('token');
//       await prefs.remove('user_data');
//       await prefs.remove('user_id');

//       // ── Single unified logout call ──
//       await ApiService().logout();
//     } catch (_) {}
//   }
// }
import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/SessionpermissionService.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/error_helper.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────

abstract class LoginEvent extends Equatable {
  const LoginEvent();
  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;
  // ── role removed: unified API returns role in the response ──

  const LoginSubmitted({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class LoginReset extends LoginEvent {}

// ─── STATES ───────────────────────────────────────────────────────────────────

abstract class LoginState extends Equatable {
  const LoginState();
  @override
  List<Object?> get props => [];
}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  final String message;
  final UserRole role; // resolved from API response

  const LoginSuccess({required this.message, required this.role});

  @override
  List<Object?> get props => [message, role];
}

class LoginFailure extends LoginState {
  final String error;
  const LoginFailure({required this.error});

  @override
  List<Object?> get props => [error];
}

// ─── BLOC ─────────────────────────────────────────────────────────────────────

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final ApiService apiService = ApiService();

  LoginBloc() : super(LoginInitial()) {
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginReset>(_onLoginReset);
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    emit(LoginLoading());
    try {
      // Sanitize email
      String email = event.email.trim();
      if (email.startsWith('mailto:')) email = email.substring(7);

      // ── Single unified login call — no role switch needed ──
      final response = await apiService.login(
        email: email,
        password: event.password,
      );

      if (response.success && response.data != null) {
        final data = response.data!;

        // ── Resolve UserRole from the response ──
        final roleStr = (data['role'] as String? ?? '').toLowerCase();
        final UserRole resolvedRole = _parseRole(roleStr);

        // ── Persist session ──
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('user_role', roleStr);
        await prefs.setString('user_data', jsonEncode(data));

        // Unified ID field — backend returns userId/staffId/etc.
        final String? userId = _extractUserId(data);
        if (userId != null) await prefs.setString('user_id', userId);

        if (data.containsKey('token')) {
          await prefs.setString('token', data['token'].toString());
        }

        SessionPermissions.instance.setFromJson(data); // ← replaces .load()
        debugPrint('[LOGIN RAW RESPONSE] ${response.data}');
        emit(LoginSuccess(message: response.message, role: resolvedRole));
      } else {
        final userFriendlyError = ErrorHelper.getLoginError(
          response.message,
          response.statusCode,
        );
        emit(LoginFailure(error: userFriendlyError));
      }
    } catch (e) {
      emit(
        LoginFailure(
          error: ErrorHelper.getUserFriendlyError(e.toString(), null),
        ),
      );
    }
  }

  void _onLoginReset(LoginReset event, Emitter<LoginState> emit) {
    emit(LoginInitial());
  }

  // ── helpers ────────────────────────────────────────────────────────────────

  UserRole _parseRole(String role) {
    switch (role) {
      case 'cto':
        return UserRole.cto;
      case 'staff':
        return UserRole.staff;
      case 'worker':
        return UserRole.worker;
      case 'client':
        return UserRole.client;
      case 'owner':
      default:
        return UserRole.owner;
    }
  }

  String? _extractUserId(Map<String, dynamic> data) {
    for (final key in ['userId', 'staffId', 'CTOId', 'workerId', 'clientId']) {
      if (data[key] != null) return data[key].toString();
    }
    return null;
  }

  static Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('is_logged_in');
      await prefs.remove('user_role');
      await prefs.remove('token');
      await prefs.remove('user_data');
      await prefs.remove('user_id');

      SessionPermissions.instance.clear(); // ← NEW

      // ── Single unified logout call ──
      await ApiService().logout();
    } catch (_) {}
  }
}
