import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/presentation/widgets/tx_amount_hero_card.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable PillField widget conforming to the connected flat field specification.
class PillField extends StatelessWidget {
  /// Creates a [PillField].
  const PillField({
    super.key,
    required this.controller,
    required this.hint,
    this.trailing,
    this.style,
    this.keyboardType,
    this.maxLines = 1,
    this.errorText,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final Widget? trailing;
  final TextStyle? style;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? errorText;
  final BorderRadius borderRadius;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final s = context.surfaces;
    final cs = Theme.of(context).colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      decoration: BoxDecoration(
        color: s.fieldInner,
        borderRadius: borderRadius,
        border: errorText == null
            ? null
            : Border.all(color: cs.error, width: 1.5),
      ),
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              maxLines: maxLines,
              keyboardType: keyboardType,
              style:
                  style ??
                  Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: cs.onSurface,
                  ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: (style ?? Theme.of(context).textTheme.bodyLarge)
                    ?.copyWith(color: s.textMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          if (trailing case final Widget t) t,
        ],
      ),
    );
  }
}

/// Connected compact input fields section for Transaction Name, Amount, and Description.
class TransactionInputFields extends StatelessWidget {
  /// Creates [TransactionInputFields].
  const TransactionInputFields({
    super.key,
    required this.type,
    required this.typeAccent,
    required this.payeeController,
    required this.noteController,
    required this.keyboardController,
    required this.useKeyboard,
    required this.keypadExpanded,
    required this.expression,
    required this.evaluatedPreview,
    required this.currencyCode,
    required this.currencySymbol,
    required this.disableAnimations,
    required this.onClear,
    required this.onToggleKeyboard,
    required this.onToggleKeypadExpanded,
  });

  final TransactionType type;
  final Color typeAccent;
  final TextEditingController payeeController;
  final TextEditingController noteController;
  final TextEditingController keyboardController;
  final bool useKeyboard;
  final bool keypadExpanded;
  final String expression;
  final String? evaluatedPreview;
  final String currencyCode;
  final String currencySymbol;
  final bool disableAnimations;
  final VoidCallback onClear;
  final VoidCallback onToggleKeyboard;
  final VoidCallback onToggleKeypadExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final nameLabel = switch (type) {
      TransactionType.expense => l10n.expenseNameHint,
      TransactionType.income => l10n.incomeNameHint,
      TransactionType.transfer => l10n.transferNameHint,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // 1. Name input field
        PillField(
          controller: payeeController,
          hint: nameLabel,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
            bottom: Radius.circular(6),
          ),
        ),
        const SizedBox(height: 2),

        // 2. Amount hero card
        TxAmountHeroCard(
          useKeyboard: useKeyboard,
          keypadExpanded: keypadExpanded,
          evaluatedPreview: evaluatedPreview,
          expression: expression,
          currencyCode: currencyCode,
          currencySymbol: currencySymbol,
          type: type,
          typeAccent: typeAccent,
          disableAnimations: disableAnimations,
          keyboardController: keyboardController,
          onClear: onClear,
          onToggleKeyboard: onToggleKeyboard,
          onToggleKeypadExpanded: onToggleKeypadExpanded,
        ),
        const SizedBox(height: 2),

        // 3. Description field
        PillField(
          controller: noteController,
          hint: l10n.descriptionHint,
          maxLines: 2,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(6),
            bottom: Radius.circular(24),
          ),
        ),
      ],
    );
  }
}
