import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Classification for a financial book/profile.
enum ProfileType {
  personal,
  business;

  /// Parses [value] into a [ProfileType], defaulting to [ProfileType.personal].
  static ProfileType fromString(String value) {
    return value == 'business' ? ProfileType.business : ProfileType.personal;
  }
}

/// Domain entity representing an isolated financial profile / book.
class Profile extends SyncEntity {
  /// Creates a [Profile].
  const Profile({
    required super.uid,
    super.userId,
    required super.createdAt,
    required super.updatedAt,
    super.deletedAt,
    required super.syncStatus,
    required super.version,
    required super.deviceId,
    required this.name,
    required this.type,
    required this.mainCurrency,
    required this.colorValue,
  });

  /// Profile display name (e.g. `'Personal'`, `'Business'`).
  final String name;

  /// Personal or Business profile type.
  final ProfileType type;

  /// Default ISO-4217 currency code for this profile.
  final String mainCurrency;

  /// ARGB color integer for UI badge tinting.
  final int colorValue;

  /// Returns a copy with updated fields.
  Profile copyWith({
    String? name,
    ProfileType? type,
    String? mainCurrency,
    int? colorValue,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Profile(
      uid: uid,
      userId: userId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      syncStatus: syncStatus ?? this.syncStatus,
      version: version ?? this.version,
      deviceId: deviceId ?? this.deviceId,
      name: name ?? this.name,
      type: type ?? this.type,
      mainCurrency: mainCurrency ?? this.mainCurrency,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  /// Serializes this profile to a JSON-compatible map.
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
    'name': name,
    'type': type.name,
    'mainCurrency': mainCurrency,
    'colorValue': colorValue,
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
    name,
    type,
    mainCurrency,
    colorValue,
  ];
}
