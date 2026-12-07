import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  const UserProfile({
    this.name = '',
    this.bio = '',
    this.favoriteSpotId,
    this.photo,
    this.photoUrl,
  });

  final String name;
  final String bio;
  final String? favoriteSpotId;
  final Uint8List? photo;
  final String? photoUrl;

  factory UserProfile.fromData(Map<String, dynamic>? data) {
    if (data == null) return const UserProfile();
    final photo = data['photo'];
    return UserProfile(
      name: _text(data['name']) ?? '',
      bio: _text(data['bio']) ?? '',
      favoriteSpotId: _text(data['favoriteSpotId']),
      photo: photo is Blob && photo.bytes.isNotEmpty ? photo.bytes : null,
      photoUrl: _text(data['photoUrl']),
    );
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;
}
