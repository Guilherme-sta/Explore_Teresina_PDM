import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../data/tourist_spots_data.dart';
import '../models/tourist_spot.dart';

class PlacesService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<TouristSpot>> watchPlaces() {
    return _db.collection('tourist_spots').snapshots().map((snapshot) {
      final storedIds = snapshot.docs.map((document) => document.id).toSet();
      final savedPlaces = snapshot.docs
          .where((document) => document.data()['isActive'] != false)
          .map(TouristSpot.fromDocument)
          .where((spot) => spot.name.isNotEmpty)
          .toList();
      return [
        ...savedPlaces,
        ...touristSpotsDemo.where((spot) => !storedIds.contains(spot.id)),
      ];
    });
  }

  CollectionReference<Map<String, dynamic>> get _favorites {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Usuário não autenticado');
    return _db.collection('users').doc(user.uid).collection('favorites');
  }

  Stream<Set<String>> watchFavoriteIds() {
    return _favorites.snapshots().map(
      (snapshot) => snapshot.docs.map((document) => document.id).toSet(),
    );
  }

  Future<void> toggleFavorite(TouristSpot spot, bool alreadyFavorite) async {
    final document = _favorites.doc(spot.id);
    if (alreadyFavorite) {
      await document.delete();
    } else {
      await document.set({
        'name': spot.name,
        'category': spot.category,
        'address': spot.address,
        'description': spot.description,
        'imageUrl': spot.imageUrl,
        'latitude': spot.position?.latitude,
        'longitude': spot.position?.longitude,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> saveProfile(User user) {
    return _db.collection('users').doc(user.uid).set({
      'name': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'lastLoginAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, dynamic>>> watchFavorites() {
    return _favorites.snapshots().map(
      (snapshot) => snapshot.docs
          .map((document) => {'id': document.id, ...document.data()})
          .toList(),
    );
  }
}
