// Shared Quiet Ledger presentation for authentication screen states and navigation.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/lockin_colors.dart';
import '../../../core/theme/lockin_dimensions.dart';
import '../../../core/theme/lockin_layout.dart';
import '../../../core/theme/lockin_spacing.dart';
import '../../../core/theme/lockin_typography.dart';
import '../../../core/widgets/lockin_page.dart';

/// Reusable authentication page scaffold on the plain canvas with the narrow auth cap.
class AuthScreenScaffold extends StatelessWidget {
  /// Creates an authentication page scaffold.
  const AuthScreenScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  /// Page title in the editorial display style.
  final String title;

  /// Supporting factual context below the title.
  final String subtitle;

  /// Form or status content shown directly on the canvas.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final layout = LockinLayout.of(context);
    final topPadding = layout.windowClass == LockinWindowClass.compact
        ? LockinSpacing.space5
        : LockinSpacing.space6;
    return LockinPage(
      contentWidth: LockinPageContentWidth.auth,
      bottomClearance: LockinPageBottomClearance.fullScreen,
      body: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Lockin',
                style: typography.displayL.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(height: LockinSpacing.space6),
            Semantics(
              header: true,
              child: Text(
                title,
                style: typography.displayM.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(height: LockinSpacing.space2),
            Text(
              subtitle,
              style: typography.bodyM.copyWith(color: colors.inkSecondary),
            ),
            const SizedBox(height: LockinSpacing.space6),
            child,
          ],
        ),
      ),
    );
  }
}

/// Standard email field used by all authentication screens.
class AuthEmailField extends StatelessWidget {
  /// Creates an email field.
  const AuthEmailField({
    super.key,
    required this.controller,
    required this.validator,
  });

  /// Text controller shared with the enclosing form.
  final TextEditingController controller;

  /// Existing validation rule for the email value.
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.next,
      autocorrect: false,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
      style: typography.bodyL.copyWith(color: colors.ink),
      cursorColor: colors.ink,
      decoration: InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(
          Icons.alternate_email,
          size: LockinDimensions.iconControl,
          color: colors.inkSecondary,
        ),
      ),
      errorBuilder: authFieldErrorBuilder,
      validator: validator,
    );
  }
}

/// Builds an inline validation error row with an icon and accessible error label.
Widget authFieldErrorBuilder(BuildContext context, String errorText) {
  return AuthFieldError(message: errorText);
}

/// Inline validation error with a non-colour error marker and accessible semantics.
class AuthFieldError extends StatelessWidget {
  /// Creates an inline field error.
  const AuthFieldError({super.key, required this.message});

  /// Existing validation message text.
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    return Semantics(
      label: 'Error: $message',
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline,
              size: LockinDimensions.iconInline,
              color: colors.danger,
            ),
            const SizedBox(width: LockinSpacing.space1),
            Expanded(
              child: Text(
                message,
                style: typography.bodyS.copyWith(color: colors.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline form-level authentication message with a non-colour error marker.
class AuthInlineMessage extends StatelessWidget {
  /// Creates an inline form message.
  const AuthInlineMessage({
    super.key,
    required this.message,
    this.isError = false,
  });

  /// Existing user-facing message text.
  final String message;

  /// Whether the message reports an error.
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final foreground = isError ? colors.danger : colors.inkSecondary;
    return Semantics(
      liveRegion: true,
      label: isError ? 'Error: $message' : message,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.info_outline,
              size: LockinDimensions.iconControl,
              color: foreground,
            ),
            const SizedBox(width: LockinSpacing.space2),
            Expanded(
              child: Text(
                message,
                style: typography.bodyS.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary-button loading indicator with an accessible status label.
class AuthLoadingIndicator extends StatelessWidget {
  /// Creates a loading indicator for an in-progress auth action.
  const AuthLoadingIndicator({super.key, required this.label});

  /// Accessible label describing the active operation.
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: LockinDimensions.iconInline,
          child: CircularProgressIndicator(
            strokeWidth: 4,
            color: colors.progressFill,
          ),
        ),
      ),
    );
  }
}
