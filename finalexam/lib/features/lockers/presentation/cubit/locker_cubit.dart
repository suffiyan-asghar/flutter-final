import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/locker.dart';
import '../../domain/usecases/book_locker.dart';
import '../../domain/usecases/release_locker.dart';
import '../../domain/usecases/watch_lockers.dart';
import 'locker_state.dart';

class LockerCubit extends Cubit<LockerState> {
  final WatchLockers watchLockers;
  final BookLocker bookLocker;
  final ReleaseLocker releaseLocker;

  StreamSubscription<List<Locker>>? _subscription;
  List<Locker> _lockers = [];
  bool _isSaving = false;

  LockerCubit({
    required this.watchLockers,
    required this.bookLocker,
    required this.releaseLocker,
  }) : super(LockerLoading()) {
    loadLockers();
  }

  Future<void> loadLockers() async {
    if (_subscription != null) await _subscription!.cancel();
    if (isClosed) return;
    emit(LockerLoading());
    _subscription = watchLockers().listen(
      (lockers) {
        if (isClosed) return;
        _lockers = lockers;
        if (!_isSaving) _showLockers();
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(
          LockerError(
            error is Failure ? error.message : 'Could not load lockers.',
            lockers: _lockers,
          ),
        );
      },
    );
  }

  void _showLockers() {
    emit(_lockers.isEmpty ? LockerEmpty() : LockerLoaded(_lockers));
  }

  Future<bool> book(String lockerId, String userId) {
    return _run(() => bookLocker(lockerId, userId, lockers: _lockers));
  }

  Future<bool> release(String lockerId, String userId) {
    return _run(() => releaseLocker(lockerId, userId, lockers: _lockers));
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (isClosed || _isSaving) return false;
    _isSaving = true;
    emit(LockerLoaded(_lockers, isSaving: true));
    try {
      await action();
      if (!isClosed) _showLockers();
      return true;
    } catch (error) {
      if (!isClosed) {
        emit(
          LockerError(
            error is Failure ? error.message : 'Could not update the locker.',
            lockers: _lockers,
          ),
        );
      }
      return false;
    } finally {
      _isSaving = false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
