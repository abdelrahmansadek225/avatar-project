import 'package:culture_egypt/app/routes/app_routes.dart';
import 'package:culture_egypt/app/theme/app_colors.dart';
import 'package:culture_egypt/core/widgets/adaptive_page.dart';
import 'package:culture_egypt/features/auth/presentation/widgets/auth_panel.dart';
import 'package:culture_egypt/features/auth/presentation/widgets/egypt_background.dart';
import 'package:culture_egypt/features/auth/presentation/widgets/egypt_logo.dart';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: EgyptBackground(
        child: AdaptivePage(
          maxWidth: 620,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: AuthPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const EgyptLogo(size: 86),
                    const SizedBox(height: 28),
                    Text(
                      'Plan a richer journey through Egypt with curated city guides, stories, and landmarks.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            height: 1.45,
                          ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.login),
                      icon: const Icon(Icons.login_rounded),
                      label: const Text('Login'),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () =>
                          Navigator.of(context).pushNamed(AppRoutes.signup),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Create Account'),
                    ),
                    const SizedBox(height: 24),
                    const Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _FeatureChip(label: 'History'),
                        _FeatureChip(label: 'Geography'),
                        _FeatureChip(label: 'Landmarks'),
                        _FeatureChip(label: 'Culture'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      avatar: const Icon(Icons.explore_rounded, size: 18),
      backgroundColor: AppColors.gold.withValues(alpha: 0.14),
      side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35)),
    );
  }
}
