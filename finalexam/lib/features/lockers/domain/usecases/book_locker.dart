import '../../../../core/failures.dart';
import '../entities/locker.dart';
import '../repositories/locker_repository.dart';

class BookLocker {
  final LockerRepository repository;

  const BookLocker({required this.repository});
  Future<void> call(
    String lockerId,
    String userId, {
    required List<Locker> lockers,
  }) async {
    final locker = lockers.where((locker) => locker.id == lockerId).firstOrNull;
    if (locker == null) {
      throw const Failure('Locker not found.');
    }
    if (locker.status != 'available' || locker.bookedBy != null) {
      throw const Failure('This locker is already booked.');
    }
    if (lockers.any((locker) => locker.bookedBy == userId)) {
      throw const Failure('You already hold a locker. Release it first.');
    }
    await repository.bookLocker(lockerId, userId);
  }
}
