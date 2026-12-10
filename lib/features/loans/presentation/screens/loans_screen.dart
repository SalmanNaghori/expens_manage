import 'package:expens_manage/core/basic_import.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_state.dart';
import 'package:expens_manage/features/loans/presentation/widgets/loans_success_body.dart';
import 'package:expens_manage/shared/widgets/empty_state.dart';
import 'package:expens_manage/shared/widgets/shimmer_loader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Standalone Loans route wrapper.
class LoansScreen extends StatelessWidget {
  /// Creates a [LoansScreen].
  const LoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<LoansCubit, LoansState>(
      builder: (BuildContext context, LoansState state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.loansTitle),
            actions: <Widget>[
              if (state is LoansSuccess && state.loans.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: IconButton.filledTonal(
                    tooltip: l10n.addLoanLabel,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: () => openAddLoanPage(context, state.accounts),
                  ),
                ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: LoansBody(
              bottomPadding: AppSpacing.shellBottomClearance(context),
            ),
          ),
        );
      },
    );
  }
}

/// Embedded Loans view used inside the Plan tab and [LoansScreen].
class LoansBody extends StatefulWidget {
  /// Creates a [LoansBody].
  const LoansBody({
    super.key,
    this.bottomPadding = AppSpacing.bottomBarClearance,
  });

  /// Bottom scroll clearance (defaults to floating bottom bar clearance).
  final double bottomPadding;

  @override
  State<LoansBody> createState() => _LoansBodyState();
}

class _LoansBodyState extends State<LoansBody> {
  final ValueNotifier<LoanDirectionFilter> _filterNotifier =
      ValueNotifier<LoanDirectionFilter>(LoanDirectionFilter.all);

  @override
  void dispose() {
    _filterNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<LoansCubit, LoansState>(
      builder: (BuildContext context, LoansState state) {
        return switch (state) {
          LoansInitial() || LoansLoading() => const ShimmerLoader(itemCount: 4),
          LoansError(:final message) => EmptyState(
            icon: Icons.error_outline_rounded,
            title: l10n.couldNotLoadLoansError,
            subtitle: message,
            actionLabel: l10n.retryLabel,
            onAction: () => context.read<LoansCubit>().load(),
          ),
          LoansSuccess(:final loans, :final accounts) when loans.isEmpty =>
            EmptyState(
              icon: Icons.handshake_outlined,
              title: l10n.noLoansTitle,
              subtitle: l10n.noLoansSubtitle,
              actionLabel: l10n.addFirstLoanLabel,
              onAction: () => openAddLoanPage(context, accounts),
            ),
          LoansSuccess(:final loans, :final accounts) => LoansSuccessBody(
            filterNotifier: _filterNotifier,
            bottomPadding: widget.bottomPadding,
            loans: loans,
            accounts: accounts,
          ),
        };
      },
    );
  }
}
