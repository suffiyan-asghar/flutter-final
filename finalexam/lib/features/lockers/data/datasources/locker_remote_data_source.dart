import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/locker.dart';
import '../models/locker_model.dart';

class LockerRemoteDataSource {
  final FirebaseFirestore firestore;
  final FirebaseAuth auth;

  const LockerRemoteDataSource({required this.firestore, required this.auth});

  Stream<List<Locker>> watchLockers() {
    return firestore
        .collection('lockers')
        .orderBy('lockerNumber')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LockerModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  void _checkUser(String userId) {
    if (auth.currentUser == null || auth.currentUser!.uid != userId) {
      throw const Failure('Please log in with your own account.');
    }
  }

  Future<void> bookLocker(String lockerId, String userId) async {
    _checkUser(userId);
    final lockerRef = firestore.collection('lockers').doc(lockerId);
    
    final bookingRef = firestore.collection('bookings').doc(userId);

    await firestore.runTransaction((transaction) async {
      final lockerDoc = await transaction.get(lockerRef);
      final bookingDoc = await transaction.get(bookingRef);
      final locker = lockerDoc.data();

      if (locker == null) {
        throw const Failure('Locker not found.');
      }
      if (locker['status'] != 'available' || locker['bookedBy'] != null) {
        throw const Failure('This locker is already booked.');
      }
      if (bookingDoc.exists) {
        throw const Failure('You already hold a locker. Release it first.');
      }

      transaction.update(lockerRef, {'status': 'booked', 'bookedBy': userId});
      transaction.set(bookingRef, {'lockerId': lockerId});
    });
  }

  Future<void> releaseLocker(String lockerId, String userId) async {
    _checkUser(userId);
    final lockerRef = firestore.collection('lockers').doc(lockerId);
    final bookingRef = firestore.collection('bookings').doc(userId);

    await firestore.runTransaction((transaction) async {
      final lockerDoc = await transaction.get(lockerRef);
      final bookingDoc = await transaction.get(bookingRef);
      final locker = lockerDoc.data();

      if (locker == null) {
        throw const Failure('Locker not found.');
      }
      if (locker['status'] != 'booked' || locker['bookedBy'] != userId) {
        throw const Failure('You can only release your own locker.');
      }
      if (bookingDoc.data()?['lockerId'] != lockerId) {
        throw const Failure('Your booking does not match this locker.');
      }

      transaction.update(lockerRef, {'status': 'available', 'bookedBy': null});
      transaction.delete(bookingRef);
    });
  }
}
