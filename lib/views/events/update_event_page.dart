import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import 'package:vertical_living/models/work_event.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class UpdateEventPage extends StatefulWidget {
  final WorkEvent event;
  final String? projectId;

  const UpdateEventPage({Key? key, required this.event, this.projectId}) : super(key: key);

  @override
  State<UpdateEventPage> createState() => _UpdateEventPageState();
}

class _UpdateEventPageState extends State<UpdateEventPage> {
  final _reviewDateController = TextEditingController();
  final _reviewerNameController = TextEditingController();
  DateTime _selectedReviewDate = DateTime.now();
  String _selectedCarpenter = 'Assign Worker';
  String _supervisorName = '';
  String _plannedStartDate = '';
  List<File> _designImages = [];
  List<File> _siteImages = [];
  String _approvalStatus = 'Pending';

  @override
  void initState() {
    super.initState();
    print('\n🔍 === UPDATE EVENT PAGE INIT DEBUG ===');
    print('📋 Received Project ID: ${widget.projectId}');
    print('🆔 Event ID: ${widget.event.id}');
    print('📅 Event Date: ${widget.event.date}');
    print('🏠 Event Unit: ${widget.event.unit}');
    print('📝 Event Description: ${widget.event.description}');
    print('=== END INIT DEBUG ===\n');
    _initializeData();
  }

  void _initializeData() {
    _selectedCarpenter = widget.event.unit;
    _supervisorName = 'Supervisor';
    _plannedStartDate = widget.event.date;
    _reviewDateController.text = '${_selectedReviewDate.day}-${_selectedReviewDate.month}-${_selectedReviewDate.year} ${_selectedReviewDate.hour.toString().padLeft(2, '0')}:${_selectedReviewDate.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _reviewDateController.dispose();
    _reviewerNameController.dispose();
    super.dispose();
  }

  Future<void> _updateEvent() async {
    print('\n🔄 === UPDATE EVENT DEBUG START ===');
    print('📋 Widget Project ID: ${widget.projectId}');
    print('🆔 Event ID: ${widget.event.id}');
    print('👤 Selected Carpenter: $_selectedCarpenter');
    print('👨‍💼 Supervisor Name: $_supervisorName');
    print('✅ Approval Status: $_approvalStatus');
    print('🖼️ Design Images Count: ${_designImages.length}');
    print('📸 Site Images Count: ${_siteImages.length}');
    
    if (widget.projectId == null || widget.projectId!.isEmpty) {
      print('❌ ERROR: Project ID is null or empty!');
      ToastHelper.showError('Project ID is missing. Cannot update event.');
      return;
    }
    
    try {
      final projectAssignee = {'carpenter': _selectedCarpenter};
      final supervisorCheck = {'name': _supervisorName, 'status': _approvalStatus};
      final eventJson = widget.event.toJson();
      final dailyTasks = [eventJson];
      
      print('\n📦 Prepared Data:');
      print('   Project Assignee: $projectAssignee');
      print('   Supervisor Check: $supervisorCheck');
      print('   Event JSON: $eventJson');
      print('   Daily Tasks: $dailyTasks');
      
      print('\n🚀 Calling createDailySchedule API (since update failed)...');
      final response = await WorkScheduleService.createDailySchedule(
        projectId: widget.projectId!,
        projectAssignee: projectAssignee,
        supervisorCheck: supervisorCheck,
        dailyTasks: dailyTasks,
        siteImages: _siteImages,
        designPlanImages: _designImages,
      );
      
      print('\n📡 API Response:');
      print('   Success: ${response.success}');
      print('   Status Code: ${response.statusCode}');
      print('   Message: ${response.message}');
      print('   Data: ${response.data}');
      
      if (response.success) {
        ToastHelper.showSuccess('Event updated successfully');
        Navigator.pop(context);
      } else {
        ToastHelper.showError('Failed to update event: ${response.message}');
      }
    } catch (e) {
      print('❌ Exception in _updateEvent: $e');
      ToastHelper.showError('Error updating event: $e');
    }
    print('=== UPDATE EVENT DEBUG END ===\n');
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Event', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.screenWidth < 600 ? 16 : 32,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, 'Event Info'),
            _buildEventInfoFields(context, responsive),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSectionHeader(context, 'Laminate/Design/Plan Images'),
            _buildImageUploadArea(context, responsive, 'Drag & drop images here', true),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSectionHeader(context, 'Site / Actual Images'),
            _buildImageUploadArea(context, responsive, 'Drag & drop images here', false),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSupervisorApprovalSection(responsive),
            SizedBox(height: responsive.getSpacing(32)),
            SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _updateEvent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                      ),
                      child: const Text('Update Event'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final responsive = ResponsiveHelper(context);
    return Padding(
      padding: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      child: Text(
        title,
        style: TextStyle(
          fontSize: responsive.getFontSize(18),
          fontWeight: FontWeight.bold,
          color: const Color(0xFF1F2937),
        ),
      ),
    );
  }

