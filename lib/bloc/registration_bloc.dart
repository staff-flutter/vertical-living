// // import 'package:flutter_bloc/flutter_bloc.dart';
// //
// // //without api
// // // abstract class RegistrationEvent {}
// //
// // // class RegistrationSubmitted extends RegistrationEvent {
// // //   final String fullName;
// // //   final String email;
// // //   final String phone;
// // //   final String password;
// // //   final String confirmPassword;
// //
// // //   RegistrationSubmitted(
// // //       {required this.fullName,
// // //       required this.email,
// // //       required this.phone,
// // //       required this.password,
// // //       required this.confirmPassword});
// // // }
// //
// // // abstract class RegistrationState {}
// //
// // // class RegistrationInitial extends RegistrationState {}
// //
// // // class RegistrationLoading extends RegistrationState {}
// //
// // // class RegistrationSuccess extends RegistrationState {}
// //
// // // class RegistrationFailure extends RegistrationState {
// // //   final String error;
// //
// // //   RegistrationFailure(this.error);
// // // }
// //
// // // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// // //   RegistrationBloc() : super(RegistrationInitial()) {
// // //     on<RegistrationSubmitted>((event, emit) async {
// // //       emit(RegistrationLoading());
// // //       await Future.delayed(Duration(seconds: 2)); // Mock load
// //
// // //       if (event.password != event.confirmPassword) {
// // //         emit(RegistrationFailure("Passwords do not match"));
// // //       } else if (event.email.isEmpty || event.fullName.isEmpty) {
// // //         emit(RegistrationFailure("All fields are required"));
// // //       } else {
// // //         emit(RegistrationSuccess());
// // //       }
// // //     });
// // //   }
// // // }
// //
// // //  with api
// //
// // import 'package:equatable/equatable.dart';
// // import 'package:vertical_kiving/utils/validators.dart';
// // // lib/blocs/registration/registration_bloc.dart
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:equatable/equatable.dart';
// //
// // import '../services/core/api_service_auth.dart';
// //
// // //
// // // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// // //   final ApiService apiService = ApiService();
// // //
// // //   RegistrationBloc() : super(RegistrationInitial()) {
// // //     on<RegistrationSubmitted>(_onRegistrationSubmitted);
// // //     on<RegistrationReset>(_onRegistrationReset);
// // //   }
// // //
// // //   Future<void> _onRegistrationSubmitted(
// // //       RegistrationSubmitted event,
// // //       Emitter<RegistrationState> emit,
// // //       ) async {
// // //     emit(RegistrationLoading());
// // //
// // //     try {
// // //       // Validate all fields
// // //       final fullNameError = Validators.validateFullName(event.fullName);
// // //       if (fullNameError != null) {
// // //         emit(RegistrationFailure(error: fullNameError));
// // //         return;
// // //       }
// // //
// // //       final emailError = Validators.validateEmail(event.email);
// // //       if (emailError != null) {
// // //         emit(RegistrationFailure(error: emailError));
// // //         return;
// // //       }
// // //
// // //       final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
// // //       if (phoneError != null) {
// // //         emit(RegistrationFailure(error: phoneError));
// // //         return;
// // //       }
// // //
// // //       final passwordError = Validators.validatePassword(event.password);
// // //       if (passwordError != null) {
// // //         emit(RegistrationFailure(error: passwordError));
// // //         return;
// // //       }
// // //
// // //       final confirmPasswordError = Validators.validateConfirmPassword(
// // //         event.confirmPassword,
// // //         event.password,
// // //       );
// // //       if (confirmPasswordError != null) {
// // //         emit(RegistrationFailure(error: confirmPasswordError));
// // //         return;
// // //       }
// // //
// // //       // ✅ CALL API
// // //       final response = await apiService.registerOwner(
// // //         email: event.email,
// // //         password: event.password,
// // //         username: event.fullName,
// // //         phoneNo: event.phoneNumber,
// // //       );
// // //
// // //       if (response['ok'] == true) {
// // //         emit(RegistrationSuccess(
// // //           message: response['message'] ?? 'Registration completed successfully!',
// // //         ));
// // //       } else {
// // //         emit(RegistrationFailure(
// // //           error: response['message'] ?? 'Registration failed',
// // //         ));
// // //       }
// // //     } catch (e) {
// // //       emit(RegistrationFailure(
// // //         error: 'An unexpected error occurred: ${e.toString()}',
// // //       ));
// // //     }
// // //   }
// // //
// // //   void _onRegistrationReset(
// // //       RegistrationReset event,
// // //       Emitter<RegistrationState> emit,
// // //       ) {
// // //     emit(RegistrationInitial());
// // //   }
// // // }
// //
// // // lib/blocs/registration/registration_bloc.dart
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:equatable/equatable.dart';
// //
// // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// //   final ApiService apiService = ApiService();
// //
// //   RegistrationBloc() : super(RegistrationInitial()) {
// //     on<RegistrationSubmitted>(_onRegistrationSubmitted);
// //     on<RegistrationReset>(_onRegistrationReset);
// //   }
// //
// //   Future<void> _onRegistrationSubmitted(
// //       RegistrationSubmitted event,
// //       Emitter<RegistrationState> emit,
// //       ) async {
// //     emit(RegistrationLoading());
// //
// //     try {
// //       // Validate all fields
// //       final fullNameError = Validators.validateFullName(event.fullName);
// //       if (fullNameError != null) {
// //         emit(RegistrationFailure(error: fullNameError));
// //         return;
// //       }
// //
// //       final emailError = Validators.validateEmail(event.email);
// //       if (emailError != null) {
// //         emit(RegistrationFailure(error: emailError));
// //         return;
// //       }
// //
// //       final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
// //       if (phoneError != null) {
// //         emit(RegistrationFailure(error: phoneError));
// //         return;
// //       }
// //
// //       final passwordError = Validators.validatePassword(event.password);
// //       if (passwordError != null) {
// //         emit(RegistrationFailure(error: passwordError));
// //         return;
// //       }
// //
// //       final confirmPasswordError = Validators.validateConfirmPassword(
// //         event.confirmPassword,
// //         event.password,
// //       );
// //       if (confirmPasswordError != null) {
// //         emit(RegistrationFailure(error: confirmPasswordError));
// //         return;
// //       }
// //
// //       // Call API
// //       final response = await apiService.registerOwner(
// //         email: event.email,
// //         password: event.password,
// //         username: event.fullName,
// //         phoneNo: event.phoneNumber,
// //       );
// //
// //       if (response.success) {
// //         emit(RegistrationSuccess(message: response.message));
// //       } else {
// //         // Build detailed error message
// //         String errorMessage = response.message;
// //
// //         // Add status code info
// //         if (response.statusCode > 0) {
// //           errorMessage += '\n(Status: ${response.statusCode})';
// //         }
// //
// //         // Add error code if available
// //         if (response.errorCode != null) {
// //           errorMessage += '\nError Code: ${response.errorCode}';
// //         }
// //
// //         emit(RegistrationFailure(error: errorMessage));
// //       }
// //     } catch (e) {
// //       emit(RegistrationFailure(
// //         error: 'Unexpected error: ${e.toString()}',
// //       ));
// //     }
// //   }
// //
// //   void _onRegistrationReset(
// //       RegistrationReset event,
// //       Emitter<RegistrationState> emit,
// //       ) {
// //     emit(RegistrationInitial());
// //   }
// // }
// //
// // // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// // //   RegistrationBloc() : super(RegistrationInitial()) {
// // //     on<RegistrationSubmitted>(_onRegistrationSubmitted);
// // //     on<RegistrationReset>(_onRegistrationReset);
// // //   }
// // //
// // //   Future<void> _onRegistrationSubmitted(
// // //     RegistrationSubmitted event,
// // //     Emitter<RegistrationState> emit,
// // //   ) async {
// // //     emit(RegistrationLoading());
// // //
// // //     try {
// // //       // Validate all fields
// // //       final fullNameError = Validators.validateFullName(event.fullName);
// // //       if (fullNameError != null) {
// // //         emit(RegistrationFailure(error: fullNameError));
// // //         return;
// // //       }
// // //
// // //       final emailError = Validators.validateEmail(event.email);
// // //       if (emailError != null) {
// // //         emit(RegistrationFailure(error: emailError));
// // //         return;
// // //       }
// // //
// // //       final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
// // //       if (phoneError != null) {
// // //         emit(RegistrationFailure(error: phoneError));
// // //         return;
// // //       }
// // //
// // //       final passwordError = Validators.validatePassword(event.password);
// // //       if (passwordError != null) {
// // //         emit(RegistrationFailure(error: passwordError));
// // //         return;
// // //       }
// // //
// // //       final confirmPasswordError = Validators.validateConfirmPassword(
// // //         event.confirmPassword,
// // //         event.password,
// // //       );
// // //       if (confirmPasswordError != null) {
// // //         emit(RegistrationFailure(error: confirmPasswordError));
// // //         return;
// // //       }
// // //
// // //       // Simulate API call
// // //       await Future.delayed(const Duration(seconds: 2));
// // //
// // //       // Success
// // //       emit(const RegistrationSuccess(
// // //         message: 'Registration completed successfully!',
// // //       ));
// // //     } catch (e) {
// // //       emit(RegistrationFailure(error: 'An unexpected error occurred: ${e.toString()}'));
// // //     }
// // //   }
// // //
// // //   void _onRegistrationReset(
// // //     RegistrationReset event,
// // //     Emitter<RegistrationState> emit,
// // //   ) {
// // //     emit(RegistrationInitial());
// // //   }
// // // }
// //
// // abstract class RegistrationEvent extends Equatable {
// //   const RegistrationEvent();
// //
// //   @override
// //   List<Object?> get props => [];
// // }
// //
// // class RegistrationSubmitted extends RegistrationEvent {
// //   final String fullName;
// //   final String email;
// //   final String phoneNumber;
// //   final String password;
// //   final String confirmPassword;
// //
// //   const RegistrationSubmitted({
// //     required this.fullName,
// //     required this.email,
// //     required this.phoneNumber,
// //     required this.password,
// //     required this.confirmPassword,
// //   });
// //
// //   @override
// //   List<Object?> get props => [fullName, email, phoneNumber, password, confirmPassword];
// // }
// //
// // class RegistrationReset extends RegistrationEvent {}
// //
// // // ============================================
// // // REGISTRATION BLOC - STATES
// // // ============================================
// //
// // // lib/blocs/registration/registration_state.dart
// //
// //
// // abstract class RegistrationState extends Equatable {
// //   const RegistrationState();
// //
// //   @override
// //   List<Object?> get props => [];
// // }
// //
// // class RegistrationInitial extends RegistrationState {}
// //
// // class RegistrationLoading extends RegistrationState {}
// //
// // class RegistrationSuccess extends RegistrationState {
// //   final String message;
// //
// //   const RegistrationSuccess({required this.message});
// //
// //   @override
// //   List<Object?> get props => [message];
// // }
// //
// // class RegistrationFailure extends RegistrationState {
// //   final String error;
// //
// //   const RegistrationFailure({required this.error});
// //
// //   @override
// //   List<Object?> get props => [error];
// // }

