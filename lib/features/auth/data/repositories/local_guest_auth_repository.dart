import 'package:expens_manage/features/auth/domain/entities/app_user.dart';
import 'package:expens_manage/features/auth/domain/repositories/auth_repository.dart';

/// Offline-only guest implementation of [AuthRepository] for v1.
class LocalGuestAuthRepository implements AuthRepository {
  /// Creates a [LocalGuestAuthRepository].
  const LocalGuestAuthRepository();

  static const AppUser _guestUser = AppUser(
    uid: 'local_guest',
    displayName: 'LocalGuest',
    isGuest: true,
  );

  @override
  Future<AppUser> getCurrentUser() async => _guestUser;
}
