import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/video_viewer_page.dart';

class FileUploadWidget extends StatefulWidget {
  final String projectId;
  final String? formId;           // for common uploads
  final String? sectionName;      // for section-specific uploads
  final List<UploadedFile> initialFiles;
  final Function(List<UploadedFile>) onFilesUpdated;
  final String title;
  final List<String> allowedExtensions;
  final Function(String, String)? onPdfTap;

  const FileUploadWidget({
    Key? key,
    required this.projectId,
    this.formId,
    this.sectionName,
    required this.initialFiles,
    required this.onFilesUpdated,
    required this.title,
    this.allowedExtensions = const ['jpg', 'jpeg', 'png', 'pdf', 'mp4', 'mov'],
    this.onPdfTap,
  }) : super(key: key);

  @override
  State<FileUploadWidget> createState() => _FileUploadWidgetState();
}

class _FileUploadWidgetState extends State<FileUploadWidget> {
  List<UploadedFile> _files = [];
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _files = List<UploadedFile>.from(widget.initialFiles);
    // Auto-refresh files on initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshFileList();
    });
  }

  Future<void> _pickAndUploadFiles() async {
    try {
      final choice = await _showFileTypeDialog();
      if (choice == null) return;

      List<File> selectedFiles = [];

      if (choice == 'images') {
        final picker = ImagePicker();
        final images = await picker.pickMultiImage(imageQuality: 70); // Reduced quality to 70%
        selectedFiles = images.map((x) => File(x.path)).toList();
      } else if (choice == 'video') {
        final picker = ImagePicker();
        final XFile? video = await picker.pickVideo(
          source: ImageSource.gallery,
          maxDuration: const Duration(minutes: 10),
        );
        if (video != null) selectedFiles = [File(video.path)];
      } else if (choice == 'documents') {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: widget.allowedExtensions,
          allowMultiple: true,
        );
        if (result != null) {
          selectedFiles = result.paths.whereType<String>().map((p) => File(p)).toList();
        }
      }

      if (selectedFiles.isNotEmpty) {
        await _uploadFiles(selectedFiles);
      }
    } catch (e) {
      if (!mounted) return;
      final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
    }
  }

  Future<void> _uploadFiles(List<File> files) async {
    if (!mounted) return;
    setState(() => _uploading = true);

    bool hasUploadErrors = false;

    try {
      for (final file in files) {
        if (!mounted) return;

        ApiResponse<Map<String, dynamic>> response;

        if (widget.sectionName == 'site_measurement') {
          if (widget.formId == null) {
            if (!mounted) return;
            ToastHelper.showError('Site measurement form not found. Please refresh the page and try again.');
            return;
          }

          // Get site measurement ID
          final checkResponse = await ApiService.getSiteMeasurement(projectId: widget.projectId);
          String siteMeasurementId;

          if (!checkResponse.success || checkResponse.data == null || checkResponse.data!.isEmpty) {
            final createResponse = await ApiService.createSiteMeasurement(
              projectId: widget.projectId,
              siteDetails: {},
            );
            siteMeasurementId = createResponse.data?['_id'] ?? widget.formId!;
          } else {
            siteMeasurementId = checkResponse.data!['_id'];
          }

          response = await SiteMeasurementService.uploadFiles(
            projectId: widget.projectId,
            formId: siteMeasurementId,
            files: [file],
          );
        } else if (widget.sectionName != null) {
          response = await RequirementFormService.uploadFilesToSection(
            projectId: widget.projectId,
            sectionName: widget.sectionName!,
            files: [file],
          );
        } else if (widget.formId != null) {
          response = await RequirementFormService.uploadMultipleFiles(
            projectId: widget.projectId,
            formId: widget.formId!,
            files: [file],
          );
        } else {
          if (!mounted) return;
          ToastHelper.showError('Upload configuration error. Please contact support.');
          return;
        }

        if (!response.success) {
          if (!mounted) return;
          final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, response.statusCode);
          ToastHelper.showError(userFriendlyError);
          hasUploadErrors = true;
          break;
        }
      }

      // Only show success if no upload errors occurred
      if (!mounted) return;
      if (!hasUploadErrors) {
        ToastHelper.showSuccess('Files uploaded successfully');
        await _refreshFileList();
      }
    } catch (e, stackTrace) {

      if (!mounted) return;
      final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
    } finally {
      if (!mounted) return;
      setState(() => _uploading = false);
    }
  }

  Future<void> _refreshFileList() async {
    try {
      if (widget.sectionName == 'site_measurement') {
        final response = await ApiService.getSiteMeasurement(projectId: widget.projectId);
        if (!mounted) return;
        
        if (response.success && response.data != null) {
          final data = response.data!;
          List<UploadedFile> uploads = [];
          
          if (data['uploads'] != null && data['uploads'] is List) {
            uploads = (data['uploads'] as List)
                .where((item) => item != null && item is Map)
                .map((f) {
                  try {
                    return UploadedFile.fromMap(Map<String, dynamic>.from(f as Map));
                  } catch (e) {
                    
                    return null;
                  }
                })
                .whereType<UploadedFile>()
                .toList();
          }
          
          if (!mounted) return;
          setState(() => _files = uploads);
          widget.onFilesUpdated(uploads);
        }
      } else {
        final response = await RequirementFormService.getRequirementForm(
          projectId: widget.projectId,
        );
        if (!mounted) return;

        if (response.success && response.data != null) {
          final formData = response.data!;
          if (widget.sectionName != null) {
            final rooms = (formData['rooms'] as List?) ?? [];
            Map<String, dynamic>? room;
            for (final r in rooms) {
              final m = r is Map ? Map<String, dynamic>.from(r as Map) : null;
              if (m != null && m['roomName'] == widget.sectionName) {
                room = m;
                break;
              }
            }
            if (room != null) {
              final roomFiles = ((room['uploads'] as List?) ?? [])
                  .whereType<Map>()
                  .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
                  .toList();
              if (!mounted) return;
              setState(() => _files = roomFiles);
              widget.onFilesUpdated(roomFiles);
            } else {
              if (!mounted) return;
              setState(() => _files = []);
              widget.onFilesUpdated([]);
            }
          } else {
            final commonFiles = ((formData['uploads'] as List?) ?? [])
                .whereType<Map>()
                .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
                .toList();
            if (!mounted) return;
            setState(() => _files = commonFiles);
            widget.onFilesUpdated(commonFiles);
          }
        }
      }
    } catch (e) {
      
      if (!mounted) return;
      widget.onFilesUpdated(_files);
    }
  }

  // Public method to refresh files from parent
  void refreshFiles() {
    _refreshFileList();
  }

  Future<void> _deleteFile(UploadedFile file) async {
    try {
      ApiResponse<Map<String, dynamic>> response;
      if (widget.sectionName == 'site_measurement') {
        // Use direct API call for site measurement files
        response = await ApiService.deleteSiteMeasurementFile(
          projectId: widget.projectId,
          uploadId: file.id,
        );
      } else if (widget.sectionName != null) {
        response = await RequirementFormService.deleteFileFromSection(
          projectId: widget.projectId,
          sectionName: widget.sectionName!,
          fileId: file.id,
        );
      } else {
        response = await RequirementFormService.deleteUploadedFile(
          projectId: widget.projectId,
          fileId: file.id,
        );
      }

      if (!mounted) return;
      if (response.success) {
        await _refreshFileList();
        ToastHelper.showSuccess('File deleted successfully');
      } else {
        final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, response.statusCode);
        ToastHelper.showError(userFriendlyError);
      }
    } catch (e) {
      if (!mounted) return;
      final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_getIconForTitle(widget.title), color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _uploading ? null : _pickAndUploadFiles,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                icon: _uploading
                    ? SizedBox(width: responsive.getIconSize(16), height: responsive.getIconSize(16), child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Icon(Icons.upload, size: responsive.getIconSize(18)),
                label: Text(_uploading ? 'Uploading...' : 'Upload', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          
          // Show prominent loading indicator while uploading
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
                  CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor: AlwaysStoppedAnimation<Color>(const Color(0xFF2563EB)),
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
                  SizedBox(height: responsive.getSpacing(4)),
                  Text(
                    'Please wait while your files are being uploaded',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(12),
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            )
          else if (_files.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(32)),
              decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
              child: Center(child: Text('No files uploaded yet', style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF)))),
            )
          else
            _buildFilesByType(responsive),
        ],
      ),
    );
  }

  Widget _buildFilesByType(ResponsiveHelper responsive) {
    final images = _files.where((f) => _isImageFile(f.fileType)).toList();
    final videos = _files.where((f) => _isVideoFile(f.fileType)).toList();
    final pdfs   = _files.where((f) => _isPdfFile(f.fileType)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (images.isNotEmpty) ...[
          _buildFileTypeSection(responsive, 'Images', images, Icons.image, const Color(0xFF10B981)),
          SizedBox(height: responsive.getSpacing(16)),
        ],
        if (videos.isNotEmpty) ...[
          _buildFileTypeSection(responsive, 'Videos', videos, Icons.videocam, const Color(0xFF8B5CF6)),
          SizedBox(height: responsive.getSpacing(16)),
        ],
        if (pdfs.isNotEmpty) ...[
          _buildFileTypeSection(responsive, 'PDFs', pdfs, Icons.picture_as_pdf, const Color(0xFFEF4444)),
        ],
      ],
    );
  }

  Widget _buildFileTypeSection(ResponsiveHelper responsive, String title, List<UploadedFile> files, IconData icon, Color color) {
    final isImage = title == 'Images';
    final isVideo = title == 'Videos';
    
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFE5E7EB))),
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: responsive.getIconSize(20)),
            SizedBox(width: responsive.getSpacing(8)),
            Text('$title (${files.length})', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
          ]),
          SizedBox(height: responsive.getSpacing(8)),
          if (isImage || isVideo)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: responsive.getSpacing(8),
                mainAxisSpacing: responsive.getSpacing(8),
                childAspectRatio: 1,
              ),
              itemCount: files.length,
              itemBuilder: (context, index) => _buildGalleryItem(files[index], responsive, isVideo),
            )
          else
            ...files.map((file) => _buildFileItem(file, responsive)),
        ],
      ),
    );
  }

  bool _isImageFile(String fileType) {
    final type = fileType.toLowerCase();
    return type.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(type);
  }

  bool _isVideoFile(String fileType) {
    final type = fileType.toLowerCase();
    return type.contains('video') || ['mp4', 'mov', 'avi'].contains(type);
  }

  bool _isPdfFile(String fileType) {
    final type = fileType.toLowerCase();
    return type.contains('pdf') || type == 'pdf';
  }

  Widget _buildGalleryItem(UploadedFile file, ResponsiveHelper responsive, bool isVideo) {
    return GestureDetector(
      onTap: () => _showFullImage(file),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: isVideo
                  ? Container(
                      color: const Color(0xFFF3F4F6),
                      child: Icon(Icons.videocam, color: const Color(0xFF8B5CF6), size: responsive.getIconSize(32)),
                    )
                  : Image.network(
                      file.fileUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFF3F4F6),
                        child: Icon(_getFileIcon(file.fileType), color: _getFileColor(file.fileType), size: responsive.getIconSize(32)),
                      ),
                    ),
            ),
          ),
          if (isVideo)
            Center(
              child: Container(
                padding: EdgeInsets.all(responsive.getSpacing(8)),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.play_arrow, color: Colors.white, size: responsive.getIconSize(24)),
              ),
            ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _confirmDeleteFile(file),
              child: Container(
                padding: EdgeInsets.all(responsive.getSpacing(4)),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, color: Colors.white, size: responsive.getIconSize(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFullImage(UploadedFile file) {
    final isVideo = _isVideoFile(file.fileType);
    
    if (isVideo) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoViewerPage(videoUrl: file.fileUrl, title: file.fileName),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (context) => Dialog(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(file.fileName, style: const TextStyle(fontSize: 14)),
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Flexible(
                child: InteractiveViewer(
                  child: Image.network(file.fileUrl, fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildFileItem(UploadedFile file, ResponsiveHelper responsive) {
    final size = file.fileSize is int ? file.fileSize as int : (file.fileSize is num ? (file.fileSize as num).toInt() : 0);
    final isPdf = _isPdfFile(file.fileType);
    
    return GestureDetector(
      onTap: isPdf && widget.onPdfTap != null ? () => widget.onPdfTap!(file.fileUrl, file.fileName) : null,
      child: Container(
        margin: EdgeInsets.only(bottom: responsive.getSpacing(8)),
        padding: EdgeInsets.all(responsive.getSpacing(8)),
        decoration: BoxDecoration(
          color: Colors.white, 
          borderRadius: BorderRadius.circular(6), 
          border: Border.all(color: const Color(0xFFE5E7EB)),
          // Add visual feedback for clickable PDFs
          boxShadow: isPdf && widget.onPdfTap != null ? [
            BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 2, offset: const Offset(0, 1))
          ] : null,
        ),
        child: Row(
          children: [
            Icon(_getFileIcon(file.fileType), color: _getFileColor(file.fileType), size: responsive.getIconSize(24)),
            SizedBox(width: responsive.getSpacing(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    file.fileName, 
                    overflow: TextOverflow.ellipsis, 
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14), 
                      fontWeight: FontWeight.w500, 
                      color: isPdf && widget.onPdfTap != null ? const Color(0xFF2563EB) : const Color(0xFF1F2937),
                      decoration: isPdf && widget.onPdfTap != null ? TextDecoration.underline : null,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(2)),
                  Text(_formatFileSize(size), style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFF6B7280))),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _confirmDeleteFile(file),
              icon: Icon(Icons.delete_outline, color: Colors.red, size: responsive.getIconSize(20)),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showFileTypeDialog() async {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select File Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.image, color: Color(0xFF10B981)), title: const Text('Images'),  subtitle: const Text('JPG, PNG files'), onTap: () => Navigator.pop(context, 'images')),
            ListTile(leading: const Icon(Icons.videocam, color: Color(0xFF8B5CF6)), title: const Text('Videos'),  subtitle: const Text('MP4, MOV files'), onTap: () => Navigator.pop(context, 'video')),
            ListTile(leading: const Icon(Icons.description, color: Color(0xFFEF4444)), title: const Text('Documents'), subtitle: const Text('PDF, DOC files'), onTap: () => Navigator.pop(context, 'documents')),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
      ),
    );
  }

  void _confirmDeleteFile(UploadedFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to delete "${file.fileName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteFile(file);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  IconData _getIconForTitle(String title) {
    final t = title.toLowerCase();
    if (t.contains('image')) return Icons.image;
    if (t.contains('video')) return Icons.videocam;
    if (t.contains('document') || t.contains('pdf')) return Icons.description;
    return Icons.attach_file;
  }

  IconData _getFileIcon(String fileType) {
    final type = fileType.toLowerCase();
    if (type.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(type)) return Icons.image;
    if (type.contains('video') || ['mp4', 'mov', 'avi'].contains(type)) return Icons.videocam;
    if (type.contains('pdf') || type == 'pdf') return Icons.picture_as_pdf;
    return Icons.description;
  }

  Color _getFileColor(String fileType) {
    final type = fileType.toLowerCase();
    if (type.contains('image') || ['jpg', 'jpeg', 'png', 'gif'].contains(type)) return const Color(0xFF10B981);
    if (type.contains('video') || ['mp4', 'mov', 'avi'].contains(type)) return const Color(0xFF8B5CF6);
    if (type.contains('pdf') || type == 'pdf') return const Color(0xFFEF4444);
    return const Color(0xFF6B7280);
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
