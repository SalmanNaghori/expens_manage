import 'package:expens_manage/core/error/app_exception.dart';
import 'package:expens_manage/core/utils/device_id_provider.dart';
import 'package:expens_manage/features/transactions/domain/entities/transaction_entry.dart';
import 'package:expens_manage/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:expens_manage/features/transactions/domain/usecases/save_transaction_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTransactionRepository implements TransactionRepository {
  final Map<String, TransactionEntry> stored = <String, TransactionEntry>{};

  @override
  Future<void> delete(String uid) async {
    stored.remove(uid);
  }

  @override
  Future<List<TransactionEntry>> getAll() async => stored.values.toList();

  @override
  Future<TransactionEntry?> getByUid(String uid) async => stored[uid];

  @override
  Future<TransactionEntry> save(TransactionEntry transaction) async {
    stored[transaction.uid] = transaction;
    return transaction;
  }
}

class _FakeDeviceIdProvider implements DeviceIdProvider {
  @override
  Future<String> getDeviceId() async => 'dev-test';
}

void main() {
  late _FakeTransactionRepository repository;
  late SaveTransactionUseCase useCase;

  setUp(() {
    repository = _FakeTransactionRepository();
    useCase = SaveTransactionUseCase(
      transactionRepository: repository,
      deviceIdProvider: _FakeDeviceIdProvider(),
    );
  });

  group('SaveTransactionUseCase', () {
    test('creates paired outgoing and incoming legs for transfers', () async {
      final outgoing = await useCase(
        accountUid: 'acc-from',
        toAccountUid: 'acc-to',
        categoryUid: 'cat-transfer',
        type: TransactionType.transfer,
        amountMinor: 7500,
        note: 'Move to savings',
        dateUtc: DateTime.utc(2026, 3, 1),
      );

      expect(repository.stored.length, 2);
      expect(outgoing.accountUid, 'acc-from');
      expect(outgoing.toAccountUid, 'acc-to');
      expect(outgoing.transferPairUid, isNotNull);

      final incoming = repository.stored[outgoing.transferPairUid!];
      expect(incoming, isNotNull);
      expect(incoming!.accountUid, 'acc-to');
      expect(incoming.toAccountUid, isNull);
      expect(incoming.transferPairUid, outgoing.uid);
      expect(incoming.amountMinor, 7500);
      expect(incoming.type, TransactionType.transfer);
    });

    test(
      'throws ValidationException when source and destination match',
      () async {
        expect(
          () => useCase(
            accountUid: 'acc-1',
            toAccountUid: 'acc-1',
            categoryUid: 'cat-1',
            type: TransactionType.transfer,
            amountMinor: 1000,
            dateUtc: DateTime.utc(2026, 3, 1),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );

    test(
      'throws ValidationException when amount is zero or negative',
      () async {
        expect(
          () => useCase(
            accountUid: 'acc-1',
            categoryUid: 'cat-1',
            type: TransactionType.expense,
            amountMinor: 0,
            dateUtc: DateTime.utc(2026, 3, 1),
          ),
          throwsA(isA<ValidationException>()),
        );
      },
    );
  });
}
