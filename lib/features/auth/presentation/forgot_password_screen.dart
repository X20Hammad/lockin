// Forgot-password UI for future account authentication.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/route_names.dart';
import '../application/auth_controller.dart';
import '../domain/auth_repository.dart';
import 'auth_shared.dart';
import 'auth_validation.dart';

/// Password-reset request screen; no reset provider is connected yet.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  /// Creates the forgot-password screen.
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _error;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    setState(() => _sent = false);
    try {
      await ref
          .read(authControllerProvider.notifier)
          .sendPasswordReset(email: _emailController.text.trim());
      if (mounted) {
        setState(() {
          _sent = true;
        });
      }
    } on AuthenticationNotImplementedException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        final authError = ref.read(authControllerProvider).error;
        setState(() {
          _error =
              authError ??
              'Could not send the reset request. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(authControllerProvider).isLoading;
    return AuthScreenScaffold(
      eyebrow: 'Account recovery',
      title: 'Reset your password',
      subtitle: 'Enter the email associated with an account. Password reset will become available when authentication is connected.',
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
            if (_sent) ...[
              const Text(
                'If an account exists for that email, a password-reset link was sent.',
              ),
              const SizedBox(height: AppConstants.spacing12),
            ],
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
                  : const Text('Send reset request'),
            ),
            const SizedBox(height: AppConstants.spacing12),
            OutlinedButton(
              onPressed: loading
                  ? null
                  : () => context.pushReplacement(RoutePaths.login),
              child: const Text('Back to login'),
            ),
          ],
        ),
      ),
    );
  }
}
