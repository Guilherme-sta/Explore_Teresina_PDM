import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'maps_availability_native.dart'
    if (dart.library.js_interop) 'maps_availability_web.dart';
import 'app_icon.dart';
import 'place_widgets.dart';

class SpotMap extends StatelessWidget {
  const SpotMap({
    super.key,
    required this.initialCameraPosition,
    required this.markers,
    this.compact = false,
    this.mapType = MapType.normal,
    this.onMapCreated,
    this.onTap,
  });
  final CameraPosition initialCameraPosition;
  final Set<Marker> markers;
  final bool compact;
  final MapType mapType;
  final ValueChanged<GoogleMapController>? onMapCreated;
  final ValueChanged<LatLng>? onTap;

  static bool get available => mapsAvailable;

  @override
  Widget build(BuildContext context) {
    if (!available) {
      return const EmptyState(
        icon: AppIcons.mapa,
        message: 'Mapa indisponível nesta versão Web.',
      );
    }
    return GoogleMap(
      initialCameraPosition: initialCameraPosition,
      markers: markers,
      mapType: mapType,
      liteModeEnabled:
          compact && !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
      onMapCreated: onMapCreated,
      onTap: onTap,
      zoomControlsEnabled: false,
      myLocationButtonEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: !compact,
      tiltGesturesEnabled: !compact,
      scrollGesturesEnabled: !compact,
      zoomGesturesEnabled: !compact,
    );
  }
}
