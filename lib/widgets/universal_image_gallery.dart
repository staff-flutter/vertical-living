import 'package:flutter/material.dart';
import 'dart:io';

class UniversalImageGallery extends StatefulWidget {
  final List<dynamic> images; // Can be List<File> or List<String> (URLs)
  final int initialIndex;
  final List<String>? titles;

  const UniversalImageGallery({
    Key? key,
    required this.images,
    required this.initialIndex,
    this.titles,
  }) : super(key: key);

  @override
  State<UniversalImageGallery> createState() => _UniversalImageGalleryState();
}

class _UniversalImageGalleryState extends State<UniversalImageGallery> {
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

  Widget _buildImage(dynamic image) {
    if (image is File) {
      return Image.file(image, fit: BoxFit.contain);
    } else if (image is String) {
      return Image.network(image, fit: BoxFit.contain);
    } else {
      return Container(
        color: Colors.grey[300],
        child: Icon(Icons.error, size: 50, color: Colors.grey[600]),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} of ${widget.images.length}'),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: _buildImage(widget.images[index]),
            ),
          );
        },
      ),
    );
  }
}

// Helper function to show gallery
void showImageGallery(
  BuildContext context,
  List<dynamic> images,
  int initialIndex, {
  List<String>? titles,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => UniversalImageGallery(
        images: images,
        initialIndex: initialIndex,
        titles: titles,
      ),
    ),
  );
}