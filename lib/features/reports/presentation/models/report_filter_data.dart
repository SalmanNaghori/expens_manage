import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_filter_data.freezed.dart';

/// Filter selection data model for reports.
@freezed
abstract class ReportFilterData with _$ReportFilterData {
  /// Creates a [ReportFilterData].
  const factory ReportFilterData({
    String? accountUid,
    String? categoryUid,
    DateTime? startDateUtc,
    DateTime? endDateUtc,
    @Default('thisMonth') String periodPreset,
  }) = _ReportFilterData;
}
