import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class ProfileService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _document(String uid) =>
      _db.collection('users').doc(uid);

  Stream<UserProfile> watchProfile(String uid) =>
      _document(uid)
          .snapshots()
          .map((snapshot) => UserProfile.fromData(snapshot.data()));

  Future<void> saveLogin(User user) {
    final name = user.displayName?.trim() ?? '';
    return _document(user.uid).set({
      if (name.isNotEmpty) 'name': name,
      'email': user.email ?? '',
      'photoUrl': user.photoURL ?? '',
      'lastLoginAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateDetails(
    User user, {
    required String name,
    required String bio,
    required String? favoriteSpotId,
  }) async {
    if (name != (user.displayName ?? '')) await user.updateDisplayName(name);
    await _document(user.uid).set({
      'name': name,
      'bio': bio,
      'favoriteSpotId': favoriteSpotId ?? FieldValue.delete(),
    }, SetOptions(merge: true));
  }

  Future<void> updatePhoto(String uid, Uint8List? photo) => _document(uid).set({
    'photo': photo == null ? FieldValue.delete() : Blob(photo),
  }, SetOptions(merge: true));
}
