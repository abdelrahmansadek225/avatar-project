import 'package:culture_egypt/app/routes/app_routes.dart';
import 'package:culture_egypt/app/theme/app_theme.dart';
import 'package:culture_egypt/features/auth/presentation/screens/login_screen.dart';
import 'package:culture_egypt/features/auth/presentation/screens/signup_screen.dart';
import 'package:culture_egypt/features/auth/presentation/screens/welcome_screen.dart';
import 'package:culture_egypt/features/cities/presentation/screens/cities_screen.dart';
import 'package:flutter/material.dart';

class CultureEgyptApp extends StatelessWidget {
  const CultureEgyptApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Culture Egypt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.welcome,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final page = switch (settings.name) {
      AppRoutes.login => const LoginScreen(),
      AppRoutes.signup => const SignupScreen(),
      AppRoutes.home => const CitiesScreen(),
      AppRoutes.welcome || _ => const WelcomeScreen(),
    };

    return PageRouteBuilder<dynamic>(
      settings: settings,
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0.02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
