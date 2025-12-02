import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/work_event.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/common/image_gallery_page.dart';
import 'package:vertical_living/widgets/universal_image_gallery.dart';
import 'package:vertical_living/services/work/work_report_service.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/core/user_service.dart';
import 'package:dio/dio.dart';


/// --------------------
/// Main AddEventsPage
/// --------------------
class AddEventsPage extends StatefulWidget {
  final DateTime? selectedDate;
  final WorkEvent? editingEvent;
  final Project? project;
  final String? selectedStaff;

  const AddEventsPage({Key? key, this.selectedDate, this.editingEvent, this.project, this.selectedStaff})
      : super(key: key);

  @override
  State<AddEventsPage> createState() => _AddEventsPageState();
}

class _AddEventsPageState extends State<AddEventsPage> {
  final List<WorkEvent> _schedules = [];
  bool _requestSupervisorApproval = false;
  final _reviewDateController = TextEditingController();
  final _reviewerNameController = TextEditingController();
  DateTime _selectedReviewDate = DateTime.now();
  String _selectedCarpenter = 'Assign Worker';
  String _supervisorName = '';
  String _plannedStartDate = 'Loading';
  List<File> _designImages = [];
  List<File> _siteImages = [];
  List<File> _plannedImages = [];
  List<File> _actualImages = [];
  List<String> _existingDesignImageUrls = []; // URLs from API for existing design images
  List<String> _existingSiteImageUrls = []; // URLs from API for existing site images
  
  bool _isLoading = true;
  List<Map<String, dynamic>> _workers = [];
  Map<String, dynamic> _projectWork = {};
  Map<String, dynamic> _projectDetails = {};
  String _approvalStatus = 'Pending';

  @override
  void initState() {
    super.initState();
    print('=== AddEventsPage initState ===');
    print('Editing Event: ${widget.editingEvent}');
    print('Editing Event ID: ${widget.editingEvent?.id}');
    print('Editing Event ScheduleID: ${widget.editingEvent?.scheduleId}');
    print('Project staffList: ${widget.project?.staffList}');
    print('Selected staff: ${widget.selectedStaff}');
    
    _reviewDateController.text = '${_selectedReviewDate.day}-${_selectedReviewDate.month}-${_selectedReviewDate.year} ${_selectedReviewDate.hour.toString().padLeft(2, '0')}:${_selectedReviewDate.minute.toString().padLeft(2, '0')}';
    
    if (widget.editingEvent != null) {
      _loadAllDailyTasksForSchedule();
    }
    
    _loadInitialData();
  }
  
