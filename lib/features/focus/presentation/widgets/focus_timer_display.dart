// Quiet Ledger monochrome focus ring and tabular-figure timer display.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lockin_colors.dart';
import '../../../../core/theme/lockin_spacing.dart';
import '../../../../core/theme/lockin_typography.dart';

/// Large monochrome timer face with a 4px progress ring.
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

  /// Accessible label for the timer region.
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<LockinColors>()!;
    final typography = Theme.of(context).extension<LockinTypography>()!;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final availableHeight = MediaQuery.sizeOf(context).height;
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    final progress = totalSeconds == 0
        ? 0.0
        : (1 - remainingSeconds / totalSeconds).clamp(0.0, 1.0).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width - 40;
        final dimension = math
            .min(maxWidth, availableHeight * 0.48)
            .clamp(160.0, 320.0)
            .toDouble();

        return Semantics(
          label: label,
          child: SizedBox.square(
            dimension: dimension,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RepaintBoundary(
                  child: TweenAnimationBuilder<double>(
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
                        progress: reduceMotion ? progress : value,
                        trackColor: colors.border,
                        progressColor: colors.ink,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(LockinSpacing.space4),
                  child: ExcludeSemantics(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$minutes:$seconds',
                        style: typography.timer.copyWith(color: colors.ink),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 4.0;
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
