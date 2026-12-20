// Smooth timestamp-derived focus ring with a restrained blue-cyan glow.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/lockin_components.dart';

/// Large timer face with animated progress and remaining duration.
class FocusTimerDisplay extends StatelessWidget {
  /// Creates the focus timer display.
  const FocusTimerDisplay({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    this.label = 'Focus session',
  });

  /// Current remaining seconds.
  final int remainingSeconds;

  /// Planned session length.
  final int totalSeconds;
  final String label;

  @override
  Widget build(BuildContext context) {
    final dimension = (MediaQuery.sizeOf(context).width - 64)
        .clamp(0.0, 320.0)
        .toDouble();
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = totalSeconds == 0
        ? 0.0
        : (1 - remainingSeconds / totalSeconds).clamp(0.0, 1.0).toDouble();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scheme = Theme.of(context).colorScheme;

    return SizedBox.square(
      dimension: dimension,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: (progress - 1 / totalSeconds.clamp(1, 14400))
                  .clamp(0.0, 1.0)
                  .toDouble(),
              end: progress,
            ),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 950),
            curve: Curves.linear,
            builder: (context, value, _) => CustomPaint(
              size: Size.square(dimension),
              painter: _FocusRingPainter(
                progress: value,
                trackColor: scheme.surfaceContainerHigh,
                colors: [scheme.primary, scheme.secondary, AppColors.cyan],
                glowColor: scheme.secondary,
                reducedMotion: reduceMotion,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacing16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LockinEyebrow(label),
                const SizedBox(height: AppConstants.spacing8),
                AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.12),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    '$minutes:$seconds',
                    key: ValueKey('$minutes:$seconds'),
                    style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontFamily: 'monospace',
                      fontSize: (dimension * 0.19).clamp(30.0, 54.0).toDouble(),
                      fontWeight: FontWeight.w600,
                      letterSpacing: -2.5,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacing4),
                Text(
                  'REMAINING',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(letterSpacing: 1.7),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.progress,
    required this.trackColor,
    required this.colors,
    required this.glowColor,
    required this.reducedMotion,
  });

  final double progress;
  final Color trackColor;
  final List<Color> colors;
  final Color glowColor;
  final bool reducedMotion;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 9.0;
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);
    if (progress <= 0) return;

    final sweep = 2 * math.pi * progress;
    final glow = Paint()
      ..color = glowColor.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..strokeCap = StrokeCap.round;
    if (!reducedMotion)
      glow.maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    if (!reducedMotion) {
      canvas.drawArc(rect, -math.pi / 2, sweep, false, glow);
    }

    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 3 * math.pi / 2,
      colors: colors,
      stops: const [0, 0.65, 1],
    );
    final stroke = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, stroke);
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      trackColor != oldDelegate.trackColor ||
      colors != oldDelegate.colors ||
      glowColor != oldDelegate.glowColor ||
      reducedMotion != oldDelegate.reducedMotion;
}
