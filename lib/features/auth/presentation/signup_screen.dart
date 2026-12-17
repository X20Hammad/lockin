// Sign-up UI for future account authentication.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/route_names.dart';
import '../application/auth_controller.dart';
import '../domain/auth_repository.dart';
import 'auth_shared.dart';
import 'auth_validation.dart';

/// Email/password sign-up screen; account creation remains unimplemented.
class SignUpScreen extends ConsumerStatefulWidget {
  /// Creates the sign-up screen.
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      final auth = ref.read(authControllerProvider);
      if (!mounted) return;
      if (auth.isAuthenticated) {
        context.go(RoutePaths.emailVerification);
      }
    } on AuthenticationNotImplementedException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        final authError = ref.read(authControllerProvider).error;
        setState(
          () => _error =
              authError ?? 'Could not create the account. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    return AuthScreenScaffold(
      eyebrow: 'New account',
      title: 'Create your Lockin account',
      subtitle: 'Future account features will be able to associate your existing local data deliberately.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthEmailField(
              controller: _emailController,
              validator: AuthValidation.email,
            ),
            const SizedBox(height: AppConstants.spacing16),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: AuthValidation.password,
            ),
            const SizedBox(height: AppConstants.spacing16),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmation,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => loading ? null : _submit(),
              decoration: InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: const Icon(Icons.lock_reset),
                suffixIcon: IconButton(
                  tooltip: _obscureConfirmation
                      ? 'Show password'
                      : 'Hide password',
                  onPressed: () {
                    setState(
                      () => _obscureConfirmation = !_obscureConfirmation,
                    );
                  },
                  icon: Icon(
                    _obscureConfirmation
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (value) => AuthValidation.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            const SizedBox(height: AppConstants.spacing16),
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: AppConstants.spacing12),
            ],
            FilledButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Create account'),
            ),
            const SizedBox(height: AppConstants.spacing12),
            OutlinedButton.icon(
              onPressed: loading
                  ? null
                  : () async {
                      await ref
                          .read(authControllerProvider.notifier)
                          .continueAsGuest();
                      if (context.mounted) context.go(RoutePaths.today);
                    },
              icon: const Icon(Icons.offline_bolt_outlined),
              label: const Text('Continue in local mode'),
            ),
            const SizedBox(height: AppConstants.spacing8),
            TextButton(
              onPressed: loading
                  ? null
                  : () => context.pushReplacement(RoutePaths.login),
              child: const Text('Already have an account? Log in'),
            ),
          ],
        ),
      ),
    );
  }
}
