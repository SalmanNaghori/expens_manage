import 'dart:async';

/// Broadcasts local persistence mutations so active screens (Dashboard,
/// Activity, Reports, Budgets) stay synchronized after create/update/delete
/// operations from any entry point.
class DataRefreshNotifier {
  /// Optional global instance wired at the composition root so all
  /// [BaseLocalRepository] subclasses notify active Cubits automatically.
  static DataRefreshNotifier? global;

  final StreamController<void> _controller = StreamController<void>.broadcast();

  /// Stream of local data change notifications.
  Stream<void> get stream => _controller.stream;

  /// Notifies active listeners that local data has changed.
  void notify() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  /// Closes the underlying broadcast stream.
  Future<void> dispose() => _controller.close();
}