// // import 'package:equatable/equatable.dart';

// // import 'package:flutter_bloc/flutter_bloc.dart';

// // import 'package:vertical_living/services/core/api_service_auth.dart';
// // import 'package:vertical_living/utils/validators.dart';
// // import 'package:vertical_living/utils/error_helper.dart';

// // abstract class RegistrationEvent extends Equatable {
// //   const RegistrationEvent();

// //   @override
// //   List<Object?> get props => [];
// // }

// // class RegistrationSubmitted extends RegistrationEvent {
// //   final String fullName;
// //   final String email;
// //   final String phoneNumber;
// //   final String password;
// //   final String confirmPassword;

// //   const RegistrationSubmitted({
// //     required this.fullName,
// //     required this.email,
// //     required this.phoneNumber,
// //     required this.password,
// //     required this.confirmPassword,
// //   });

// //   @override
// //   List<Object?> get props => [fullName, email, phoneNumber, password, confirmPassword];
// // }

// // class RegistrationReset extends RegistrationEvent {}

// // abstract class RegistrationState extends Equatable {
// //   const RegistrationState();

// //   @override
// //   List<Object?> get props => [];
// // }

// // class RegistrationInitial extends RegistrationState {}

// // class RegistrationLoading extends RegistrationState {}

// // class RegistrationSuccess extends RegistrationState {
// //   final String message;

