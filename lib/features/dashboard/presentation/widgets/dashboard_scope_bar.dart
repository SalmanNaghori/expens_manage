import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/usecases/get_accounts_with_balances_usecase.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_cubit.dart';
import 'package:expens_manage/features/dashboard/presentation/controller/dashboard_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Compact month switcher and account filter row at the top of the dashboard.
class DashboardScopeBar extends StatelessWidget {
  /// Creates a [DashboardScopeBar].
  const DashboardScopeBar({super.key, required this.state});

  /// Current loaded dashboard state.
  final DashboardSuccess state;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final month = state.selectedMonthUtc ?? AppDateUtils.nowUtc();
    final locale = Localizations.maybeLocaleOf(context)?.languageCode;
    final monthLabel = AppDateUtils.formatMonthYear(month, locale: locale);

    String accountLabel = 'All accounts';
    if (state.selectedAccountUid != null) {
      for (final a in state.accounts) {
        if (a.account.uid == state.selectedAccountUid) {
          accountLabel = a.account.name;
          break;
        }
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: <Widget>[
          Container(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Previous month',
                  icon: const Icon(Icons.chevron_left_rounded, size: 18),
                  onPressed: () =>
                      context.read<DashboardCubit>().changeMonth(-1),
                ),
                AnimatedSwitcher(
                  duration: disableAnimations
                      ? AppDurations.zero
                      : AppDurations.fast,
                  child: Text(
                    monthLabel,
                    key: ValueKey<String>(monthLabel),
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Next month',
                  icon: const Icon(Icons.chevron_right_rounded, size: 18),
                  onPressed: () =>
                      context.read<DashboardCubit>().changeMonth(1),
                ),
              ],
            ),
          ),
          const Spacer(),
          PopupMenuButton<String?>(
            tooltip: 'Filter by account',
            onSelected: (String? uid) =>
                context.read<DashboardCubit>().selectAccount(uid),
            itemBuilder: (BuildContext ctx) => <PopupMenuEntry<String?>>[
              const PopupMenuItem<String?>(
                value: null,
                child: Text('All accounts'),
              ),
              ...state.accounts.map(
                (AccountWithBalance a) => PopupMenuItem<String?>(
                  value: a.account.uid,
                  child: Text(a.account.name),
                ),
              ),
            ],
            child: IgnorePointer(
              child: FilterChip(
                avatar: Icon(
                  Icons.account_balance_wallet_outlined,
                  size: AppDimens.iconSm,
                  color: state.selectedAccountUid != null
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
                label: Text(accountLabel),
                selected: state.selectedAccountUid != null,
                onSelected: (_) {},
              ),
            ),
          ),
        ],
      ),
    );
  }
}
