import 'package:flutter/material.dart';
import 'dart:io';
import 'package:vertical_living/services/work/daily_task_image_service.dart';
import 'package:vertical_living/utils/image_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class DailyTaskImageWidget extends StatefulWidget {
  final String scheduleId;
  final String taskId;
  final String projectId;
  final String date;
  final List<String> initialImages;
  final Function(List<String>)? onImagesUpdated;

  const DailyTaskImageWidget({
    Key? key,
    required this.scheduleId,
    required this.taskId,
    required this.projectId,
    required this.date,
    this.initialImages = const [],
    this.onImagesUpdated,
  }) : super(key: key);

  @override
  State<DailyTaskImageWidget> createState() => _DailyTaskImageWidgetState();
}

class _DailyTaskImageWidgetState extends State<DailyTaskImageWidget> {
  List<String> _taskImages = [];
  List<File> _selectedFiles = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _taskImages = List.from(widget.initialImages);
  }

  Future<void> _addImages() async {
    final imageFiles = await DailyTaskImageService.pickImages();
    if (imageFiles.isNotEmpty) {
      setState(() {
        _selectedFiles.addAll(imageFiles);
      });
    }
  }

  Future<void> _uploadImages() async {
    if (_isUploading || _selectedFiles.isEmpty) return;

    try {
      setState(() => _isUploading = true);

      final response = await DailyTaskImageService.uploadTaskImages(
        scheduleId: widget.scheduleId,
        taskId: widget.taskId,
        date: widget.date,
        imageFiles: _selectedFiles,
      );

      if (response.success) {
        ToastHelper.showSuccess('Images uploaded successfully');
        
        if (response.data != null && response.data!['data'] != null) {
          final uploadData = response.data!['data'];
          if (uploadData['uploads'] != null) {
            final uploads = uploadData['uploads'] as List;
            final newImageUrls = uploads.map((upload) => upload['url'].toString()).toList();
            setState(() {
              _taskImages.addAll(newImageUrls);
              _selectedFiles.clear();
            });
            widget.onImagesUpdated?.call(_taskImages);
          }
        }
      } else {
        ToastHelper.showError(response.message ?? 'Failed to upload images');
      }
    } catch (e) {
      ToastHelper.showError('Error uploading images: $e');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _removeSelectedFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _refreshTaskImages() async {
    try {
      final updatedTaskData = await DailyTaskImageService.refreshTaskData(
        projectId: widget.projectId,
        taskId: widget.taskId,
      );

      if (updatedTaskData != null) {
        final updatedImages = DailyTaskImageService.extractTaskImages(updatedTaskData);
        setState(() {
          _taskImages = updatedImages;
        });
        widget.onImagesUpdated?.call(_taskImages);
        print('📷 Updated images for task: $_taskImages');
      }
    } catch (e) {
      print('❌ Error refreshing task images: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Task Images',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          
          // Selected files preview
          if (_selectedFiles.isNotEmpty) ...[
            Text('Selected Images (${_selectedFiles.length})', 
                 style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: _selectedFiles.asMap().entries.map((entry) {
                final index = entry.key;
                final file = entry.value;
                return Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        image: DecorationImage(
                          image: FileImage(file),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () => _removeSelectedFile(index),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white, size: 12),
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
          
          // Uploaded images
          if (_taskImages.isNotEmpty) ...[
            Text('Uploaded Images (${_taskImages.length})', 
                 style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            ImageHelper.buildImageGallery(
              imageUrls: _taskImages,
              itemWidth: 50,
              itemHeight: 50,
              maxImages: 5,
            ),
            const SizedBox(height: 8),
          ],
          
          // Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _addImages,
                  icon: const Icon(Icons.add_photo_alternate, size: 16),
                  label: const Text('Add Images', style: TextStyle(fontSize: 12)),
                ),
              ),
              if (_selectedFiles.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isUploading ? null : _uploadImages,
                    icon: _isUploading 
                        ? const SizedBox(width: 16, height: 16, 
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.cloud_upload, size: 16),
                    label: Text(_isUploading ? 'Uploading...' : 'Upload', 
                               style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}