// //   const RegistrationSuccess({required this.message});

// //   @override
// //   List<Object?> get props => [message];
// // }

// // class RegistrationFailure extends RegistrationState {
// //   final String error;

// //   const RegistrationFailure({required this.error});

// //   @override
// //   List<Object?> get props => [error];
// // }

// // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// //   final ApiService apiService = ApiService();

// //   RegistrationBloc() : super(RegistrationInitial()) {
// //     on<RegistrationSubmitted>(_onRegistrationSubmitted);
// //     on<RegistrationReset>(_onRegistrationReset);
// //   }

// //   Future<void> _onRegistrationSubmitted(
// //       RegistrationSubmitted event,
// //       Emitter<RegistrationState> emit,
// //       ) async {
// //     emit(RegistrationLoading());

// //     try {
// //       final fullNameError = Validators.validateFullName(event.fullName);
// //       if (fullNameError != null) {
// //         emit(RegistrationFailure(error: fullNameError));
// //         return;
// //       }

// //       final emailError = Validators.validateEmail(event.email);
// //       if (emailError != null) {
// //         emit(RegistrationFailure(error: emailError));
// //         return;
// //       }

// //       final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
// //       if (phoneError != null) {
// //         emit(RegistrationFailure(error: phoneError));
// //         return;
// //       }

