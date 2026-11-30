import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_theme.dart';
import '../widgets/filtered_photo.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.onComplete});
  final Future<void> Function() onComplete;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _pages = PageController();
  int _page = 0;
  bool _saving = false;

  static const _slides = [
    (
      'ponte-estaiada',
      'Descubra a cidade verde',
      'Comece sua visita pelos lugares que contam a história de Teresina.',
    ),
    (
      'encontro-dos-rios',
      'Explore no seu ritmo',
      'Encontre parques, espaços culturais e pontos turísticos no mapa.',
    ),
    (
      'theatro-quatro-de-setembro',
      'Guarde seus favoritos',
      'Salve os lugares que você quer visitar e acesse sua lista quando precisar.',
    ),
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _advance() async {
    if (_page < _slides.length - 1) {
      await _pages.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      setState(() => _saving = true);
      await widget.onComplete();
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _pages,
                itemCount: _slides.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, index) {
                  final (id, title, subtitle) = _slides[index];
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      FilteredPhoto(id: id, protectText: true),
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 64,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 32,
                                height: 1.12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              Positioned(
                top: 0,
                left: 24,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: SvgPicture.asset(
                      'assets/logo/logotipo-branco.svg',
                      width: 136,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -1,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: ClipPath(
                    clipper: _Wave(),
                    child: const ColoredBox(
                      color: AppTheme.background,
                      child: SizedBox(height: 38),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              Semantics(
                label: 'Página ${_page + 1} de 3',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: _page == index ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: _page == index
                            ? AppTheme.purple
                            : const Color(0xffd9c9f3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 430),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _advance,
                    child: Text(_page == 2 ? 'Começar' : 'Continuar'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Wave extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, size.height * .55)
    ..cubicTo(
      size.width * .35,
      -16,
      size.width * .66,
      size.height * 1.22,
      size.width,
      4,
    )
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  @override
  bool shouldReclip(_Wave oldClipper) => false;
}
