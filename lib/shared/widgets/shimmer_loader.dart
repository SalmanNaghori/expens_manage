import 'package:expens_manage/core/theme/app_colors.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

/// Lightweight skeleton shimmer block that respects `MediaQuery.disableAnimations`.
class ShimmerBox extends StatefulWidget {
  /// Creates a [ShimmerBox].
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = AppSpacing.radiusSm,
  });

  /// Box width.
  final double width;

  /// Box height.
  final double height;

  /// Corner radius.
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.shimmer,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final baseColor = scheme.surfaceContainerHigh;
    final highlightColor = Color.alphaBlend(
      AppColors.shimmerHighlight,
      scheme.surfaceContainerLow,
    );

    if (MediaQuery.disableAnimationsOf(context)) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + (3.0 * t), 0),
              end: Alignment(-0.5 + (3.0 * t), 0),
              colors: <Color>[baseColor, highlightColor, baseColor],
            ),
          ),
        );
      },
    );
  }
}

/// Reusable skeleton shimmer loader for list and dashboard screens.
class ShimmerLoader extends StatelessWidget {
  /// Creates a [ShimmerLoader].
  const ShimmerLoader({
    super.key,
    this.itemCount = 5,
    this.showHeroCard = true,
  });

  /// Number of skeleton list rows to display.
  final int itemCount;

  /// Whether to render a hero card placeholder above the rows.
  final bool showHeroCard;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.md),
      children: <Widget>[
        if (showHeroCard) ...<Widget>[
          const ShimmerBox(height: 156, radius: AppSpacing.radiusXl),
          const SizedBox(height: AppSpacing.lg),
        ],
        for (var i = 0; i < itemCount; i++) ...<Widget>[
          const Row(
            children: <Widget>[
              ShimmerBox(width: 44, height: 44, radius: 22),
              SizedBox(width: AppSpacing.ms),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ShimmerBox(width: 140, height: 14),
                    SizedBox(height: AppSpacing.sm),
                    ShimmerBox(width: 90, height: 12),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.ms),
              ShimmerBox(width: 64, height: 16),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}