// //       final passwordError = Validators.validatePassword(event.password);
// //       if (passwordError != null) {
// //         emit(RegistrationFailure(error: passwordError));
// //         return;
// //       }

// //       final confirmPasswordError = Validators.validateConfirmPassword(
// //         event.confirmPassword,
// //         event.password,
// //       );
// //       if (confirmPasswordError != null) {
// //         emit(RegistrationFailure(error: confirmPasswordError));
// //         return;
// //       }

// //       final response = await apiService.registerOwner(
// //         email: event.email,
// //         password: event.password,
// //         username: event.fullName,
// //         phoneNo: event.phoneNumber,
// //       );

// //       if (response.success) {
// //         emit(RegistrationSuccess(message: response.message));
// //       } else {
// //         final userFriendlyError = ErrorHelper.getRegistrationError(response.message, response.statusCode);
// //         emit(RegistrationFailure(error: userFriendlyError));
// //       }
// //     } catch (e) {
// //       final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
// //       emit(RegistrationFailure(error: userFriendlyError));
// //     }
// //   }

// //   void _onRegistrationReset(
// //       RegistrationReset event,
// //       Emitter<RegistrationState> emit,
// //       ) {
// //     emit(RegistrationInitial());
// //   }
// // }
// import 'dart:convert';
// import 'package:equatable/equatable.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/validators.dart';
// import 'package:vertical_living/utils/error_helper.dart';

// // ─── EVENTS ───────────────────────────────────────────────────────────────────

// abstract class RegistrationEvent extends Equatable {
//   const RegistrationEvent();
//   @override
//   List<Object?> get props => [];
// }

// class RegistrationSubmitted extends RegistrationEvent {
//   final String fullName;
//   final String email;
//   final String phoneNumber;
//   final String password;
//   final String confirmPassword;
//   final String? invite; // null = owner self-registration via 110A flow

//   const RegistrationSubmitted({
//     required this.fullName,
//     required this.email,
//     required this.phoneNumber,
//     required this.password,
//     required this.confirmPassword,
//     this.invite,
//   });

