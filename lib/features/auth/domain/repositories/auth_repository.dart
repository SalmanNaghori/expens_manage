import 'package:expens_manage/features/auth/domain/entities/app_user.dart';

/// Authentication contract; defaults to [LocalGuestAuthRepository] in v1.
abstract interface class AuthRepository {
  /// Returns the current active user.
  Future<AppUser> getCurrentUser();
}
