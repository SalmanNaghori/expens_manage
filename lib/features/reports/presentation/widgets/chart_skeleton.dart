import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:material_ui/material_ui.dart';

/// Shimmer loading placeholder for chart cards.
class ChartSkeleton extends StatelessWidget {
  /// Creates a [ChartSkeleton].
  const ChartSkeleton({super.key, this.height = AppDimens.chartHeight});

  /// Placeholder height.
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: ShimmerLoader(itemCount: 2)),
          SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}
