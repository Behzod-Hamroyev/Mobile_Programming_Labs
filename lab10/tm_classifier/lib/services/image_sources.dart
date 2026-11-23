import 'dart:async';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart' as picker;

class ImageSourceException implements Exception {
  const ImageSourceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ImageSources {
  final _picker = picker.ImagePicker();

  Future<Uint8List?> fromCamera() async {
    final shot = await _picker.pickImage(
      source: picker.ImageSource.camera,
      maxWidth: 1024,
    );
    return shot == null ? null : await shot.readAsBytes();
  }

  Future<Uint8List?> fromGallery() async {
    final shot = await _picker.pickImage(
      source: picker.ImageSource.gallery,
      maxWidth: 1024,
    );
    return shot == null ? null : await shot.readAsBytes();
  }

  Future<Uint8List> fromUrl(String url) async {
    final address = Uri.tryParse(url.trim());
    if (address == null || !address.hasScheme || !address.hasAuthority) {
      throw const ImageSourceException('That is not a complete address. It should start with https://');
    }

    final http.Response response;
    try {
      response = await http
          .get(address)
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const ImageSourceException('The download took too long. Check the connection and try again.');
    } catch (e) {
      throw const ImageSourceException('Could not reach that address. Are you online?');
    }

    if (response.statusCode != 200) {
      throw ImageSourceException('The server answered ${response.statusCode}, not an image.');
    }
    final type = response.headers['content-type'] ?? '';
    if (!type.startsWith('image/')) {
      throw ImageSourceException('That address returned $type, not an image.');
    }
    return response.bodyBytes;
  }
}
