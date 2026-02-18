import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class SubContractImageUpload extends StatefulWidget {
  final String title;
  final List<File> localFiles;
  final List<Map<String, dynamic>> serverFiles;
  final Function(List<File>) onLocalFilesChanged;
  final String? subContractId; // null during creation, set during editing
  final bool isBeforeWork;
  final bool isEditing;

  bool get _canUpload => isEditing || subContractId != null;

  const SubContractImageUpload({
    Key? key,
    required this.title,
    required this.localFiles,
    required this.serverFiles,
    required this.onLocalFilesChanged,
    this.subContractId,
    required this.isBeforeWork,
    this.isEditing = false,
  }) : super(key: key);

  @override
  State<SubContractImageUpload> createState() => _SubContractImageUploadState();
}

class _SubContractImageUploadState extends State<SubContractImageUpload> {
  bool _uploading = false;

  Future<void> _pickImages() async {
    try {
      final picker = ImagePicker();
      final pickedFiles = await picker.pickMultiImage(imageQuality: 70);
      
      if (pickedFiles.isNotEmpty) {
        final newFiles = pickedFiles.map((file) => File(file.path)).toList();
        
        if (widget.subContractId != null) {
          // If editing, upload immediately
          await _uploadToServer(newFiles);
        } else {
          // If creating, just add to local files
          final updatedFiles = [...widget.localFiles, ...newFiles];
          widget.onLocalFilesChanged(updatedFiles);
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick images: $e')),
      );
    }
  }

  Future<void> _uploadToServer(List<File> files) async {
    if (widget.subContractId == null) return;
    
    setState(() => _uploading = true);
    
    try {
      List<MultipartFile> multipartFiles = [];
      for (var file in files) {
        multipartFiles.add(await MultipartFile.fromFile(
          file.path, 
          filename: file.path.split('/').last
        ));
      }

      final result = widget.isBeforeWork
          ? await SubContractService.uploadBeforeWork(widget.subContractId!, multipartFiles)
          : await SubContractService.uploadAfterWork(widget.subContractId!, multipartFiles);

      if (result['ok'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Images uploaded successfully')),
        );
        // Notify parent to refresh data
        if (widget.onLocalFilesChanged != null) {
          widget.onLocalFilesChanged([]);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: ${result['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      setState(() => _uploading = false);
    }
  }

  void _removeLocalFile(int index) {
    final updatedFiles = [...widget.localFiles];
    updatedFiles.removeAt(index);
    widget.onLocalFilesChanged(updatedFiles);
  }

  void _showFullImage(String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(title, style: const TextStyle(fontSize: 14)),
              leading: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            Flexible(
              child: InteractiveViewer(
                child: Image.network(imageUrl, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final hasImages = widget.localFiles.isNotEmpty || widget.serverFiles.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.image,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _uploading ? null : _pickImages,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: _uploading
                    ? SizedBox(
                        width: responsive.getIconSize(16),
                        height: responsive.getIconSize(16),
                        child: const CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(Icons.add_photo_alternate, size: responsive.getIconSize(18)),
                label: Text(
                  _uploading ? 'Uploading...' : (widget.subContractId != null ? 'Upload Images' : 'Add Images'),
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          
          if (_uploading)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(24)),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2563EB)),
              ),
              child: Column(
                children: [
                  const CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  Text(
                    'Uploading images...',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            )
          else if (!hasImages)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Center(
                child: Text(
                  'No images uploaded yet',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Local files (during creation)
                if (widget.localFiles.isNotEmpty) ...[
                  Text(
                    'Selected Images (${widget.localFiles.length})',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: responsive.getSpacing(8),
                      mainAxisSpacing: responsive.getSpacing(8),
                      childAspectRatio: 1,
                    ),
                    itemCount: widget.localFiles.length,
                    itemBuilder: (context, index) {
                      final file = widget.localFiles[index];
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                file,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: const Color(0xFFF3F4F6),
                                  child: Icon(
                                    Icons.error,
                                    color: Colors.red,
                                    size: responsive.getIconSize(32),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => _removeLocalFile(index),
                              child: Container(
                                padding: EdgeInsets.all(responsive.getSpacing(4)),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: responsive.getIconSize(16),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
                
                // Server files (during editing)
                if (widget.serverFiles.isNotEmpty) ...[
                  if (widget.localFiles.isNotEmpty) SizedBox(height: responsive.getSpacing(16)),
                  Text(
                    'Uploaded Images (${widget.serverFiles.length})',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: responsive.getSpacing(8),
                      mainAxisSpacing: responsive.getSpacing(8),
                      childAspectRatio: 1,
                    ),
                    itemCount: widget.serverFiles.length,
                    itemBuilder: (context, index) {
                      final file = widget.serverFiles[index];
                      final imageUrl = file['url'] ?? '';
                      final fileName = file['filename'] ?? 'Image ${index + 1}';
                      
                      return GestureDetector(
                        onTap: () => _showFullImage(imageUrl, fileName),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              loadingBuilder: (context, child, progress) {
                                return progress == null
                                    ? child
                                    : const Center(child: CircularProgressIndicator());
                              },
                              errorBuilder: (context, error, stackTrace) => Container(
                                color: const Color(0xFFF3F4F6),
                                child: Icon(
                                  Icons.error,
                                  color: Colors.red,
                                  size: responsive.getIconSize(32),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}