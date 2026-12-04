import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/trash/data/services/trash_service.dart';
import 'package:expens_manage/features/trash/domain/entities/trash_item.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// State for [TrashCubit].
sealed class TrashState extends Equatable {
  const TrashState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial loading state.
class TrashLoading extends TrashState {
  /// Creates a [TrashLoading].
  const TrashLoading();
}

/// Loaded Recycle Bin items grouped by [TrashEntityType].
class TrashLoaded extends TrashState {
  /// Creates a [TrashLoaded].
  const TrashLoaded({required this.items});

  /// All active-window soft-deleted items.
  final List<TrashItem> items;

  /// Items grouped by entity type.
  Map<TrashEntityType, List<TrashItem>> get grouped {
    final map = <TrashEntityType, List<TrashItem>>{};
    for (final item in items) {
      map.putIfAbsent(item.type, () => <TrashItem>[]).add(item);
    }
    return map;
  }

  @override
  List<Object?> get props => <Object?>[items];
}

/// Cubit managing Recycle Bin listing, restore, and permanent deletion.
class TrashCubit extends Cubit<TrashState> {
  /// Creates a [TrashCubit].
  TrashCubit({required TrashService trashService})
    : _trashService = trashService,
      super(const TrashLoading());

  final TrashService _trashService;

  /// Loads Recycle Bin items.
  Future<void> load() async {
    emit(const TrashLoading());
    final items = await _trashService.getTrashItems();
    if (!isClosed) {
      emit(TrashLoaded(items: items));
    }
  }

  /// Restores [item] and refreshes the list.
  Future<void> restore(TrashItem item) async {
    await _trashService.restoreItem(item);
    await load();
  }

  /// Permanently deletes [item] locally and refreshes the list.
  Future<void> deleteForever(TrashItem item) async {
    await _trashService.deleteForever(item);
    await load();
  }
}
