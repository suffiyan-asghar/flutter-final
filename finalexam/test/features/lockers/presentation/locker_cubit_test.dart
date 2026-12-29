import 'dart:async';

import 'package:finalexam/core/failures.dart';
import 'package:finalexam/features/lockers/domain/entities/locker.dart';
import 'package:finalexam/features/lockers/domain/repositories/locker_repository.dart';
import 'package:finalexam/features/lockers/domain/usecases/book_locker.dart';
import 'package:finalexam/features/lockers/domain/usecases/release_locker.dart';
import 'package:finalexam/features/lockers/domain/usecases/watch_lockers.dart';
import 'package:finalexam/features/lockers/presentation/cubit/locker_cubit.dart';
import 'package:finalexam/features/lockers/presentation/cubit/locker_state.dart';
import 'package:flutter_test/flutter_test.dart';

class TestLockerRepository implements LockerRepository {
  final controller = StreamController<List<Locker>>(sync: true);
  final pendingBooking = Completer<void>();
  int bookingCalls = 0;

  @override
  Stream<List<Locker>> watchLockers() => controller.stream;

  @override
  Future<void> bookLocker(String lockerId, String userId) {
    bookingCalls++;
    return pendingBooking.future;
  }

  @override
  Future<void> releaseLocker(String lockerId, String userId) async {
    throw const Failure('You do not hold this locker.');
  }
}

void main() {
  late TestLockerRepository repository;
  late LockerCubit cubit;
  const locker = Locker(id: '1', lockerNumber: 1, status: 'available');

  setUp(() {
    repository = TestLockerRepository();
    cubit = LockerCubit(
      watchLockers: WatchLockers(repository: repository),
      bookLocker: BookLocker(repository: repository),
      releaseLocker: ReleaseLocker(repository: repository),
    );
  });

  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
    await repository.controller.close();
  });

  test('live updates produce empty, loaded, and error states', () {
    expect(cubit.state, isA<LockerLoading>());
    repository.controller.add([]);
    expect(cubit.state, isA<LockerEmpty>());
    repository.controller.add([locker]);
    expect((cubit.state as LockerLoaded).lockers, [locker]);
    repository.controller.addError(const Failure('Connection lost.'));
    expect((cubit.state as LockerError).message, 'Connection lost.');
  });

  test(
    'blocks duplicate actions while booking and keeps live updates',
    () async {
      repository.controller.add([locker]);
      final booking = cubit.book('1', 'student');
      expect((cubit.state as LockerLoaded).isSaving, isTrue);
      repository.controller.add([]);
      expect(await cubit.book('1', 'student'), isFalse);
      expect(repository.bookingCalls, 1);
      expect((cubit.state as LockerLoaded).isSaving, isTrue);
      repository.pendingBooking.complete();
      expect(await booking, isTrue);
      expect(cubit.state, isA<LockerEmpty>());
    },
  );

  test(
    'repository release failure preserves lockers and reports the error',
    () async {
      const owned = Locker(
        id: '1',
        lockerNumber: 1,
        status: 'booked',
        bookedBy: 'student',
      );
      repository.controller.add([owned]);
      expect(await cubit.release('1', 'student'), isFalse);
      final state = cubit.state as LockerError;
      expect(state.message, 'You do not hold this locker.');
      expect(state.lockers, [owned]);
    },
  );

  test('ignores booking after the Cubit closes', () async {
    await cubit.close();
    expect(await cubit.book('1', 'student'), isFalse);
    expect(repository.bookingCalls, 0);
  });
}
