import 'package:finalexam/core/failures.dart';
import 'package:finalexam/features/lockers/domain/entities/locker.dart';
import 'package:finalexam/features/lockers/domain/repositories/locker_repository.dart';
import 'package:finalexam/features/lockers/domain/usecases/book_locker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLockerRepository extends Mock implements LockerRepository {}

void main() {
  late MockLockerRepository repository;
  late BookLocker bookLocker;
  const available = Locker(id: '1', lockerNumber: 1, status: 'available');

  setUp(() {
    repository = MockLockerRepository();
    bookLocker = BookLocker(repository: repository);
  });

  test('books an available locker for a student holding no locker', () async {
    when(() => repository.bookLocker('1', 'student')).thenAnswer((_) async {});

    await bookLocker('1', 'student', lockers: [available]);

    verify(() => repository.bookLocker('1', 'student')).called(1);
  });

  test('rejects an already-booked locker without writing', () async {
    const booked = Locker(
      id: '1',
      lockerNumber: 1,
      status: 'booked',
      bookedBy: 'other-student',
    );

    await expectLater(
      bookLocker('1', 'student', lockers: [booked]),
      throwsA(
        isA<Failure>().having(
          (error) => error.message,
          'message',
          'This locker is already booked.',
        ),
      ),
    );

    verifyNever(() => repository.bookLocker(any(), any()));
  });

  test('rejects booking another locker when the student holds one', () async {
    const held = Locker(
      id: '2',
      lockerNumber: 2,
      status: 'booked',
      bookedBy: 'student',
    );

    await expectLater(
      bookLocker('1', 'student', lockers: [available, held]),
      throwsA(
        isA<Failure>().having(
          (error) => error.message,
          'message',
          'You already hold a locker. Release it first.',
        ),
      ),
    );

    verifyNever(() => repository.bookLocker(any(), any()));
  });

  test('rejects a missing locker without writing', () async {
    await expectLater(
      bookLocker('missing', 'student', lockers: [available]),
      throwsA(
        isA<Failure>().having(
          (error) => error.message,
          'message',
          'Locker not found.',
        ),
      ),
    );

    verifyNever(() => repository.bookLocker(any(), any()));
  });

  test(
    'preserves a transaction rejection when the loaded list is stale',
    () async {
      const failure = Failure('This locker is already booked.');
      when(() => repository.bookLocker('1', 'student')).thenThrow(failure);

      await expectLater(
        bookLocker('1', 'student', lockers: [available]),
        throwsA(same(failure)),
      );

      verify(() => repository.bookLocker('1', 'student')).called(1);
    },
  );
}
