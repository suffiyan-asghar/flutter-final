import '../repositories/locker_repository.dart';

class ReleaseLocker {
  final LockerRepository repository;

  const ReleaseLocker({required this.repository});

  Future<void> call(String lockerId, String userId) {
    return repository.releaseLocker(lockerId, userId);
  }
}