//   @override
//   List<Object?> get props => [
//     fullName,
//     email,
//     phoneNumber,
//     password,
//     confirmPassword,
//     invite,
//   ];
// }

// class RegistrationReset extends RegistrationEvent {}

// // ─── STATES ───────────────────────────────────────────────────────────────────

// abstract class RegistrationState extends Equatable {
//   const RegistrationState();
//   @override
//   List<Object?> get props => [];
// }

// class RegistrationInitial extends RegistrationState {}

// class RegistrationLoading extends RegistrationState {}

// class RegistrationSuccess extends RegistrationState {
//   final String message;
//   final UserRole role; // resolved from API response

//   const RegistrationSuccess({required this.message, required this.role});

//   @override
//   List<Object?> get props => [message, role];
// }

// class RegistrationFailure extends RegistrationState {
//   final String error;
//   const RegistrationFailure({required this.error});

//   @override
//   List<Object?> get props => [error];
// }

// // ─── BLOC ─────────────────────────────────────────────────────────────────────

// class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
//   final ApiService apiService = ApiService();

//   RegistrationBloc() : super(RegistrationInitial()) {
//     on<RegistrationSubmitted>(_onRegistrationSubmitted);
//     on<RegistrationReset>(_onRegistrationReset);
//   }

//   Future<void> _onRegistrationSubmitted(
//     RegistrationSubmitted event,
//     Emitter<RegistrationState> emit,
//   ) async {
//     emit(RegistrationLoading());

//     try {
//       // ── Client-side validation ────────────────────────────────────────────
//       final fullNameError = Validators.validateFullName(event.fullName);
//       if (fullNameError != null) {
//         emit(RegistrationFailure(error: fullNameError));
//         return;
//       }
//       final emailError = Validators.validateEmail(event.email);
//       if (emailError != null) {
//         emit(RegistrationFailure(error: emailError));
//         return;
//       }
//       final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
//       if (phoneError != null) {
//         emit(RegistrationFailure(error: phoneError));
//         return;
//       }
//       final passwordError = Validators.validatePassword(event.password);
//       if (passwordError != null) {
//         emit(RegistrationFailure(error: passwordError));
//         return;
//       }
//       final confirmError = Validators.validateConfirmPassword(
//         event.confirmPassword,
//         event.password,
//       );
//       if (confirmError != null) {
//         emit(RegistrationFailure(error: confirmError));
//         return;
//       }

//       // ── Single unified registration call ──────────────────────────────────
//       // invite is null for owner self-reg (use 110A instead),
//       // or a Base64 token for CTO / staff / worker / client invite flows.
//       final response = await apiService.registerUser(
//         email: event.email.trim(),
//         password: event.password,
//         name: event.fullName.trim(),
//         phoneNo: event.phoneNumber.trim(),
//         invite: event.invite,
//       );

//       if (response.success && response.data != null) {
//         final data = response.data!;

//         // ── Resolve role returned by API ──────────────────────────────────
//         final roleStr = (data['role'] as String? ?? '').toLowerCase();
//         final UserRole resolvedRole = _parseRole(roleStr);

//         // ── Auto-login: persist session just like LoginBloc does ──────────
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.setBool('is_logged_in', true);
//         await prefs.setString('user_role', roleStr);
//         await prefs.setString('user_data', jsonEncode(data));

//         final String? userId = _extractUserId(data);
//         if (userId != null) await prefs.setString('user_id', userId);

//         if (data.containsKey('token')) {
//           await prefs.setString('token', data['token'].toString());
//         }

//         emit(
//           RegistrationSuccess(message: response.message, role: resolvedRole),
//         );
//       } else {
//         final userFriendlyError = ErrorHelper.getRegistrationError(
//           response.message,
//           response.statusCode,
//         );
//         emit(RegistrationFailure(error: userFriendlyError));
//       }
//     } catch (e) {
//       emit(
//         RegistrationFailure(
//           error: ErrorHelper.getUserFriendlyError(e.toString(), null),
//         ),
//       );
//     }
//   }

