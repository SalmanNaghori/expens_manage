import 'package:material_ui/material_ui.dart';

/// Animation durations and curves used across the application.
abstract final class AppDurations {
  /// Fast micro-interactions (200 ms).
  static const Duration fast = Duration(milliseconds: 200);

  /// Standard UI transitions (300 ms).
  static const Duration normal = Duration(milliseconds: 300);

  /// Slow chart & counter entrance (600 ms).
  static const Duration slow = Duration(milliseconds: 600);

  /// Chart entrance duration alias.
  static const Duration chart = slow;

  /// Stagger step delay between list/card items (50 ms).
  static const Duration staggerStep = Duration(milliseconds: 50);

  /// Shimmer sweep cycle duration.
  static const Duration shimmer = Duration(milliseconds: 1200);

  /// Zero duration when reduced motion is enabled.
  static const Duration zero = Duration.zero;
}

/// Standard easing curves.
abstract final class AppCurves {
  /// Smooth emphasized deceleration for entrances and counters.
  static const Curve emphasized = Curves.easeOutCubic;

  /// Snappy standard curve for state switches.
  static const Curve standard = Curves.easeInOutCubic;

  /// Spring-like overshoot for bottom bar icon scale & success checks.
  static const Curve spring = Curves.easeOutBack;
}
