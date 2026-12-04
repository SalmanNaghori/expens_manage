import 'dart:math' as math;

import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:material_ui/material_ui.dart';

/// Animated circular progress ring with rounded stroke caps, respecting
/// `MediaQuery.disableAnimations`.
class AnimatedProgressRing extends StatelessWidget {
  /// Creates an [AnimatedProgressRing].
  const AnimatedProgressRing({
    super.key,
    required this.progress,
    required this.color,
    this.trackColor,
    this.size = AppDimens.budgetRingSize,
    this.strokeWidth = AppDimens.progressStroke,
    this.center,
  });

  /// Normalized progress in `0.0..1.0`.
  final double progress;

  /// Active arc color.
  final Color color;

  /// Optional track background color.
  final Color? trackColor;

  /// Outer diameter.
  final double size;

  /// Arc stroke width.
  final double strokeWidth;

  /// Optional centered widget inside the ring.
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);
    final resolvedTrack =
        trackColor ??
        Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.16);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget buildRing(double value) {
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ProgressRingPainter(
            progress: value,
            color: color,
            trackColor: resolvedTrack,
            strokeWidth: strokeWidth,
          ),
          child: center != null ? Center(child: center) : null,
        ),
      );
    }

    if (disableAnimations) {
      return buildRing(target);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: AppDurations.chart,
      curve: AppCurves.emphasized,
      builder: (BuildContext context, double value, Widget? _) {
        return buildRing(value);
      },
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) {
      return;
    }

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final arcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
