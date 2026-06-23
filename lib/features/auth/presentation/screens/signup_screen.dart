import 'package:culture_egypt/app/routes/app_routes.dart';
import 'package:culture_egypt/core/utils/validators.dart';
import 'package:culture_egypt/core/widgets/adaptive_page.dart';
import 'package:culture_egypt/core/widgets/app_text_field.dart';
import 'package:culture_egypt/core/widgets/primary_button.dart';
import 'package:culture_egypt/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:culture_egypt/features/auth/presentation/widgets/auth_panel.dart';
import 'package:culture_egypt/features/auth/presentation/widgets/egypt_background.dart';
import 'package:culture_egypt/features/auth/presentation/widgets/egypt_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final user = await ref
        .read(authViewModelProvider.notifier)
        .register(
          fullName: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (!mounted || user == null) {
      return;
    }

    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);
    final viewModel = ref.read(authViewModelProvider.notifier);

    return Scaffold(
      body: EgyptBackground(
        child: AdaptivePage(
          child: AuthPanel(
            child: Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const EgyptLogo(size: 64),
                    const SizedBox(height: 30),
                    AppTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      icon: Icons.badge_outlined,
                      textInputAction: TextInputAction.next,
                      validator: Validators.requiredFullName,
                      autofillHints: const [AutofillHints.name],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _emailController,
                      label: 'Email',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.requiredEmail,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _passwordController,
                      label: 'Password',
                      icon: Icons.lock_outline_rounded,
                      obscureText: state.obscurePassword,
                      textInputAction: TextInputAction.next,
                      validator: Validators.strongPassword,
                      autofillHints: const [AutofillHints.newPassword],
                      suffixIcon: IconButton(
                        tooltip: state.obscurePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: viewModel.togglePasswordVisibility,
                        icon: Icon(
                          state.obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _confirmPasswordController,
                      label: 'Confirm Password',
                      icon: Icons.verified_user_outlined,
                      obscureText: state.obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      validator: (value) => Validators.confirmPassword(
                        value,
                        _passwordController.text,
                      ),
                      autofillHints: const [AutofillHints.newPassword],
                      suffixIcon: IconButton(
                        tooltip: state.obscureConfirmPassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: viewModel.toggleConfirmPasswordVisibility,
                        icon: Icon(
                          state.obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    if (state.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        state.errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: 'Create Account',
                      icon: Icons.person_add_alt_1_rounded,
                      isLoading: state.isLoading,
                      onPressed: () {
                        TextInput.finishAutofillContext();
                        _submit();
                      },
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(AppRoutes.login),
                      child: const Text('Already have an account? Login'),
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
