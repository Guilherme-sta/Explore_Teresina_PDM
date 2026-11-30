import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TouristSpot {
  const TouristSpot({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.address,
    this.imageUrl,
    this.position,
    this.featured = false,
    this.openingHours,
    this.entryFee,
    this.gallery = const [],
    this.photoCredit,
  });

  final String id;
  final String name;
  final String category;
  final String description;
  final String address;
  final String? imageUrl;
  final LatLng? position;
  final bool featured;
  final String? openingHours;
  final String? entryFee;
  final List<String> gallery;
  final String? photoCredit;

  factory TouristSpot.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) => TouristSpot.fromData(document.id, document.data());

  factory TouristSpot.fromData(String id, Map<String, dynamic> data) {
    final location = data['location'];
    final position = switch (location) {
      GeoPoint() => _coordinates(location.latitude, location.longitude),
      Map() => _coordinates(location['latitude'], location['longitude']),
      _ => null,
    };
    final gallery = data['gallery'];
    final entryFee = data['entryFee'];
    return TouristSpot(
      id: id,
      name: _text(data['name']) ?? 'Local turístico',
      category:
          _text(data['category']) ??
          _text(data['categoryName']) ??
          _text(data['categoryId']) ??
          'Ponto turístico',
      description: _text(data['description']) ?? '',
      address: _text(data['address']) ?? 'Teresina, PI',
      imageUrl:
          _text(data['imageUrl']) ??
          _text(data['image']) ??
          _text(data['imageAsset']),
      position: position ?? _coordinates(data['latitude'], data['longitude']),
      featured: data['isFeatured'] == true,
      openingHours: _text(data['openingHours']),
      entryFee: entryFee is num && entryFee.isFinite
          ? 'R\$ ${entryFee.toStringAsFixed(2).replaceAll('.', ',')}'
          : _text(entryFee),
      gallery: gallery is Iterable
          ? List.unmodifiable(gallery.map(_text).whereType<String>())
          : const [],
      photoCredit: _text(data['photoCredit']),
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static LatLng? _coordinates(Object? lat, Object? lng) {
    if (lat is! num ||
        lng is! num ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      return null;
    }
    return LatLng(lat.toDouble(), lng.toDouble());
  }
}
