import 'package:finalexam/core/failures.dart';
import 'package:finalexam/features/lockers/domain/entities/locker.dart';
import 'package:finalexam/features/lockers/domain/repositories/locker_repository.dart';
import 'package:finalexam/features/lockers/domain/usecases/release_locker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLockerRepository extends Mock implements LockerRepository {}

void main() {
  late MockLockerRepository repository;
  late ReleaseLocker releaseLocker;
  const owned = Locker(
    id: '1',
    lockerNumber: 1,
    status: 'booked',
    bookedBy: 'student',
  );

  setUp(() {
    repository = MockLockerRepository();
    releaseLocker = ReleaseLocker(repository: repository);
  });

  test('releases the locker held by the student', () async {
    when(() => repository.releaseLocker('1', 'student'))
        .thenAnswer((_) async {});

    await releaseLocker('1', 'student', lockers: [owned]);

    verify(() => repository.releaseLocker('1', 'student')).called(1);
  });

  test('rejects releasing another student locker without writing', () async {
    await expectLater(
      releaseLocker('1', 'other-student', lockers: [owned]),
      throwsA(
        isA<Failure>().having(
          (error) => error.message,
          'message',
          'You can only release your own locker.',
        ),
      ),
    );

    verifyNever(() => repository.releaseLocker(any(), any()));
  });

  test('rejects releasing an available locker without writing', () async {
    const available = Locker(id: '1', lockerNumber: 1, status: 'available');

    await expectLater(
      releaseLocker('1', 'student', lockers: [available]),
      throwsA(isA<Failure>()),
    );

    verifyNever(() => repository.releaseLocker(any(), any()));
  });

  test('rejects releasing a missing locker without writing', () async {
    await expectLater(
      releaseLocker('missing', 'student', lockers: [owned]),
      throwsA(
        isA<Failure>().having(
          (error) => error.message,
          'message',
          'Locker not found.',
        ),
      ),
    );

    verifyNever(() => repository.releaseLocker(any(), any()));
  });
}
