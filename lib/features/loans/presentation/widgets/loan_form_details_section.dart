import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:material_ui/material_ui.dart';

/// Loan name, lender/borrower, and optional description text fields.
class LoanFormDetailsSection extends StatelessWidget {
  /// Creates a [LoanFormDetailsSection].
  const LoanFormDetailsSection({
    super.key,
    required this.nameController,
    required this.lenderController,
    required this.descriptionController,
    required this.direction,
  });

  /// Controller for the loan title.
  final TextEditingController nameController;

  /// Controller for the bank/lender or borrower name.
  final TextEditingController lenderController;

  /// Controller for the optional description.
  final TextEditingController descriptionController;

  /// Borrowed vs lent direction.
  final LoanDirection direction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.loanSectionLabel,
          style: textTheme.titleSmall?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: nameController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.loanNameLabel),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: lenderController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: direction == LoanDirection.borrowed
                ? l10n.bankOrLenderLabel
                : l10n.borrowerNameLabel,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: descriptionController,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.descriptionOptionalLabel),
        ),
      ],
    );
  }
}
