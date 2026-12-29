class Locker {
  final String id;
  final int lockerNumber;
  final String status;
  final String? bookedBy;

  const Locker({
    required this.id,
    required this.lockerNumber,
    required this.status,
    this.bookedBy,
  });
}
