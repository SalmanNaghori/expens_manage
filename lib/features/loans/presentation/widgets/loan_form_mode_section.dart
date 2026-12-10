import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:material_ui/material_ui.dart';

/// Toggle between creating a new loan and migrating an already-paying loan.
class LoanFormModeSection extends StatelessWidget {
  /// Creates a [LoanFormModeSection].
  const LoanFormModeSection({
    super.key,
    required this.isAlreadyPaying,
    required this.direction,
    required this.onSelectionChanged,
  });

  /// Whether the loan started in the past.
  final bool isAlreadyPaying;

  /// Borrowed vs lent direction for the helper text.
  final LoanDirection direction;

  /// Called when the user toggles New loan / Already paying.
  final ValueChanged<Set<bool>> onSelectionChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: <ButtonSegment<bool>>[
            ButtonSegment<bool>(value: false, label: Text(l10n.newLoanLabel)),
            ButtonSegment<bool>(
              value: true,
              label: Text(l10n.alreadyPayingLabel),
            ),
          ],
          selected: <bool>{isAlreadyPaying},
          onSelectionChanged: onSelectionChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          isAlreadyPaying
              ? l10n.alreadyPayingHelper
              : (direction == LoanDirection.borrowed
                    ? l10n.newLoanBorrowedHelper
                    : l10n.newLoanLentHelper),
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}
