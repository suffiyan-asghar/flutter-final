import '../entities/locker.dart';
import '../repositories/locker_repository.dart';

class WatchLockers {
  final LockerRepository repository;

  const WatchLockers({required this.repository});

  Stream<List<Locker>> call() => repository.watchLockers();
}
