# Campus Locker Booking

Flutter practice app using feature-first Clean Architecture and Cubit.
Firebase project: `final-exam-6d8e8`.

Firebase initialization, auth data/domain/presentation code, and locker domain,
model, Cubit, and Firestore data source code are present. Booking and release
transactions update both `lockers/{lockerId}` and `bookings/{userId}`.

The application is connected from Firebase Authentication through the live locker
list. Booking and release use Firestore transactions, and `firestore.rules`
enforces ownership and one booking per student.

Before running against the Firebase project:

1. Enable Email/Password in Firebase Authentication.
2. Create the Cloud Firestore database.
3. Publish the rules with `firebase deploy --only firestore:rules --project final-exam-6d8e8`.
4. In the Firebase Console, create documents in `lockers` with these fields:

```json
{
  "lockerNumber": 1,
  "status": "available",
  "bookedBy": null
}
```

The app creates and deletes `bookings/{userId}` automatically. Existing occupied
lockers must also have a matching booking document containing their `lockerId`.
Students cannot create or delete locker documents.

The security rules have passed local Firestore emulator checks. Live Firebase
setup and native builds have not been verified. macOS also requires an Apple
signing team and provisioning profile supporting the Keychain Sharing entitlement.
The test suite includes booking and release unit tests with mocked repositories,
Cubit tests, and loaded-list widget tests. It covers occupied lockers, the
one-locker limit, releasing another student's locker, and the visible actions
for each locker status.

Use cases validate the loaded locker list for immediate feedback. Firestore
transactions independently recheck the current database state before saving.

Run checks with `flutter analyze` and `flutter test`.
