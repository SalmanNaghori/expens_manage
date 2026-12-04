import 'dart:io';

import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/objectbox.g.dart' hide StorageException;
import 'package:path_provider/path_provider.dart';

/// Manages the lifecycle of the local ObjectBox [Store].
class ObjectBoxStore {
  ObjectBoxStore._(this.store);

  /// Underlying ObjectBox [Store].
  final Store store;

  /// Opens the ObjectBox [Store] inside the application documents directory.
  static Future<ObjectBoxStore> create() async {
    try {
      final docsDir = await getApplicationDocumentsDirectory();
      final storeDir =
          '${docsDir.path}${Platform.pathSeparator}expens_manage_ob';
      final store = await openStore(directory: storeDir);
      return ObjectBoxStore._(store);
    } catch (error) {
      throw StorageException('Failed to open ObjectBox store.', cause: error);
    }
  }

  /// Closes the underlying ObjectBox [Store].
  void close() => store.close();
}
