import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/services/design/sample_design_service.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:dio/dio.dart';

class SampleDesignFileUpload extends StatefulWidget {
  final String projectId;
  final String roomName;
  final List<UploadedFile> initialFiles;
  final Function(List<UploadedFile>) onFilesUpdated;

  const SampleDesignFileUpload({
    Key? key,
    required this.projectId,
    required this.roomName,
    required this.initialFiles,
    required this.onFilesUpdated,
  }) : super(key: key);

  @override
  State<SampleDesignFileUpload> createState() => _SampleDesignFileUploadState();
}

class _SampleDesignFileUploadState extends State<SampleDesignFileUpload> {
  late DateTime _startDate;
  late DateTime _deadline;
  bool _isEditingStartDate = false;
  bool _isEditingDeadline = false;
  List<UploadedFile> _files = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _files = List.from(widget.initialFiles);
  }

  Future<void> _pickAndUploadFiles() async {
    try {
      final choice = await _showFileTypeDialog();
      if (choice == null) return;

      List<File> filesToUpload = [];

      if (choice == 'images') {
        final picker = ImagePicker();
        final images = await picker.pickMultiImage();
        filesToUpload = images.map((xFile) => File(xFile.path)).toList();
      } else if (choice == 'pdfs') {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
          allowMultiple: true,
        );
        if (result != null) {
          filesToUpload = result.paths.where((path) => path != null).map((path) => File(path!)).toList();
        }
      }

      if (filesToUpload.isNotEmpty) {
        setState(() => _isUploading = true);
        
        try {
          // Upload files one by one to avoid timeout
          for (final file in filesToUpload) {
            if (!mounted) return;
            
            final response = await SampleDesignService.uploadFiles(
              projectId: widget.projectId,
              roomName: widget.roomName,
              files: [file], // Upload one file at a time
            );
            
            if (!response.success) {
              if (mounted) ToastHelper.showError('Failed to upload ${file.path.split('/').last}: ${response.message}');
              break;
            }
            
            // Update files after each successful upload
            if (response.data != null && mounted) {
              final roomData = response.data!;
              if (roomData is Map && roomData['files'] != null) {
                final updatedFiles = (roomData['files'] as List<dynamic>)
                    .map((f) => UploadedFile.fromMap(f))
                    .toList();
                setState(() => _files = updatedFiles);
                widget.onFilesUpdated(_files);
              }
            }
          }
          
          if (mounted) ToastHelper.showSuccess('Files uploaded successfully');
        } catch (e) {
          if (mounted) {
            final errorMessage = e is DioException 
                ? ApiService.getDetailedErrorMessage(e)
                : (e.toString().contains('Exception: ') 
                    ? e.toString().replaceFirst('Exception: ', '') 
                    : 'Upload error. Please try again.');
            ToastHelper.showError(errorMessage);
          }
        } finally {
          if (mounted) setState(() => _isUploading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        final errorMessage = e is DioException 
            ? ApiService.getDetailedErrorMessage(e)
            : (e.toString().contains('Exception: ') 
                ? e.toString().replaceFirst('Exception: ', '') 
                : 'Error uploading files. Please try again.');
        ToastHelper.showError(errorMessage);
      }
    }
  }

  Future<String?> _showFileTypeDialog() async {
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select File Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.image, color: Colors.blue),
              title: const Text('Images'),
              onTap: () => Navigator.pop(context, 'images'),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
              title: const Text('PDF Files'),
              onTap: () => Navigator.pop(context, 'pdfs'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showFullImage(UploadedFile file) {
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
                child: file.fileName.toLowerCase().endsWith('.pdf')
                    ? Center(child: Icon(Icons.picture_as_pdf, size: 100, color: Colors.red))
                    : Image.network(file.fileUrl, fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteFile(UploadedFile file) async {
    // Optimistically remove from UI first
    if (mounted) {
      setState(() => _files.removeWhere((f) => f.id == file.id));
      widget.onFilesUpdated(_files);
    }
    
    final response = await SampleDesignService.deleteFile(
      projectId: widget.projectId,
      roomName: widget.roomName,
      fileId: file.id,
    );

    if (response.success) {
      ToastHelper.showSuccess('File deleted');
    } else {
      // Revert on failure
      if (mounted) {
        setState(() => _files.add(file));
        widget.onFilesUpdated(_files);
      }
      ToastHelper.showError(response.message);
    }
  }

  Duration get _remainingTime => _deadline.difference(DateTime.now());

  String get _formattedRemainingTime {
    if (_remainingTime.isNegative) return 'Overdue';
    final days = _remainingTime.inDays;
    final hours = _remainingTime.inHours % 24;
    final minutes = _remainingTime.inMinutes % 60;
    final seconds = _remainingTime.inSeconds % 60;
    return '${days}d ${hours}h ${minutes}m ${seconds}s';
  }
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Upload Button
        SizedBox(
          width: double.infinity,
          height: responsive.getButtonHeight(),
          child: ElevatedButton.icon(
            onPressed: _isUploading ? null : _pickAndUploadFiles,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: _isUploading 
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(Icons.upload_file, size: responsive.getIconSize(18)),
            label: Text(
              _isUploading ? 'Uploading...' : 'Upload Files',
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        
        if (_files.isNotEmpty) ...[
          SizedBox(height: responsive.getSpacing(16)),
          Text(
            'Uploaded Files (${_files.length})',
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: responsive.getSpacing(8)),
          
          // Gallery Grid for Images
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: responsive.getSpacing(8),
              mainAxisSpacing: responsive.getSpacing(8),
              childAspectRatio: 1,
            ),
            itemCount: _files.length,
            itemBuilder: (context, index) {
              final file = _files[index];
              final isPdf = file.fileName.toLowerCase().endsWith('.pdf');
              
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
                        child: isPdf
                            ? Container(
                                color: const Color(0xFFF3F4F6),
                                child: Icon(Icons.picture_as_pdf, color: Colors.red, size: responsive.getIconSize(32)),
                              )
                            : Image.network(
                                file.fileUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  color: const Color(0xFFF3F4F6),
                                  child: Icon(Icons.image, color: Colors.blue, size: responsive.getIconSize(32)),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _deleteFile(file),
                        child: Container(
                          padding: EdgeInsets.all(responsive.getSpacing(4)),
                          decoration: const BoxDecoration(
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
            },
          ),
        ],
        
        if (_files.isEmpty)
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
                'No files uploaded yet',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  color: const Color(0xFF9CA3AF),
                ),
              ),
            ),
          ),
      ],
    );
  }
  Widget _buildStageTimings(ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2563EB), width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
              SizedBox(width: responsive.getSpacing(12)),
              Text('Stage Timings', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),

          // Started On (Editable)
          _buildEditableTimingItem(
            responsive,
            Icons.play_circle,
            'Started On',
            DateFormat('dd MMM yyyy, hh:mm a').format(_startDate),
            0xFF3B82F6,
            _isEditingStartDate,
                () => _showDatePicker(true),
          ),
          SizedBox(height: responsive.getSpacing(10)),

          // Completed On
          BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
            builder: (context, stageState) {
              String completedOnText = 'Not Available';
              if (stageState is ProjectStageLoaded && stageState.stageState.siteMeasurementCompletedDate != null) {
                completedOnText = DateFormat('dd MMM yyyy, hh:mm a').format(stageState.stageState.siteMeasurementCompletedDate!);
              }
              return _buildTimingItem(responsive, Icons.check_circle, 'Completed On', completedOnText, 0xFF10B981, false);
            },
          ),
          SizedBox(height: responsive.getSpacing(10)),

          // Deadline (Editable)
          _buildEditableTimingItem(
            responsive,
            Icons.calendar_today,
            'Deadline',
            DateFormat('dd MMM yyyy, hh:mm a').format(_deadline),
            0xFFA855F7,
            _isEditingDeadline,
                () => _showDatePicker(false),
          ),
          SizedBox(height: responsive.getSpacing(10)),

          // Remaining Time
          _buildTimingItem(responsive, Icons.access_time, 'Remaining', _formattedRemainingTime, 0xFFF59E0B, false),
        ],
      ),
    );
  }
  Widget _buildEditableTimingItem(
      ResponsiveHelper responsive,
      IconData icon,
      String label,
      String value,
      int colorValue,
      bool isEditing,
      VoidCallback onEdit,
      ) {
    Color color = Color(colorValue);
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w500, color: const Color(0xFF6B7280))),
            ],
          ),
        ),
        GestureDetector(
          onTap: onEdit,
          child: Icon(Icons.edit, size: responsive.getIconSize(18), color: const Color(0xFF2563EB)),
        ),
      ],
    );
  }
  Widget _buildTimingItem(ResponsiveHelper responsive, IconData icon, String label, String value, int colorValue, bool hasEdit) {
    Color color = Color(colorValue);
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w500, color: const Color(0xFF6B7280))),
            ],
          ),
        ),
      ],
    );
  }

  // ===================== DATE PICKER =====================
  Future<void> _showDatePicker(bool isStartDate) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(isStartDate ? _startDate : _deadline),
      );

      if (pickedTime != null) {
        final newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        setState(() {
          if (isStartDate) {
            _startDate = newDateTime;
            ToastHelper.showSuccess('Start date updated');
          } else {
            _deadline = newDateTime;
            ToastHelper.showSuccess('Deadline updated');
          }
        });
      }
    }
  }
}
