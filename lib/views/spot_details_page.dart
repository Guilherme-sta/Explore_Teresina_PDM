import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/tourist_spot.dart';
import '../theme/app_theme.dart';
import '../theme/category_style.dart';
import '../widgets/app_icon.dart';
import '../widgets/filtered_photo.dart';
import '../widgets/place_widgets.dart';
import '../widgets/spot_map.dart';

class SpotDetailsPage extends StatelessWidget {
  const SpotDetailsPage({
    super.key,
    required this.spot,
    required this.heroTag,
    required this.favorites,
    required this.onFavorite,
  });
  final TouristSpot spot;
  final String heroTag;
  final Stream<Set<String>> favorites;
  final ValueChanged<Set<String>> onFavorite;

  Uri get _directions {
    final position = spot.position;
    final destination = position == null
        ? '${spot.name}, ${spot.address}'
        : '${position.latitude},${position.longitude}';
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
    });
  }

  Future<void> _openMaps(BuildContext context) async {
    try {
      if (await launchUrl(_directions, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    if (context.mounted) {
      _failure(context, 'Não foi possível abrir o Google Maps.');
    }
  }

  Future<void> _share(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: '${spot.name}\n${spot.address}\n$_directions',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        _failure(context, 'Não foi possível compartilhar o local.');
      }
    }
  }

  void _failure(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final credit =
        spot.photoCredit ??
        ((spot.imageUrl?.trim().isEmpty ?? true)
            ? localPhotoCredits[spot.id]
            : null);
    final position = spot.position;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              SizedBox(
                height: 330,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: FilteredPhoto.spot(spot, protectText: true),
                    ),
                    Positioned(
                      top: 0,
                      left: 12,
                      right: 12,
                      child: SafeArea(
                        bottom: false,
                        child: Row(
                          children: [
                            IconButton.filledTonal(
                              tooltip: 'Voltar',
                              onPressed: () => Navigator.pop(context),
                              icon: const AppIcon(AppIcons.voltar),
                            ),
                            const Spacer(),
                            Builder(
                              builder: (context) => IconButton.filledTonal(
                                tooltip: 'Compartilhar',
                                onPressed: () => _share(context),
                                icon: const AppIcon(AppIcons.compartilhar),
                              ),
                            ),
                            StreamBuilder<Set<String>>(
                              stream: favorites,
                              builder: (context, snapshot) {
                                final ids = snapshot.data;
                                return FavoriteButton(
                                  saved: ids?.contains(spot.id) ?? false,
                                  onPressed: ids == null
                                      ? null
                                      : () => onFavorite(ids),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 22,
                      right: 22,
                      bottom: 24,
                      child: Text(
                        spot.name,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CategoryLabel(spot.category),
                    if (credit != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Foto: $credit',
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (spot.description.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(spot.description),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      'Informações',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            _InfoTile(
                              icon: CategoryStyle.from(spot.category).icon,
                              label: 'Nome',
                              value: spot.name,
                            ),
                            _InfoTile(
                              icon: AppIcons.relogio,
                              label: 'Horário de funcionamento',
                              value: spot.openingHours ?? notInformed,
                            ),
                            _InfoTile(
                              icon: AppIcons.entrada,
                              label: 'Custo de entrada',
                              value: spot.entryFee ?? notInformed,
                            ),
                            _InfoTile(
                              icon: AppIcons.local,
                              label: 'Endereço',
                              value: spot.address,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (spot.gallery.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Galeria',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 130,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: spot.gallery.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (_, index) => ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: SizedBox(
                              width: 180,
                              child: FilteredPhoto(
                                id: spot.id,
                                url: spot.gallery[index],
                                category: CategoryStyle.from(spot.category),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (position != null) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radius),
                        child: SizedBox(
                          height: 190,
                          child: _DetailsMap(spot: spot, position: position),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () => _openMaps(context),
                      icon: const AppIcon(AppIcons.comoChegar),
                      label: const Text('Como chegar'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });
  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: AppIcon(icon, color: AppTheme.purple),
    title: Text(
      label,
      style: const TextStyle(color: AppTheme.muted, fontSize: 12),
    ),
    subtitle: Text(
      value,
      style: const TextStyle(
        color: AppTheme.ink,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _DetailsMap extends StatefulWidget {
  const _DetailsMap({required this.spot, required this.position});
  final TouristSpot spot;
  final LatLng position;

  @override
  State<_DetailsMap> createState() => _DetailsMapState();
}

class _DetailsMapState extends State<_DetailsMap> {
  BitmapDescriptor? _pin;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SpotMap.available && !_loading) {
      _loading = true;
      _loadPin();
    }
  }

  Future<void> _loadPin() async {
    try {
      final pin = await BitmapDescriptor.asset(
        createLocalImageConfiguration(context),
        CategoryStyle.from(widget.spot.category).pin,
        width: 44,
      );
      if (mounted) setState(() => _pin = pin);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => SpotMap(
    initialCameraPosition: CameraPosition(target: widget.position, zoom: 15),
    compact: true,
    markers: {
      Marker(
        markerId: MarkerId(widget.spot.id),
        position: widget.position,
        icon: _pin ?? BitmapDescriptor.defaultMarker,
      ),
    },
  );
}
