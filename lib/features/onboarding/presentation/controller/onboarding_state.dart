import 'package:equatable/equatable.dart';

/// State for [OnboardingCubit].
class OnboardingState extends Equatable {
  /// Creates an [OnboardingState].
  const OnboardingState({
    this.step = 0,
    this.name = '',
    this.currencyCode = 'INR',
    this.monthlyIncomeText = '',
    this.accountName = 'Cash',
    this.isSaving = false,
    this.accountNameError,
    this.incomeError,
    this.errorMessage,
  });

  final int step;
  final String name;
  final String currencyCode;
  final String monthlyIncomeText;
  final String accountName;
  final bool isSaving;
  final String? accountNameError;
  final String? incomeError;
  final String? errorMessage;

  OnboardingState copyWith({
    int? step,
    String? name,
    String? currencyCode,
    String? monthlyIncomeText,
    String? accountName,
    bool? isSaving,
    String? accountNameError,
    bool clearAccountError = false,
    String? incomeError,
    bool clearIncomeError = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      name: name ?? this.name,
      currencyCode: currencyCode ?? this.currencyCode,
      monthlyIncomeText: monthlyIncomeText ?? this.monthlyIncomeText,
      accountName: accountName ?? this.accountName,
      isSaving: isSaving ?? this.isSaving,
      accountNameError: clearAccountError
          ? null
          : (accountNameError ?? this.accountNameError),
      incomeError: clearIncomeError ? null : (incomeError ?? this.incomeError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    step,
    name,
    currencyCode,
    monthlyIncomeText,
    accountName,
    isSaving,
    accountNameError,
    incomeError,
    errorMessage,
  ];
}
