import 'package:culture_egypt/core/di/service_locator.dart';
import 'package:culture_egypt/features/auth/domain/entities/auth_user.dart';
import 'package:culture_egypt/features/auth/domain/usecases/login_usecase.dart';
import 'package:culture_egypt/features/auth/domain/usecases/register_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authViewModelProvider =
    StateNotifierProvider.autoDispose<AuthViewModel, AuthState>((ref) {
      return AuthViewModel(
        loginUseCase: getIt<LoginUseCase>(),
        registerUseCase: getIt<RegisterUseCase>(),
      );
    });

class AuthState {
  const AuthState({
    this.isLoading = false,
    this.rememberMe = false,
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.user,
    this.errorMessage,
  });

  final bool isLoading;
  final bool rememberMe;
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final AuthUser? user;
  final String? errorMessage;

  AuthState copyWith({
    bool? isLoading,
    bool? rememberMe,
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    AuthUser? user,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      rememberMe: rememberMe ?? this.rememberMe,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword:
          obscureConfirmPassword ?? this.obscureConfirmPassword,
      user: user ?? this.user,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AuthViewModel extends StateNotifier<AuthState> {
  AuthViewModel({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
  }) : _loginUseCase = loginUseCase,
       _registerUseCase = registerUseCase,
       super(const AuthState());

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;

  void toggleRememberMe(bool? value) {
    state = state.copyWith(rememberMe: value ?? false, clearError: true);
  }

  void togglePasswordVisibility() {
    state = state.copyWith(
      obscurePassword: !state.obscurePassword,
      clearError: true,
    );
  }

  void toggleConfirmPasswordVisibility() {
    state = state.copyWith(
      obscureConfirmPassword: !state.obscureConfirmPassword,
      clearError: true,
    );
  }

  Future<AuthUser?> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _loginUseCase(
        LoginParams(
          email: email,
          password: password,
          rememberMe: state.rememberMe,
        ),
      );
      state = state.copyWith(isLoading: false, user: user);
      return user;
    } on Exception catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
      return null;
    }
  }

  Future<AuthUser?> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _registerUseCase(
        RegisterParams(fullName: fullName, email: email, password: password),
      );
      state = state.copyWith(isLoading: false, user: user);
      return user;
    } on Exception catch (error) {
      state = state.copyWith(isLoading: false, errorMessage: error.toString());
      return null;
    }
  }
}
