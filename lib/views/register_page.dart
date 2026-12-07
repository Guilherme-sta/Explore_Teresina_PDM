import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../widgets/app_icon.dart';
import '../widgets/auth_widgets.dart';

enum _Field { name, email, password, confirmation }

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _auth = AuthController();
  bool _loading = false;
  bool _hidePassword = true;
  bool _submitted = false;
  final _touched = <_Field>{};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _loading = true);
    try {
      await action();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(authErrorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Antes da primeira tentativa, cada campo só é validado depois que a pessoa
  // sai dele; a partir daí o erro acompanha a digitação e some ao corrigir.
  AutovalidateMode _mode(_Field field) => _submitted || _touched.contains(field)
      ? AutovalidateMode.always
      : AutovalidateMode.disabled;

  Widget _tracked(_Field field, Widget child) => Focus(
    skipTraversal: true,
    canRequestFocus: false,
    onFocusChange: (hasFocus) {
      if (!hasFocus && mounted && _touched.add(field)) setState(() {});
    },
    child: child,
  );

  void _submit() {
    setState(() => _submitted = true);
    if (!_form.currentState!.validate()) return;
    _run(
      () =>
          _auth.register(_name.text.trim(), _email.text.trim(), _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      photoId: 'ponte-estaiada',
      title: 'Crie sua conta',
      subtitle: 'Cadastre-se para salvar lugares e montar seu perfil.',
      children: [
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _tracked(
                _Field.name,
                TextFormField(
                  controller: _name,
                  autovalidateMode: _mode(_Field.name),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    prefixIcon: AppIcon(AppIcons.perfil),
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Informe seu nome.'
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              _tracked(
                _Field.email,
                TextFormField(
                  controller: _email,
                  autovalidateMode: _mode(_Field.email),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'E-mail',
                    prefixIcon: AppIcon(AppIcons.email),
                  ),
                  validator: (value) =>
                      RegExp(r'^\S+@\S+\.\S+$').hasMatch(value?.trim() ?? '')
                      ? null
                      : 'Informe um endereço de e-mail válido.',
                ),
              ),
              const SizedBox(height: 14),
              _tracked(
                _Field.password,
                TextFormField(
                  controller: _password,
                  autovalidateMode: _mode(_Field.password),
                  // A confirmação depende da senha: reconstruir revalida a
                  // confirmação se ela já estiver sendo validada.
                  onChanged: (_) => setState(() {}),
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    prefixIcon: const AppIcon(AppIcons.senha),
                    suffixIcon: IconButton(
                      tooltip: _hidePassword
                          ? 'Mostrar senha'
                          : 'Ocultar senha',
                      onPressed: () =>
                          setState(() => _hidePassword = !_hidePassword),
                      icon: AppIcon(
                        _hidePassword ? AppIcons.olho : AppIcons.olhoFechado,
                      ),
                    ),
                  ),
                  validator: (value) => (value?.length ?? 0) < 6
                      ? 'Use pelo menos seis caracteres.'
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              _tracked(
                _Field.confirmation,
                TextFormField(
                  autovalidateMode: _mode(_Field.confirmation),
                  obscureText: _hidePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _loading ? null : _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Confirmar senha',
                    prefixIcon: AppIcon(AppIcons.senha),
                  ),
                  validator: (value) => value != _password.text
                      ? 'As senhas não conferem.'
                      : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: _loading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Criar conta'),
        ),
        const AuthDivider(),
        GoogleSignInButton(
          onPressed: _loading ? null : () => _run(_auth.signInWithGoogle),
        ),
        AuthSwitchLink(
          question: 'Já tem uma conta?',
          action: 'Entrar',
          onPressed: _loading ? null : () => Navigator.pop(context),
        ),
      ],
    );
  }
}
