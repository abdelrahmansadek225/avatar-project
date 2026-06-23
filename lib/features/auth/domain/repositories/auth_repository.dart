import 'package:culture_egypt/features/auth/domain/entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  });
}
