import 'package:expens_manage/core/router/app_router.dart';
import 'package:expens_manage/core/theme/app_dimens.dart';
import 'package:expens_manage/core/theme/app_durations.dart';
import 'package:expens_manage/core/theme/app_spacing.dart';
import 'package:expens_manage/core/utils/currency_catalog.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_cubit.dart';
import 'package:expens_manage/features/onboarding/presentation/controller/onboarding_state.dart';
import 'package:expens_manage/shared/widgets/app_scaffold.dart';
import 'package:expens_manage/shared/widgets/currency_picker_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Polished two-step first-launch onboarding flow (Welcome -> Essential Setup)
/// collecting only name (optional), currency (INR default), monthly income
/// (optional), and primary account name (Cash default).
class OnboardingScreen extends StatefulWidget {
  /// Creates an [OnboardingScreen].
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _accountController = TextEditingController(
    text: 'Cash',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _incomeController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  Future<void> _finish({bool skipOptional = false}) async {
    final ok = await context.read<OnboardingCubit>().completeOnboarding(
      skipOptional: skipOptional,
    );
    if (ok && mounted) {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _pickCurrency(String current) async {
    final chosen = await CurrencyPickerSheet.show(
      context,
      selectedCode: current,
    );
    if (chosen != null && mounted) {
      context.read<OnboardingCubit>().updateCurrency(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listener: (BuildContext context, OnboardingState state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }
      },
      builder: (BuildContext context, OnboardingState state) {
        final cubit = context.read<OnboardingCubit>();
        final currencyInfo = CurrencyCatalog.findByCode(state.currencyCode);

        return AppScaffold(
          body: AnimatedSwitcher(
            duration: AppDurations.normal,
            child: state.step == 0
                ? _WelcomeStep(
                    key: const ValueKey<int>(0),
                    isSaving: state.isSaving,
                    onGetStarted: () {
                      HapticFeedback.lightImpact();
                      cubit.goToSetup();
                    },
                    onSkip: () => _finish(skipOptional: true),
                  )
                : ListView(
                    key: const ValueKey<int>(1),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: <Widget>[
                      Text(
                        'Quick Setup',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Just the essentials — you can update everything anytime in Settings.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'What should we call you? (Optional)',
                          hintText: 'e.g. Salman',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                        onChanged: cubit.updateName,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Card(
                        child: ListTile(
                          leading: Text(
                            currencyInfo.flag,
                            style: textTheme.titleLarge,
                          ),
                          title: const Text('Which currency do you use?'),
                          subtitle: Text(
                            '${currencyInfo.code} (${currencyInfo.symbol}) - ${currencyInfo.name}',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _pickCurrency(state.currencyCode),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _incomeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'What is your monthly income? (Optional)',
                          hintText: '0.00',
                          prefixText: '${currencyInfo.symbol} ',
                          errorText: state.incomeError,
                          suffixIcon: TextButton(
                            onPressed: () {
                              _incomeController.clear();
                              cubit.updateMonthlyIncome('');
                            },
                            child: const Text('Skip'),
                          ),
                        ),
                        onChanged: cubit.updateMonthlyIncome,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        controller: _accountController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          labelText: 'Primary account name',
                          hintText: 'Cash',
                          prefixIcon: const Icon(
                            Icons.account_balance_wallet_outlined,
                          ),
                          errorText: state.accountNameError,
                        ),
                        onChanged: cubit.updateAccountName,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      FilledButton(
                        onPressed: state.isSaving ? null : () => _finish(),
                        child: Text(
                          state.isSaving ? 'Setting up...' : 'Continue to Home',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: state.isSaving
                            ? null
                            : () => _finish(skipOptional: true),
                        child: const Text('Use defaults & skip'),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({
    super.key,
    required this.isSaving,
    required this.onGetStarted,
    required this.onSkip,
  });

  final bool isSaving;
  final VoidCallback onGetStarted;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Spacer(),
          Center(
            child: Container(
              width: AppDimens.emptyBadgeSize,
              height: AppDimens.emptyBadgeSize,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: AppDimens.iconEmpty,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Welcome to Expense Manager',
            textAlign: TextAlign.center,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Track daily spending, manage budgets and EMIs, and export clean financial reports — all stored privately on your device.',
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          FilledButton(
            onPressed: isSaving ? null : onGetStarted,
            child: const Text('Get Started'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: isSaving ? null : onSkip,
            child: const Text('Skip setup & use INR defaults'),
          ),
        ],
      ),
    );
  }
}
