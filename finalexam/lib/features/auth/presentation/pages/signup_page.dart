import 'package:flutter/material.dart';

import 'login_page.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) => const LoginPage(isSignup: true);
}
