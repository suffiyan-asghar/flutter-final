import '../repositories/auth_repository.dart';

class SignIn {
  final AuthRepository repository;

  const SignIn({required this.repository});

  Future<void> call(String email, String password) {
    return repository.signIn(email, password);
  }
}
