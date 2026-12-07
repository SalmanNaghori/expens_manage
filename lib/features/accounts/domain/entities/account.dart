import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Supported financial account types.
enum AccountType {
  savings,
  current,
  credit,
  cash,
  wallet;

  /// Parses [value] into an [AccountType], defaulting to [AccountType.savings].
  static AccountType fromString(String value) {
    return switch (value) {
      'current' => AccountType.current,
      'credit' => AccountType.credit,
      'cash' => AccountType.cash,
      'wallet' => AccountType.wallet,
      _ => AccountType.savings,
    };
  }
}

/// Domain entity representing a user account (bank, credit, cash, or wallet).
class Account extends SyncEntity {
  /// Creates an [Account].
  const Account({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    this.profileUid = '',
    required this.name,
    required this.bankName,
    required this.type,
    required this.currency,
    required this.openingBalanceMinor,
    required this.colorValue,
    this.accentColorValue = 0,
    this.accountNumberLast4 = '',
    this.creditLimitMinor = 0,
    this.statementDay = 0,
    this.dueDay = 0,
    this.notes = '',
    this.isArchived = false,
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Display name for the account.
  final String name;

  /// Bank or institution name.
  final String bankName;

  /// Account classification.
  final AccountType type;

  /// ISO-4217 currency code (e.g. `'USD'`, `'INR'`).
  final String currency;

  /// Opening balance in integer minor units.
  final int openingBalanceMinor;

  /// Card background color ARGB integer.
  final int colorValue;

  /// Card accent color ARGB integer.
  final int accentColorValue;

  /// Optional masked last 4 digits (e.g. `'4321'`).
  final String accountNumberLast4;

  /// Optional credit limit in minor units (for Credit Cards).
  final int creditLimitMinor;

  /// Billing cycle statement day (1-31).
  final int statementDay;

  /// Payment due day (1-31).
  final int dueDay;

  /// Optional account notes or description.
  final String notes;

  /// Whether the account is archived from active selection.
  final bool isArchived;

  /// Returns a copy with updated fields.
  Account copyWith({
    String? profileUid,
    String? name,
    String? bankName,
    AccountType? type,
    String? currency,
    int? openingBalanceMinor,
    int? colorValue,
    int? accentColorValue,
    String? accountNumberLast4,
    int? creditLimitMinor,
    int? statementDay,
    int? dueDay,
    String? notes,
    bool? isArchived,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Account(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      profileUid: profileUid ?? this.profileUid,
      name: name ?? this.name,
      bankName: bankName ?? this.bankName,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      openingBalanceMinor: openingBalanceMinor ?? this.openingBalanceMinor,
      colorValue: colorValue ?? this.colorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      accountNumberLast4: accountNumberLast4 ?? this.accountNumberLast4,
      creditLimitMinor: creditLimitMinor ?? this.creditLimitMinor,
      statementDay: statementDay ?? this.statementDay,
      dueDay: dueDay ?? this.dueDay,
      notes: notes ?? this.notes,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  /// Serializes this [Account] to JSON for outbox/backup payloads.
  Map<String, Object?> toJson() => <String, Object?>{
    'uid': uid,
    'userId': userId,
    'createdAt': AppDateUtils.toIsoUtcString(createdAt),
    'updatedAt': AppDateUtils.toIsoUtcString(updatedAt),
    'deletedAt': deletedAt == null
        ? null
        : AppDateUtils.toIsoUtcString(deletedAt!),
    'syncStatus': syncStatus.name,
    'version': version,
    'deviceId': deviceId,
    'profileUid': profileUid,
    'name': name,
    'bankName': bankName,
    'type': type.name,
    'currency': currency,
    'openingBalanceMinor': openingBalanceMinor,
    'colorValue': colorValue,
    'accentColorValue': accentColorValue,
    'accountNumberLast4': accountNumberLast4,
    'creditLimitMinor': creditLimitMinor,
    'statementDay': statementDay,
    'dueDay': dueDay,
    'notes': notes,
    'isArchived': isArchived,
  };

  @override
  List<Object?> get props => <Object?>[
    uid,
    userId,
    createdAt,
    updatedAt,
    deletedAt,
    syncStatus,
    version,
    deviceId,
    profileUid,
    name,
    bankName,
    type,
    currency,
    openingBalanceMinor,
    colorValue,
    accentColorValue,
    accountNumberLast4,
    creditLimitMinor,
    statementDay,
    dueDay,
    notes,
    isArchived,
  ];
}
