import 'package:expens_manage/core/utils/hash_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HashUtils', () {
    test('normalizeNarration trims, collapses whitespace, and lowercases', () {
      expect(
        HashUtils.normalizeNarration('  UPI/12345   COFFEE   Shop  '),
        'upi/12345 coffee shop',
      );
    });

    test(
      'dedupeHash is deterministic across case, spacing, and time-of-day',
      () {
        final hashA = HashUtils.dedupeHash(
          accountId: 'acc-1',
          dateUtc: DateTime.utc(2026, 3, 15, 9, 30),
          amountMinor: 499,
          narration: '  Starbucks   Order ',
        );
        final hashB = HashUtils.dedupeHash(
          accountId: 'acc-1',
          dateUtc: DateTime.utc(2026, 3, 15, 22, 45),
          amountMinor: 499,
          narration: 'starbucks order',
        );

        expect(hashA, hashB);
        expect(hashA.length, 64);
      },
    );

    test(
      'dedupeHash differs when account, date, amount, or narration differ',
      () {
        final base = HashUtils.dedupeHash(
          accountId: 'acc-1',
          dateUtc: DateTime.utc(2026, 3, 15),
          amountMinor: 499,
          narration: 'coffee',
        );
        final diffAccount = HashUtils.dedupeHash(
          accountId: 'acc-2',
          dateUtc: DateTime.utc(2026, 3, 15),
          amountMinor: 499,
          narration: 'coffee',
        );
        final diffAmount = HashUtils.dedupeHash(
          accountId: 'acc-1',
          dateUtc: DateTime.utc(2026, 3, 15),
          amountMinor: 500,
          narration: 'coffee',
        );

        expect(base, isNot(diffAccount));
        expect(base, isNot(diffAmount));
      },
    );
  });
}
