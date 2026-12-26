import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  FirebaseStorage? get _storage {
    try {
      return FirebaseStorage.instance;
    } catch (e) {
      debugPrint('Firebase Storage not initialized or optional: $e');
      return null;
    }
  }

  // Upload user profile photo / avatar (Tries Firebase Storage, falls back to local path)
  Future<String?> uploadProfileImage({
    required String uid,
    required File imageFile,
  }) async {
    try {
      final storage = _storage;
      if (storage != null) {
        final ref = storage.ref().child('users/$uid/profile_image.jpg');
        final uploadTask = await ref.putFile(imageFile);
        return await uploadTask.ref.getDownloadURL();
      }
    } catch (e) {
      debugPrint('Firebase Storage optional fallback for uploadProfileImage: $e');
    }
    // Local device fallback: Return local file path
    return imageFile.path;
  }

  // Upload exported resume PDF (Tries Firebase Storage, falls back gracefully)
  Future<String?> uploadResumePdf({
    required String uid,
    required Uint8List pdfBytes,
    required String filename,
  }) async {
    try {
      final storage = _storage;
      if (storage != null) {
        final ref = storage.ref().child('resumes/$uid/$filename');
        final metadata = SettableMetadata(contentType: 'application/pdf');
        final uploadTask = await ref.putData(pdfBytes, metadata);
        return await uploadTask.ref.getDownloadURL();
      }
    } catch (e) {
      debugPrint('Firebase Storage optional fallback for uploadResumePdf: $e');
    }
    return null;
  }

  // Delete file from Firebase Storage (Graceful no-op on fallback)
  Future<void> deleteFile(String path) async {
    try {
      final storage = _storage;
      if (storage != null) {
        final ref = storage.ref().child(path);
        await ref.delete();
      }
    } catch (e) {
      debugPrint('Firebase Storage optional deleteFile fallback: $e');
    }
  }
}
