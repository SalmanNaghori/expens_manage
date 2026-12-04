import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:expens_manage/core/utils/date_utils.dart';

/// Deterministic hashing helpers used for transaction import deduplication.
abstract final class HashUtils {
  /// Normalizes a bank statement narration by trimming, collapsing repeated
  /// whitespace to a single space, and converting to lowercase.
  static String normalizeNarration(String narration) =>
      narration.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

  /// Computes a SHA-256 deduplication hash from [accountId], UTC date-only
  /// components of [dateUtc], integer [amountMinor], and normalized
  /// [narration].
  static String dedupeHash({
    required String accountId,
    required DateTime dateUtc,
    required int amountMinor,
    required String narration,
  }) {
    final dayUtc = AppDateUtils.startOfDayUtc(dateUtc);
    final dateKey =
        '${dayUtc.year.toString().padLeft(4, '0')}-'
        '${dayUtc.month.toString().padLeft(2, '0')}-'
        '${dayUtc.day.toString().padLeft(2, '0')}';
    final normalizedNarration = normalizeNarration(narration);
    final payload = '$accountId|$dateKey|$amountMinor|$normalizedNarration';
    return sha256.convert(utf8.encode(payload)).toString();
  }
}
