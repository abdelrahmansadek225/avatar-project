import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide Badge;

import 'core/theme/avatar_colors.dart';
import 'data/repositories/avatar_repository_impl.dart';
import 'firebase_options.dart';
import 'presentation/pages/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = true;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    firebaseReady = false;
  }

  final repository = AvatarRepositoryImpl();
  await repository.init();

  runApp(
    DevicePreview(
      enabled: false,
      builder: (context) => AvatarApp(
        firebaseReady: firebaseReady,
        repository: repository,
      ),
    ),
  );
}

class AvatarApp extends StatelessWidget {
  final bool firebaseReady;
  final AvatarRepositoryImpl repository;

  const AvatarApp({
    super.key,
    required this.firebaseReady,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Culture Egypt',
      debugShowCheckedModeBanner: false,
      locale: DevicePreview.locale(context),
      builder: (context, child) {
        child = DevicePreview.appBuilder(context, child);

        return CupertinoTheme(
          data: const CupertinoThemeData(
            brightness: Brightness.dark,
            primaryColor: AvatarColors.gold,
            scaffoldBackgroundColor: AvatarColors.darkBlue,
            barBackgroundColor: AvatarColors.darkSurface,
            textTheme: CupertinoTextThemeData(
              primaryColor: AvatarColors.gold,
              textStyle: TextStyle(
                color: Colors.white,
                decoration: TextDecoration.none,
              ),
              navLargeTitleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 28,
                color: Colors.white,
                decoration: TextDecoration.none,
              ),
              navTitleTextStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 17,
                color: Colors.white,
                decoration: TextDecoration.none,
              ),
              actionTextStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 17,
                color: AvatarColors.gold,
                decoration: TextDecoration.none,
              ),
              tabLabelTextStyle: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 10,
                color: AvatarColors.sand,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              decoration: TextDecoration.none,
            ),
            child: child,
          ),
        );
      },
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AvatarColors.gold,
          brightness: Brightness.dark,
          primary: AvatarColors.gold,
          secondary: AvatarColors.skyBlue,
          surface: AvatarColors.darkSurface,
        ),
        scaffoldBackgroundColor: AvatarColors.darkBlue,
        fontFamily: 'SF Pro Display',
        splashFactory: InkSparkle.splashFactory,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AvatarColors.darkSurface.withValues(alpha: 0.82),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(
              color: AvatarColors.gold,
              width: 1.2,
            ),
          ),
          labelStyle: const TextStyle(
            color: AvatarColors.sand,
          ),
        ),
        cardTheme: CardThemeData(
          color: AvatarColors.darkCard.withValues(alpha: 0.92),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      home: AuthGate(
        firebaseReady: firebaseReady,
        repository: repository,
      ),
    );
  }
}
