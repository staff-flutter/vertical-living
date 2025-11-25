import 'package:flutter/material.dart';
import 'network_helper.dart';

class ImageHelper {
  static const String baseImageUrl = 'https://verticalliving-files.s3.ap-south-1.amazonaws.com/images/uploads/';
  
  /// Constructs full image URL from filename
  static String getFullImageUrl(String filename) {
    if (filename.startsWith('http')) {
      return filename; // Already a full URL
    }
    return '$baseImageUrl$filename';
  }
  
  /// Widget to display network image with error handling
  static Widget buildNetworkImage({
    required String imageUrl,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    final fullUrl = getFullImageUrl(imageUrl);
    
    return Container(
      width: width,
      height: height,
      child: Image.network(
        fullUrl,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return placeholder ?? Container(
            color: Colors.grey[200],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return errorWidget ?? Container(
            color: Colors.grey[200],
            child: const Center(
              child: Icon(Icons.error, color: Colors.red),
            ),
          );
        },
      ),
    );
  }
  
  /// Widget for image gallery display
  static Widget buildImageGallery({
    required List<String> imageUrls,
    double itemWidth = 80,
    double itemHeight = 80,
    int maxImages = 5,
  }) {
    if (imageUrls.isEmpty) {
      return Container(
        width: itemWidth,
        height: itemHeight,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Icon(Icons.image_not_supported, color: Colors.grey),
        ),
      );
    }
    
    final displayImages = imageUrls.take(maxImages).toList();
    final remainingCount = imageUrls.length - maxImages;
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...displayImages.asMap().entries.map((entry) {
          final index = entry.key;
          final imageUrl = entry.value;
          
          return Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: buildNetworkImage(
                  imageUrl: imageUrl,
                  width: itemWidth,
                  height: itemHeight,
                  fit: BoxFit.cover,
                ),
              ),
              if (index == maxImages - 1 && remainingCount > 0)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '+$remainingCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        }).toList(),
      ],
    );
  }
}