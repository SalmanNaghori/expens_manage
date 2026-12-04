import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/accounts/data/data_sources/account_local_data_source.dart';
import 'package:expens_manage/features/accounts/data/repositories/account_repository_impl.dart';
import 'package:expens_manage/features/accounts/domain/entities/account.dart';
import 'package:expens_manage/features/sync/domain/entities/sync_queue_item.dart';
import 'package:expens_manage/features/sync/domain/repositories/outbox_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAccountLocalDataSource extends Mock
    implements AccountLocalDataSource {}

class _FakeOutboxRepository implements OutboxRepository {
  final List<SyncQueueItem> items = <SyncQueueItem>[];

  @override
  Future<void> enqueue(SyncQueueItem item) async {
    items.add(item);
  }

  @override
  Future<List<SyncQueueItem>> getPending() async =>
      items.where((i) => i.syncStatus == SyncStatus.pending).toList();

  @override
  Future<void> markSynced(String uid) async {}
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'device-test-1';
}

void main() {
  late _MockAccountLocalDataSource localDataSource;
  late _FakeOutboxRepository outboxRepository;
  late AccountRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(
      Account(
        uid: 'fallback',
        createdAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
        syncStatus: SyncStatus.pending,
        version: 1,
        deviceId: 'device-test-1',
        name: 'Fallback',
        bankName: 'Bank',
        type: AccountType.savings,
        currency: 'USD',
        openingBalanceMinor: 0,
        colorValue: 0xFF000000,
      ),
    );
  });

  setUp(() {
    localDataSource = _MockAccountLocalDataSource();
    outboxRepository = _FakeOutboxRepository();
    repository = AccountRepositoryImpl(
      localDataSource: localDataSource,
      outboxRepository: outboxRepository,
      deviceIdProvider: _FakeDeviceIdProvider(),
    );
  });

  Account buildAccount({int version = 1}) {
    final now = DateTime.utc(2026, 1, 1);
    return Account(
      uid: 'acc-1',
      createdAt: now,
      updatedAt: now,
      syncStatus: SyncStatus.synced,
      version: version,
      deviceId: 'old-device',
      name: 'Main Savings',
      bankName: 'Test Bank',
      type: AccountType.savings,
      currency: 'USD',
      openingBalanceMinor: 50000,
      colorValue: 0xFF0F766E,
    );
  }

  group('BaseLocalRepository outbox enqueue', () {
    test(
      'creates new entity with version=1, pending status, and create outbox',
      () async {
        final input = buildAccount();
        when(
          () => localDataSource.getByUid('acc-1', includeDeleted: true),
        ).thenAnswer((_) async => null);
        when(() => localDataSource.put(any())).thenAnswer(
          (Invocation invocation) async =>
              invocation.positionalArguments.first as Account,
        );

        final saved = await repository.save(input);

        expect(saved.version, 1);
        expect(saved.syncStatus, SyncStatus.pending);
        expect(saved.deviceId, 'device-test-1');
        expect(outboxRepository.items.length, 1);
        expect(outboxRepository.items.first.entityType, 'account');
        expect(outboxRepository.items.first.entityUid, 'acc-1');
        expect(outboxRepository.items.first.operation, SyncOperation.create);
      },
    );

    test('updates existing entity with version+1 and update outbox', () async {
      final existing = buildAccount(version: 2);
      when(
        () => localDataSource.getByUid('acc-1', includeDeleted: true),
      ).thenAnswer((_) async => existing);
      when(() => localDataSource.put(any())).thenAnswer(
        (Invocation invocation) async =>
            invocation.positionalArguments.first as Account,
      );

      final saved = await repository.save(existing.copyWith(name: 'Updated'));

      expect(saved.version, 3);
      expect(saved.syncStatus, SyncStatus.pending);
      expect(outboxRepository.items.length, 1);
      expect(outboxRepository.items.first.operation, SyncOperation.update);
    });

    test(
      'soft-deletes existing entity and enqueues delete outbox item',
      () async {
        final existing = buildAccount(version: 3);
        when(
          () => localDataSource.getByUid('acc-1', includeDeleted: true),
        ).thenAnswer((_) async => existing);
        when(() => localDataSource.put(any())).thenAnswer(
          (Invocation invocation) async =>
              invocation.positionalArguments.first as Account,
        );

        await repository.delete('acc-1');

        final captured =
            verify(() => localDataSource.put(captureAny())).captured.single
                as Account;
        expect(captured.isDeleted, isTrue);
        expect(captured.version, 4);
        expect(captured.syncStatus, SyncStatus.pending);
        expect(outboxRepository.items.length, 1);
        expect(outboxRepository.items.first.operation, SyncOperation.delete);
      },
    );

    test(
      'soft-delete throws NotFoundException when entity is missing',
      () async {
        when(
          () => localDataSource.getByUid('missing', includeDeleted: true),
        ).thenAnswer((_) async => null);

        expect(
          () => repository.delete('missing'),
          throwsA(isA<NotFoundException>()),
        );
      },
    );
  });
}
