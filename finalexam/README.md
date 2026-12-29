# Campus Locker Booking

Flutter practice app using feature-first Clean Architecture and Cubit.
Firebase project: `final-exam-6d8e8`.

Firebase initialization, auth data/domain/presentation code, and locker domain,
model, Cubit, and Firestore data source code are present. Booking and release
transactions update both `lockers/{lockerId}` and `bookings/{userId}`.

The locker repository implementation, app wiring, locker UI, security rules,
and required booking, release, and widget tests are still to be completed.
The Firebase operations have not yet been verified against a live backend or emulator.

Run checks with `flutter analyze` and `flutter test`.
