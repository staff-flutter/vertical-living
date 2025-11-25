import 'package:flutter/material.dart';
import 'image_gallery_viewer.dart';

class ClickableImage extends StatelessWidget {
  final String imageUrl;
  final List<String>? galleryUrls;
  final int? galleryIndex;
  final List<String>? galleryTitles;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ClickableImage({
    Key? key,
    required this.imageUrl,
    this.galleryUrls,
    this.galleryIndex,
    this.galleryTitles,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.onTap,
    this.onLongPress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => _openGallery(context),
      onLongPress: onLongPress ?? () => _openGallery(context),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.zero,
        child: Image.network(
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
        ),
      ),
    );
  }

  void _openGallery(BuildContext context) {
    final urls = galleryUrls ?? [imageUrl];
    final index = galleryIndex ?? 0;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageGalleryViewer(
          imageUrls: urls,
          initialIndex: index,
          imageTitles: galleryTitles,
        ),
      ),
    );
  }
}