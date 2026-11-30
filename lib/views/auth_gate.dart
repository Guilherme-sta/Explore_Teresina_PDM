import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../controllers/auth_controller.dart';
import 'login_page.dart';
import 'main_shell.dart';
import 'onboarding_page.dart';
import 'onboarding_progress.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final _users = AuthController().userChanges;
  final _preferences = OnboardingProgress();
  bool? _done;

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    bool done;
    try {
      done = await _preferences.read();
    } catch (_) {
      done = false;
    }
    if (mounted) setState(() => _done = done);
  }

  Future<void> _complete() async {
    try {
      await _preferences.complete();
      if (mounted) setState(() => _done = true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível salvar. Tente novamente.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_done == false) return OnboardingPage(onComplete: _complete);
    if (_done == null) return const _Loading();
    return StreamBuilder<User?>(
      stream: _users,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _Loading();
        }
        final user = snapshot.data;
        return user == null
            ? const LoginPage()
            : MainShell(key: ValueKey(user.uid), user: user);
      },
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
