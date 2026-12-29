
import '../repositories/auth_repository.dart';

class SignUp {
  final AuthRepository repository;

  const SignUp({required this.repository});

  Future<void> call(String email, String password) {
    return repository.signUp(email, password);
  }
}
