import 'package:equatable/equatable.dart';

/// Profile-scoped user preferences for financial reminders and alerts.
class NotificationPreferences extends Equatable {
  /// Creates [NotificationPreferences].
  const NotificationPreferences({
    this.masterEnabled = true,
    this.emiRemindersEnabled = true,
    this.recurringRemindersEnabled = true,
    this.budgetAlertsEnabled = true,
    this.reminderLeadDays = 1,
    this.profileUid = '',
  });

  final bool masterEnabled;
  final bool emiRemindersEnabled;
  final bool recurringRemindersEnabled;
  final bool budgetAlertsEnabled;
  final int reminderLeadDays;
  final String profileUid;

  NotificationPreferences copyWith({
    bool? masterEnabled,
    bool? emiRemindersEnabled,
    bool? recurringRemindersEnabled,
    bool? budgetAlertsEnabled,
    int? reminderLeadDays,
    String? profileUid,
  }) {
    return NotificationPreferences(
      masterEnabled: masterEnabled ?? this.masterEnabled,
      emiRemindersEnabled: emiRemindersEnabled ?? this.emiRemindersEnabled,
      recurringRemindersEnabled:
          recurringRemindersEnabled ?? this.recurringRemindersEnabled,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
      profileUid: profileUid ?? this.profileUid,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'masterEnabled': masterEnabled,
    'emiRemindersEnabled': emiRemindersEnabled,
    'recurringRemindersEnabled': recurringRemindersEnabled,
    'budgetAlertsEnabled': budgetAlertsEnabled,
    'reminderLeadDays': reminderLeadDays,
    'profileUid': profileUid,
  };

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      masterEnabled: (json['masterEnabled'] as bool?) ?? true,
      emiRemindersEnabled: (json['emiRemindersEnabled'] as bool?) ?? true,
      recurringRemindersEnabled:
          (json['recurringRemindersEnabled'] as bool?) ?? true,
      budgetAlertsEnabled: (json['budgetAlertsEnabled'] as bool?) ?? true,
      reminderLeadDays: (json['reminderLeadDays'] as num?)?.toInt() ?? 1,
      profileUid: (json['profileUid'] as String?) ?? '',
    );
  }

  @override
  List<Object?> get props => <Object?>[
    masterEnabled,
    emiRemindersEnabled,
    recurringRemindersEnabled,
    budgetAlertsEnabled,
    reminderLeadDays,
    profileUid,
  ];
}
