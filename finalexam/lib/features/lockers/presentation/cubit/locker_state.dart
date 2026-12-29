import '../../domain/entities/locker.dart';

abstract class LockerState {}

class LockerLoading extends LockerState {}

class LockerLoaded extends LockerState {
  final List<Locker> lockers;
  final bool isSaving;

  LockerLoaded(this.lockers, {this.isSaving = false});
}

class LockerEmpty extends LockerState {}

class LockerError extends LockerState {
  final String message;
  final List<Locker> lockers;

  LockerError(this.message, {this.lockers = const []});
}
