import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthController();
  bool _loading = false;
  bool _hidePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
    } catch (error) {
      _message(authErrorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_email.text.trim().isEmpty) {
      _message('Informe seu e-mail para receber o link.');
      return;
    }
    await _run(() async {
      await _auth.resetPassword(_email.text.trim());
      _message('Enviamos o link de recuperação para seu e-mail.');
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      photoId: 'encontro-dos-rios',
      title: 'Entre para explorar',
      subtitle: 'Entre para salvar lugares e planejar visitas.',
      children: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
            labelText: 'E-mail',
            prefixIcon: AppIcon(AppIcons.email),
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _password,
          obscureText: _hidePassword,
          autofillHints: const [AutofillHints.password],
          decoration: InputDecoration(
            labelText: 'Senha',
            prefixIcon: const AppIcon(AppIcons.senha),
            suffixIcon: IconButton(
              tooltip: _hidePassword ? 'Mostrar senha' : 'Ocultar senha',
              onPressed: () => setState(() => _hidePassword = !_hidePassword),
              icon: AppIcon(
                _hidePassword ? AppIcons.olho : AppIcons.olhoFechado,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _loading ? null : _resetPassword,
            child: const Text('Esqueci minha senha'),
          ),
        ),
        FilledButton(
          onPressed: _loading
              ? null
              : () => _run(
                  () => _auth.signIn(_email.text.trim(), _password.text),
                ),
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Entrar'),
        ),
        const AuthDivider(),
        GoogleSignInButton(
          onPressed: _loading ? null : () => _run(_auth.signInWithGoogle),
        ),
        AuthSwitchLink(
          question: 'Não tem uma conta?',
          action: 'Cadastre-se',
          onPressed: _loading
              ? null
              : () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const RegisterPage()),
                ),
        ),
      ],
    );
  }
}
