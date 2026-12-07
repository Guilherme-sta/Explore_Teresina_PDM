import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/app_icon.dart';

import '../controllers/places_controller.dart';
import '../controllers/profile_controller.dart';
import '../models/tourist_spot.dart';
import 'explore_page.dart';
import 'favorites_page.dart';
import 'map_page.dart';
import 'profile_page.dart';
import 'spot_details_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.user});
  final User user;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final _controller = PlacesController();
  late final _places = _controller.places;
  late final _favorites = _controller.favorites;
  final _pending = <String>{};
  final _map = GlobalKey<PlacesMapPageState>();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    ProfileController().saveLogin(widget.user).catchError((Object _) {});
  }

  void _openTab(int tab) => setState(() => _tab = tab);

  Future<void> _toggle(TouristSpot spot, Set<String> ids) async {
    if (!_pending.add(spot.id)) return;
    try {
      await _controller.toggleFavorite(spot, ids);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível atualizar seus salvos.'),
          ),
        );
      }
    } finally {
      _pending.remove(spot.id);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<TouristSpot>>(
    stream: _places,
    builder: (context, placesSnapshot) =>
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: _favorites,
          builder: (context, favoritesSnapshot) {
            final spots = placesSnapshot.data ?? const <TouristSpot>[];
            final byId = {for (final spot in spots) spot.id: spot};
            final favorites =
                (favoritesSnapshot.data ?? const <Map<String, dynamic>>[])
                    .map(
                      (data) =>
                          byId[data['id']] ??
                          TouristSpot.fromData(data['id'] as String, data),
                    )
                    .toList();
            final ids = favorites.map((spot) => spot.id).toSet();
            final canSave = favoritesSnapshot.hasData;
            VoidCallback? favorite(TouristSpot spot) =>
                canSave ? () => _toggle(spot, ids) : null;
            void open(TouristSpot spot, String tag) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => SpotDetailsPage(
                    spot: spot,
                    heroTag: tag,
                    favorites: _controller.favoriteIds,
                    onFavorite: (current) => _toggle(spot, current),
                  ),
                ),
              );
            }

            return Scaffold(
              body: IndexedStack(
                index: _tab,
                children: [
                  ExplorePage(
                    displayName: widget.user.displayName,
                    spots: spots,
                    favoriteIds: ids,
                    favorite: favorite,
                    open: open,
                    loading:
                        placesSnapshot.connectionState ==
                        ConnectionState.waiting,
                    error: placesSnapshot.hasError,
                    nearby: () {
                      _openTab(1);
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _map.currentState?.locate(),
                      );
                    },
                  ),
                  PlacesMapPage(
                    key: _map,
                    active: _tab == 1,
                    spots: spots,
                    favoriteIds: ids,
                    favorite: favorite,
                    open: open,
                    placesError: placesSnapshot.hasError,
                  ),
                  FavoritesPage(
                    spots: favorites,
                    remove: favorite,
                    open: open,
                    loading:
                        favoritesSnapshot.connectionState ==
                        ConnectionState.waiting,
                    error: favoritesSnapshot.hasError,
                    explore: () => _openTab(0),
                  ),
                  ProfilePage(
                    user: widget.user,
                    saved: favorites.length,
                    mapped: spots.where((spot) => spot.position != null).length,
                    spots: spots,
                    open: open,
                  ),
                ],
              ),
              bottomNavigationBar: NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: _openTab,
                destinations: const [
                  NavigationDestination(
                    icon: AppIcon(AppIcons.inicio),
                    selectedIcon: AppIcon(AppIcons.inicio),
                    label: 'Início',
                  ),
                  NavigationDestination(
                    icon: AppIcon(AppIcons.mapa),
                    selectedIcon: AppIcon(AppIcons.mapa),
                    label: 'Mapa',
                  ),
                  NavigationDestination(
                    icon: AppIcon(AppIcons.favorito),
                    selectedIcon: AppIcon(AppIcons.favoritoCheio),
                    label: 'Salvos',
                  ),
                  NavigationDestination(
                    icon: AppIcon(AppIcons.perfil),
                    selectedIcon: AppIcon(AppIcons.perfil),
                    label: 'Perfil',
                  ),
                ],
              ),
            );
          },
        ),
  );
}
