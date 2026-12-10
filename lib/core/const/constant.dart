import 'package:expens_manage/core/l10n/l10n_extension.dart';
import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/loans/presentation/controller/loans_cubit.dart';
import 'package:expens_manage/features/loans/presentation/screens/add_loan_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Application-wide static constants, default values, and immutable
/// configuration lists.
abstract final class AppConstants {
  /// Default currency code used on first launch and fallback formatting.
  static const String defaultCurrency = 'INR';

  /// Default primary account name suggested during onboarding.
  static const String defaultAccountName = 'Cash';

  /// Number of days soft-deleted records remain in the Recycle Bin.
  static const int trashRetentionDays = 30;

  /// Grouped category icon identifiers displayed in the category icon picker.
  static const Map<String, List<String>> categoryIconGroups =
      <String, List<String>>{
        'Everyday & Shopping': <String>[
          'category',
          'shopping_cart',
          'shopping_bag',
          'card_giftcard',
          'pets',
        ],
        'Food & Dining': <String>['restaurant', 'local_cafe', 'fastfood'],
        'Transport & Travel': <String>[
          'directions_car',
          'flight',
          'directions_bus',
          'local_gas_station',
        ],
        'Home & Bills': <String>[
          'home',
          'receipt_long',
          'bolt',
          'phone_android',
          'subscriptions',
        ],
        'Health & Lifestyle': <String>[
          'medical_services',
          'fitness_center',
          'movie',
          'school',
        ],
        'Work & Finance': <String>[
          'payments',
          'work',
          'trending_up',
          'savings',
          'account_balance_wallet',
        ],
      };

  /// Flat list of all supported predefined category icon identifiers.
  static const List<String> categoryIconOptions = <String>[
    'category',
    'shopping_cart',
    'shopping_bag',
    'card_giftcard',
    'pets',
    'restaurant',
    'local_cafe',
    'fastfood',
    'directions_car',
    'flight',
    'directions_bus',
    'local_gas_station',
    'home',
    'receipt_long',
    'bolt',
    'phone_android',
    'subscriptions',
    'medical_services',
    'fitness_center',
    'movie',
    'school',
    'payments',
    'work',
    'trending_up',
    'savings',
    'account_balance_wallet',
  ];
}

/// Opens [AddLoanScreen] on the root navigator so the bottom bar stays hidden.
Future<void> openAddLoanPage(
  BuildContext context,
  List<Account> accounts,
) async {
  if (accounts.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.createAccountFirstError)),
    );
    return;
  }
  final cubit = context.read<LoansCubit>();
  await context.push<bool>(
    AppRoutes.loanForm,
    extra: AddLoanArgs(accounts: accounts, cubit: cubit),
  );
}

/// Returns how many monthly installments have elapsed since [startDateUtc],
/// clamped to `[0, tenure]`.
int elapsedInstallmentsSince(DateTime startDateUtc, int tenure) {
  final now = AppDateUtils.startOfDayUtc(AppDateUtils.nowUtc());
  final start = AppDateUtils.startOfDayUtc(startDateUtc);
  if (!start.isBefore(now)) {
    return 0;
  }
  var months = (now.year - start.year) * 12 + (now.month - start.month);
  if (now.day >= start.day) {
    months++;
  }
  return months.clamp(0, tenure > 0 ? tenure : 999);
}

/// Computes the final installment UTC date from [startDateUtc] and
/// [tenureMonths].
DateTime calculateLoanEndDateUtc(DateTime startDateUtc, int tenureMonths) {
  if (tenureMonths <= 0) {
    return startDateUtc;
  }
  final targetMonth = startDateUtc.month + tenureMonths;
  final yearOffset = (targetMonth - 1) ~/ 12;
  final month = ((targetMonth - 1) % 12) + 1;
  final lastDay = DateTime.utc(
    startDateUtc.year + yearOffset,
    month + 1,
    0,
  ).day;
  final day = startDateUtc.day.clamp(1, lastDay);
  return DateTime.utc(startDateUtc.year + yearOffset, month, day);
}
