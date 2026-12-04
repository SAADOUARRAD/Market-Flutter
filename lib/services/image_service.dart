import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  static const int maxImageBytes = 300 * 1024;

  // Selectionner une image depuis la galerie
  Future<XFile?> pickImage() async {
    return await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
    );
  }

  // Compresser une image
  Future<Uint8List> compressImage(XFile file) async {
    final originalBytes = await file.readAsBytes();

    final decodedImage = img.decodeImage(originalBytes);

    if (decodedImage == null) {
      throw Exception('Image invalide ou non supportee.');
    }

    var image = img.bakeOrientation(decodedImage);

    // Redimensionner en conservant les proportions
    if (image.width > 800 || image.height > 800) {
      image = image.width >= image.height
          ? img.copyResize(image, width: 800)
          : img.copyResize(image, height: 800);
    }

    // Compression JPEG
    int quality = 85;

    Uint8List compressedBytes = img.encodeJpg(image, quality: quality);

    // Reduire progressivement la qualite
    while (compressedBytes.length > maxImageBytes && quality > 25) {
      quality -= 10;

      compressedBytes = img.encodeJpg(image, quality: quality);
    }

    // Reduire davantage les dimensions si necessaire
    while (compressedBytes.length > maxImageBytes &&
        image.width > 1 &&
        image.height > 1) {
      image = img.copyResize(image, width: (image.width * 0.8).round());

      compressedBytes = img.encodeJpg(image, quality: quality);
    }

    if (compressedBytes.length > maxImageBytes) {
      throw Exception('Impossible de compresser cette image.');
    }

    return compressedBytes;
  }

  // Convertir une image en Base64
  String toBase64(Uint8List bytes) {
    return 'data:image/jpeg;base64,${base64Encode(bytes)}';
  }

  // Verifier si une image est stockee en Base64
  static bool isBase64Image(String source) {
    return source.startsWith('data:image/');
  }

  // Decoder une image Base64
  static Uint8List decodeBase64Image(String source) {
    final encoded = source.substring(source.indexOf(',') + 1);

    return base64Decode(encoded);
  }
}
