import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/accounts/presentation/widgets/account_card.dart';
import 'package:material_ui/material_ui.dart';

/// Horizontal compact strip of accounts for quick balance check and filtering on Home screen.
class DashboardAccountsStrip extends StatelessWidget {
  /// Creates a [DashboardAccountsStrip].
  const DashboardAccountsStrip({
    super.key,
    required this.accounts,
    required this.selectedAccountUid,
    required this.hideBalances,
    required this.onTapAccount,
  });

  final List<AccountWithBalance> accounts;
  final String? selectedAccountUid;
  final bool hideBalances;
  final ValueChanged<String> onTapAccount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: accounts.length,
        separatorBuilder: (BuildContext ctx, int idx) =>
            const SizedBox(width: AppSpacing.sm),
        itemBuilder: (BuildContext ctx, int idx) {
          final item = accounts[idx];
          return AccountCard(
            item: item,
            isCompact: true,
            onTap: () => onTapAccount(item.account.uid),
          );
        },
      ),
    );
  }
}
