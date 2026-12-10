import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal period & account filter bar at the top of Reports.
class PeriodSelector extends StatelessWidget {
  /// Creates a [PeriodSelector].
  const PeriodSelector({
    super.key,
    required this.selectedPreset,
    required this.onPresetSelected,
    required this.accounts,
    required this.selectedAccountUid,
    required this.onAccountSelected,
  });

  /// Currently active period preset.
  final ReportPeriodPreset selectedPreset;

  /// Called when the user selects a preset.
  final ValueChanged<ReportPeriodPreset> onPresetSelected;

  /// Accounts available for filtering.
  final List<Account> accounts;

  /// Currently selected account UID (`null` = all accounts).
  final String? selectedAccountUid;

  /// Called when the user selects an account filter (`null` = all accounts).
  final ValueChanged<String?> onAccountSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    String selectedAccountLabel = l10n.allAccountsLabel;
    if (selectedAccountUid != null) {
      for (final a in accounts) {
        if (a.uid == selectedAccountUid) {
          selectedAccountLabel = a.name;
          break;
        }
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: <Widget>[
          ...ReportPeriodPreset.values.map((ReportPeriodPreset preset) {
            final selected = preset == selectedPreset;
            final label = preset == ReportPeriodPreset.custom
                ? l10n.customPeriodLabel
                : preset.label;
            return Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: ChoiceChip(
                label: Text(label),
                selected: selected,
                onSelected: (_) => onPresetSelected(preset),
              ),
            );
          }),
          const SizedBox(width: AppSpacing.xs),
          PopupMenuButton<String?>(
            tooltip: l10n.filterByAccountTooltip,
            onSelected: onAccountSelected,
            itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String?>>[
              PopupMenuItem<String?>(
                value: null,
                child: Text(l10n.allAccountsLabel),
              ),
              ...accounts.map(
                (Account a) =>
                    PopupMenuItem<String?>(value: a.uid, child: Text(a.name)),
              ),
            ],
            child: IgnorePointer(
              child: FilterChip(
                avatar: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: AppDimens.iconSm,
                  color: selectedAccountUid != null
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                label: Text(selectedAccountLabel),
                selected: selectedAccountUid != null,
                onSelected: (_) {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
