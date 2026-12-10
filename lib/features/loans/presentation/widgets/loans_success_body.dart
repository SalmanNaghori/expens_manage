import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/usecases/loan_usecases.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loan_summary_card.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loans_summary_hero.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/staggered_entrance.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Pull-to-refresh list body for the Loans tab with hero summary and cards.
class LoansSuccessBody extends StatelessWidget {
  /// Creates a [LoansSuccessBody].
  const LoansSuccessBody({
    super.key,
    required this.filterNotifier,
    required this.bottomPadding,
    required this.loans,
    required this.accounts,
  });

  final ValueNotifier<LoanDirectionFilter> filterNotifier;
  final double bottomPadding;
  final List<LoanWithSummary> loans;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<LoanDirectionFilter>(
      valueListenable: filterNotifier,
      builder: (BuildContext context, LoanDirectionFilter filter, _) {
        final filtered = loans.where((LoanWithSummary item) {
          return switch (filter) {
            LoanDirectionFilter.all => true,
            LoanDirectionFilter.borrowed =>
              item.loan.direction == LoanDirection.borrowed,
            LoanDirectionFilter.lent =>
              item.loan.direction == LoanDirection.lent,
          };
        }).toList();

        return RefreshIndicator(
          onRefresh: () => context.read<LoansCubit>().load(),
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              bottomPadding,
            ),
            children: <Widget>[
              StaggeredEntrance(
                index: 0,
                child: LoansSummaryHero(
                  loans: filtered,
                  filter: filter,
                  onFilterChanged: (LoanDirectionFilter next) {
                    filterNotifier.value = next;
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (filtered.isEmpty)
                EmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: l10n.noFilteredLoansTitle(filter.name),
                  subtitle: l10n.noFilteredLoansSubtitle,
                  actionLabel: l10n.addLoanLabel,
                  onAction: () => openAddLoanPage(context, accounts),
                )
              else
                ...List<Widget>.generate(filtered.length, (int index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: StaggeredEntrance(
                      index: index + 1,
                      child: LoanSummaryCard(
                        summary: filtered[index],
                        accounts: accounts,
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}
