import '../../../../core/failures.dart';
import '../entities/locker.dart';
import '../repositories/locker_repository.dart';

class ReleaseLocker {
  final LockerRepository repository;

  const ReleaseLocker({required this.repository});

  Future<void> call(
    String lockerId,
    String userId, {
    required List<Locker> lockers,
  }) async {
    final locker = lockers.where((locker) => locker.id == lockerId).firstOrNull;
    if (locker == null) {
      throw const Failure('Locker not found.');
    }
    if (locker.status != 'booked' || locker.bookedBy != userId) {
      throw const Failure('You can only release your own locker.');
    }
    await repository.releaseLocker(lockerId, userId);
  }
}
