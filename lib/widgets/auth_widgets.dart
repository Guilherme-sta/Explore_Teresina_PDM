import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'filtered_photo.dart';

String authErrorMessage(Object error) => switch (error) {
  FirebaseAuthException(:final code) => switch (code) {
    'invalid-email' => 'Informe um endereço de e-mail válido.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Confira o e-mail e a senha.',
    'email-already-in-use' => 'Este e-mail já tem uma conta.',
    'weak-password' => 'Escolha uma senha com pelo menos seis caracteres.',
    'too-many-requests' => 'Muitas tentativas. Aguarde e tente novamente.',
    'network-request-failed' => 'Confira sua conexão e tente novamente.',
    'popup-closed-by-user' => 'A janela de acesso com Google foi fechada.',
    _ => 'Não foi possível concluir o acesso.',
  },
  _ => 'Não foi possível concluir o acesso.',
};

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.photoId,
    required this.title,
    required this.subtitle,
    required this.children,
  });
  final String photoId;
  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(
                height: 240,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    FilteredPhoto(id: photoId, protectText: true),
                    SafeArea(
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/logo/logotipo-branco.svg',
                          width: 156,
                        ),
                      ),
                    ),
                    if (canPop)
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: IconButton.filledTonal(
                              tooltip: 'Voltar',
                              onPressed: () => Navigator.pop(context),
                              icon: const AppIcon(AppIcons.voltar),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -22),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Material(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppTheme.radius),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTheme.gutter),
                        child: AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(subtitle),
                              const SizedBox(height: 22),
                              ...children,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(child: Divider()),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text('ou', style: TextStyle(color: AppTheme.muted)),
        ),
        Expanded(child: Divider()),
      ],
    ),
  );
}

class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xff3c4043),
      disabledBackgroundColor: Colors.white,
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      side: const BorderSide(color: Color(0xffdadce0)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: Theme.of(context).textTheme.labelLarge
          ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    ),
    child: Row(
      children: [
        SvgPicture.asset('assets/icones/google.svg', width: 20, height: 20),
        const Expanded(
          child: Text('Continuar com Google', textAlign: TextAlign.center),
        ),
        const SizedBox(width: 20),
      ],
    ),
  );
}

class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.action,
    required this.onPressed,
  });
  final String question;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question, style: const TextStyle(color: AppTheme.muted)),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          child: Text(action),
        ),
      ],
    ),
  );
}
