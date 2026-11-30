import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import '../models/tourist_spot.dart';
import '../theme/category_style.dart';
import '../widgets/place_widgets.dart';
import '../widgets/spot_map.dart';

class PlacesMapPage extends StatefulWidget {
  const PlacesMapPage({
    super.key,
    required this.active,
    required this.spots,
    required this.favoriteIds,
    required this.favorite,
    required this.open,
    required this.placesError,
  });
  final bool active;
  final List<TouristSpot> spots;
  final Set<String> favoriteIds;
  final FavoriteAction favorite;
  final OpenSpot open;
  final bool placesError;

  @override
  State<PlacesMapPage> createState() => PlacesMapPageState();
}

class PlacesMapPageState extends State<PlacesMapPage> {
  static const _initial = CameraPosition(
    target: LatLng(-5.078, -42.813),
    zoom: 13,
  );
  final _pins = <CategoryStyle, (BitmapDescriptor, BitmapDescriptor)>{};
  GoogleMapController? _map;
  LatLng? _location;
  BitmapDescriptor? _locationPin;
  CategoryStyle? _category;
  String _query = '';
  String? _selectedId;
  bool _satellite = false;
  bool _locating = false;
  bool _opened = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (SpotMap.available && !_opened) {
      _opened = true;
      _loadPins();
    }
  }

  Future<void> _loadPins() async {
    final config = createLocalImageConfiguration(context);
    final pins = <CategoryStyle, (BitmapDescriptor, BitmapDescriptor)>{};
    for (final style in CategoryStyle.values) {
      try {
        pins[style] = (
          await BitmapDescriptor.asset(config, style.pin, width: 38),
          await BitmapDescriptor.asset(config, style.pin, width: 55),
        );
      } catch (_) {
        // Google Maps can still display its default marker.
      }
    }
    BitmapDescriptor? locationPin;
    try {
      locationPin = await BitmapDescriptor.asset(
        config,
        'assets/png/pins/voce-esta-aqui@3x.png',
        width: 32,
      );
    } catch (_) {
      // Use a default marker.
    }
    if (mounted) {
      setState(() {
        _pins.addAll(pins);
        _locationPin = locationPin;
      });
    }
  }

  Future<void> locate() async {
    if (!SpotMap.available || _locating || !mounted) return;
    setState(() => _locating = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _notice('Ative a localização do dispositivo.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _notice('Permita o acesso à localização para ver onde você está.');
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return;
      final location = LatLng(position.latitude, position.longitude);
      setState(() => _location = location);
      await _map?.animateCamera(CameraUpdate.newLatLngZoom(location, 15));
    } catch (_) {
      _notice('Não foi possível encontrar sua localização.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _notice(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!SpotMap.available) {
      return const SpotMap(initialCameraPosition: _initial, markers: {});
    }
    final spots = filterSpots(
      widget.spots,
      _query,
      _category,
    ).where((spot) => spot.position != null).toList();
    final selected = spots.where((spot) => spot.id == _selectedId).firstOrNull;
    final location = _location;
    return LayoutBuilder(
      builder: (context, bounds) {
        // The platform view stays mounted when changing tabs.
        return Stack(
          fit: StackFit.expand,
          children: [
            if (widget.active || _map != null)
              SpotMap(
                initialCameraPosition: location == null
                    ? _initial
                    : CameraPosition(target: location, zoom: 15),
                mapType: _satellite ? MapType.satellite : MapType.normal,
                onMapCreated: (controller) => setState(() => _map = controller),
                onTap: (_) => setState(() => _selectedId = null),
                markers: {
                  for (final spot in spots)
                    Marker(
                      markerId: MarkerId(spot.id),
                      position: spot.position!,
                      icon:
                          (spot.id == _selectedId
                              ? _pins[CategoryStyle.from(spot.category)]?.$2
                              : _pins[CategoryStyle.from(spot.category)]?.$1) ??
                          BitmapDescriptor.defaultMarker,
                      consumeTapEvents: true,
                      onTap: () => setState(() => _selectedId = spot.id),
                    ),
                  if (location != null)
                    Marker(
                      markerId: const MarkerId('current-user'),
                      position: location,
                      anchor: const Offset(.5, .5),
                      icon:
                          _locationPin ??
                          BitmapDescriptor.defaultMarkerWithHue(
                            BitmapDescriptor.hueAzure,
                          ),
                    ),
                },
              ),
            Positioned(
              top: 0,
              left: 14,
              right: 14,
              child: SafeArea(
                bottom: false,
                child: PointerInterceptor(
                  child: Material(
                    color: Colors.transparent,
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        SpotFilters(
                          selected: _category,
                          onCategory: (value) => setState(() {
                            _category = value;
                            _selectedId = null;
                          }),
                          onSearch: (value) => setState(() {
                            _query = value;
                            _selectedId = null;
                          }),
                        ),
                        if (widget.placesError || spots.isEmpty)
                          Chip(
                            label: Text(
                              widget.placesError
                                  ? 'Não foi possível carregar os locais.'
                                  : 'Nenhum ponto no mapa',
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 14,
              bottom: selected == null ? 30 : 132,
              child: PointerInterceptor(
                child: Column(
                  children: [
                    FloatingActionButton.small(
                      heroTag: null,
                      tooltip: _satellite ? 'Ver mapa' : 'Ver satélite',
                      onPressed: () => setState(() => _satellite = !_satellite),
                      child: const Icon(Icons.layers_outlined),
                    ),
                    const SizedBox(height: 8),
                    FloatingActionButton(
                      heroTag: null,
                      tooltip: 'Minha localização',
                      onPressed: _locating ? null : locate,
                      child: _locating
                          ? const CircularProgressIndicator()
                          : const Icon(Icons.my_location),
                    ),
                  ],
                ),
              ),
            ),
            if (selected != null)
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: PointerInterceptor(
                  child: placeCard(
                    selected,
                    'mapa',
                    widget.favoriteIds,
                    widget.favorite,
                    widget.open,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
