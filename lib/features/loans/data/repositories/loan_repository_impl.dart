import 'package:expens_manage/core/data/base_local_repository.dart';
import 'package:expens_manage/core/sync/sync_status.dart';
import 'package:expens_manage/features/loans/data/data_sources/loan_local_data_source.dart';
import 'package:expens_manage/features/loans/domain/entities/loan.dart';
import 'package:expens_manage/features/loans/domain/entities/loan_payment.dart';
import 'package:expens_manage/features/loans/domain/repositories/loan_repository.dart';
import 'package:expens_manage/features/profiles/presentation/controller/active_profile_cubit.dart';

/// Offline-first [LoanRepository] backed by ObjectBox and the sync outbox.
class LoanRepositoryImpl extends BaseLocalRepository<Loan>
    implements LoanRepository {
  /// Creates a [LoanRepositoryImpl].
  const LoanRepositoryImpl({
    required LoanLocalDataSource localDataSource,
    ProfileScope? profileScope,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource,
       _profileScope = profileScope;

  final LoanLocalDataSource _localDataSource;
  final ProfileScope? _profileScope;

  @override
  String get entityType => 'loan';

  @override
  Future<List<Loan>> getAll() async {
    final list = await _localDataSource.getAllLoans();
    final activeUid = _profileScope?.activeProfileUid;
    if (activeUid == null || activeUid.isEmpty) {
      return list;
    }
    return list
        .where((Loan l) => l.profileUid == activeUid || l.profileUid.isEmpty)
        .toList();
  }

  @override
  Future<Loan?> getByUid(String uid) => _localDataSource.getLoanByUid(uid);

  @override
  Future<Loan> save(Loan loan) {
    final activeUid = _profileScope?.activeProfileUid ?? '';
    final scoped = loan.profileUid.isEmpty && activeUid.isNotEmpty
        ? loan.copyWith(profileUid: activeUid)
        : loan;
    return saveWithOutbox(scoped);
  }

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<Loan?> findLocalByUid(String uid) =>
      _localDataSource.getLoanByUid(uid, includeDeleted: true);

  @override
  Future<Loan> persistLocal(Loan entity) => _localDataSource.putLoan(entity);

  @override
  Map<String, Object?> toJsonMap(Loan entity) => entity.toJson();

  @override
  Loan copyWithSyncMetadata(
    Loan entity, {
    required DateTime updatedAt,
    required DateTime? deletedAt,
    required SyncStatus syncStatus,
    required int version,
    required String deviceId,
  }) {
    return entity.copyWith(
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      syncStatus: syncStatus,
      version: version,
      deviceId: deviceId,
    );
  }
}

/// Offline-first [LoanPaymentRepository] backed by ObjectBox and the outbox.
class LoanPaymentRepositoryImpl extends BaseLocalRepository<LoanPayment>
    implements LoanPaymentRepository {
  /// Creates a [LoanPaymentRepositoryImpl].
  const LoanPaymentRepositoryImpl({
    required LoanLocalDataSource localDataSource,
    required super.outboxRepository,
    required super.deviceIdProvider,
  }) : _localDataSource = localDataSource;

  final LoanLocalDataSource _localDataSource;

  @override
  String get entityType => 'loan_payment';

  @override
  Future<List<LoanPayment>> getByLoanUid(String loanUid) =>
      _localDataSource.getPaymentsByLoanUid(loanUid);

  @override
  Future<LoanPayment?> getByUid(String uid) =>
      _localDataSource.getPaymentByUid(uid);

  @override
  Future<LoanPayment> save(LoanPayment payment) => saveWithOutbox(payment);

  @override
  Future<void> delete(String uid) async {
    await softDeleteWithOutbox(uid);
  }

  @override
  Future<LoanPayment?> findLocalByUid(String uid) =>
      _localDataSource.getPaymentByUid(uid, includeDeleted: true);

  @override
  Future<LoanPayment> persistLocal(LoanPayment entity) =>
      _localDataSource.putPayment(entity);

  @override
  Map<String, Object?> toJsonMap(LoanPayment entity) => entity.toJson();

  @override
  LoanPayment copyWithSyncMetadata(
    LoanPayment entity, {
    required DateTime updatedAt,
    required DateTime? deletedAt,
    required SyncStatus syncStatus,
    required int version,
    required String deviceId,
  }) {
    return entity.copyWith(
      updatedAt: updatedAt,
      deletedAt: deletedAt,
      syncStatus: syncStatus,
      version: version,
      deviceId: deviceId,
    );
  }
}