  Future<void> _loadAllDailyTasksForSchedule() async {
    if (widget.editingEvent?.scheduleId == null) {
      _schedules.add(widget.editingEvent!);
      return;
    }
    
    try {
      final response = await WorkScheduleService.getDailySchedule(widget.project!.id);
      if (response.success && response.data != null) {
        final responseData = response.data! as Map<String, dynamic>;
        final scheduleList = responseData['data'] as List? ?? [];
        
        for (var schedule in scheduleList) {
          if (schedule['_id'] == widget.editingEvent!.scheduleId) {
            // Load existing images from schedule
            final designPlanImages = schedule['designPlanImages'] as List? ?? [];
            final siteImages = schedule['siteImages'] as List? ?? [];
            
            setState(() {
              _existingDesignImageUrls = designPlanImages
                  .map((img) => img['url']?.toString() ?? '')
                  .where((url) => url.isNotEmpty)
                  .toList();
              
              _existingSiteImageUrls = siteImages
                  .map((img) => img['url']?.toString() ?? '')
                  .where((url) => url.isNotEmpty)
                  .toList();
            });
            
            print('📸 Loaded existing design images: ${_existingDesignImageUrls.length}');
            print('📸 Loaded existing site images: ${_existingSiteImageUrls.length}');
            
            final dailyTasks = schedule['dailyTasks'] as List? ?? [];
            for (var task in dailyTasks) {
              final event = WorkEvent(
                id: task['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
                description: task['workDescription'] ?? 'Work description not Provided',
                unit: task['room'] ?? 'General',
                materials: (task['materialsNeeded'] as List?)?.join(', ') ?? 'N/A',
                startTime: task['startTime'] ?? '09:00',
                endTime: task['endTime'] ?? '17:00',
                manpower: task['manpower']?.toString() ?? '1',
                status: task['status'] ?? 'planned',
                date: task['datePlanned'] ?? DateTime.now().toIso8601String(),
                scheduleId: schedule['_id'],
              );
              _schedules.add(event);
            }
            break;
          }
        }
      }
    } catch (e) {
      print('Error loading all daily tasks: $e');
      _schedules.add(widget.editingEvent!);
    }
  }

  Future<void> _loadInitialData() async {
    if (widget.project?.id == null) {
      setState(() => _isLoading = false);
      return;
    }
    
    try {
      // Get current user's name
      final currentUserName = await UserService.getCurrentUserName();
      if (currentUserName != null && currentUserName.isNotEmpty) {
        _supervisorName = currentUserName;
        _reviewerNameController.text = currentUserName;
        print('   ✅ Set supervisor/reviewer name from current user: $_supervisorName');
      }
      
      // Call all three APIs
      final futures = await Future.wait([
        WorkScheduleService.getProjectWork(widget.project!.id),
        WorkScheduleService.getWorkers(widget.project!.organizationId ?? widget.project!.id),
        WorkScheduleService.getProjectDetails(widget.project!.id),
      ]);
      
      final projectWorkResponse = futures[0];
      final workersResponse = futures[1];
      final projectDetailsResponse = futures[2];
      
      setState(() {
        if (projectWorkResponse.success && projectWorkResponse.data != null) {
          final responseData = projectWorkResponse.data! as Map<String, dynamic>;
          // Handle both nested and direct response structures
          _projectWork = responseData['data'] ?? responseData;
          print('   ✅ Project Work Data: $_projectWork');
        }


        if (workersResponse.success && workersResponse.data != null) {
          print('\n🔍 Processing Workers Data...');
          _workers = workersResponse.data! as List<Map<String, dynamic>>;
          print('   ✅ Processed ${_workers.length} workers directly from API');

          print('   Final Workers List:');
          for (int i = 0; i < _workers.length; i++) {
            final worker = _workers[i];
            print('     Worker $i: ${worker}');
            print('     - WorkerName: ${worker['workerName']}');
            print('     - Email: ${worker['email']}');
            print('     - ID: ${worker['_id']}');
          }
        } else {
          print('❌ Workers API failed or no data');
          _workers = [{'workerName': widget.project?.name ?? 'Project Worker', '_id': 'default'}];
        }

        if (projectDetailsResponse.success && projectDetailsResponse.data != null) {
          print('\n🔍 Processing Project Details...');
          final responseData = projectDetailsResponse.data! as Map<String, dynamic>;
          _projectDetails = responseData['data'] ?? responseData;
          print('   Project Details: $_projectDetails');

          // Check for createdAt at root level
          if (_projectDetails['createdAt'] != null) {
            try {
              final createdAt = DateTime.parse(_projectDetails['createdAt']);
              _plannedStartDate = '${createdAt.day}-${createdAt.month}-${createdAt.year}';
              print('   ✅ Parsed CreatedAt: $_plannedStartDate');
            } catch (e) {
              _plannedStartDate = DateTime.now().toString().split(' ')[0];
              print('   ❌ Error parsing CreatedAt, using today: $e');
            }
          } else {
            _plannedStartDate = DateTime.now().toString().split(' ')[0];
            print('   ⚠️ No createdAt found, using today');
          }
        } else {
          print('❌ Project Details API failed or no data');
          _plannedStartDate = DateTime.now().toString().split(' ')[0];
        }

        print('\n🎯 Setting Selected Carpenter...');
        if (_workers.isNotEmpty) {
          final firstWorker = _workers.first;
          _selectedCarpenter = firstWorker['workerName'] ?? firstWorker['name'] ?? 'Unknown Worker';
          print('   ✅ Selected: $_selectedCarpenter from ${_workers.length} workers');
        } else {
          _selectedCarpenter = 'No Workers Available';
          print('   ❌ No workers available');
        }

        print('\n📋 Final State:');
        print('   Workers Count: ${_workers.length}');
        print('   Selected Carpenter: $_selectedCarpenter');
        print('   Planned Start Date: $_plannedStartDate');
        print('   Supervisor Name: $_supervisorName');
        print('   Project StaffList: ${widget.project?.staffList}');

        _isLoading = false;

      });
      
    } catch (e) {
      print('Error loading initial data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _reviewDateController.dispose();
    _reviewerNameController.dispose();
    super.dispose();
  }

  Future<void> _saveWorkTask() async {
    print('\n🚀 === SAVE WORK TASK DEBUG ===');
    print('Project ID: ${widget.project?.id}');
    print('Selected Date: ${widget.selectedDate}');
    print('Schedules Count: ${_schedules.length}');
    print('Editing Event: ${widget.editingEvent?.id}');
    
    print('\n📸 === IMAGE SAVE DEBUG ===');
    print('Design Images Count: ${_designImages.length}');
    print('Site Images Count: ${_siteImages.length}');
    print('Existing Design Image URLs: ${_existingDesignImageUrls.length}');
    print('Existing Site Image URLs: ${_existingSiteImageUrls.length}');
    
    for (int i = 0; i < _designImages.length; i++) {
      print('  Design Image $i: ${_designImages[i].path} (${_designImages[i].lengthSync()} bytes)');
    }
    
    for (int i = 0; i < _siteImages.length; i++) {
      print('  Site Image $i: ${_siteImages[i].path} (${_siteImages[i].lengthSync()} bytes)');
    }
    
    print('=== END IMAGE DEBUG ===\n');
    
    if (widget.project?.id == null) {
      print('❌ No project ID, returning');
      ToastHelper.showError('No project selected');
      return;
    }
    
    if (_schedules.isEmpty) {
      print('❌ No schedules to save');
      ToastHelper.showError('Please add at least one task');
      return;
    }
    
    // Get current user's ID for reviewerId
    final currentUserId = await UserService.getCurrentUserId();
    print('👤 Current User ID: $currentUserId');
    
    try {
      // Check if we're editing an existing event
      if (widget.editingEvent != null) {
        // Update existing event - keep _id for update
        final dailyTasksData = _schedules.map((s) {
          // Always use selectedDate if available (it's the source of truth)
          // Override the date BEFORE calling toJson() to avoid conversion issues
          String? correctDate;
          if (widget.selectedDate != null) {
            correctDate = widget.selectedDate!.toIso8601String();
            print('✅ [UPDATE] Using selectedDate: $correctDate');
          }
          
          final taskData = s.toJson();
          print('Original task data from toJson(): $taskData');
          
          // Only keep _id for existing tasks (valid MongoDB ObjectIds)
          // Remove _id for new tasks (timestamp-based IDs)
          if (s.id.length != 24 || !RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s.id)) {
            taskData.remove('_id');
          } else {
            taskData['_id'] = s.id;
          }
          
          // Always override datePlanned with the correct ISO date
          if (correctDate != null) {
            taskData['datePlanned'] = correctDate;
            print('✅ [UPDATE] Overrode datePlanned to: ${taskData['datePlanned']}');
          } else if (taskData['datePlanned'] == null) {
            // Fallback to current date if no date is set
            taskData['datePlanned'] = DateTime.now().toIso8601String();
            print('⚠️ [UPDATE] Set datePlanned to current date: ${taskData['datePlanned']}');
          } else {
            // If datePlanned exists but is in wrong format, try to fix it
            final existingDate = taskData['datePlanned'].toString();
            if (!existingDate.contains('T') || !existingDate.contains('Z')) {
              // Not in ISO format, try to parse and convert
              try {
                final parsed = DateTime.parse(existingDate);
                taskData['datePlanned'] = parsed.toIso8601String();
                print('✅ [UPDATE] Fixed datePlanned format: ${taskData['datePlanned']}');
              } catch (e) {
                print('❌ [UPDATE] Could not parse date: $existingDate, using current date');
                taskData['datePlanned'] = DateTime.now().toIso8601String();
              }
            }
          }
          return taskData;
        }).toList();
        
        // Find carpenter ObjectId from workers list
        String? carpenterObjectId;
        for (final worker in _workers) {
          if (worker['workerName'] == _selectedCarpenter) {
            carpenterObjectId = worker['_id'];
            break;
          }
        }
        
        final projectAssigneeData = {
          'projectName': _projectWork['projectName'] ?? 'hall',
          'siteAddress': _projectWork['siteAddress'] ?? '',
          'designReferenceId': _projectWork['designReferenceId'] ?? 'hal-work-2',
          'carpenterName': null,
          'carpenterUIName': _selectedCarpenter,
          'supervisorName': _supervisorName.isNotEmpty ? _supervisorName : 'kavya',
          'plannedStartDate': widget.selectedDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
        };
        
        final supervisorCheckData = {
          'reviewerName': _supervisorName.isNotEmpty ? _supervisorName : 'kavya',
          'reviewerId': currentUserId,
          'reviewDateTime': DateTime.now().toIso8601String().replaceAll('.000Z', ''),
          'status': _approvalStatus.toLowerCase() == 'approved' ? 'approved' : 
                   _approvalStatus.toLowerCase() == 'changes required' ? 'needs_changes' : 'pending',
          'remarks': '',
          'gatekeeping': 'allow_with_watch',
        };
        
        print('\n🔍 === API BODY STRUCTURE DEBUG ===');
        print('Expected API Body Structure:');
        print('  - projectAssignee: $projectAssigneeData');
        print('  - supervisorCheck: $supervisorCheckData');
        print('  - dailyTasks: $dailyTasksData');
        print('  - siteImages: ${_siteImages.length} files');
        print('  - designPlanImages: ${_designImages.length} files');
        print('\nAPI Endpoint: PUT /api/worktasks/update/${widget.project!.id}/${widget.editingEvent!.id}');
        print('Task ID being updated: ${widget.editingEvent!.id}');
        print('\n⚠️ WARNING: The task ID ${widget.editingEvent!.id} might not exist on server!');
        print('This will cause 404 error and fallback to CREATE API.');
        print('Consider using the correct schedule ID from getDailySchedule response.');
        print('=== END API BODY DEBUG ===\n');

        print('\n📤 === CALLING UPDATE API ===');
        print('Site Images being sent: ${_siteImages.length}');
        print('Design Images being sent: ${_designImages.length}');
        
        final response = await WorkScheduleService.updateEvent(
          projectId: widget.project!.id,
          taskId: widget.editingEvent!.scheduleId ?? widget.editingEvent!.id,
          projectAssignee: projectAssigneeData,
          supervisorCheck: supervisorCheckData,
          dailyTasks: dailyTasksData,
          siteImages: _siteImages,
          designPlanImages: _designImages,
        );
        
        print('\n📡 Update API Response:');
        print('Success: ${response.success}');
        print('Status Code: ${response.statusCode}');
        print('Message: ${response.message}');
        print('Response Data: ${response.data}');
        
        if (response.success) {
          ToastHelper.showSuccess('Task updated successfully');
          if (mounted) {
            Navigator.of(context).pop(true);
          }
        } else if (response.statusCode == 404) {
          print('\n⚠️ Task not found (404), falling back to CREATE API...');
          
          // Fallback to create since task doesn't exist
          print('\n📤 === CALLING FALLBACK CREATE API ===');
          print('Site Images being sent: ${_siteImages.length}');
          print('Design Images being sent: ${_designImages.length}');
          
          final createResponse = await WorkScheduleService.createDailySchedule(
            projectId: widget.project!.id,
            projectAssignee: projectAssigneeData,
            supervisorCheck: supervisorCheckData,
            dailyTasks: dailyTasksData,
            siteImages: _siteImages,
            designPlanImages: _designImages,
          );
          
          print('\n📡 Fallback CREATE API Response:');
          print('Success: ${createResponse.success}');
          print('Status Code: ${createResponse.statusCode}');
          print('Message: ${createResponse.message}');
          print('Data: ${createResponse.data}');
          
          if (createResponse.success) {
            ToastHelper.showSuccess('Task created successfully (fallback)');
            if (mounted) {
              Navigator.of(context).pop(true);
            }
          } else {
            ToastHelper.showError('Failed to create task: ${createResponse.message}');
          }
        } else {
          ToastHelper.showError('Failed to update task: ${response.message}');
        }
      } else {
        // Create new event (existing logic)
        final dailyTasksData = _schedules.map((s) {
          // Always use selectedDate if available (it's the source of truth)
          // Override the date BEFORE calling toJson() to avoid conversion issues
          String? correctDate;
          if (widget.selectedDate != null) {
            correctDate = widget.selectedDate!.toIso8601String();
            print('✅ Using selectedDate: $correctDate');
          }
          
          final taskData = s.toJson();
          print('Original task data from toJson(): $taskData');
          
          // Remove _id field - let server generate it
          taskData.remove('_id');
          
          // Always override datePlanned with the correct ISO date
          if (correctDate != null) {
            taskData['datePlanned'] = correctDate;
            print('✅ Overrode datePlanned to: ${taskData['datePlanned']}');
          } else if (taskData['datePlanned'] == null) {
            // Fallback to current date if no date is set
            taskData['datePlanned'] = DateTime.now().toIso8601String();
            print('⚠️ Set datePlanned to current date: ${taskData['datePlanned']}');
          } else {
            // If datePlanned exists but is in wrong format, try to fix it
            final existingDate = taskData['datePlanned'].toString();
            if (!existingDate.contains('T') || !existingDate.contains('Z')) {
              // Not in ISO format, try to parse and convert
              try {
                final parsed = DateTime.parse(existingDate);
                taskData['datePlanned'] = parsed.toIso8601String();
                print('✅ Fixed datePlanned format: ${taskData['datePlanned']}');
              } catch (e) {
                print('❌ Could not parse date: $existingDate, using current date');
                taskData['datePlanned'] = DateTime.now().toIso8601String();
              }
            }
          }
          
          print('Final task data: $taskData');
          return taskData;
        }).toList();
        
        // Find carpenter ObjectId from workers list
        String? carpenterObjectId;
        for (final worker in _workers) {
          if (worker['workerName'] == _selectedCarpenter) {
            carpenterObjectId = worker['_id'];
            break;
          }
        }
        
        final projectAssigneeData = {
          'projectName': _projectWork['projectName'] ?? 'hall',
          'siteAddress': _projectWork['siteAddress'] ?? '',
          'designReferenceId': _projectWork['designReferenceId'] ?? 'hal-work-1',
          'carpenterName': carpenterObjectId ?? _workers.first['_id'], // Use ObjectId
          'supervisorName': _supervisorName.isNotEmpty ? _supervisorName : 'kavya',
          'plannedStartDate': widget.selectedDate?.toIso8601String() ?? DateTime.now().toIso8601String(),
        };
        
        final supervisorCheckData = {
          'reviewerName': _supervisorName.isNotEmpty ? _supervisorName : 'kavya',
          'reviewerId': currentUserId,
          'reviewDateTime': DateTime.now().toIso8601String(),
          'status': _approvalStatus.toLowerCase().replaceAll(' ', '_'),
          'remarks': '',
          'gatekeeping': _approvalStatus.toLowerCase() == 'pending' ? 'block' : 'allow_with_watch',
        };
        
        print('\n📋 API Request Data:');
        print('ProjectAssignee: $projectAssigneeData');
        print('SupervisorCheck: $supervisorCheckData');
        print('DailyTasks: $dailyTasksData');
        
        print('\n📤 === CALLING CREATE API ===');
        print('Site Images being sent: ${_siteImages.length}');
        print('Design Images being sent: ${_designImages.length}');
        
        final response = await WorkScheduleService.createDailySchedule(
          projectId: widget.project!.id,
          projectAssignee: projectAssigneeData,
          supervisorCheck: supervisorCheckData,
          dailyTasks: dailyTasksData,
          siteImages: _siteImages,
          designPlanImages: _designImages,
        );
        
        print('\n📡 API Response:');
        print('Success: ${response.success}');
        print('Status Code: ${response.statusCode}');
        print('Message: ${response.message}');
        print('Data: ${response.data}');
        
        if (response.success) {
          ToastHelper.showSuccess('Work task saved successfully');
          if (mounted) {
            Navigator.of(context).pop(true);
          }
        } else {
          ToastHelper.showError('Failed to save work task: ${response.message}');
        }
      }
    } catch (e) {
      print('❌ Error in _saveWorkTask: $e');
      final errorMessage = e is DioException 
          ? ApiService.getDetailedErrorMessage(e)
          : (e.toString().contains('Exception: ') 
              ? e.toString().replaceFirst('Exception: ', '') 
              : 'Error saving work task. Please try again.');
      ToastHelper.showError(errorMessage);
    }
    print('=== END SAVE WORK TASK DEBUG ===\n');
  }



  Future<void> _deleteTask(WorkEvent task) async {
    if (task.scheduleId != null && task.id.length == 24) {
      try {
        final response = await WorkScheduleService.deleteDailyTask(task.scheduleId!, task.id);
        if (response.success) {
          setState(() => _schedules.remove(task));
          ToastHelper.showSuccess('Task deleted successfully');
        } else {
          ToastHelper.showError('Failed to delete task');
        }
      } catch (e) {
        ToastHelper.showError('Error deleting task');
      }
    } else {
      setState(() => _schedules.remove(task));
    }
  }

  Future<void> _showAddScheduleDialog() async {
    final newSchedule = await showDialog<WorkEvent>(
      context: context,
      builder: (context) => const AddScheduleDialog(),
    );
    if (newSchedule != null) {
      setState(() {
        _schedules.add(newSchedule);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Add Events', style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: responsive.getFontSize(18),
          )),
          backgroundColor: const Color(0xFF2563EB),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: const SafeArea(
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Add Events', style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: responsive.getFontSize(18),
        )),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: responsive.getAdaptivePadding(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildTopActionButtons(context, responsive),

            _buildSectionHeader(context, 'Project Info'),

            _buildProjectInfoFields(context, responsive),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSectionHeader(context, 'Daily Work Schedule'),
            _buildWorkScheduleSection(context, responsive),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSectionHeader(context, 'Laminate/Design/Plan Images — for Explanation'),
            _buildImageUploadArea(context, responsive, 'Drag & drop images here', true),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSectionHeader(context, 'Site / Actual Images — for Visual Confirmation'),
            _buildImageUploadArea(context, responsive, 'Drag & drop images here', false),
            SizedBox(height: responsive.getSpacing(24)),
            _buildSupervisorApprovalSection(responsive),
            SizedBox(height: responsive.getSpacing(32)),
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + responsive.getOrientationSpacing(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size.fromHeight(responsive.getButtonHeight()),
                      ),
                      child: Text('Cancel', style: TextStyle(
                        fontSize: responsive.getFontSize(14),
                      )),
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _saveWorkTask();
                        // Navigation is handled inside _saveWorkTask method
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        minimumSize: Size.fromHeight(responsive.getButtonHeight()),
                      ),
                      child: Text(
                        widget.editingEvent != null ? 'Update Event' : 'Save Event',
                        style: TextStyle(fontSize: responsive.getFontSize(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }
  
  Widget buildTopActionButtons(BuildContext context, ResponsiveHelper responsive) {
    double buttonHeight = responsive.getButtonHeight();
    double iconSize = responsive.getIconSize(20);
    double spacing = responsive.getSpacing(10);

    // Only show buttons when editing an existing event
    if (widget.editingEvent == null) {
      return SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing),
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing / 2,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              // Export JSON logic
            },
            icon: Icon(Icons.file_download, size: iconSize, color: Colors.white),
            label: Text('Export JSON', style: TextStyle(color: Colors.white, fontSize: responsive.getFontSize(13))),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(110, buttonHeight),
              backgroundColor: Colors.blueGrey[600],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              // Import JSON logic
            },
            icon: Icon(Icons.file_upload, size: iconSize, color: Colors.white),
            label: Text('Import JSON', style: TextStyle(color: Colors.white, fontSize: responsive.getFontSize(13))),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(110, buttonHeight),
              backgroundColor: Colors.teal[700],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              try {
                print('\n📄 === GENERATE PDF DEBUG ===');
                print('Project ID: ${widget.project?.id}');
                print('Schedule ID: ${widget.editingEvent?.scheduleId}');
                
                if (widget.project?.id == null || widget.project!.id.isEmpty) {
                  ToastHelper.showError('No project selected for PDF generation');
                  return;
                }
                
                final response = await WorkScheduleService.generatePdf(
                  projectId: widget.project!.id,
                  scheduleId: widget.editingEvent?.scheduleId,
                  data: {},
                );
                
                print('PDF API Response: success=${response.success}, message=${response.message}');
                
                if (response.success) {
                  ToastHelper.showSuccess('PDF generated successfully!');
                } else {
                  ToastHelper.showError('PDF generation failed: ${response.message}');
                }
              } catch (e) {
                print('PDF generation error: $e');
                ToastHelper.showError('PDF generation failed: $e');
              }
            },
            icon: Icon(Icons.picture_as_pdf, size: iconSize, color: Colors.white),
            label: Text('Print/PDF', style: TextStyle(color: Colors.white, fontSize: responsive.getFontSize(13))),
            style: ElevatedButton.styleFrom(
              minimumSize: Size(110, buttonHeight),
              backgroundColor: Colors.indigo,
            ),
          ),
        ],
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

  Widget _buildProjectInfoFields(BuildContext context, ResponsiveHelper responsive) {
    final isWide = responsive.screenWidth > 600;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: isWide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Project Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        _buildInfoRow('Project Name', _projectWork['projectName'] ??  'N/A',responsive),
                        const SizedBox(height: 8),
                        _buildInfoRow('Location', _projectWork['siteAddress']?.isNotEmpty == true ? _projectWork['siteAddress'] : '',responsive),
                        const SizedBox(height: 8),
                        _buildInfoRow('Reference No.', _projectWork['designReferenceId'] ?? 'N/A',responsive),
                        const SizedBox(height: 16),
                        // _buildCarpenterDropdown(responsive),
                        const SizedBox(height: 8),
                        _buildInfoRow('Planned Start Date', _plannedStartDate,responsive),

                      ],
                    ),
                  ),
                  SizedBox(width: responsive.getSpacing(24)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Assignment Details', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.bold)),
                        SizedBox(height: responsive.getSpacing(12)),
                        _buildCarpenterDropdown(responsive),
                        SizedBox(height: responsive.getSpacing(12)),
                        _buildInfoRow('Supervisor Name', _supervisorName, responsive),
                        SizedBox(height: responsive.getSpacing(12)),
                        _buildInfoRow('Planned Start Date', _plannedStartDate, responsive),
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Project Details', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.bold)),
                  SizedBox(height: responsive.getSpacing(12)),
                  _buildInfoRow('Project Name', _projectWork['projectName'] ?? 'N/A', responsive),
                  SizedBox(height: responsive.getSpacing(12)),
                  _buildInfoRow('Location', _projectWork['siteAddress']?.isNotEmpty == true ? _projectWork['siteAddress'] : '', responsive),
                  SizedBox(height: responsive.getSpacing(12)),
                  _buildInfoRow('Reference No.', _projectWork['designReferenceId'] ?? 'N/A', responsive),
                  SizedBox(height: responsive.getSpacing(20)),
                  Text('Assignment Details', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.bold)),
                  SizedBox(height: responsive.getSpacing(12)),
                  _buildCarpenterDropdown(responsive),
                  SizedBox(height: responsive.getSpacing(12)),
                  _buildInfoRow('Supervisor Name', _supervisorName, responsive),
                  SizedBox(height: responsive.getSpacing(12)),
                  _buildInfoRow('Planned Start Date', _plannedStartDate, responsive),
                ],
              ),
      ),
    );
  }

  Widget _buildCarpenterDropdown(ResponsiveHelper responsive) {
    final workerNames = _workers.map((worker) =>
    worker['workerName'] ?? worker['name'] ?? 'Unknown Worker'
    ).toList().cast<String>();

    if (workerNames.isEmpty) {
      workerNames.add('No Workers Available');
    }

    if (!workerNames.contains(_selectedCarpenter)) {
      _selectedCarpenter = workerNames.first;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Assign Carpenter', style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          value: _selectedCarpenter,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: workerNames.map((name) => DropdownMenuItem(
            value: name,
            child: Text(name),
          )).toList(),
          onChanged: (value) => setState(() => _selectedCarpenter = value!),
        ),
      ],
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
  // Widget _buildInfoRow(String label, String value) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w500)),
  //       const SizedBox(height: 4),
  //       Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
  //     ],
  //   );
  // }

  Widget _buildWorkScheduleSection(BuildContext context, ResponsiveHelper responsive) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Work Schedules',
                    style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _showAddScheduleDialog,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Task'),
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4169E1)),
                    ),
                    SizedBox(width: responsive.getSpacing(8)),
                    OutlinedButton(
                      onPressed: () => setState(() => _schedules.clear()),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                      child: const Text('Clear', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: responsive.getSpacing(16)),
            if (_schedules.isEmpty)
              Container(
                padding: EdgeInsets.all(responsive.getSpacing(32)),
                child: Column(
                  children: [
                    Icon(Icons.schedule, size: responsive.getIconSize(48), color: Colors.grey),
                    SizedBox(height: responsive.getSpacing(16)),
                    Text('No schedules added yet',
                        style: TextStyle(color: Colors.grey, fontSize: responsive.getFontSize(16))),
                    SizedBox(height: responsive.getSpacing(8)),
                    Text('Click "Add Task" to create your first work schedule',
                        style: TextStyle(color: Colors.grey, fontSize: responsive.getFontSize(12))),
                  ],
                ),
              )
            else
              Column(
                children: _schedules.map((s) => _buildScheduleCard(s, responsive)).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleCard(WorkEvent schedule, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Expanded(
              child: Text(schedule.description,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: responsive.getFontSize(14))),
            ),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF4169E1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(schedule.status,
                    style: TextStyle(color: Colors.white, fontSize: responsive.getFontSize(10))),
              ),
              IconButton(
                onPressed: () => _deleteTask(schedule),
                icon: const Icon(Icons.delete, color: Colors.red),
              )
            ])
          ]),
          SizedBox(height: responsive.getSpacing(8)),
          Text('Room: ${schedule.unit}',
              style: TextStyle(fontSize: responsive.getFontSize(12), color: Colors.grey[600])),
          Text('Time: ${schedule.startTime} - ${schedule.endTime}',
              style: TextStyle(fontSize: responsive.getFontSize(12), color: Colors.grey[600])),
          Text('Materials: ${schedule.materials}',
              style: TextStyle(fontSize: responsive.getFontSize(12), color: Colors.grey[600])),
          Text('Manpower: ${schedule.manpower}',
              style: TextStyle(fontSize: responsive.getFontSize(12), color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildImageUploadArea(BuildContext context, ResponsiveHelper responsive, String text, bool isDesign) {
    final List<File> newImages = isDesign ? _designImages : _siteImages;
    final List<String> existingImageUrls = isDesign ? _existingDesignImageUrls : _existingSiteImageUrls;
    final int totalImageCount = newImages.length + existingImageUrls.length;
    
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
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.cloud_upload, size: responsive.getIconSize(24), color: Colors.grey),
                      SizedBox(height: responsive.getSpacing(4)),
                      Flexible(
                        child: Text(
                          text, 
                          style: TextStyle(color: Colors.grey, fontSize: responsive.getFontSize(12)),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(4)),
                      ElevatedButton.icon(
                        onPressed: () => _pickImages(isDesign),
                        icon: const Icon(Icons.folder_open, size: 16),
                        label: const Text('Browse', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4169E1),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (totalImageCount > 0) ...[
          SizedBox(height: responsive.getSpacing(8)),
          Container(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: totalImageCount,
              itemBuilder: (context, index) {
                // Show existing images first, then new images
                if (index < existingImageUrls.length) {
                  // Existing image from API (URL)
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: NetworkImage(existingImageUrls[index]),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeExistingImage(index, isDesign),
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
                  );
                } else {
                  // New image (File)
                  final fileIndex = index - existingImageUrls.length;
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    width: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(newImages[fileIndex]),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _removeImage(fileIndex, isDesign),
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
                  );
                }
              },
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _pickImages(bool isDesign) async {
    print('\n📷 === PICK IMAGES DEBUG ===');
    print('Picking images for: ${isDesign ? "Design" : "Site"}');
    
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    
    if (result != null) {
      print('Files selected: ${result.files.length}');
      
      setState(() {
        final newImages = result.paths.map((path) {
          final file = File(path!);
          print('  - Selected: ${file.path} (${file.lengthSync()} bytes)');
          return file;
        }).toList();
        
        if (isDesign) {
          _designImages.addAll(newImages);
          print('Total design images now: ${_designImages.length}');
        } else {
          _siteImages.addAll(newImages);
          print('Total site images now: ${_siteImages.length}');
        }
      });
    } else {
      print('No files selected');
    }
    print('=== END PICK IMAGES DEBUG ===\n');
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

  void _removeExistingImage(int index, bool isDesign) {
    setState(() {
      if (isDesign) {
        _existingDesignImageUrls.removeAt(index);
      } else {
        _existingSiteImageUrls.removeAt(index);
      }
    });
  }

  void _showImageGallery(List<File> images, int initialIndex) {
    showImageGallery(context, images, initialIndex);
  }



  Future<void> _pickPlannedImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _plannedImages.addAll(result.paths.map((path) => File(path!)).toList());
      });
    }
  }

  Future<void> _pickActualImages() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _actualImages.addAll(result.paths.map((path) => File(path!)).toList());
      });
    }
  }

  void _resetComparisonImages() {
    setState(() {
      _plannedImages.clear();
      _actualImages.clear();
    });
  }

  /// ✅ Full Advanced Supervisor Approval Section
  Widget _buildSupervisorApprovalSection(ResponsiveHelper responsive) {
    // Soft Neutral Theme Colors
    const Color accentBlue = Color(0xFF5B8DEF);
    const Color softGreen = Color(0xFF77CBB9);
    const Color warningOrange = Color(0xFFFFB74D);
    const Color cardBackground = Colors.white;
    const Color borderColor = Color(0xFFE5E7EB); // light gray border
    const Color textColor = Color(0xFF374151); // dark gray for readability

    final bool isWide = responsive.screenWidth > 700;

    return Card(
      color: cardBackground,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: Colors.grey.withOpacity(0.15),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Supervisor Approval',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            SizedBox(height: responsive.getSpacing(20)),

            // ---- Planned vs Actual Section ----
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section title + buttons
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Planned vs Actual — Image Comparison',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          _sliderButton('Pick Planned', accentBlue, _pickPlannedImages),
                          SizedBox(width:responsive.getSpacing(12)),
                          _sliderButton('Pick Actual', accentBlue, _pickActualImages),
                          SizedBox(width:responsive.getSpacing(12)),
                          _sliderButton('Reset', Colors.grey[600]!, _resetComparisonImages),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.getSpacing(16)),

                  // Image preview placeholder
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: borderColor),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined,
                              size: responsive.getIconSize(40), color: Colors.grey[400]),
                          SizedBox(height: 8),
                          Text(
                            'Upload “Planned” and “Actual” images for visual comparison.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: responsive.getFontSize(13),
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_plannedImages.isNotEmpty || _actualImages.isNotEmpty) ...[
                    SizedBox(height: responsive.getSpacing(16)),
                    Container(
                      height: 150,
                      child: Row(
                        children: [
                          if (_plannedImages.isNotEmpty)
                            Expanded(
                              child: Column(
                                children: [
                                  Text('Planned', style: TextStyle(fontWeight: FontWeight.bold)),
                                  SizedBox(height: 8),
                                  Expanded(
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: _plannedImages.length,
                                      itemBuilder: (context, index) => GestureDetector(
                                        onTap: () => _showImageGallery(_plannedImages, index),
                                        child: Container(
                                          margin: EdgeInsets.only(right: 8),
                                          width: 100,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            image: DecorationImage(
                                              image: FileImage(_plannedImages[index]),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_plannedImages.isNotEmpty && _actualImages.isNotEmpty)
                            SizedBox(width: 16),
                          if (_actualImages.isNotEmpty)
                            Expanded(
                              child: Column(
                                children: [
                                  Text('Actual', style: TextStyle(fontWeight: FontWeight.bold)),
                                  SizedBox(height: 8),
                                  Expanded(
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: _actualImages.length,
                                      itemBuilder: (context, index) => GestureDetector(
                                        onTap: () => _showImageGallery(_actualImages, index),
                                        child: Container(
                                          margin: EdgeInsets.only(right: 8),
                                          width: 100,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            image: DecorationImage(
                                              image: FileImage(_actualImages[index]),
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: responsive.getSpacing(8)),
                  Center(
                    child: Text(
                      'Tip: Use the slider to visually compare differences.',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: Colors.grey[500],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.getSpacing(24)),

            // ---- Reviewer Information ----
            Text(
              'Reviewer Details',
              style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),

            isWide
                ? Row(
              children: [
                Expanded(child: _readonlyInput('Reviewer Name', 'Name of Reviewer', responsive)),
                SizedBox(width: responsive.getSpacing(16)),
                Expanded(
                    child: _buildDateTimeInput('Review Date & Time', responsive)),
              ],
            )
                : Column(
              children: [
                _readonlyInput('Reviewer Name', 'Name of Reviewer', responsive),
                SizedBox(height: responsive.getSpacing(12)),
                _buildDateTimeInput('Review Date & Time', responsive),
              ],
            ),
            SizedBox(height: responsive.getSpacing(24)),

            // ---- Approval Buttons ----
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Approval Actions',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: textColor,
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
                Expanded(child: _approvalButton('Pending', Colors.grey[200]!, textColor, 'Pending')),
                SizedBox(width: responsive.getSpacing(8)),
                Expanded(child: _approvalButton('Approve', softGreen, Colors.white, 'Approved')),
                SizedBox(width: responsive.getSpacing(8)),
                Expanded(child: _outlineButton('Changes Required', warningOrange, 'Changes Required')),
              ],
            ),

            SizedBox(height: responsive.getSpacing(24)),

            // ---- Remarks and Gatekeeping ----
            Text(
              'Remarks/Observations',
              style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),

            isWide
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _remarksField(responsive)),
                SizedBox(width: responsive.getSpacing(16)),
                Expanded(child: _gatekeepingDropdown(responsive)),
              ],
            )
                : Column(
              children: [
                _remarksField(responsive),
                SizedBox(height: responsive.getSpacing(16)),
                _gatekeepingDropdown(responsive),
              ],
            ),
          ],
        ),
      ),
    );
  }

// -------------------
// Helper Widgets
// -------------------

  Widget _sliderButton(String text, Color color, VoidCallback onPressed) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      child: Text(text, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
    );
  }

  Widget _readonlyInput(String label, String value, ResponsiveHelper responsive, {IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
        SizedBox(height: responsive.getSpacing(4)),
        TextFormField(
          controller: _reviewerNameController,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
            hintText: value,
            suffixIcon: icon != null ? Icon(icon, size: 18, color: Colors.grey[600]) : null,
          ),
          onChanged: (value) {
            setState(() {
              _supervisorName = value;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDateTimeInput(String label, ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
        SizedBox(height: responsive.getSpacing(4)),
        TextFormField(
          controller: _reviewDateController,
          readOnly: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
            suffixIcon: Icon(Icons.calendar_today, size: 18, color: Colors.grey[600]),
          ),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _selectedReviewDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (date != null) {
              final time = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_selectedReviewDate),
              );
              if (time != null) {
                setState(() {
                  _selectedReviewDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                  _reviewDateController.text = '${date.day}-${date.month}-${date.year} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
                });
              }
            }
          },
        ),
      ],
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
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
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
      child: Text(text,
          style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Widget _remarksField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Remarks / Observations',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
        SizedBox(height: responsive.getSpacing(6)),
        TextFormField(
          maxLines: 4,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
            hintText: 'Note deviations, rework, or confirmation remarks...',
          ),
        ),
      ],
    );
  }

  Widget _gatekeepingDropdown(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Gatekeeping (Workflow Interlock)',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: responsive.getFontSize(13))),
        SizedBox(height: responsive.getSpacing(6)),
        DropdownButtonFormField<String>(
          value: 'BLOCK - Supervisor Watch',
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          items: const [
            DropdownMenuItem(
              value: 'BLOCK - Supervisor Watch',
              child: Text('BLOCK to start work with Supervisor Watch', style: TextStyle(fontSize: 12)),
            ),
            DropdownMenuItem(
              value: 'ALLOW - Material Arrival',
              child: Text('ALLOW to start work with Supervisor Watch', style: TextStyle(fontSize: 12)),
            ),
          ],
          onChanged: (_) {},
        ),
        SizedBox(height: responsive.getSpacing(6)),
        Text(
          'Prevents workflow progress until supervisor approval is received.',
          style: TextStyle(
            fontSize: responsive.getFontSize(8),
            color: Colors.grey[600],
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }


  Widget _buildOutlinedButton(String text, {bool isReset = false}) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: isReset ? Colors.black : const Color(0xFF4527A0)),
        foregroundColor: isReset ? Colors.black : const Color(0xFF4527A0),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget _buildInputField(String label, String value, ResponsiveHelper responsive, [IconData? icon]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        SizedBox(height: responsive.getSpacing(4)),
        TextFormField(
          initialValue: value,
          readOnly: true,
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            suffixIcon: icon != null ? Icon(icon, size: 18, color: Colors.grey) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildApprovalButton(String text, Color bgColor, Color textColor) {
    return ElevatedButton(
      onPressed: () {},
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: textColor,
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  Widget _buildChangesButton(String text, Color color) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: color, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }

  Widget _buildRemarksField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Remarks / Observations', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        SizedBox(height: responsive.getSpacing(4)),
        TextFormField(
          maxLines: 4,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildGatekeepingField(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gatekeeping (Workflow Interlock)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        SizedBox(height: responsive.getSpacing(4)),
        DropdownButtonFormField<String>(
          value: 'BLOCK work to start with Supervisor Watch',
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white,
          ),
          items: const [
            DropdownMenuItem(
              value: 'BLOCK work to start with Supervisor Watch',
              child: Text('BLOCK work to start with Supervisor Watch'),
            ),
            DropdownMenuItem(
              value: 'ALLOW work to start with Material Arrival Stage',
              child: Text('ALLOW work to start with Material Arrival Stage'),
            ),
          ],
          onChanged: (_) {},
        ),
        SizedBox(height: responsive.getSpacing(4)),
        Text(
          'Matches CRM philosophy — prevent next step until approval.',
          style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey[600]),
        ),
      ],
    );
  }
}

/// --------------------
/// AddScheduleDialog
/// --------------------
class AddScheduleDialog extends StatefulWidget {
  const AddScheduleDialog({Key? key}) : super(key: key);

  @override
  State<AddScheduleDialog> createState() => _AddScheduleDialogState();
}

class _AddScheduleDialogState extends State<AddScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _unitController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _materialsController = TextEditingController();
  final _manpowerController = TextEditingController();

  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 17, minute: 0);
  String _status = 'planned';
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateController.text =
    '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year}';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    _materialsController.dispose();
    _manpowerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    const royalBlue = Color(0xFF4169E1);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        width: responsive.screenWidth * 0.9,
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
              Text('Daily Work Schedule',
                  style: TextStyle(fontSize: responsive.getFontSize(18), fontWeight: FontWeight.bold)),
              SizedBox(height: responsive.getSpacing(16)),

              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'DATE (dd-mm-yyyy)',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() {
                      _selectedDate = date;
                      _dateController.text = '${date.day}-${date.month}-${date.year}';
                    });
                  }
                },
              ),
              SizedBox(height: responsive.getSpacing(12)),
              TextFormField(
                controller: _unitController,
                decoration: const InputDecoration(labelText: 'ROOM / UNIT'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              SizedBox(height: responsive.getSpacing(12)),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'WORK DESCRIPTION'),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              SizedBox(height: responsive.getSpacing(12)),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'START',
                      hintText: _startTime.format(context),
                      suffixIcon: const Icon(Icons.access_time),
                    ),
                    onTap: () async {
                      final time = await showTimePicker(context: context, initialTime: _startTime);
                      if (time != null) setState(() => _startTime = time);
                    },
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: TextFormField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'END',
                      hintText: _endTime.format(context),
                      suffixIcon: const Icon(Icons.access_time),
                    ),
                    onTap: () async {
                      final time = await showTimePicker(context: context, initialTime: _endTime);
                      if (time != null) setState(() => _endTime = time);
                    },
                  ),
                ),
              ]),
              SizedBox(height: responsive.getSpacing(12)),
              Row(children: [
                Expanded(
                  child: TextFormField(
                    controller: _materialsController,
                    decoration: const InputDecoration(labelText: 'MATERIALS NEEDED'),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: TextFormField(
                    controller: _manpowerController,
                    decoration: const InputDecoration(labelText: 'MANPOWER'),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ]),
              SizedBox(height: responsive.getSpacing(16)),

              DropdownButtonFormField<String>(
                value: _status,
                items: const [
                  DropdownMenuItem(value: 'planned', child: Text('Planned')),
                  DropdownMenuItem(value: 'in-progress', child: Text('In Progress')),
                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                ],
                onChanged: (v) => setState(() => _status = v!),
                decoration: const InputDecoration(labelText: 'STATUS'),
              ),

              SizedBox(height: responsive.getSpacing(24)),
              Row(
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
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          Navigator.pop(
                              context,
                              WorkEvent(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                date: _dateController.text,
                                unit: _unitController.text,
                                description: _descriptionController.text,
                                startTime: _startTime.format(context),
                                endTime: _endTime.format(context),
                                materials: _materialsController.text,
                                manpower: _manpowerController.text,
                                status: _status,
                              ));
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: royalBlue),
                      child: const Text('Add Task', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
