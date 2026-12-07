import 'package:flutter/material.dart';
import '../models/tourist_spot.dart';
import '../widgets/app_icon.dart';
import '../widgets/place_widgets.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({
    super.key,
    required this.spots,
    required this.remove,
    required this.open,
    required this.loading,
    required this.error,
    required this.explore,
  });
  final List<TouristSpot> spots;
  final FavoriteAction remove;
  final OpenSpot open;
  final bool loading;
  final bool error;
  final VoidCallback explore;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Salvos')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: switch ((loading, error, spots.isEmpty)) {
          (true, _, _) => const CircularProgressIndicator(),
          (_, true, _) => const EmptyState(
            icon: AppIcons.offline,
            message: 'Não foi possível carregar os salvos.',
          ),
          (_, _, true) => EmptyState(
            icon: AppIcons.favorito,
            message: 'Você ainda não salvou nenhum lugar.',
            action: FilledButton(
              onPressed: explore,
              child: const Text('Explorar lugares'),
            ),
          ),
          _ => GridView.builder(
            padding: const EdgeInsets.all(20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 226,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: spots.length,
            itemBuilder: (context, index) => placeCard(
              spots[index],
              'salvos',
              {spots[index].id},
              remove,
              open,
              compact: true,
            ),
          ),
        },
      ),
    ),
  );
}
