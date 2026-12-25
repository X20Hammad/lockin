// Login UI for future account authentication.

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
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.selection,
    );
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
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return AuthScreenScaffold(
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
            const SizedBox(height: LockinSpacing.space4),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => loading ? null : _submit(),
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: loading
                    ? null
                    : () {
                        lockinHaptic(
                          enabled: ref
                              .read(interactionPreferencesProvider)
                              .hapticsEnabled,
                          kind: LockinHapticKind.selection,
                        );
                        context.push(RoutePaths.forgotPassword);
                      },
                child: const Text('Forgot password?'),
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
                  ? const AuthLoadingIndicator(label: 'Signing in')
                  : const Text('Log in'),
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
                      context.pushReplacement(RoutePaths.signUp);
                    },
              child: const Text('Create an account'),
            ),
          ],
        ),
      ),
    );
  }
}
