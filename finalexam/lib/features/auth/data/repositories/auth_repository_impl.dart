import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource dataSource;

  const AuthRepositoryImpl({required this.dataSource});

  @override
  Stream<AppUser?> watchAuthState() {
    return dataSource.watchAuthState().map((user) {
      if (user == null) return null;
      return AppUser(id: user.uid, email: user.email ?? '');
    });
  }

  @override
  Future<void> signIn(String email, String password) {
    return _run(() => dataSource.signIn(email, password));
  }

  @override
  Future<void> signUp(String email, String password) {
    return _run(() => dataSource.signUp(email, password));
  }

  @override
  Future<void> signOut() => _run(dataSource.signOut);

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      throw Failure(error.message ?? 'Authentication failed. Try again.');
    }
  }
}
