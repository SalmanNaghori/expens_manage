import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/date_utils.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/core/utils/uuid_utils.dart';
import 'package:expens_manage/features/categories/domain/entities/category.dart';
import 'package:expens_manage/features/categories/domain/repositories/category_repository.dart';
import 'package:expens_manage/features/categories/presentation/controller/categories_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Manages category listing, creation, editing, and soft deletion.
class CategoriesCubit extends Cubit<CategoriesState> {
  /// Creates a [CategoriesCubit].
  CategoriesCubit({
    required CategoryRepository categoryRepository,
    required DeviceIdProvider deviceIdProvider,
    required Talker talker,
  }) : _categoryRepository = categoryRepository,
       _deviceIdProvider = deviceIdProvider,
       _talker = talker,
       super(const CategoriesInitial());

  final CategoryRepository _categoryRepository;
  final DeviceIdProvider _deviceIdProvider;
  final Talker _talker;

  /// Loads all active categories.
  Future<void> load() async {
    emit(const CategoriesLoading());
    try {
      final list = await _categoryRepository.getAll();
      if (isClosed) {
        return;
      }
      _talker.info('Loaded categories count=${list.length}');
      emit(CategoriesSuccess(list));
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'CategoriesCubit.load');
      if (!isClosed) {
        emit(CategoriesError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'CategoriesCubit.load');
      if (!isClosed) {
        emit(const CategoriesError('Unable to load categories.'));
      }
    }
  }

  /// Creates or updates a category and reloads.
  Future<bool> saveCategory({
    Category? existing,
    required String name,
    required CategoryType type,
    required String iconName,
    required int colorValue,
    String? parentUid,
    List<String> keywords = const <String>[],
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      emit(const CategoriesError('Category name is required.'));
      return false;
    }

    try {
      final now = AppDateUtils.nowUtc();
      final deviceId = await _deviceIdProvider.getDeviceId();
      final normalizedKeywords = keywords
          .map((String k) => k.trim().toLowerCase())
          .where((String k) => k.isNotEmpty)
          .toList();

      final category = existing == null
          ? Category(
              uid: UuidUtils.generateV4(),
              createdAt: now,
              updatedAt: now,
              syncStatus: SyncStatus.pending,
              version: 1,
              deviceId: deviceId,
              name: trimmedName,
              type: type,
              parentUid: parentUid,
              iconName: iconName,
              colorValue: colorValue,
              keywords: normalizedKeywords,
            )
          : existing.copyWith(
              name: trimmedName,
              type: type,
              parentUid: parentUid,
              clearParentUid: parentUid == null,
              iconName: iconName,
              colorValue: colorValue,
              keywords: normalizedKeywords,
            );

      final saved = await _categoryRepository.save(category);
      _talker.info('Saved category uid=${saved.uid}');
      await load();
      return true;
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'CategoriesCubit.saveCategory');
      if (!isClosed) {
        emit(CategoriesError(error.message));
      }
      return false;
    } catch (error, stack) {
      _talker.handle(error, stack, 'CategoriesCubit.saveCategory');
      if (!isClosed) {
        emit(const CategoriesError('Unable to save category.'));
      }
      return false;
    }
  }

  /// Soft-deletes a category by [uid].
  Future<void> deleteCategory(String uid) async {
    try {
      await _categoryRepository.delete(uid);
      _talker.info('Deleted category uid=$uid');
      await load();
    } on AppException catch (error, stack) {
      _talker.handle(error, stack, 'CategoriesCubit.deleteCategory');
      if (!isClosed) {
        emit(CategoriesError(error.message));
      }
    } catch (error, stack) {
      _talker.handle(error, stack, 'CategoriesCubit.deleteCategory');
      if (!isClosed) {
        emit(const CategoriesError('Unable to delete category.'));
      }
    }
  }
}
