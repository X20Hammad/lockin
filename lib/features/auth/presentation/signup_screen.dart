// Sign-up UI for future account authentication.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_motion.dart';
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
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.selection,
    );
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
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return AuthScreenScaffold(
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
            const SizedBox(height: LockinSpacing.space4),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              style: typography.bodyL.copyWith(color: colors.ink),
              cursorColor: colors.ink,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(
                  Icons.lock_outline,
                  size: LockinDimensions.iconControl,
                  color: colors.inkSecondary,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () {
                    lockinHaptic(
                      enabled: ref
                          .read(interactionPreferencesProvider)
                          .hapticsEnabled,
                      kind: LockinHapticKind.selection,
                    );
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
              ),
              errorBuilder: authFieldErrorBuilder,
              validator: AuthValidation.password,
            ),
            const SizedBox(height: LockinSpacing.space4),
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmation,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => loading ? null : _submit(),
              style: typography.bodyL.copyWith(color: colors.ink),
              cursorColor: colors.ink,
              decoration: InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: Icon(
                  Icons.lock_reset,
                  size: LockinDimensions.iconControl,
                  color: colors.inkSecondary,
                ),
                suffixIcon: IconButton(
                  tooltip: _obscureConfirmation
                      ? 'Show password'
                      : 'Hide password',
                  onPressed: () {
                    lockinHaptic(
                      enabled: ref
                          .read(interactionPreferencesProvider)
                          .hapticsEnabled,
                      kind: LockinHapticKind.selection,
                    );
                    setState(
                      () => _obscureConfirmation = !_obscureConfirmation,
                    );
                  },
                  icon: Icon(
                    _obscureConfirmation
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: LockinDimensions.iconControl,
                    color: colors.inkSecondary,
                  ),
                ),
              ),
              errorBuilder: authFieldErrorBuilder,
              validator: (value) => AuthValidation.confirmPassword(
                value,
                _passwordController.text,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: LockinSpacing.space4),
              AuthInlineMessage(message: _error!, isError: true),
            ],
            const SizedBox(height: LockinSpacing.space4),
            FilledButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const AuthLoadingIndicator(label: 'Creating account')
                  : const Text('Create account'),
            ),
            const SizedBox(height: LockinSpacing.space3),
            OutlinedButton.icon(
              onPressed: loading
                  ? null
                  : () async {
                      lockinHaptic(
                        enabled: ref
                            .read(interactionPreferencesProvider)
                            .hapticsEnabled,
                        kind: LockinHapticKind.selection,
                      );
                      await ref
                          .read(authControllerProvider.notifier)
                          .continueAsGuest();
                      if (context.mounted) context.go(RoutePaths.today);
                    },
              icon: const Icon(
                Icons.offline_bolt_outlined,
                size: LockinDimensions.iconControl,
              ),
              label: const Text('Continue in local mode'),
            ),
            const SizedBox(height: LockinSpacing.space2),
            TextButton(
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
              child: const Text('Already have an account? Log in'),
            ),
          ],
        ),
      ),
    );
  }
}
