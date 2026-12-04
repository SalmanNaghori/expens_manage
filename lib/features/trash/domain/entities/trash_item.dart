import 'package:equatable/equatable.dart';

/// Entity category for items in the Recycle Bin.
enum TrashEntityType {
  account,
  transaction,
  loan,
  budget,
  category,
  goal;

  /// Human-readable group header label.
  String get groupLabel => switch (this) {
    TrashEntityType.account => 'Accounts',
    TrashEntityType.transaction => 'Transactions',
    TrashEntityType.loan => 'Loans',
    TrashEntityType.budget => 'Budgets',
    TrashEntityType.category => 'Categories',
    TrashEntityType.goal => 'Goals',
  };
}

/// Represents a soft-deleted record visible in the Recycle Bin.
class TrashItem extends Equatable {
  /// Creates a [TrashItem].
  const TrashItem({
    required this.uid,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.deletedAtUtc,
    required this.daysRemaining,
  });

  /// Record `uid`.
  final String uid;

  /// Entity type.
  final TrashEntityType type;

  /// Primary display title.
  final String title;

  /// Secondary display text.
  final String subtitle;

  /// Soft-delete timestamp in UTC.
  final DateTime deletedAtUtc;

  /// Days remaining in the 30-day restore window.
  final int daysRemaining;

  @override
  List<Object?> get props => <Object?>[
    uid,
    type,
    title,
    subtitle,
    deletedAtUtc,
    daysRemaining,
  ];
}
