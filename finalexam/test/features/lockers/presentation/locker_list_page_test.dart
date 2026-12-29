import 'package:bloc_test/bloc_test.dart';
import 'package:finalexam/features/auth/domain/entities/app_user.dart';
import 'package:finalexam/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:finalexam/features/auth/presentation/cubit/auth_state.dart';
import 'package:finalexam/features/lockers/domain/entities/locker.dart';
import 'package:finalexam/features/lockers/presentation/cubit/locker_cubit.dart';
import 'package:finalexam/features/lockers/presentation/cubit/locker_state.dart';
import 'package:finalexam/features/lockers/presentation/pages/locker_list_page.dart';
import 'package:finalexam/features/lockers/presentation/widgets/locker_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockLockerCubit extends MockCubit<LockerState> implements LockerCubit {}

void main() {
  late MockAuthCubit authCubit;
  late MockLockerCubit lockerCubit;
  const available = Locker(id: '1', lockerNumber: 1, status: 'available');
  const mine = Locker(
    id: '2',
    lockerNumber: 2,
    status: 'booked',
    bookedBy: 'student',
  );
  const other = Locker(
    id: '3',
    lockerNumber: 3,
    status: 'booked',
    bookedBy: 'other',
  );

  setUp(() {
    authCubit = MockAuthCubit();
    lockerCubit = MockLockerCubit();
    whenListen(
      authCubit,
      const Stream<AuthState>.empty(),
      initialState: const AuthState(
        user: AppUser(id: 'student', email: 'student@campus.edu'),
      ),
    );
  });

  tearDown(() async {
    await authCubit.close();
    await lockerCubit.close();
  });

  Future<void> showLockers(WidgetTester tester, List<Locker> lockers) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    whenListen(
      lockerCubit,
      const Stream<LockerState>.empty(),
      initialState: LockerLoaded(lockers),
    );
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<LockerCubit>.value(value: lockerCubit),
        ],
        child: const MaterialApp(home: LockerListPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('loaded list distinguishes all statuses and restricts actions', (
    tester,
  ) async {
    await showLockers(tester, [available, mine, other]);

    expect(find.text('Campus lockers'), findsOneWidget);
    expect(find.byType(LockerTile), findsNWidgets(3));
    expect(find.text('Locker 1'), findsOneWidget);
    expect(find.text('Locker 2'), findsOneWidget);
    expect(find.text('Locker 3'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('Booked by you'), findsOneWidget);
    expect(find.text('Booked by another student'), findsOneWidget);

    final statusColors =
        ['Available', 'Booked by you', 'Booked by another student']
            .map((label) => tester.widget<Text>(find.text(label)).style!.color)
            .toSet();
    expect(statusColors.length, 3);

    final myTile = find.byKey(const ValueKey('2'));
    final otherTile = find.byKey(const ValueKey('3'));
    expect(
      find.descendant(of: myTile, matching: find.text('Release locker')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: otherTile, matching: find.byType(FilledButton)),
      findsNothing,
    );
    expect(find.text('Release locker'), findsOneWidget);
    final bookButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Book locker'),
    );
    expect(bookButton.onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('booking sends the selected locker and signed-in student', (
    tester,
  ) async {
    when(() => lockerCubit.book('1', 'student')).thenAnswer((_) async => true);
    await showLockers(tester, [available, other]);

    await tester.tap(find.widgetWithText(FilledButton, 'Book locker'));
    await tester.pump();

    verify(() => lockerCubit.book('1', 'student')).called(1);
  });

  testWidgets('release targets the student own locker', (tester) async {
    when(() => lockerCubit.release('2', 'student'))
        .thenAnswer((_) async => true);
    await showLockers(tester, [mine, other]);

    await tester.tap(find.widgetWithText(FilledButton, 'Release locker'));
    await tester.pump();

    verify(() => lockerCubit.release('2', 'student')).called(1);
    verifyNever(() => lockerCubit.release('3', any()));
  });
}
