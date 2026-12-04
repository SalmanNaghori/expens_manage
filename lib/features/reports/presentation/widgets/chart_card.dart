import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/reports/presentation/widgets/chart_empty.dart';
import 'package:expens_manage/features/reports/presentation/widgets/chart_skeleton.dart';
import 'package:expens_manage/shared/widgets/app_card.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

/// Shared wrapper for every chart across the app: header (title, subtitle,
/// optional export action), optional summary/legend, loading skeleton, empty
/// state, and 600 ms entrance animation respecting `MediaQuery.disableAnimations`.
class ChartCard extends StatelessWidget {
  /// Creates a [ChartCard].
  const ChartCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
    this.onExportPdf,
    this.onExportXlsx,
    this.headerBottom,
    this.footer,
    this.isLoading = false,
    this.isEmpty = false,
    this.emptyMessage = 'No data in this period',
    this.emptyIcon = Icons.bar_chart_rounded,
    this.chartHeight = AppDimens.chartHeight,
  });

  /// Primary chart title.
  final String title;

  /// Secondary subtitle (for example date range or scope).
  final String subtitle;

  /// Chart widget.
  final Widget child;

  /// Optional custom trailing widget.
  final Widget? trailing;

  /// Optional PDF export callback.
  final VoidCallback? onExportPdf;

  /// Optional XLSX export callback.
  final VoidCallback? onExportXlsx;

  /// Optional widget rendered between the header and the chart.
  final Widget? headerBottom;

  /// Optional legend or summary rendered beneath the chart.
  final Widget? footer;

  /// Whether to render [ChartSkeleton].
  final bool isLoading;

  /// Whether to render [ChartEmpty].
  final bool isEmpty;

  /// Message shown when [isEmpty] is `true`.
  final String emptyMessage;

  /// Icon shown when [isEmpty] is `true`.
  final IconData emptyIcon;

  /// Skeleton/empty placeholder height.
  final double chartHeight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget? resolvedTrailing = trailing;
    if (resolvedTrailing == null &&
        (onExportPdf != null || onExportXlsx != null)) {
      resolvedTrailing = PopupMenuButton<String>(
        tooltip: 'Export chart',
        icon: Icon(
          Icons.ios_share_rounded,
          size: AppDimens.iconMd,
          color: scheme.onSurfaceVariant,
        ),
        onSelected: (String value) {
          if (value == 'pdf') {
            onExportPdf?.call();
          } else if (value == 'xlsx') {
            onExportXlsx?.call();
          }
        },
        itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String>>[
          if (onExportPdf != null)
            const PopupMenuItem<String>(
              value: 'pdf',
              child: Text('Export PDF'),
            ),
          if (onExportXlsx != null)
            const PopupMenuItem<String>(
              value: 'xlsx',
              child: Text('Export XLSX'),
            ),
        ],
      );
    }

    final Widget body;
    if (isLoading) {
      body = ChartSkeleton(height: chartHeight);
    } else if (isEmpty) {
      body = ChartEmpty(
        message: emptyMessage,
        icon: emptyIcon,
        height: chartHeight,
      );
    } else {
      body = RepaintBoundary(child: child);
    }

    final card = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: textTheme.titleMedium),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              ?resolvedTrailing,
            ],
          ),
          if (headerBottom != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            headerBottom!,
          ],
          const SizedBox(height: AppSpacing.md),
          body,
          if (footer != null && !isLoading && !isEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            footer!,
          ],
        ],
      ),
    );

    if (disableAnimations) {
      return card;
    }

    return card
        .animate()
        .fadeIn(duration: AppDurations.chart, curve: AppCurves.emphasized)
        .slideY(
          begin: 0.04,
          end: 0,
          duration: AppDurations.chart,
          curve: AppCurves.emphasized,
        );
  }
}
