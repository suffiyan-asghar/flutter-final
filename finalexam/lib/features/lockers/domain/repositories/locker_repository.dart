import '../entities/locker.dart';

abstract class LockerRepository {
  Stream<List<Locker>> watchLockers();
  Future<void> bookLocker(String lockerId, String userId);
  Future<void> releaseLocker(String lockerId, String userId);
}
