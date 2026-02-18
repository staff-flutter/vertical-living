import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:vertical_living/services/work/work_report_service.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';

class CreateWorkReportPage extends StatefulWidget {
  final String? projectId;
  final String? organizationId;
  final List<String>? taskImages;
  
  const CreateWorkReportPage({super.key, this.projectId, this.organizationId, this.taskImages});

  @override
  State<CreateWorkReportPage> createState() => _CreateWorkReportPageState();
}

class _CreateWorkReportPageState extends State<CreateWorkReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _workerNameCtrl = TextEditingController();
  final _placeOfWorkCtrl = TextEditingController();
  final _placeOfStayCtrl = TextEditingController();
  final _shiftDoneCtrl = TextEditingController();
  final _workDoneCtrl = TextEditingController();

  DateTime _date = DateTime.now();
  TimeOfDay _reportingTime = TimeOfDay.now();
  TimeOfDay _workStartTime = TimeOfDay.now();
  TimeOfDay _travelingTime = TimeOfDay.now();
  TimeOfDay _finishingTime = TimeOfDay.now();
  
  List<File> _selectedImages = [];
  List<Map<String, dynamic>> _uploadedImages = [];
  List<String> _taskImageUrls = [];
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();

    if (widget.taskImages != null) {
      _taskImageUrls = List.from(widget.taskImages!);

    } else {
      _taskImageUrls=[];
    }
  }

  @override
  void dispose() {
    _workerNameCtrl.dispose();
    _placeOfWorkCtrl.dispose();
    _placeOfStayCtrl.dispose();
    _shiftDoneCtrl.dispose();
    _workDoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime(bool isReporting, bool isWorkStart, bool isTraveling, bool isFinishing) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (t != null) {
      setState(() {
        if (isReporting) _reportingTime = t;
        if (isWorkStart) _workStartTime = t;
        if (isTraveling) _travelingTime = t;
        if (isFinishing) _finishingTime = t;
      });
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((xfile) => File(xfile.path)));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeTaskImage(int index) {
    setState(() {
      _taskImageUrls.removeAt(index);
    });
  }

  // void _openImageGallery(int initialIndex) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => ImageViewDialog(
  //       imageUrl: _taskImageUrls[initialIndex],
  //       onDownload: () => _downloadImage(_taskImageUrls[initialIndex]),
  //     ),
  //   );
  // }

  Future<void> _downloadImage(String imageUrl) async {
    try {
      // Extract key from S3 URL
      final uri = Uri.parse(imageUrl);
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
        ToastHelper.showError('Failed to get download URL');
      }
    } catch (e) {
      ToastHelper.showError('Download failed: $e');
    }
  }

  Future<void> _uploadImages() async {
    for (File image in _selectedImages) {
      final response = await WorkReportService.uploadImage(imageFile: image);
      
      if (response.success && response.data != null) {
        _uploadedImages.add({
          'fileType': 'image',
          'url': response.data!['url'],
          'originalName': image.path.split('/').last,
          'uploadedAt': DateTime.now().toIso8601String(),
        });
      } else {
        ToastHelper.showError('Failed to upload ${image.path.split('/').last}');
      }
    }
  }

  Future<void> _saveReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.projectId == null || widget.organizationId == null) {
      ToastHelper.showError('Project ID and Organization ID are required');
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Upload images first
      await _uploadImages();

      // Add task images (already uploaded)
      for (String taskImageUrl in _taskImageUrls) {
        _uploadedImages.add({
          'fileType': 'image',
          'url': taskImageUrl,
          'originalName': taskImageUrl.split('/').last,
          'uploadedAt': DateTime.now().toIso8601String(),
        });
      }

      final response = await WorkReportService.createWorkReport(
        projectId: widget.projectId!,
        organizationId: widget.organizationId!,
        workerName: _workerNameCtrl.text,
        date: _date.toIso8601String(),
        placeOfWork: _placeOfWorkCtrl.text,
        reportingTime: _reportingTime.format(context),
        workStartTime: _workStartTime.format(context),
        travelingTime: _travelingTime.format(context),
        workDone: _workDoneCtrl.text,
        finishingTime: _finishingTime.format(context),
        shiftDone: _shiftDoneCtrl.text,
        placeOfStay: _placeOfStayCtrl.text,
        images: _uploadedImages,
      );

      if (response.statusCode==201) {
        ToastHelper.showSuccess('Work report saved successfully');
        // 
        // 
        // 
        // 
        // 
        // 
        // 

        Navigator.of(context).pop();
        return;
      } else {
        ToastHelper.showError('Failed to save report: ${response.message}');
      }
    } catch (e) {
      ToastHelper.showError('Failed to save report: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateLabel = DateFormat('dd-MM-yyyy').format(_date);
    final reportingTimeLabel = _reportingTime.format(context);
    final workStartTimeLabel = _workStartTime.format(context);
    final travelingTimeLabel = _travelingTime.format(context);
    final finishingTimeLabel = _finishingTime.format(context);

    return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text('Create Work Report', style: TextStyle(color: Colors.blue, fontSize: 18, fontWeight: FontWeight.w600)),
          actions: [
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else
              TextButton(
                onPressed: _saveReport,
                child: const Text('Save Report', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
              ),
            IconButton(icon: const Icon(Icons.close, color: Colors.blue), onPressed: () => Navigator.of(context).pop()),
          ],
          automaticallyImplyLeading: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: Worker Name + Date
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Worker Name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _workerNameCtrl,
                            validator: (value) => value?.isEmpty == true ? 'Worker name is required' : null,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _pickDate,
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(dateLabel, style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 2: Place of Work + Reporting Time
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Place of Work', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _placeOfWorkCtrl,
                            validator: (value) => value?.isEmpty == true ? 'Place of work is required' : null,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Reporting Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => _pickTime(true, false, false, false),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(reportingTimeLabel, style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.access_time_outlined, size: 18, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 3: Work Start Time + Travelling Time
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Work Start Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => _pickTime(false, true, false, false),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(workStartTimeLabel, style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.access_time_outlined, size: 18, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Travelling Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => _pickTime(false, false, true, false),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(travelingTimeLabel, style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.access_time_outlined, size: 18, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 4: Finishing Time + Shift Done
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Finishing Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: () => _pickTime(false, false, false, true),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(finishingTimeLabel, style: const TextStyle(fontSize: 13)),
                                  const Icon(Icons.access_time_outlined, size: 18, color: Colors.grey),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Shift Done', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _shiftDoneCtrl,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              hintText: 'e.g., 8 hours',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Place of Stay
                const Text('Place of Stay', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _placeOfStayCtrl,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),

                // Work Done
                const Text('Work Done', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _workDoneCtrl,
                  maxLines: 4,
                  validator: (value) => value?.isEmpty == true ? 'Work done description is required' : null,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    hintText: 'Describe the work completed...',
                  ),
                ),
                const SizedBox(height: 14),

                // Work Images
                const Text('Work Images', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Column(
                    children: [
                      if (_taskImageUrls.isEmpty && _selectedImages.isEmpty)
                        InkWell(
                          onTap: _pickImages,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.grey.shade400),
                                  const SizedBox(height: 8),
                                  Text('Tap to add images', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        Column(
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                // Task images from dialog (uploaded via WorkReportService)
                                ..._taskImageUrls.asMap().entries.map((entry) {
                                  int index = entry.key;
                                  String imageUrl = entry.value;
                                  
                                  return Stack(
                                    children: [
                                      InkWell(
                                        onTap: () => Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => ImageGalleryViewer(
                                              imageUrls: _taskImageUrls,
                                              initialIndex: index,
                                            ),
                                          ),
                                        ),
                                        child: Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(4),
                                            image: DecorationImage(
                                              image: NetworkImage(imageUrl),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: 2,
                                        right: 2,
                                        child: InkWell(
                                          onTap: () => _removeTaskImage(index),
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Colors.red,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(Icons.close, color: Colors.white, size: 16),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                                // Selected local images
                                ..._selectedImages.asMap().entries.map((entry) {
                                  int index = entry.key;
                                  File image = entry.value;
                                  return Stack(
                                    children: [
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(4),
                                          image: DecorationImage(
                                            image: FileImage(image),
                                            fit: BoxFit.cover,
                                          ),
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
                                            child: const Icon(Icons.close, color: Colors.white, size: 16),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextButton.icon(
                              onPressed: _pickImages,
                              icon: const Icon(Icons.add),
                              label: const Text('Add More Images'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }
}
