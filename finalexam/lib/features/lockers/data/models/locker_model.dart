import '../../domain/entities/locker.dart';

class LockerModel {
  static Locker fromMap(String id, Map<String, dynamic> data) {
    return Locker(
      id: id,
      lockerNumber: data['lockerNumber'] as int,
      status: data['status'] as String,
      bookedBy: data['bookedBy'] as String?,
    );
  }

  static Map<String, dynamic> toMap(Locker locker) {
    return {
      'lockerNumber': locker.lockerNumber,
      'status': locker.status,
      'bookedBy': locker.bookedBy,
    };
  }
}
