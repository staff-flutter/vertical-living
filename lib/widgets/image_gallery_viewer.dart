import 'dart:io';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class ImageGalleryViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  final List<String>? imageTitles;

  const ImageGalleryViewer({
    Key? key,
    required this.imageUrls,
    this.initialIndex = 0,
    this.imageTitles,
  }) : super(key: key);

  @override
  State<ImageGalleryViewer> createState() => _ImageGalleryViewerState();
}

class _ImageGalleryViewerState extends State<ImageGalleryViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(widget.imageTitles?[_currentIndex] ?? '${_currentIndex + 1} of ${widget.imageUrls.length}'),
        actions: [
          IconButton(
            onPressed: () => _downloadImage(widget.imageUrls[_currentIndex]),
            icon: const Icon(Icons.download, color: Colors.white),
            tooltip: 'Download',
          ),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: Center(
                  child: _buildImage(widget.imageUrls[index]),
                ),
              );
            },
          ),
          if (widget.imageUrls.length > 1) ...[
            Positioned(
              left: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: _currentIndex > 0 ? _previousImage : null,
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 30),
                ),
              ),
            ),
            Positioned(
              right: 16,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: _currentIndex < widget.imageUrls.length - 1 ? _nextImage : null,
                  icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 30),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _previousImage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextImage() {
    if (_currentIndex < widget.imageUrls.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Widget _buildImage(String imagePath) {
    if (imagePath.startsWith('http') || imagePath.startsWith('https')) {
      // Network image
      return Image.network(
        imagePath,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.error, color: Colors.white, size: 50),
          );
        },
      );
    } else {
      // Local file - use FileImage provider
      final cleanPath = imagePath.replaceFirst('file://', '');
      return Image(
        image: FileImage(File(cleanPath)),
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.error, color: Colors.white, size: 50),
          );
        },
      );
    }
  }

  Future<void> _downloadImage(String imageUrl) async {
    try {
      
      final uri = Uri.parse(imageUrl);
      // Extract full path after domain (e.g., "work-reports/delii-1763963997984.png")
      final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;

      final response = await WorkScheduleService.getDownloadUrl(key);

      if (response.success) {
        final downloadUrl = response.data?['url'];
        if (downloadUrl != null) {
          ToastHelper.showSuccess('Download started');
          
        } else {
          ToastHelper.showError('No download URL in response');
        }
      } else {
        ToastHelper.showError('Failed to get download URL: ${response.message}');
      }
    } catch (e) {
      
      ToastHelper.showError('Download failed: $e');
    }
  }
}