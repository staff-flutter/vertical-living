import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/error_helper.dart';

/// ----- EVENT CLASSES -----
abstract class LoginEvent extends Equatable {
  const LoginEvent();

  @override
  List<Object?> get props => [];
}

class LoginSubmitted extends LoginEvent {
  final String email;
  final String password;
  final String role; // 'owner', 'cto', 'staff', 'worker', 'client'

  const LoginSubmitted({
    required this.email,
    required this.password,
    required this.role,
  });

  @override
  List<Object?> get props => [email, password, role];
}

class LoginReset extends LoginEvent {}

/// ----- STATE CLASSES -----
abstract class LoginState extends Equatable {
  const LoginState();

  @override
  List<Object?> get props => [];
}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  final String message;

  const LoginSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class LoginFailure extends LoginState {
  final String error;
  const LoginFailure({required this.error});

  @override
  List<Object?> get props => [error];
}

/// ----- BLOC CLASS -----
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final ApiService apiService = ApiService();

  // Maintain role state
  UserRole? currentRole;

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
      if (email.startsWith('mailto:')) {
        email = email.substring(7);
      }

      // Determine role
      switch (event.role.toLowerCase()) {
        case 'owner':
          currentRole = UserRole.owner; // Assuming enum or string
          break;
        case 'cto':
          currentRole = UserRole.cto;
          break;
        case 'staff':
          currentRole = UserRole.staff;
          break;
        case 'worker':
          currentRole = UserRole.worker;
          break;
        case 'client':
          currentRole = UserRole.client;
          break;
        default:
          currentRole = UserRole.owner;
      }

      // Call API based on role
      late ApiResponse<Map<String, dynamic>> response;

      switch (currentRole) {
        case UserRole.owner:
          response = await apiService.loginOwner(email: email, password: event.password);
          break;
        case UserRole.cto:
          response = await apiService.loginCTO(email: email, password: event.password);
          break;
        case UserRole.staff:
          response = await apiService.loginStaff(email: email, password: event.password);
          break;
        case UserRole.worker:
          response = await apiService.loginWorker(email: email, password: event.password);
          break;
        case UserRole.client:
          response = await apiService.loginClient(email: email, password: event.password);
          break;
        default:
          await apiService.loginOwner(
            email: email,
            password: event.password,
          );
      }

      // Process response
      if (response.success) {
        print('🔐 Login successful, saving session data...');
        // Save session data locally
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_logged_in', true);
        await prefs.setString('user_role', currentRole.toString().split('.').last);
        if (response.data != null && response.data!['token'] != null) {
          await prefs.setString('token', response.data!['token']);
          print('🔐 Token saved: ${response.data!['token'].substring(0, 20)}...');
        }
        print('🔐 Saved is_logged_in: true');
        print('🔐 Saved user_role: ${currentRole.toString().split('.').last}');
        emit(LoginSuccess(message: response.message));
      } else {
        final userFriendlyError = ErrorHelper.getLoginError(response.message, response.statusCode);
        emit(LoginFailure(error: userFriendlyError));
      }
    } catch (e) {
      final userFriendlyError = ErrorHelper.getUserFriendlyError(e.toString(), null);
      emit(LoginFailure(error: userFriendlyError));
    }
  }

  void _onLoginReset(LoginReset event, Emitter<LoginState> emit) {
    emit(LoginInitial());
  }

  void setRole(UserRole role) {
    currentRole = role;
  }
}
