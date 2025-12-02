import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:vertical_living/models/task.dart';
import 'package:vertical_living/services/work/work_report_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/image_helper.dart';
import 'package:vertical_living/views/reports/createReport.dart';

class TaskDetailsDialog extends StatefulWidget {
  final Task task;
  final String? projectId;
  final String? organizationId;

  const TaskDetailsDialog({
    Key? key,
    required this.task,
    this.projectId,
    this.organizationId,
  }) : super(key: key);

  @override
  State<TaskDetailsDialog> createState() => _TaskDetailsDialogState();
}

class _TaskDetailsDialogState extends State<TaskDetailsDialog> {
  List<Map<String, dynamic>> _uploadedImages = [];
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImages() async {
    print('📸 TaskDetailsDialog _pickImages() called');
    print('📸 Starting image picker...');
    final List<XFile> images = await _picker.pickMultiImage();
    print('📸 Selected ${images.length} images');
    
    if (images.isNotEmpty) {
      setState(() => _isUploading = true);
      print('📤 Starting upload process...');
      
      for (XFile xfile in images) {
        print('📤 Uploading: ${xfile.name} (${xfile.path})');
        final response = await WorkReportService.uploadImage(imageFile: File(xfile.path));
        print('📤 Upload response: success=${response.success}, message=${response.message}');
        
        if (response.success && response.data != null) {
          print('✅ Upload successful: ${response.data!['url']}');
          setState(() {
            _uploadedImages.add({
              'url': response.data!['url'],
              'originalName': xfile.name,
            });
          });
          print('📸 Total uploaded images: ${_uploadedImages.length}');
        } else {
          print('❌ Upload failed: ${response.message}');
          ToastHelper.showError('Failed to upload ${xfile.name}');
        }
      }
      
      setState(() => _isUploading = false);
      print('📤 Upload process completed. Total images: ${_uploadedImages.length}');
    } else {
      print('📸 No images selected');
    }
  }

  void _removeImage(int index) {
    print('🗑️ Removing image at index $index');
    print('🗑️ Image being removed: ${_uploadedImages[index]}');
    setState(() {
      _uploadedImages.removeAt(index);
    });
    print('🗑️ Remaining images: ${_uploadedImages.length}');
  }

  @override
  Widget build(BuildContext context) {
    print('🔥 UPDATED TaskDetailsDialog build method called');
    print('=== TaskDetailsDialog Debug ===');
    print('Task ID: ${widget.task.id}');
    print('Task Title: ${widget.task.title}');
    print('Task Description: ${widget.task.description}');
    print('Task Status: ${widget.task.status}');
    print('Task Priority: ${widget.task.priority}');
    print('Task Due Date: ${widget.task.dueDate}');
    print('Task Department: ${widget.task.department}');
    print('Task Project: ${widget.task.project}');
    print('Task Assigned To: ${widget.task.assignedTo}');
    print('Project ID: ${widget.projectId}');
    print('Organization ID: ${widget.organizationId}');
    print('Uploaded Images Count: ${_uploadedImages.length}');
    for (int i = 0; i < _uploadedImages.length; i++) {
      print('Image $i: ${_uploadedImages[i]}');
    }
    print('===============================');
    
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Task Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Task Name', widget.task.title),
              _buildDetailRow('Description', widget.task.description),
              _buildDetailRow('Status', widget.task.status),
              _buildDetailRow('Priority', widget.task.priority),
              _buildDetailRow('Due Date', widget.task.dueDate),
              _buildDetailRow('Department', widget.task.department),
              _buildDetailRow('Project', widget.task.project),
              _buildDetailRow('Assigned To', widget.task.assignedTo),
              const SizedBox(height: 16),
              const Text(
                'Task Images',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _uploadedImages.isEmpty && !_isUploading
                    ? InkWell(
                        onTap: _pickImages,
                        child: Container(
                          height: 60,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate, color: Colors.grey[600]),
                                const SizedBox(height: 4),
                                Text('Add Images', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              ],
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          if (_isUploading)
                            const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _uploadedImages.asMap().entries.map((entry) {
                              int index = entry.key;
                              Map<String, dynamic> imageData = entry.value;
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: ImageHelper.buildNetworkImage(
                                      imageUrl: imageData['url'],
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: InkWell(
                                      onTap: () => _removeImage(index),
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
                          TextButton.icon(
                            onPressed: _isUploading ? null : _pickImages,
                            icon: const Icon(Icons.add, size: 16),
                            label: Text(_uploadedImages.isEmpty ? 'Add Images' : 'Add More', style: const TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      final imageUrls = _uploadedImages.map((img) => img['url'] as String).toList();
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => CreateWorkReportPage(
                            projectId: widget.projectId,
                            organizationId: widget.organizationId,
                            taskImages: imageUrls,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.assignment),
                    label: const Text('Create Report'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF374151),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'Not specified',
              style: TextStyle(
                color: value.isNotEmpty ? const Color(0xFF1F2937) : const Color(0xFF9CA3AF),
              ),
            ),
          ),
        ],
      ),
    );
  }
}