//   void _onRegistrationReset(
//     RegistrationReset event,
//     Emitter<RegistrationState> emit,
//   ) {
//     emit(RegistrationInitial());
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
// } 
import'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/validators.dart';
import 'package:vertical_living/utils/error_helper.dart';

// ─── EVENTS ───────────────────────────────────────────────────────────────────

abstract class RegistrationEvent extends Equatable {
  const RegistrationEvent();
  @override
  List<Object?> get props => [];
}

/// Invite-based registration for CTO / staff / worker / client.
/// Also handles owner invite flow — pass the Base64 invite token.
class RegistrationSubmitted extends RegistrationEvent {
  final String fullName;
  final String email;
  final String phoneNumber;
  final String password;
  final String confirmPassword;
  final String? invite;

  const RegistrationSubmitted({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.confirmPassword,
    this.invite,
  });

  @override
  List<Object?> get props => [
    fullName,
    email,
    phoneNumber,
    password,
    confirmPassword,
    invite,
  ];
}

/// Owner + Organization creation in one step (API 110A).
class OrgOwnerRegistrationSubmitted extends RegistrationEvent {
  final String username;
  final String email;
  final String phoneNo;
  final String password;
  final String confirmPassword;
  final String organizationName;
  final String type;
  final String address;
  final String registeredEntity;
  final String? organizationPhoneNo;
  final String? secondaryPhoneNo;
  final String? website;
  final String? gstin;
  final String? logoUrl;

  const OrgOwnerRegistrationSubmitted({
    required this.username,
    required this.email,
    required this.phoneNo,
    required this.password,
    required this.confirmPassword,
    required this.organizationName,
    required this.type,
    required this.address,
    required this.registeredEntity,
    this.organizationPhoneNo,
    this.secondaryPhoneNo,
    this.website,
    this.gstin,
    this.logoUrl,
  });

  @override
  List<Object?> get props => [
    username,
    email,
    phoneNo,
    password,
    confirmPassword,
    organizationName,
    type,
    address,
    registeredEntity,
  ];
}

class RegistrationReset extends RegistrationEvent {}

// ─── STATES ───────────────────────────────────────────────────────────────────

abstract class RegistrationState extends Equatable {
  const RegistrationState();
  @override
  List<Object?> get props => [];
}

class RegistrationInitial extends RegistrationState {}

class RegistrationLoading extends RegistrationState {}

class RegistrationSuccess extends RegistrationState {
  final String message;
  final UserRole role;

  const RegistrationSuccess({required this.message, required this.role});

  @override
  List<Object?> get props => [message, role];
}

class RegistrationFailure extends RegistrationState {
  final String error;
  const RegistrationFailure({required this.error});

  @override
  List<Object?> get props => [error];
}

// ─── BLOC ─────────────────────────────────────────────────────────────────────

