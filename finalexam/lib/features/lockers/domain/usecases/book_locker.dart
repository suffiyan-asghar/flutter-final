import '../repositories/locker_repository.dart';

class BookLocker {
  final LockerRepository repository;

  const BookLocker({required this.repository});
  Future<void> call(String lockerId, String userId) {
    return repository.bookLocker(lockerId, userId);
  }
}
