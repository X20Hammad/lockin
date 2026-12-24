// Reusable restrained motion, haptic, and loading components.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

Duration lockinAnimationDuration(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

/// Haptic strength used by [lockinHaptic] for meaningful interactions.
enum LockinHapticKind { selection, light, medium }

Future<void> lockinHaptic({
  required bool enabled,
  bool success = false,
  LockinHapticKind? kind,
}) async {
  if (!enabled) return;
  final resolved =
      kind ?? (success ? LockinHapticKind.medium : LockinHapticKind.selection);
  switch (resolved) {
    case LockinHapticKind.selection:
      await HapticFeedback.selectionClick();
    case LockinHapticKind.light:
      await HapticFeedback.lightImpact();
    case LockinHapticKind.medium:
      await HapticFeedback.mediumImpact();
  }
}

class LockinSkeleton extends StatelessWidget {
  const LockinSkeleton({super.key, this.height = 16, this.width});

  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 650),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppConstants.radius8),
      ),
    );
  }
}

class LockinCompletionScale extends StatefulWidget {
  const LockinCompletionScale({
    super.key,
    required this.completed,
    required this.child,
  });

  final bool completed;
  final Widget child;

  @override
  State<LockinCompletionScale> createState() => _LockinCompletionScaleState();
}

class _LockinCompletionScaleState extends State<LockinCompletionScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1,
          end: 1.12,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.12,
          end: 1,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_controller);
  }

  @override
  void didUpdateWidget(LockinCompletionScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completed && !oldWidget.completed) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      child: widget.child,
      builder: (context, child) =>
          Transform.scale(scale: _scale.value, child: child),
    );
  }
}

class LockinAchievementUnlock extends StatelessWidget {
  const LockinAchievementUnlock({
    super.key,
    required this.unlocked,
    required this.child,
  });

  final bool unlocked;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(unlocked),
      tween: Tween(begin: unlocked && !reduceMotion ? 0.92 : 1, end: 1),
      duration: reduceMotion ? Duration.zero : AppConstants.durationMedium,
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: child,
    );
  }
}
