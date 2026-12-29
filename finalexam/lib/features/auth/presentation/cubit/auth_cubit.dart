import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/log_in.dart';
import '../../domain/usecases/log_out.dart';
import '../../domain/usecases/sign_up.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final SignIn signIn;
  final SignUp signUp;
  final SignOut signOut;
  StreamSubscription<AppUser?>? _subscription;

  AuthCubit({required AuthRepository repository})
    : signIn = SignIn(repository: repository),
      signUp = SignUp(repository: repository),
      signOut = SignOut(repository: repository),
      super(const AuthState(initialized: false)) {
    _subscription = repository.watchAuthState().listen(
      (user) {
        if (!isClosed) emit(AuthState(user: user));
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(
            AuthState(
              error: error is Failure
                  ? error.message
                  : 'Could not check your session.',
            ),
          );
        }
      },
    );
  }

  Future<void> login(String email, String password) {
    return _run(() => signIn(email.trim(), password));
  }

  Future<void> register(String email, String password) {
    return _run(() => signUp(email.trim(), password));
  }

  Future<void> logout() => _run(() => signOut());

  Future<void> _run(Future<void> Function() action) async {
    if (isClosed || state.isLoading) return;
    emit(AuthState(user: state.user, isLoading: true));
    try {
      await action();
      if (!isClosed) emit(AuthState(user: state.user));
    } catch (error) {
      if (!isClosed) {
        emit(
          AuthState(
            user: state.user,
            error: error is Failure
                ? error.message
                : 'Something went wrong. Try again.',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
