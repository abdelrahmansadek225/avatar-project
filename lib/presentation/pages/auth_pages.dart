import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' hide Badge;

import '../../core/theme/avatar_colors.dart';
import '../../data/services/auth_service.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _authService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } catch (e) {
      setState(() => _error = _friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _authService.signInWithGoogle();
    } catch (e) {
      setState(() => _error = _friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthShell(
      title: 'Avatar',
      subtitle:
          'Sign in to unlock cities, earn XP, and keep your progress synced.',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _AuthField(
              controller: _emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || !value.contains('@')) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _AuthField(
              controller: _passwordController,
              label: 'Password',
              obscureText: true,
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              _AuthError(text: _error!),
            ],
            const SizedBox(height: 20),
            _AuthButton(
              label: 'Sign in',
              loading: _loading,
              onPressed: _login,
            ),
            const SizedBox(height: 12),
            _GhostButton(
              label: 'Continue with Google',
              icon: CupertinoIcons.profile_circled,
              onPressed: _loginWithGoogle,
            ),
            const SizedBox(height: 18),
            CupertinoButton(
              onPressed: _loading
                  ? null
                  : () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(builder: (_) => const SignupView()),
                      );
                    },
              child: const Text(
                'Create an account',
                style: TextStyle(
                    color: AvatarColors.gold, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;

  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _authService.signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _nameController.text.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = _friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signupWithGoogle() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _authService.signInWithGoogle();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _error = _friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AuthShell(
      title: 'Create account',
      subtitle:
          'Join with email or Google to save your cities, XP, badges, and profile.',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _AuthField(
              controller: _nameController,
              label: 'Display name',
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a display name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _AuthField(
              controller: _emailController,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || !value.contains('@')) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _AuthField(
              controller: _passwordController,
              label: 'Password',
              obscureText: true,
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Password must be at least 6 characters';
                }
                return null;
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              _AuthError(text: _error!),
            ],
            const SizedBox(height: 20),
            _AuthButton(
              label: 'Create account',
              loading: _loading,
              onPressed: _signup,
            ),
            const SizedBox(height: 12),
            _GhostButton(
              label: 'Sign up with Google',
              icon: CupertinoIcons.profile_circled,
              onPressed: _signupWithGoogle,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _AuthShell({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF07111F),
              AvatarColors.darkBlue,
              Color(0xFF182B4D)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: AvatarColors.darkCard.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.06)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 30,
                          offset: const Offset(0, 20),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [
                                AvatarColors.gold,
                                AvatarColors.deepGold
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AvatarColors.gold.withValues(alpha: 0.25),
                                blurRadius: 24,
                              ),
                            ],
                          ),
                          child: const Icon(CupertinoIcons.map_fill,
                              color: AvatarColors.darkBlue, size: 34),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          subtitle,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 15, height: 1.4),
                        ),
                        const SizedBox(height: 24),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  const _AuthField({
    required this.controller,
    required this.label,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AvatarColors.sand),
        filled: true,
        fillColor: AvatarColors.darkSurface.withValues(alpha: 0.8),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none),
      ),
    );
  }
}

class _AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool loading;

  const _AuthButton({
    required this.label,
    required this.onPressed,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: loading ? null : onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AvatarColors.gold, Color(0xFFE6B84A)]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: loading
                ? const CupertinoActivityIndicator()
                : Text(
                    label,
                    style: const TextStyle(
                        color: AvatarColors.darkBlue,
                        fontWeight: FontWeight.w800),
                  ),
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _GhostButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.16)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          backgroundColor: Colors.white.withValues(alpha: 0.03),
          padding: const EdgeInsets.symmetric(horizontal: 14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _GoogleMark(icon: icon),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  final IconData icon;

  const _GoogleMark({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Icon(icon, size: 16, color: AvatarColors.darkBlue),
    );
  }
}

class _AuthError extends StatelessWidget {
  final String text;

  const _AuthError({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF6B2E2E).withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: const Color(0xFFCC6666).withValues(alpha: 0.4)),
      ),
      child: Text(text,
          style: const TextStyle(color: Color(0xFFFFD8D8), fontSize: 13)),
    );
  }
}

String _friendlyAuthError(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'configuration-not-found':
        return 'Firebase Auth is not enabled yet. Turn on Email/Password and Google sign-in in the Firebase Console, then reload.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'wrong-password':
        return 'Wrong password. Please try again.';
      case 'email-already-in-use':
        return 'This email is already registered. Try signing in instead.';
      case 'weak-password':
        return 'Use a stronger password with at least 6 characters.';
      case 'user-not-found':
        return 'No account found for this email.';
      case 'popup-blocked':
        return 'The Google sign-in popup was blocked. Allow popups and try again.';
      case 'canceled':
        return 'Google sign-in was canceled.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }

  final text = error.toString();
  if (text.contains('CONFIGURATION_NOT_FOUND')) {
    return 'Firebase Auth is not configured yet. Enable Email/Password and Google sign-in in the Firebase Console.';
  }
  return text.replaceFirst('Exception: ', '');
}
