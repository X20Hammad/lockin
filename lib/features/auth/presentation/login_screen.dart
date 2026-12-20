// Login UI for future account authentication.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/route_names.dart';
import '../application/auth_controller.dart';
import '../domain/auth_repository.dart';
import 'auth_shared.dart';
import 'auth_validation.dart';

/// Email/password login screen; authentication remains unimplemented here.
class LoginScreen extends ConsumerStatefulWidget {
  /// Creates the login screen.
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      final auth = ref.read(authControllerProvider);
      if (!mounted) return;
      if (auth.isAuthenticated && auth.user?.emailVerified == false) {
        context.go(RoutePaths.emailVerification);
      } else if (auth.isAuthenticated) {
        context.go(RoutePaths.today);
      }
    } on AuthenticationNotImplementedException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        final authError = ref.read(authControllerProvider).error;
        setState(() {
          _error = authError ?? 'Could not sign in. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    return AuthScreenScaffold(
      eyebrow: 'Welcome back',
      title: 'Log in to Lockin',
      subtitle: 'Account access is prepared for a future provider. Local mode needs no account.',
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
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => loading ? null : _submit(),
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: loading
                    ? null
                    : () => context.push(RoutePaths.forgotPassword),
                child: const Text('Forgot password?'),
              ),
            ),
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
                  : const Text('Log in'),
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
                  : () => context.pushReplacement(RoutePaths.signUp),
              child: const Text('Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}
