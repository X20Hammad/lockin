// Forgot-password UI for future account authentication.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/widgets/lockin_motion.dart';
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
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.selection,
    );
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
            if (_sent) ...[
              const SizedBox(height: LockinSpacing.space4),
              const AuthInlineMessage(
                message: 'If an account exists for that email, a password-reset link was sent.',
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: LockinSpacing.space4),
              AuthInlineMessage(message: _error!, isError: true),
            ],
            const SizedBox(height: LockinSpacing.space4),
            FilledButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const AuthLoadingIndicator(label: 'Sending reset request')
                  : const Text('Send reset request'),
            ),
            const SizedBox(height: LockinSpacing.space3),
            OutlinedButton(
              onPressed: loading
                  ? null
                  : () {
                      lockinHaptic(
                        enabled: ref
                            .read(interactionPreferencesProvider)
                            .hapticsEnabled,
                        kind: LockinHapticKind.selection,
                      );
                      context.pushReplacement(RoutePaths.login);
                    },
              child: const Text('Back to login'),
            ),
          ],
        ),
      ),
    );
  }
}
