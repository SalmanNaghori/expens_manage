import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Category classification for income vs expense items.
enum CategoryType {
  income,
  expense;

  /// Parses [value] into a [CategoryType], defaulting to [CategoryType.expense].
  static CategoryType fromString(String value) {
    return switch (value) {
      'income' => CategoryType.income,
      _ => CategoryType.expense,
    };
  }
}

/// Domain entity representing a transaction category.
class Category extends SyncEntity {
  /// Creates a [Category].
  const Category({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    this.profileUid = '',
    this.parentUid,
    required this.name,
    required this.type,
    required this.iconName,
    required this.colorValue,
    this.isDefault = false,
    this.keywords = const <String>[],
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Optional parent `Category.uid` when this is a sub-category.
  final String? parentUid;

  /// Display name of the category.
  final String name;

  /// Whether this category applies to income or expense.
  final CategoryType type;

  /// Material icon identifier name.
  final String iconName;

  /// ARGB color integer.
  final int colorValue;

  /// Whether this category was seeded by default.
  final bool isDefault;

  /// Lowercase keywords used for auto-categorizing imported narrations.
  final List<String> keywords;

  /// Returns a copy with updated fields.
  Category copyWith({
    String? profileUid,
    String? parentUid,
    bool clearParentUid = false,
    String? name,
    CategoryType? type,
    String? iconName,
    int? colorValue,
    bool? isDefault,
    List<String>? keywords,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Category(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      profileUid: profileUid ?? this.profileUid,
      parentUid: clearParentUid ? null : (parentUid ?? this.parentUid),
      name: name ?? this.name,
      type: type ?? this.type,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      isDefault: isDefault ?? this.isDefault,
      keywords: keywords ?? this.keywords,
    );
  }

  /// Serializes this [Category] to JSON.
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
    'parentUid': parentUid,
    'name': name,
    'type': type.name,
    'iconName': iconName,
    'colorValue': colorValue,
    'isDefault': isDefault,
    'keywords': keywords,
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
    parentUid,
    name,
    type,
    iconName,
    colorValue,
    isDefault,
    keywords,
  ];
}
