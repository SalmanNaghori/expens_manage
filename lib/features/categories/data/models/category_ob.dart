import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:objectbox/objectbox.dart';

/// ObjectBox persistence model for [Category].
@Entity()
class CategoryOb {
  /// Creates a [CategoryOb].
  CategoryOb({
    this.id = 0,
    required this.uid,
    this.userId,
    required this.createdAtMs,
    required this.updatedAtMs,
    this.deletedAtMs,
    required this.syncStatus,
    required this.version,
    required this.deviceId,
    this.profileUid = '',
    this.parentUid,
    required this.name,
    required this.type,
    required this.iconName,
    required this.colorValue,
    this.isDefault = false,
    this.keywords = const <String>[],
  });

  /// Maps a domain [Category] into a [CategoryOb].
  factory CategoryOb.fromDomain(Category domain, {int existingId = 0}) {
    return CategoryOb(
      id: existingId,
      uid: domain.uid,
      userId: domain.userId,
      createdAtMs: domain.createdAt.toUtc().millisecondsSinceEpoch,
      updatedAtMs: domain.updatedAt.toUtc().millisecondsSinceEpoch,
      deletedAtMs: domain.deletedAt?.toUtc().millisecondsSinceEpoch,
      syncStatus: domain.syncStatus.name,
      version: domain.version,
      deviceId: domain.deviceId,
      profileUid: domain.profileUid,
      parentUid: domain.parentUid,
      name: domain.name,
      type: domain.type.name,
      iconName: domain.iconName,
      colorValue: domain.colorValue,
      isDefault: domain.isDefault,
      keywords: List<String>.from(domain.keywords),
    );
  }

  @Id()
  int id;

  @Unique()
  String uid;

  String? userId;
  int createdAtMs;
  int updatedAtMs;
  int? deletedAtMs;
  String syncStatus;
  int version;
  String deviceId;

  @Index()
  String profileUid;

  String? parentUid;
  String name;
  String type;
  String iconName;
  int colorValue;
  bool isDefault;
  List<String> keywords;

  /// Converts this ObjectBox record into a domain [Category].
  Category toDomain() {
    return Category(
      uid: uid,
      userId: userId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs, isUtc: true),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(updatedAtMs, isUtc: true),
      deletedAt: deletedAtMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(deletedAtMs!, isUtc: true),
      syncStatus: SyncStatus.fromString(syncStatus),
      version: version,
      deviceId: deviceId,
      profileUid: profileUid,
      parentUid: parentUid,
      name: name,
      type: CategoryType.fromString(type),
      iconName: iconName,
      colorValue: colorValue,
      isDefault: isDefault,
      keywords: List<String>.unmodifiable(keywords),
    );
  }
}
