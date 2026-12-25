// Email-verification status and refresh screen for Firebase accounts.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/application/interaction_preferences.dart';
import '../../../core/router/route_names.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/widgets/lockin_motion.dart';
import '../application/auth_controller.dart';
import 'auth_shared.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  String? _message;
  bool _messageIsError = false;

  Future<void> _sendAgain() async {
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.selection,
    );
    setState(() {
      _message = null;
      _messageIsError = false;
    });
    try {
      await ref.read(authControllerProvider.notifier).sendEmailVerification();
      if (!mounted) return;
      setState(() {
        _message = 'A verification email was sent.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _message = 'Could not send a verification email.';
        _messageIsError = true;
      });
    }
  }

  Future<void> _refresh() async {
    lockinHaptic(
      enabled: ref.read(interactionPreferencesProvider).hapticsEnabled,
      kind: LockinHapticKind.selection,
    );
    setState(() {
      _message = null;
      _messageIsError = false;
    });
    try {
      final verified = await ref
          .read(authControllerProvider.notifier)
          .refreshEmailVerification();
      if (!mounted) return;
      if (verified) {
        context.go(RoutePaths.today);
      } else {
        setState(() {
          _message = 'Email is still unverified. Open the verification link, then refresh.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _message = 'Could not refresh verification status.';
        _messageIsError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final email = auth.user?.email ?? '';
    final loading = auth.isLoading;
    return AuthScreenScaffold(
      title: 'Verify your email',
      subtitle:
          'Check $email for the Lockin verification link. You can continue using local mode while verification is pending.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_message != null) ...[
            AuthInlineMessage(message: _message!, isError: _messageIsError),
            const SizedBox(height: LockinSpacing.space4),
          ],
          FilledButton(
            onPressed: loading ? null : _refresh,
            child: loading
                ? const AuthLoadingIndicator(label: 'Checking verification')
                : const Text('I verified my email'),
          ),
          const SizedBox(height: LockinSpacing.space3),
          OutlinedButton(
            onPressed: loading ? null : _sendAgain,
            child: const Text('Resend verification email'),
          ),
          const SizedBox(height: LockinSpacing.space3),
          TextButton(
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
            child: const Text('Continue in local mode'),
          ),
          const SizedBox(height: LockinSpacing.space2),
          TextButton(
            onPressed: loading
                ? null
                : () async {
                    lockinHaptic(
                      enabled: ref
                          .read(interactionPreferencesProvider)
                          .hapticsEnabled,
                      kind: LockinHapticKind.selection,
                    );
                    await ref.read(authControllerProvider.notifier).signOut();
                    if (context.mounted) context.go(RoutePaths.login);
                  },
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
