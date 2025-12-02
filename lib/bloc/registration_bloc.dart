// import 'package:flutter_bloc/flutter_bloc.dart';
//
// //without api
// // abstract class RegistrationEvent {}
//
// // class RegistrationSubmitted extends RegistrationEvent {
// //   final String fullName;
// //   final String email;
// //   final String phone;
// //   final String password;
// //   final String confirmPassword;
//
// //   RegistrationSubmitted(
// //       {required this.fullName,
// //       required this.email,
// //       required this.phone,
// //       required this.password,
// //       required this.confirmPassword});
// // }
//
// // abstract class RegistrationState {}
//
// // class RegistrationInitial extends RegistrationState {}
//
// // class RegistrationLoading extends RegistrationState {}
//
// // class RegistrationSuccess extends RegistrationState {}
//
// // class RegistrationFailure extends RegistrationState {
// //   final String error;
//
// //   RegistrationFailure(this.error);
// // }
//
// // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// //   RegistrationBloc() : super(RegistrationInitial()) {
// //     on<RegistrationSubmitted>((event, emit) async {
// //       emit(RegistrationLoading());
// //       await Future.delayed(Duration(seconds: 2)); // Mock load
//
// //       if (event.password != event.confirmPassword) {
// //         emit(RegistrationFailure("Passwords do not match"));
// //       } else if (event.email.isEmpty || event.fullName.isEmpty) {
// //         emit(RegistrationFailure("All fields are required"));
// //       } else {
// //         emit(RegistrationSuccess());
// //       }
// //     });
// //   }
// // }
//
// //  with api
//
// import 'package:equatable/equatable.dart';
// import 'package:vertical_kiving/utils/validators.dart';
// // lib/blocs/registration/registration_bloc.dart
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
//
// import '../services/core/api_service_auth.dart';
//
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
// //       // ✅ CALL API
// //       final response = await apiService.registerOwner(
// //         email: event.email,
// //         password: event.password,
// //         username: event.fullName,
// //         phoneNo: event.phoneNumber,
// //       );
// //
// //       if (response['ok'] == true) {
// //         emit(RegistrationSuccess(
// //           message: response['message'] ?? 'Registration completed successfully!',
// //         ));
// //       } else {
// //         emit(RegistrationFailure(
// //           error: response['message'] ?? 'Registration failed',
// //         ));
// //       }
// //     } catch (e) {
// //       emit(RegistrationFailure(
// //         error: 'An unexpected error occurred: ${e.toString()}',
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
//
// // lib/blocs/registration/registration_bloc.dart
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:equatable/equatable.dart';
//
// class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
//   final ApiService apiService = ApiService();
//
//   RegistrationBloc() : super(RegistrationInitial()) {
//     on<RegistrationSubmitted>(_onRegistrationSubmitted);
//     on<RegistrationReset>(_onRegistrationReset);
//   }
//
//   Future<void> _onRegistrationSubmitted(
//       RegistrationSubmitted event,
//       Emitter<RegistrationState> emit,
//       ) async {
//     emit(RegistrationLoading());
//
//     try {
//       // Validate all fields
//       final fullNameError = Validators.validateFullName(event.fullName);
//       if (fullNameError != null) {
//         emit(RegistrationFailure(error: fullNameError));
//         return;
//       }
//
//       final emailError = Validators.validateEmail(event.email);
//       if (emailError != null) {
//         emit(RegistrationFailure(error: emailError));
//         return;
//       }
//
//       final phoneError = Validators.validatePhoneNumber(event.phoneNumber);
//       if (phoneError != null) {
//         emit(RegistrationFailure(error: phoneError));
//         return;
//       }
//
//       final passwordError = Validators.validatePassword(event.password);
//       if (passwordError != null) {
//         emit(RegistrationFailure(error: passwordError));
//         return;
//       }
//
//       final confirmPasswordError = Validators.validateConfirmPassword(
//         event.confirmPassword,
//         event.password,
//       );
//       if (confirmPasswordError != null) {
//         emit(RegistrationFailure(error: confirmPasswordError));
//         return;
//       }
//
//       // Call API
//       final response = await apiService.registerOwner(
//         email: event.email,
//         password: event.password,
//         username: event.fullName,
//         phoneNo: event.phoneNumber,
//       );
//
//       if (response.success) {
//         emit(RegistrationSuccess(message: response.message));
//       } else {
//         // Build detailed error message
//         String errorMessage = response.message;
//
//         // Add status code info
//         if (response.statusCode > 0) {
//           errorMessage += '\n(Status: ${response.statusCode})';
//         }
//
//         // Add error code if available
//         if (response.errorCode != null) {
//           errorMessage += '\nError Code: ${response.errorCode}';
//         }
//
//         emit(RegistrationFailure(error: errorMessage));
//       }
//     } catch (e) {
//       emit(RegistrationFailure(
//         error: 'Unexpected error: ${e.toString()}',
//       ));
//     }
//   }
//
//   void _onRegistrationReset(
//       RegistrationReset event,
//       Emitter<RegistrationState> emit,
//       ) {
//     emit(RegistrationInitial());
//   }
// }
//
// // class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
// //   RegistrationBloc() : super(RegistrationInitial()) {
// //     on<RegistrationSubmitted>(_onRegistrationSubmitted);
// //     on<RegistrationReset>(_onRegistrationReset);
// //   }
// //
// //   Future<void> _onRegistrationSubmitted(
// //     RegistrationSubmitted event,
// //     Emitter<RegistrationState> emit,
// //   ) async {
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
// //       // Simulate API call
// //       await Future.delayed(const Duration(seconds: 2));
// //
// //       // Success
// //       emit(const RegistrationSuccess(
// //         message: 'Registration completed successfully!',
// //       ));
// //     } catch (e) {
// //       emit(RegistrationFailure(error: 'An unexpected error occurred: ${e.toString()}'));
// //     }
// //   }
// //
// //   void _onRegistrationReset(
// //     RegistrationReset event,
// //     Emitter<RegistrationState> emit,
// //   ) {
// //     emit(RegistrationInitial());
// //   }
// // }
//
// abstract class RegistrationEvent extends Equatable {
//   const RegistrationEvent();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class RegistrationSubmitted extends RegistrationEvent {
//   final String fullName;
//   final String email;
//   final String phoneNumber;
//   final String password;
//   final String confirmPassword;
//
//   const RegistrationSubmitted({
//     required this.fullName,
//     required this.email,
//     required this.phoneNumber,
//     required this.password,
//     required this.confirmPassword,
//   });
//
//   @override
//   List<Object?> get props => [fullName, email, phoneNumber, password, confirmPassword];
// }
//
// class RegistrationReset extends RegistrationEvent {}
//
// // ============================================
// // REGISTRATION BLOC - STATES
// // ============================================
//
// // lib/blocs/registration/registration_state.dart
//
//
// abstract class RegistrationState extends Equatable {
//   const RegistrationState();
//
//   @override
//   List<Object?> get props => [];
// }
//
// class RegistrationInitial extends RegistrationState {}
//
// class RegistrationLoading extends RegistrationState {}
//
// class RegistrationSuccess extends RegistrationState {
//   final String message;
//
//   const RegistrationSuccess({required this.message});
//
//   @override
//   List<Object?> get props => [message];
// }
//
// class RegistrationFailure extends RegistrationState {
//   final String error;
//
//   const RegistrationFailure({required this.error});
//
//   @override
//   List<Object?> get props => [error];
// }


