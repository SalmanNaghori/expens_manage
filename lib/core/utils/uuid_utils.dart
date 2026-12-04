import 'package:uuid/uuid.dart';

/// Generates RFC 4122 version 4 UUID strings for entity `uid` fields.
abstract final class UuidUtils {
  static const Uuid _uuid = Uuid();

  /// Returns a newly generated UUID v4 string.
  static String generateV4() => _uuid.v4();
}
