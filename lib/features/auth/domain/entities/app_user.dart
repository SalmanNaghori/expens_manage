import 'package:equatable/equatable.dart';

/// Represents the current local or authenticated user.
class AppUser extends Equatable {
  /// Creates an [AppUser].
  const AppUser({
    required this.uid,
    required this.displayName,
    required this.isGuest,
  });

  /// Stable local/cloud user identifier.
  final String uid;

  /// Display name.
  final String displayName;

  /// Whether the user is in offline-only local guest mode.
  final bool isGuest;

  @override
  List<Object?> get props => <Object?>[uid, displayName, isGuest];
}