class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  final ApiService apiService = ApiService();

  RegistrationBloc() : super(RegistrationInitial()) {
    on<RegistrationSubmitted>(_onRegistrationSubmitted);
    on<OrgOwnerRegistrationSubmitted>(_onOrgOwnerRegistrationSubmitted);
    on<RegistrationReset>(_onRegistrationReset);
  }

  // ── Invite-based / unified registration ───────────────────────────────────

  Future<void> _onRegistrationSubmitted(
    RegistrationSubmitted event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(RegistrationLoading());

    try {
      final fullNameError = Validators.validateFullName(event.fullName);
      if (fullNameError != null) {
        emit(RegistrationFailure(error: fullNameError));
        return;
      }
      final emailError = Validators.validateEmail(event.email);
      if (emailError != null) {
        emit(RegistrationFailure(error: emailError));
        return;
      }
      final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
      if (phoneError != null) {
        emit(RegistrationFailure(error: phoneError));
        return;
      }
      final passwordError = Validators.validatePassword(event.password);
      if (passwordError != null) {
        emit(RegistrationFailure(error: passwordError));
        return;
      }
      final confirmError = Validators.validateConfirmPassword(
        event.confirmPassword,
        event.password,
      );
      if (confirmError != null) {
        emit(RegistrationFailure(error: confirmError));
        return;
      }

      final response = await apiService.registerUser(
        email: event.email.trim(),
        password: event.password,
        name: event.fullName.trim(),
        phoneNo: event.phoneNumber.trim(),
        invite: event.invite,
      );

      if (response.success && response.data != null) {
        await _persistSession(response.data!);
        final resolvedRole = _parseRole(
          (response.data!['role'] as String? ?? '').toLowerCase(),
        );
        emit(
          RegistrationSuccess(message: response.message, role: resolvedRole),
        );
      } else {
        emit(
          RegistrationFailure(
            error: ErrorHelper.getRegistrationError(
              response.message,
              response.statusCode,
            ),
          ),
        );
      }
    } catch (e) {
      emit(
        RegistrationFailure(
          error: ErrorHelper.getUserFriendlyError(e.toString(), null),
        ),
      );
    }
  }

  // ── Org + Owner creation (API 110A) ───────────────────────────────────────

  Future<void> _onOrgOwnerRegistrationSubmitted(
    OrgOwnerRegistrationSubmitted event,
    Emitter<RegistrationState> emit,
  ) async {
    emit(RegistrationLoading());

    try {
      final nameError = Validators.validateFullName(event.username);
      if (nameError != null) {
        emit(RegistrationFailure(error: nameError));
        return;
      }
      final emailError = Validators.validateEmail(event.email);
      if (emailError != null) {
        emit(RegistrationFailure(error: emailError));
        return;
      }
      final phoneError = Validators.validatePhoneNumber(event.phoneNo);
      if (phoneError != null) {
        emit(RegistrationFailure(error: phoneError));
        return;
      }
      final passwordError = Validators.validatePassword(event.password);
      if (passwordError != null) {
        emit(RegistrationFailure(error: passwordError));
        return;
      }
      final confirmError = Validators.validateConfirmPassword(
        event.confirmPassword,
        event.password,
      );
      if (confirmError != null) {
        emit(RegistrationFailure(error: confirmError));
        return;
      }

      final response = await apiService.registerOrgAndOwner(
        email: event.email,
        password: event.password,
        username: event.username,
        phoneNo: event.phoneNo,
        organizationName: event.organizationName,
        type: event.type,
        address: event.address,
        registeredEntity: event.registeredEntity,
        organizationPhoneNo: event.organizationPhoneNo,
        secondaryPhoneNo: event.secondaryPhoneNo,
        website: event.website,
        gstin: event.gstin,
        logoUrl: event.logoUrl,
      );

      if (response.success && response.data != null) {
        await _persistSession(response.data!);
        // 110A always creates an owner
        emit(
          RegistrationSuccess(message: response.message, role: UserRole.owner),
        );
      } else {
        emit(
          RegistrationFailure(
            error: ErrorHelper.getRegistrationError(
              response.message,
              response.statusCode,
            ),
          ),
        );
      }
    } catch (e) {
      emit(
        RegistrationFailure(
          error: ErrorHelper.getUserFriendlyError(e.toString(), null),
        ),
      );
    }
  }

  void _onRegistrationReset(
    RegistrationReset event,
    Emitter<RegistrationState> emit,
  ) {
    emit(RegistrationInitial());
  }

  // ── shared helpers ────────────────────────────────────────────────────────

  /// Persists session data to SharedPreferences after a successful registration.
  /// Mirrors exactly what LoginBloc does so the user is auto-logged in.
  Future<void> _persistSession(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final roleStr = (data['role'] as String? ?? '').toLowerCase();

    await prefs.setBool('is_logged_in', true);
    await prefs.setString('user_role', roleStr);
    await prefs.setString('user_data', jsonEncode(data));

    final userId = _extractUserId(data);
    if (userId != null) await prefs.setString('user_id', userId);

    if (data.containsKey('token')) {
      await prefs.setString('token', data['token'].toString());
    }
  }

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
}
