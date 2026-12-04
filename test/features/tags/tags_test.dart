import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/tags/domain/entities/tag.dart';
import 'package:expens_manage/features/tags/domain/repositories/tag_repository.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_cubit.dart';
import 'package:expens_manage/features/tags/presentation/controller/tags_state.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/transactions/domain/usecases/transaction_filter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _FakeTagRepo implements TagRepository {
  final List<Tag> _items = <Tag>[];

  @override
  Future<void> delete(String uid) async {
    _items.removeWhere((Tag t) => t.uid == uid);
  }

  @override
  Future<List<Tag>> getAll() async => List<Tag>.unmodifiable(_items);

  @override
  Future<Tag?> getByUid(String uid) async {
    for (final t in _items) {
      if (t.uid == uid) {
        return t;
      }
    }
    return null;
  }

  @override
  Future<Tag> save(Tag tag) async {
    final idx = _items.indexWhere((Tag t) => t.uid == tag.uid);
    if (idx >= 0) {
      _items[idx] = tag;
    } else {
      _items.add(tag);
    }
    return tag;
  }
}

class _FakeTransactionRepo implements TransactionRepository {
  _FakeTransactionRepo(this.items);
  final List<TransactionEntry> items;

  @override
  Future<void> delete(String uid) async {}

  @override
  Future<List<TransactionEntry>> getAll() async => items;

  @override
  Future<TransactionEntry?> getByUid(String uid) async => null;

  @override
  Future<TransactionEntry> save(TransactionEntry transaction) async =>
      transaction;
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'test-device';
}

TransactionEntry _tx({
  required String uid,
  List<String> tagUids = const <String>[],
  DateTime? deletedAt,
}) {
  final now = DateTime.utc(2026, 5, 10);
  return TransactionEntry(
    uid: uid,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
    syncStatus: SyncStatus.synced,
    version: 1,
    deviceId: 'test-device',
    accountUid: 'acc-1',
    categoryUid: 'cat-1',
    type: TransactionType.expense,
    amountMinor: 5000,
    dateUtc: now,
    tagUids: tagUids,
  );
}

void main() {
  test('TagsCubit loads usage counts, saves, searches, and deletes', () async {
    final tagRepo = _FakeTagRepo();
    final txRepo = _FakeTransactionRepo(<TransactionEntry>[
      _tx(uid: 'tx-1', tagUids: const <String>['tag-work']),
      _tx(uid: 'tx-2', tagUids: const <String>['tag-work', 'tag-travel']),
      _tx(
        uid: 'tx-deleted',
        tagUids: const <String>['tag-work'],
        deletedAt: DateTime.utc(2026, 5, 11),
      ),
    ]);
    final cubit = TagsCubit(
      tagRepository: tagRepo,
      transactionRepository: txRepo,
      deviceIdProvider: _FakeDeviceIdProvider(),
      talker: Talker(),
    );

    final created = await cubit.saveTag(name: 'Work', colorValue: 0xFFC77C69);
    expect(created, isNotNull);

    // Seed an explicit tag matching tx-1/tx-2's tagUid to verify usage count.
    await tagRepo.save(
      Tag(
        uid: 'tag-work',
        createdAt: DateTime.utc(2026, 5, 1),
        updatedAt: DateTime.utc(2026, 5, 1),
        syncStatus: SyncStatus.synced,
        version: 1,
        deviceId: 'test-device',
        name: 'Office',
        colorValue: 0xFF4A9B74,
      ),
    );
    await cubit.load();

    final state = cubit.state as TagsSuccess;
    expect(state.tags.length, 2);
    expect(state.usageCounts['tag-work'], 2);

    cubit.setSearchQuery('off');
    expect((cubit.state as TagsSuccess).filteredTags.single.name, 'Office');

    await cubit.deleteTag('tag-work');
    expect((cubit.state as TagsSuccess).tags.length, 1);

    await cubit.close();
  });

  test('TransactionFilter filters by tagUid and clears via clearTag', () {
    final txs = <TransactionEntry>[
      _tx(uid: 't1', tagUids: const <String>['tag-a']),
      _tx(uid: 't2', tagUids: const <String>['tag-b']),
      _tx(uid: 't3', tagUids: const <String>['tag-a', 'tag-b']),
    ];

    const filter = TransactionFilter(tagUid: 'tag-a');
    expect(filter.hasActiveFilters, isTrue);
    final matched = filter.apply(txs);
    expect(matched.map((TransactionEntry e) => e.uid), <String>['t1', 't3']);

    final cleared = filter.copyWith(clearTag: true);
    expect(cleared.tagUid, isNull);
    expect(cleared.hasActiveFilters, isFalse);
    expect(cleared.apply(txs).length, 3);
  });
}
