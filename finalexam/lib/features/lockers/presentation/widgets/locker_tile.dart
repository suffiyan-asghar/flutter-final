import 'package:flutter/material.dart';

import '../../domain/entities/locker.dart';

class LockerTile extends StatelessWidget {
  final Locker locker;
  final String userId;
  final bool canBook;
  final bool isSaving;
  final VoidCallback onBook;
  final VoidCallback onRelease;

  const LockerTile({
    super.key,
    required this.locker,
    required this.userId,
    required this.canBook,
    required this.isSaving,
    required this.onBook,
    required this.onRelease,
  });

  @override
  Widget build(BuildContext context) {
    final isMine = locker.status == 'booked' && locker.bookedBy == userId;
    final isAvailable = locker.status == 'available' && locker.bookedBy == null;
    final color = isMine
        ? Colors.blue
        : isAvailable
        ? Colors.green.shade800
        : Colors.grey.shade700;
    final label = isMine
        ? 'Booked by you'
        : isAvailable
        ? 'Available'
        : 'Booked by another student';

    VoidCallback? action;
    if (!isSaving) {
      if (isMine) {
        action = onRelease;
      } else if (isAvailable && canBook) {
        action = onBook;
      }
    }

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Icon(isAvailable ? Icons.lock_open : Icons.lock, color: color),
        title: Text('Locker ${locker.lockerNumber}'),
        subtitle: Text(label, style: TextStyle(color: color)),
        trailing: isMine || isAvailable
            ? FilledButton(
                onPressed: action,
                child: Text(isMine ? 'Release locker' : 'Book locker'),
              )
            : null,
      ),
    );
  }
}
