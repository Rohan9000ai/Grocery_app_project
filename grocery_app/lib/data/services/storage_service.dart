import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exception.dart';

// Thin wrapper around Firebase Storage (image upload and delete).
// We use bytes (Uint8List) instead of File, so it works on Android and web.
class StorageService {
  final FirebaseStorage _storage;

  StorageService(this._storage);

  // Uploads an image and returns its download url.
  // path comes from StoragePaths, e.g. StoragePaths.categoryImage(id).
  Future<String> uploadImage({
    required String path,
    required Uint8List bytes,
  }) async {
    final maxBytes = AppConstants.maxImageSizeKb * 1024;
    if (bytes.lengthInBytes > maxBytes) {
      throw AppException(
        'Image is too big. Please choose one under '
        '${AppConstants.maxImageSizeKb} KB.',
      );
    }

    final ref = _storage.ref(path);
    await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
    return ref.getDownloadURL();
  }

  // Deletes an image using its download url. Missing file is not an error.
  Future<void> deleteImage(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }
}