import '../../domain/entities/app_user.dart';

class AuthState {
  final AppUser? user;
  final bool initialized;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.user,
    this.initialized = true,
    this.isLoading = false,
    this.error,
  });
}
