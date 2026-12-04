import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/domain/repositories/tag_repository.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_state.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages custom transaction tags, usage counts, and soft deletion.
class TagsCubit extends Cubit<TagsState> {
  /// Creates a [TagsCubit].
  TagsCubit({
    required TagRepository tagRepository,
    required TransactionRepository transactionRepository,
    required DeviceIdProvider deviceIdProvider,
    required Talker talker,
  }) : _tagRepository = tagRepository,
       _transactionRepository = transactionRepository,
       _deviceIdProvider = deviceIdProvider,
       _talker = talker,
       super(const TagsInitial());

  final TagRepository _tagRepository;
  final TransactionRepository _transactionRepository;
  final DeviceIdProvider _deviceIdProvider;
  final Talker _talker;
  String _searchQuery = '';

  /// Loads all active tags and computes transaction usage counts.
  Future<void> load() async {
    emit(const TagsLoading());
    try {
      final tags = await _tagRepository.getAll();
      final txs = await _transactionRepository.getAll();
      if (isClosed) {
        return;
      }
      final counts = <String, int>{};
      for (final tx in txs) {
        if (tx.isDeleted) {
          continue;
        }
        for (final tagUid in tx.tagUids) {
          counts[tagUid] = (counts[tagUid] ?? 0) + 1;
        }
      }
      _talker.info('Loaded tags count=${tags.length}');
      emit(
        TagsSuccess(
          tags: tags,
          usageCounts: Map<String, int>.unmodifiable(counts),
          searchQuery: _searchQuery,
        ),
      );
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TagsCubit.load');
      if (!isClosed) {
        emit(TagsError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'TagsCubit.load');
      if (!isClosed) {
        emit(const TagsError('Unable to load tags.'));
      }
    }
  }

  /// Updates the search query without hitting storage again.
  void setSearchQuery(String query) {
    _searchQuery = query;
    final current = state;
    if (current is TagsSuccess) {
      emit(
        TagsSuccess(
          tags: current.tags,
          usageCounts: current.usageCounts,
          searchQuery: query,
        ),
      );
    }
  }

  /// Creates or updates a custom [Tag] and returns the saved entity.
  Future<Tag?> saveTag({
    Tag? existing,
    required String name,
    required int colorValue,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    try {
      final now = AppDateUtils.nowUtc();
      final Tag saved;
      if (existing != null) {
        saved = await _tagRepository.save(
          existing.copyWith(
            name: trimmed,
            colorValue: colorValue,
            updatedAt: now,
          ),
        );
      } else {
        final deviceId = await _deviceIdProvider.getDeviceId();
        saved = await _tagRepository.save(
          Tag(
            uid: UuidUtils.generateV4(),
            createdAt: now,
            updatedAt: now,
            syncStatus: SyncStatus.pending,
            version: 1,
            deviceId: deviceId,
            name: trimmed,
            colorValue: colorValue,
          ),
        );
      }
      _talker.info('Saved tag uid=${saved.uid}');
      await load();
      return saved;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TagsCubit.saveTag');
      if (!isClosed) {
        emit(TagsError(error.message));
      }
      return null;
    }
  }

  /// Soft-deletes a tag by [uid] while preserving historical transaction refs.
  Future<void> deleteTag(String uid) async {
    try {
      await _tagRepository.delete(uid);
      _talker.info('Deleted tag uid=$uid');
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'TagsCubit.deleteTag');
      if (!isClosed) {
        emit(TagsError(error.message));
      }
    }
  }
}
