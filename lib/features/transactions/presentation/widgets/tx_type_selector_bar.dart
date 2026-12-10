import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 3-way animated segmented pill selector for Expense, Income, and Transfer.
class TxTypeSelectorBar extends StatelessWidget {
  /// Creates a [TxTypeSelectorBar].
  const TxTypeSelectorBar({
    super.key,
    required this.selected,
    required this.disableAnimations,
    required this.onChanged,
  });

  final TransactionType selected;
  final bool disableAnimations;
  final ValueChanged<TransactionType> onChanged;

  static const List<TransactionType> _types = <TransactionType>[
    TransactionType.expense,
    TransactionType.income,
    TransactionType.transfer,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surfaces = context.surfaces;
    final colorScheme = Theme.of(context).colorScheme;
    final duration = disableAnimations
        ? AppDurations.zero
        : const Duration(milliseconds: 200);

    return Row(
      children: <Widget>[
        for (int i = 0; i < _types.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              height: 48,
              decoration: BoxDecoration(
                color: _types[i] == selected
                    ? colorScheme.primary
                    : surfaces.container,
                borderRadius: BorderRadius.circular(
                  _types[i] == selected ? 24 : 14,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(
                    _types[i] == selected ? 24 : 14,
                  ),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onChanged(_types[i]);
                  },
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: duration,
                      style:
                          (Theme.of(context).textTheme.titleMedium ??
                                  const TextStyle())
                              .copyWith(
                                fontWeight: _types[i] == selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: _types[i] == selected
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurface,
                              ),
                      child: Text(switch (_types[i]) {
                        TransactionType.expense => l10n.expenseLabel,
                        TransactionType.income => l10n.incomeLabel,
                        TransactionType.transfer => l10n.transferLabel,
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
