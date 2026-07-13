import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide Badge;
import 'package:provider/provider.dart';

import '../../data/repositories/avatar_repository_impl.dart';
import '../../core/theme/avatar_colors.dart';
import '../../domain/usecases/avatar_usecases.dart';
import '../providers/avatar_provider.dart';
import 'avatar_shell.dart';
import 'auth_pages.dart';

class AuthGate extends StatelessWidget {
  final bool firebaseReady;
  final AvatarRepositoryImpl repository;

  const AuthGate({
    super.key,
    required this.firebaseReady,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) {
      return const FirebaseSetupView();
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const FirebaseSetupView(
            message:
                'Firebase Auth is not fully configured yet. Enable Email/Password and Google sign-in in the Firebase Console.',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CupertinoPageScaffold(
            child: Center(child: CupertinoActivityIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const LoginView();
        }

        return ChangeNotifierProvider(
          key: ValueKey(user.uid),
          create: (_) => AvatarProvider(
            repository: repository,
            getCitiesUseCase: GetCitiesUseCase(repository),
            getUserProfileUseCase: GetUserProfileUseCase(repository),
            getLocationUseCase: GetLocationUseCase(repository),
            completeTaskUseCase: CompleteTaskUseCase(repository),
            uploadTaskPhotoUseCase: UploadTaskPhotoUseCase(repository),
          )
            ..init()
            ..startLocationTracking(),
          child: const AvatarShell(),
        );
      },
    );
  }
}

class FirebaseSetupView extends StatelessWidget {
  final String? message;

  const FirebaseSetupView({
    super.key,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AvatarColors.darkBlue,
              AvatarColors.royalBlue,
              Color(0xFF09111F)
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.exclamationmark_shield_fill,
                    color: AvatarColors.gold, size: 72),
                const SizedBox(height: 20),
                const Text(
                  'Firebase setup needed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  message ??
                      'Add Firebase config files for Android, iOS, and web so the login and signup screens can connect to your project.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white70, fontSize: 15, height: 1.5),
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AvatarColors.darkCard.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: AvatarColors.gold.withValues(alpha: 0.25)),
                  ),
                  child: const Text(
                    'Once Firebase is configured, the app will show email/password login, signup, and Google sign-in automatically.',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 14, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
