import 'package:flutter/material.dart';
import 'clickable_image.dart';

class SafeNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final List<String>? galleryUrls;
  final int? galleryIndex;
  final List<String>? galleryTitles;
  final bool enableGallery;
  final VoidCallback? onTap;

  const SafeNetworkImage({
    Key? key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.galleryUrls,
    this.galleryIndex,
    this.galleryTitles,
    this.enableGallery = true,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (enableGallery) {
      return ClickableImage(
        imageUrl: imageUrl,
        galleryUrls: galleryUrls,
        galleryIndex: galleryIndex,
        galleryTitles: galleryTitles,
        fit: fit,
        width: width,
        height: height,
        onTap: onTap,
      );
    }
    
    return Image.network(
      imageUrl,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          child: Icon(
            Icons.image_not_supported,
            color: Colors.grey[600],
            size: 40,
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
    );
  }
}