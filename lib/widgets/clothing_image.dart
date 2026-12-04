import 'package:flutter/material.dart';

import '../services/image_service.dart';

class ClothingImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const ClothingImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.loadingWidget,
    this.errorWidget,
  });

  static const Color _green = Color(0xFF183C32);
  static const Color _ivory = Color(0xFFF5F3EE);

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _buildPlaceholder();
    }

    // Image Base64 stockee dans Firestore
    if (ImageService.isBase64Image(imageUrl)) {
      try {
        final bytes = ImageService.decodeBase64Image(imageUrl);

        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
        );
      } catch (_) {
        return _buildPlaceholder();
      }
    }

    // Image provenant d'une URL Internet
    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,

      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) {
          return child;
        }

        return loadingWidget ??
            Container(
              width: width,
              height: height,
              color: _ivory,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(
                color: _green,
                strokeWidth: 2,
              ),
            );
      },

      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildPlaceholder() {
    return errorWidget ??
        Container(
          width: width,
          height: height,
          color: _ivory,
          alignment: Alignment.center,
          child: const Icon(Icons.checkroom_outlined, size: 45, color: _green),
        );
  }
}
