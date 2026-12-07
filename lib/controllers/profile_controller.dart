import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_profile.dart';
import '../services/profile_service.dart';

class ProfileController {
  static const maxPhotoBytes = 700 * 1024;

  final ProfileService _service = ProfileService();

  Stream<UserProfile> watch(String uid) => _service.watchProfile(uid);
  Future<void> saveLogin(User user) => _service.saveLogin(user);

  Future<void> updateDetails(
    User user, {
    required String name,
    required String bio,
    required String? favoriteSpotId,
  }) => _service.updateDetails(
    user,
    name: name,
    bio: bio,
    favoriteSpotId: favoriteSpotId,
  );

  Future<Uint8List?> pickPhoto(ImageSource source) async {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    if (bytes.length > maxPhotoBytes) throw const PhotoTooLargeException();
    return bytes;
  }

  Future<void> updatePhoto(String uid, Uint8List? photo) =>
      _service.updatePhoto(uid, photo);
}

class PhotoTooLargeException implements Exception {
  const PhotoTooLargeException();
}
