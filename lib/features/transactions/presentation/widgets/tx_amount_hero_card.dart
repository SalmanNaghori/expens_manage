import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:material_ui/material_ui.dart';

/// Hero amount input card matching the screenshot design:
/// soft filled container, amount text on the left, calculator toggle button on the right.
class TxAmountHeroCard extends StatelessWidget {
  /// Creates a [TxAmountHeroCard].
  const TxAmountHeroCard({
    super.key,
    required this.useKeyboard,
    required this.keypadExpanded,
    required this.evaluatedPreview,
    required this.expression,
    required this.currencyCode,
    required this.currencySymbol,
    required this.type,
    required this.typeAccent,
    required this.disableAnimations,
    required this.keyboardController,
    required this.onClear,
    required this.onToggleKeyboard,
    required this.onToggleKeypadExpanded,
  });

  final bool useKeyboard;
  final bool keypadExpanded;
  final String? evaluatedPreview;
  final String expression;
  final String currencyCode;
  final String currencySymbol;
  final TransactionType type;
  final Color typeAccent;
  final bool disableAnimations;
  final TextEditingController keyboardController;
  final VoidCallback onClear;
  final VoidCallback onToggleKeyboard;
  final VoidCallback onToggleKeypadExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surfaces = context.surfaces;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      decoration: BoxDecoration(
        color: surfaces.fieldInner,
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.only(left: 16, right: 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: useKeyboard
                ? TextField(
                    controller: keyboardController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                      fontSize: 22,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      hintStyle: textTheme.headlineMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                        fontSize: 22,
                      ),
                      prefixText: currencySymbol.isNotEmpty
                          ? '$currencySymbol '
                          : '',
                      prefixStyle: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                        fontSize: 22,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                : GestureDetector(
                    onTap: onToggleKeypadExpanded,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        '$currencySymbol$expression',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurface,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),
          ),
          IconButton(
            tooltip: useKeyboard
                ? l10n.keypadCalculatorTooltip
                : l10n.keyboardTooltip,
            onPressed: onToggleKeyboard,
            icon: Icon(
              useKeyboard
                  ? Icons.calculate_outlined
                  : Icons.keyboard_alt_outlined,
              size: 22,
              color: surfaces.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
