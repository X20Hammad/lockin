// Email-verification status and refresh screen for Firebase accounts.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/route_names.dart';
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
      eyebrow: 'Account verification',
      title: 'Verify your email',
      subtitle:
          'Check $email for the Lockin verification link. You can continue using local mode while verification is pending.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_message != null) ...[
            Text(
              _message!,
              style: TextStyle(
                color: _messageIsError
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppConstants.spacing12),
          ],
          FilledButton(
            onPressed: loading ? null : _refresh,
            child: loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('I verified my email'),
          ),
          const SizedBox(height: AppConstants.spacing12),
          OutlinedButton(
            onPressed: loading ? null : _sendAgain,
            child: const Text('Resend verification email'),
          ),
          const SizedBox(height: AppConstants.spacing12),
          TextButton(
            onPressed: loading
                ? null
                : () async {
                    await ref
                        .read(authControllerProvider.notifier)
                        .continueAsGuest();
                    if (context.mounted) context.go(RoutePaths.today);
                  },
            child: const Text('Continue in local mode'),
          ),
          TextButton(
            onPressed: loading
                ? null
                : () async {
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
