import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../pages/login_page.dart';

class AuthGate extends StatelessWidget {
  final Widget signedInPage;

  const AuthGate({super.key, required this.signedInPage});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (!state.initialized) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.user != null) {
          return KeyedSubtree(
            key: ValueKey(state.user!.id),
            child: signedInPage,
          );
        }

        return Navigator(
          onGenerateRoute: (_) =>
              MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        );
      },
    );
  }
}
