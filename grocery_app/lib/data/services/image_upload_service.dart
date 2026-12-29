import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../../core/config/app_config.dart';
import '../../core/errors/app_exception.dart';

// Uploads an image to Cloudinary (free image hosting) and returns its url.
// It replaces Firebase Storage, which needs the paid Blaze plan.
class ImageUploadService {
  // Largest picture we accept (matches "Up to 5 MB" in the design).
  static const int maxBytes = 5 * 1024 * 1024;

  // Cloudinary resizes and compresses the picture when it is shown:
  // max width 800, automatic quality, automatic format (WebP etc.).
  static const String _optimize = 'w_800,c_limit,q_auto,f_auto';

  Future<String> uploadImage(Uint8List bytes) async {
    if (!AppConfig.isCloudinaryConfigured) {
      throw const AppException(
        'Image upload is not set up yet. Add your Cloudinary names '
        'in lib/core/config/app_config.dart.',
      );
    }
    if (bytes.lengthInBytes > maxBytes) {
      throw const AppException('Image is too big. Please choose one under 5 MB.');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppConfig.cloudinaryCloudName}/image/upload',
    );

    // A "multipart" request is how a file is sent to a web server.
    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppConfig.cloudinaryUploadPreset
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'upload.jpg'),
      );

    final http.Response response;
    try {
      final streamed = await request.send().timeout(const Duration(seconds: 40));
      response = await http.Response.fromStream(streamed);
    } catch (_) {
      throw const AppException(
        'Could not upload the image. Check your internet and try again.',
      );
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      body = {};
    }

    final url = body['secure_url'];
    if (response.statusCode != 200 || url is! String) {
      final reason = (body['error'] as Map?)?['message'];
      throw AppException(
        reason == null ? 'Image upload failed.' : 'Image upload failed: $reason',
      );
    }

    return _addOptimization(url);
  }

  // .../upload/v123/pic.jpg  ->  .../upload/w_800,.../v123/pic.jpg
  String _addOptimization(String url) {
    return url.replaceFirst('/upload/', '/upload/$_optimize/');
  }
}