import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/locker.dart';
import '../../domain/repositories/locker_repository.dart';
import '../datasources/locker_remote_data_source.dart';

class LockerRepositoryImpl implements LockerRepository {
  final LockerRemoteDataSource dataSource;

  const LockerRepositoryImpl({required this.dataSource});

  @override
  Stream<List<Locker>> watchLockers() async* {
    try {
      yield* dataSource.watchLockers();
    } on FirebaseException catch (error) {
      throw Failure(error.message ?? 'Could not load lockers.');
    }
  }

  @override
  Future<void> bookLocker(String lockerId, String userId) {
    return _run(() => dataSource.bookLocker(lockerId, userId));
  }

  @override
  Future<void> releaseLocker(String lockerId, String userId) {
    return _run(() => dataSource.releaseLocker(lockerId, userId));
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseException catch (error) {
      throw Failure(error.message ?? 'Could not update the locker.');
    }
  }
}