import 'package:equatable/equatable.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/validators.dart';
import 'package:vertical_living/utils/error_helper.dart';

abstract class RegistrationEvent extends Equatable {
  const RegistrationEvent();

  @override
  List<Object?> get props => [];
}

class RegistrationSubmitted extends RegistrationEvent {
  final String fullName;
  final String email;
  final String phoneNumber;
  final String password;
  final String confirmPassword;

  const RegistrationSubmitted({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.password,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [fullName, email, phoneNumber, password, confirmPassword];
}

class RegistrationReset extends RegistrationEvent {}


abstract class RegistrationState extends Equatable {
  const RegistrationState();

  @override
  List<Object?> get props => [];
}

class RegistrationInitial extends RegistrationState {}

class RegistrationLoading extends RegistrationState {}

class RegistrationSuccess extends RegistrationState {
  final String message;

  const RegistrationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class RegistrationFailure extends RegistrationState {
  final String error;

  const RegistrationFailure({required this.error});

  @override
  List<Object?> get props => [error];
}




class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  final ApiService apiService = ApiService();

  RegistrationBloc() : super(RegistrationInitial()) {
    on<RegistrationSubmitted>(_onRegistrationSubmitted);
    on<RegistrationReset>(_onRegistrationReset);
  }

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

      final confirmPasswordError = Validators.validateConfirmPassword(
        event.confirmPassword,
        event.password,
      );
      if (confirmPasswordError != null) {
        emit(RegistrationFailure(error: confirmPasswordError));
        return;
      }

      final response = await apiService.registerOwner(
        email: event.email,
        password: event.password,
        username: event.fullName,
        phoneNo: event.phoneNumber,
      );

      if (response.success) {
        emit(RegistrationSuccess(message: response.message));
      } else {
        final userFriendlyError = ErrorHelper.getRegistrationError(response.message, response.statusCode);
        emit(RegistrationFailure(error: userFriendlyError));
      }
    } catch (e) {
      final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
      emit(RegistrationFailure(error: userFriendlyError));
    }
  }

  void _onRegistrationReset(
      RegistrationReset event,
      Emitter<RegistrationState> emit,
      ) {
    emit(RegistrationInitial());
  }
}
