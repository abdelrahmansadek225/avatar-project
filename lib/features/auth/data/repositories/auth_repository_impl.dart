import 'package:culture_egypt/features/auth/data/models/auth_user_model.dart';
import 'package:culture_egypt/features/auth/domain/entities/auth_user.dart';
import 'package:culture_egypt/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  @override
  Future<AuthUser> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));

    return AuthUserModel(
      id: email.hashCode.abs().toString(),
      fullName: 'Culture Explorer',
      email: email.trim().toLowerCase(),
    );
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));

    return AuthUserModel(
      id: '${fullName.hashCode.abs()}-${email.hashCode.abs()}',
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
    );
  }
}
