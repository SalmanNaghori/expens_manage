import 'package:expens_manage/core/sync/sync_entity.dart';
import 'package:expens_manage/core/sync/sync_status.dart';

/// Domain entity representing a user-defined transaction tag/label.
class Tag extends SyncEntity {
  /// Creates a [Tag].
  const Tag({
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
    required this.colorValue,
  });

  /// Owning `Profile.uid`.
  final String profileUid;

  /// Display name (e.g. "Office", "Tax Deductible").
  final String name;

  /// ARGB color integer.
  final int colorValue;

  /// Returns a copy with updated fields.
  Tag copyWith({
    String? profileUid,
    String? name,
    int? colorValue,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    SyncStatus? syncStatus,
    int? version,
    String? deviceId,
  }) {
    return Tag(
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
      colorValue: colorValue ?? this.colorValue,
    );
  }

  /// Serializes this tag for JSON backup/export.
  Map<String, Object?> toJson() => <String, Object?>{
    'uid': uid,
    'userId': userId,
    'createdAtMs': createdAt.millisecondsSinceEpoch,
    'updatedAtMs': updatedAt.millisecondsSinceEpoch,
    'deletedAtMs': deletedAt?.millisecondsSinceEpoch,
    'syncStatus': syncStatus.name,
    'version': version,
    'deviceId': deviceId,
    'profileUid': profileUid,
    'name': name,
    'colorValue': colorValue,
  };

  /// Deserializes a [Tag] from JSON.
  factory Tag.fromJson(Map<String, dynamic> json) {
    final deletedAtMs = json['deletedAtMs'] as int?;
    return Tag(
      uid: json['uid'] as String,
      userId: json['userId'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAtMs'] as int,
        isUtc: true,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        json['updatedAtMs'] as int,
        isUtc: true,
      ),
      deletedAt: deletedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deletedAtMs, isUtc: true),
      syncStatus: SyncStatus.fromString((json['syncStatus'] as String?) ?? ''),
      version: (json['version'] as int?) ?? 1,
      deviceId: (json['deviceId'] as String?) ?? '',
      profileUid: (json['profileUid'] as String?) ?? '',
      name: json['name'] as String,
      colorValue: (json['colorValue'] as int?) ?? 0xFFC77C69,
    );
  }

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
    colorValue,
  ];
}
