import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/tourist_spot.dart';
import '../theme/category_style.dart';

const localPhotoCredits = <String, String>{
  'ponte-estaiada': 'Joao alberto viana paz neto · CC BY-SA 4.0',
  'encontro-dos-rios': 'Mauricio Pokemon / MTur Destinos · domínio público',
  'parque-potycabana': 'Almanaque Lusofonista · domínio público',
  'museu-do-piaui': 'Almanaque Lusofonista · CC BY 3.0 BR',
  'theatro-quatro-de-setembro': 'Almanaque Lusofonista · CC BY 3.0 BR',
  'central-artesanato': 'Bimaldo · CC BY-SA 4.0',
  'palacio-de-karnak': 'Moura Alves / MTur Destinos · domínio público',
  'estacao-ferroviaria-teresina':
      'Moura Alves / MTur Destinos · domínio público',
  'museu-dom-avelar': 'Almanaque Lusofonista · CC0',
  'teatro-joao-paulo-ii': 'Moacir Ximenes · domínio público',
  'parque-lagoas-do-norte':
      'Mauricio Pokemon / MTur Destinos · domínio público',
  'zoobotanico-teresina': 'Almanaque Lusofonista · domínio público',
  'matriz-fatima-santos-francisco-jacinta':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'paroquia-santa-edwiges':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'mercado-mafua':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'mercado-renascenca':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'mercado-parque-piaui':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'teatro-do-boi':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'centro-cultural-efata':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'cooperart-poty':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
  'casa-do-cantador':
      'Foto do usuário · uso interno (sem crédito de licença livre confirmado)',
};

class FilteredPhoto extends StatelessWidget {
  const FilteredPhoto({
    super.key,
    required this.id,
    this.url,
    this.protectText = false,
    this.category = CategoryStyle.tourist,
  });

  FilteredPhoto.spot(TouristSpot spot, {Key? key, bool protectText = false})
    : this(
        key: key,
        id: spot.id,
        url: spot.imageUrl,
        protectText: protectText,
        category: CategoryStyle.from(spot.category),
      );

  final String id;
  final String? url;
  final bool protectText;
  final CategoryStyle category;

  Widget _placeholder() => ColoredBox(
    color: Color.alphaBlend(
      category.color.withValues(alpha: .12),
      Colors.white,
    ),
    child: Center(
      child: SvgPicture.asset(
        category.icon,
        width: 44,
        height: 44,
        colorFilter: ColorFilter.mode(category.color, BlendMode.srcIn),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final source = url?.trim() ?? '';
    final asset = source.isEmpty && localPhotoCredits.containsKey(id)
        ? 'assets/images/locais/$id.jpg'
        : source;
    final image = switch (asset) {
      '' => _placeholder(),
      _ when asset.startsWith('assets/') => Image.asset(
        asset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => _placeholder(),
      ),
      _ => Image.network(
        asset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => _placeholder(),
      ),
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            1.03,
            0,
            0,
            0,
            3,
            0,
            1,
            0,
            0,
            0,
            0,
            0,
            .98,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
          ]),
          child: image,
        ),
        const ColoredBox(color: Color(0x125f289e)),
        if (protectText)
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xa51e132d),
                  Color(0xa01e132d),
                  Color(0xd51e132d),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