  Widget _buildEventInfoFields(BuildContext context, ResponsiveHelper responsive) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Event Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildInfoRow('Description', widget.event.description, responsive),
            const SizedBox(height: 8),
            _buildInfoRow('Unit/Room', widget.event.unit, responsive),
            const SizedBox(height: 8),
            _buildInfoRow('Time', '${widget.event.startTime} - ${widget.event.endTime}', responsive),
            const SizedBox(height: 8),
            _buildInfoRow('Materials', widget.event.materials, responsive),
            const SizedBox(height: 8),
            _buildInfoRow('Manpower', widget.event.manpower, responsive),
            const SizedBox(height: 8),
            _buildInfoRow('Status', widget.event.status, responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        Text(
          value,
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildImageUploadArea(BuildContext context, ResponsiveHelper responsive, String text, bool isDesign) {
    final List<File> images = isDesign ? _designImages : _siteImages;
    
    return Column(
      children: [
        Container(
          height: 120,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload, size: responsive.getIconSize(32), color: Colors.grey),
                SizedBox(height: responsive.getSpacing(8)),
                Text(text, style: TextStyle(color: Colors.grey, fontSize: responsive.getFontSize(14))),
                SizedBox(height: responsive.getSpacing(8)),
                ElevatedButton.icon(
                  onPressed: () => _pickImages(isDesign),
                  icon: const Icon(Icons.folder_open),
                  label: const Text('Browse Files'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4169E1)),
                ),
              ],
            ),
          ),
        ),
        if (images.isNotEmpty) ...[
          SizedBox(height: responsive.getSpacing(8)),
          Container(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              itemBuilder: (context, index) => Container(
                margin: const EdgeInsets.only(right: 8),
                width: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: FileImage(images[index]),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _removeImage(index, isDesign),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _pickImages(bool isDesign) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    
    if (result != null) {
      setState(() {
        final newImages = result.paths.map((path) => File(path!)).toList();
        if (isDesign) {
          _designImages.addAll(newImages);
        } else {
          _siteImages.addAll(newImages);
        }
      });
    }
  }

  void _removeImage(int index, bool isDesign) {
    setState(() {
      if (isDesign) {
        _designImages.removeAt(index);
      } else {
        _siteImages.removeAt(index);
      }
    });
  }

  Widget _buildSupervisorApprovalSection(ResponsiveHelper responsive) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Approval Actions',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _approvalStatus,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: responsive.getFontSize(12),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Row(
              children: [
                Expanded(child: _approvalButton('Pending', Colors.grey[200]!, Colors.black, 'Pending')),
                SizedBox(width: responsive.getSpacing(8)),
                Expanded(child: _approvalButton('Approve', Colors.green, Colors.white, 'Approved')),
                SizedBox(width: responsive.getSpacing(8)),
                Expanded(child: _outlineButton('Changes Required', Colors.orange, 'Changes Required')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (_approvalStatus) {
      case 'Approved':
        return Colors.green;
      case 'Changes Required':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Widget _approvalButton(String text, Color bgColor, Color textColor, String status) {
    return ElevatedButton(
      onPressed: () => setState(() => _approvalStatus = status),
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Widget _outlineButton(String text, Color color, String status) {
    return OutlinedButton(
      onPressed: () => setState(() => _approvalStatus = status),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }
}