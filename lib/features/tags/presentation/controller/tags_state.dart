import 'package:equatable/equatable.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';

/// Base state for [TagsCubit].
sealed class TagsState extends Equatable {
  const TagsState();

  @override
  List<Object?> get props => <Object?>[];
}

/// Initial state before tags are loaded.
final class TagsInitial extends TagsState {
  const TagsInitial();
}

/// Loading tags.
final class TagsLoading extends TagsState {
  const TagsLoading();
}

/// Tags loaded successfully with usage counts and optional search query.
final class TagsSuccess extends TagsState {
  const TagsSuccess({
    required this.tags,
    required this.usageCounts,
    this.searchQuery = '',
  });

  final List<Tag> tags;
  final Map<String, int> usageCounts;
  final String searchQuery;

  /// Tags filtered by [searchQuery].
  List<Tag> get filteredTags {
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) {
      return tags;
    }
    return tags.where((Tag t) => t.name.toLowerCase().contains(q)).toList();
  }

  @override
  List<Object?> get props => <Object?>[tags, usageCounts, searchQuery];
}

/// Tag operation failed.
final class TagsError extends TagsState {
  const TagsError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
