// Shared Lockin surfaces and hierarchy accents for the blue-cyan design system.

import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

/// A layered Lockin surface with an optional focused glow treatment.
class LockinPanel extends StatelessWidget {
  /// Creates a panel around [child].
  const LockinPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.spacing16),
    this.accent = false,
  });

  /// Panel content.
  final Widget child;

  /// Inner spacing.
  final EdgeInsetsGeometry padding;

  /// Adds a restrained blue edge and shadow for high priority content.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final colors = dark
        ? [AppColors.darkSurfaceHighlight, scheme.surfaceContainer]
        : [AppColors.lightSurfaceHighlight, scheme.surface];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radius16),
        border: Border.all(
          color: accent
              ? scheme.primary.withValues(alpha: dark ? 0.55 : 0.3)
              : scheme.outlineVariant.withValues(alpha: 0.8),
        ),
        boxShadow: accent
            ? [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: dark ? 0.14 : 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ]
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Compact heading with Lockin's cyan signal mark and optional action.
class LockinSectionHeading extends StatelessWidget {
  /// Creates a heading for a screen section.
  const LockinSectionHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.action,
    this.onAction,
  });

  /// Main section title.
  final String title;

  /// Optional small uppercase context label.
  final String? eyebrow;

  /// Optional action label.
  final String? action;

  /// Action callback.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppConstants.spacing20,
      AppConstants.spacing24,
      AppConstants.spacing12,
      AppConstants.spacing8,
    ),
    child: Row(
      children: [
        Container(
          width: 3,
          height: 28,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary,
            borderRadius: BorderRadius.circular(AppConstants.radius8),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.secondary
                    .withValues(alpha: 0.35),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppConstants.spacing12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null)
                Text(
                  eyebrow!.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                    letterSpacing: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
        ),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

/// Small uppercase descriptor used to establish screen hierarchy.
class LockinEyebrow extends StatelessWidget {
  /// Creates a concise descriptor.
  const LockinEyebrow(this.label, {super.key});

  /// Text displayed as the descriptor.
  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.secondary,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
    ),
  );
}
