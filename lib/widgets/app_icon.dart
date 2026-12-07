import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

abstract final class AppIcons {
  static const _base = 'assets/icones';
  static const avancar = '$_base/avancar.svg';
  static const buscar = '$_base/buscar.svg';
  static const camadas = '$_base/camadas.svg';
  static const camera = '$_base/camera.svg';
  static const chevron = '$_base/chevron.svg';
  static const comoChegar = '$_base/como-chegar.svg';
  static const compartilhar = '$_base/compartilhar.svg';
  static const editar = '$_base/editar.svg';
  static const email = '$_base/email.svg';
  static const entrada = '$_base/entrada.svg';
  static const estrela = '$_base/estrela.svg';
  static const favorito = '$_base/favorito.svg';
  static const favoritoCheio = '$_base/favorito-cheio.svg';
  static const filtro = '$_base/filtro.svg';
  static const info = '$_base/info.svg';
  static const inicio = '$_base/inicio.svg';
  static const local = '$_base/local.svg';
  static const mapa = '$_base/mapa.svg';
  static const minhaLocalizacao = '$_base/minha-localizacao.svg';
  static const notificacao = '$_base/notificacao.svg';
  static const offline = '$_base/offline.svg';
  static const olho = '$_base/olho.svg';
  static const olhoFechado = '$_base/olho-fechado.svg';
  static const perfil = '$_base/perfil.svg';
  static const relogio = '$_base/relogio.svg';
  static const sair = '$_base/sair.svg';
  static const senha = '$_base/senha.svg';
  static const todos = '$_base/todos.svg';
  static const voltar = '$_base/voltar.svg';
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.asset, {super.key, this.size, this.color});
  final String asset;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final dimension = size ?? theme.size ?? 24;
    final base = color ?? theme.color ?? Colors.black;
    final tint = base.withValues(alpha: base.a * (theme.opacity ?? 1));
    return SizedBox.square(
      dimension: dimension,
      child: Center(
        child: SvgPicture.asset(
          asset,
          width: dimension,
          height: dimension,
          colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
        ),
      ),
    );
  }
}
