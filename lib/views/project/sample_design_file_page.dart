import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/services/stage/stage_reset_service.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'site_measurement_page.dart';
import 'package:vertical_living/widgets/project_progress_bar.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/services/design/sample_design_service.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/widgets/sample_design_file_upload.dart';
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/widgets/stage_timings_card.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_completion_button.dart';
import 'package:vertical_living/widgets/stage_error_box.dart';
import 'package:vertical_living/widgets/reset_stage_button.dart';
import 'dart:async';

import 'package:vertical_living/views/schedule/work_schedule_overview_page.dart';
import 'package:vertical_living/views/shortlist_image.dart';

class SampleDesignFilesPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool siteMeasurementCompleted;

  const SampleDesignFilesPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.siteMeasurementCompleted = false,
  }) : super(key: key);

  @override
  State<SampleDesignFilesPage> createState() => _SampleDesignFilesPageState();
}

class _SampleDesignFilesPageState extends State<SampleDesignFilesPage> {
  List<ProjectRoom> _rooms = [];
  DateTime? _deadline;
  String? _formId;
  List<String> _uploadedImages = [];
  Map<String, dynamic>? _timer;
  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _siteTimer;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;
  bool _submittingComplete = false;
  DateTime? _siteCompletedAt;
  Map<String, dynamic>? _siteMeasurements;
  Map<String, dynamic>? _siteMeasurementDetails;
  bool _loadingSiteMeasurementStatus = true;
  late DateTime _startDate;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadSiteMeasurementStatus();
    _loadStageInfo();
    _loadRooms();
    _loadTimer();
  }

  Future<void> _loadSiteMeasurementStatus() async {
    setState(() => _loadingSiteMeasurementStatus = true);
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
      if (response.success && response.data != null) {
        _siteMeasurementDetails = response.data;
        print('[SampleDesign] Site measurement status: ${_siteMeasurementDetails?['completedAt']}');
      } else {
        _siteMeasurementDetails = {};
      }
    } catch (e) {
      print('[SampleDesign] Failed to load site measurement status: $e');
      _siteMeasurementDetails = {};
    }
    setState(() => _loadingSiteMeasurementStatus = false);
  }

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response =
      await SampleDesignService.getSampleDesign(projectId: widget.project.id);

      if (!mounted) return;

      setState(() {
        if (response.success && response.data != null) {
          // normalize to Map
          final data = Map<String, dynamic>.from(response.data! as Map);
          _stageInfo = data;                      // <-- use this for completedAt
          _siteMeasurements = data;

          final completedAtStr = data['completedAt'] as String?;
          _siteCompletedAt =
          completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;

          final timer = data['timer'] as Map<String, dynamic>?;
          if (timer != null) {
            if (timer['deadLine'] != null) {
              _deadline = DateTime.parse(timer['deadLine']);
            }
            if (timer['startedAt'] != null) {
              _startDate = DateTime.parse(timer['startedAt']);
            }
          }

          final assignedTo = data['assignedTo'] as Map<String, dynamic>?;
          if (assignedTo != null) {
            _assignedStaffId = assignedTo['_id']?.toString();
            _assignedStaffName = assignedTo['staffName']?.toString();
          } else {
            _assignedStaffId = null;
            _assignedStaffName = null;
          }
        } else {
          _stageInfo = null;
          _siteMeasurements = null;
          _siteCompletedAt = null;
          _assignedStaffId = null;
          _assignedStaffName = null;
        }
        _loadingStageInfo = false;                // <-- important
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stageInfo = null;
        _siteMeasurements = null;
        _siteCompletedAt = null;
        _assignedStaffId = null;
        _assignedStaffName = null;
        _loadingStageInfo = false;                // <-- important
      });
    }
  }

  Future<void> _loadTimer() async {
    try {
      final response = await RequirementFormService.getRequirementForm(projectId: widget.project.id);
      if (mounted && response.success && response.data != null) {
        setState(() {
          _timer = response.data!['timer'] as Map<String, dynamic>?;
        });
      }
    } catch (e) {
      print('Timer loading failed: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadRooms() async {
    try {
      // First try to get rooms from sample design
      final response = await SampleDesignService.getSampleDesign(projectId: widget.project.id);
      List<ProjectRoom> rooms = [];
      
      if (response.success && response.data != null) {
        final designData = response.data!;
        
        if (designData is Map) {
          if (designData['_id'] != null) _formId = designData['_id'];
          if (designData['deadLine'] != null) _deadline = DateTime.tryParse(designData['deadLine']);
          
          // Load assigned staff information
          final assignedTo = designData['assignedTo'] as Map<String, dynamic>?;
          if (assignedTo != null) {
            _assignedStaffId = assignedTo['_id'] as String?;
            _assignedStaffName = assignedTo['staffName'] as String?;
          }
          
          if (designData['data'] is List) {
            rooms = (designData['data'] as List).map((r) => ProjectRoom.fromMap(r)).toList();
          } else if (designData['rooms'] is List) {
            rooms = (designData['rooms'] as List).map((r) => ProjectRoom.fromMap(r)).toList();
          }
        }
      }
      
      // If no rooms in sample design, check alternate data paths
      if (rooms.isEmpty && response.success && response.data != null) {
        final data = response.data!;
        print('Sample design response structure: $data');
        
        // Try different data paths
        if (data['sampleDesign'] is Map) {
          final sampleData = data['sampleDesign'];
          if (sampleData['rooms'] is List) {
            rooms = (sampleData['rooms'] as List).map((r) => ProjectRoom.fromMap(r)).toList();
          }
        }
      }
      
      if (mounted) {
        setState(() {
          _rooms = rooms;
        });
      }
    } catch (e) {
      print('Error loading rooms: $e');
      if (mounted) {
        // Handle network errors gracefully
        if (e.toString().contains('SocketException') || e.toString().contains('Failed host lookup')) {
          ToastHelper.showError('Network error: Please check your internet connection');
        } else {
          ToastHelper.showError('Failed to load rooms: ${e.toString()}');
        }
      }
    }
  }

  Future<void> _addRoom() async {
    showDialog(
      context: context,
      builder: (context) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Add Room'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(hintText: 'Room name'),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (controller.text.isNotEmpty) {
                  final roomName = controller.text.trim();
                  if (_rooms.any((room) => room.roomName.toLowerCase() == roomName.toLowerCase())) {
                    ToastHelper.showError('Room "$roomName" already exists');
                    return;
                  }
                  
                  Navigator.pop(context);
                  final response = await SampleDesignService.createRoom(
                    projectId: widget.project.id,
                    roomName: roomName,
                  );
                  if (response.success) {
                    await _loadRooms();
                    ToastHelper.showSuccess('Room added');
                  } else {
                    ToastHelper.showError(response.message);
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isLoading = state is ProjectStageLoading;
        
        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.siteMeasurementCompleted;
          print('[SampleDesign] BLoC state - Site measurement completed: $canAccess');
        }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: Padding(
          padding: EdgeInsets.only(left: responsive.getSpacing(12)),
          child: BackButtonWidget(
            color: const Color(0xFF374151),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => SiteMeasurementPage(
                    project: widget.project,
                    organization: widget.organization,
                    userRole: widget.userRole,
                    prerequisitesCompleted: true,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: Icon(Icons.menu, color: const Color(0xFF374151), size: responsive.getIconSize(24)),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ],
        title: Row(
          children: [
            Icon(Icons.design_services, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
            SizedBox(width: responsive.getSpacing(12)),
            Text(
              'Sample Design Files',
              style: TextStyle(fontSize: responsive.getFontSize(18), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937)),
            ),
          ],
        ),
      ),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: SafeArea(
        child: isLoading || _loadingSiteMeasurementStatus
            ? Center(child: CircularProgressIndicator())
            : !canAccess
            ? _buildSiteMeasurementErrorBox(responsive)
            : SingleChildScrollView(
          padding: EdgeInsets.all(responsive.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Action Buttons
              BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
                builder: (context, stageState) {
                  bool isCompleted = false;
                  if (stageState is ProjectStageLoaded) {
                    isCompleted = stageState.stageState.sampleDesignCompleted;
                  }
                  
                  return Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: responsive.getButtonHeight(),
                          child: ElevatedButton.icon(
                            onPressed: !canAccess ? null : _addRoom,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !canAccess ? const Color(0xFFD1D5DB) : const Color(0xFF7C3AED),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            icon: Icon(Icons.add, size: responsive.getIconSize(18)),
                            label: Text('Add Room', style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w600, color: Colors.white)),
                          ),
                        ),
                      ),
                      const Spacer(),
                      Expanded(
                        child: SizedBox(
                          height: responsive.getButtonHeight(),
                          child: ElevatedButton.icon(
                            onPressed: !canAccess ? null : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ShortlistingPage(
                                    projectId: widget.project.id,
                                    organizationId: widget.organization.id,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: !canAccess ? const Color(0xFFD1D5DB) : const Color(0xFF10B981),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            icon: Icon(Icons.collections, size: responsive.getIconSize(18)),
                            label: Text('Shortlist', style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w600, color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: responsive.getSpacing(12)),
              BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
                builder: (context, stageState) {
                  final completedAt = _stageInfo?['completedAt'];
                  final isStageCompleted = completedAt != null;

                  return SizedBox(
                    width: double.infinity,
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: _submittingComplete ? null : (isStageCompleted ? () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => WorkScheduleOverviewPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                              sampleDesignCompleted: true,
                            ),
                          ),
                        );
                      } : () async {
                        if (_submittingComplete) return;
                        setState(() => _submittingComplete = true);

                        try {
                          final response = await SampleDesignService.markCompleted(projectId: widget.project.id);

                          // Accept both success and 400 (already completed) as valid
                          if (response.success || response.statusCode == 400) {
                            context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 3));
                            ToastHelper.showSuccess('Sample Design marked as complete');

                            // Navigate immediately without delays
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WorkScheduleOverviewPage(
                                  project: widget.project,
                                  organization: widget.organization,
                                  userRole: widget.userRole,
                                  sampleDesignCompleted: true,
                                ),
                              ),
                            );
                          } else {
                            ToastHelper.showError(response.message ?? 'Failed to complete stage');
                          }
                        } catch (e) {
                          final errorMessage = e is DioException 
                              ? ApiService.getDetailedErrorMessage(e)
                              : (e.toString().contains('Exception: ') 
                                  ? e.toString().replaceFirst('Exception: ', '') 
                                  : 'Error completing stage. Please try again.');
                          ToastHelper.showError(errorMessage);
                        } finally {
                          setState(() => _submittingComplete = false);
                        }
                      }),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isStageCompleted
                            ? const Color(0xFF059669)
                            : _submittingComplete
                                ? const Color(0xFFD1D5DB)
                                : canAccess
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: _submittingComplete
                          ? SizedBox(
                              width: responsive.getIconSize(18),
                              height: responsive.getIconSize(18),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                              size: responsive.getIconSize(20),
                            ),
                      label: Text(
                        _submittingComplete
                            ? 'Marking…'
                            : isStageCompleted
                                ? 'Completed ✓'
                                : 'Mark Complete',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(16),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: responsive.getSpacing(12)),
              ResetStageButton(
                canAccess: canAccess,
                onPressed: () async {
                  try {
                    final response = await StageResetService.resetSampleDesign(
                      projectId: widget.project.id,
                    );

                    if (response.success) {
                      context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 3));
                      ToastHelper.showSuccess('Sample Design stage reset successfully');
                    } else {
                      ToastHelper.showError('Failed to reset stage: ${response.message}');
                    }
                  } catch (e) {
                    ToastHelper.showError('Error resetting stage: ${e.toString()}');
                  }
                },
              ),
              SizedBox(height: responsive.getSpacing(16)),

              // Staff Member & Stage Timing
              StaffAssignmentWidget(
                project: widget.project,
                organization: widget.organization,
                userRole: widget.userRole,
                stageName: 'SampleDesignModel',
                assignedStaffId: _assignedStaffId,
                assignedStaffName: _assignedStaffName,
                onStaffAssigned: (staffId, staffName) {
                  setState(() {
                    _assignedStaffId = staffId;
                    _assignedStaffName = staffName;
                  });
                },
              ),
              SizedBox(height: responsive.getSpacing(16)),
             _buildStageTimings(responsive),
              SizedBox(height: responsive.getSpacing(16)),
              
              // Image Upload Gallery
              if (canAccess) ...[

                SizedBox(height: responsive.getSpacing(16)),
              ],

              if (!canAccess)
                _buildErrorBox(responsive)
              else
                BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
                  builder: (context, stageState) {
                    bool isCompleted = false;
                    if (stageState is ProjectStageLoaded) {
                      isCompleted = stageState.stageState.sampleDesignCompleted;
                    }
                    
                    if (_rooms.isEmpty && !isCompleted) {
                      return _buildEmptyState(responsive);
                    } else if (_rooms.isEmpty && isCompleted) {
                      return _buildCompletedEmptyState(responsive);
                    } else {
                      return Column(
                        children: [
                          _buildRoomsList(responsive, isCompleted),
                          if (isCompleted) ...[
                            SizedBox(height: responsive.getSpacing(16)),
                            _buildCompletionBanner(responsive),
                          ],
                        ],
                      );
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
      },
    );
  }

  Widget _buildStageTimings(ResponsiveHelper responsive) {
    final deadline = _timer != null && _timer!['deadLine'] != null 
        ? DateTime.parse(_timer!['deadLine']) 
        : DateTime.now().add(const Duration(days: 15));
    final remaining = deadline.difference(DateTime.now());
    final remainingText = remaining.isNegative ? 'Overdue' : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';
    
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
          SizedBox(height: responsive.getSpacing(16)),
          _buildTimingItem(responsive, Icons.play_circle, 'Started On', 
            _timer?['startedAt'] != null ? DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.parse(_timer!['startedAt'])) : 'Not Started', 0xFF3B82F6),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(responsive, Icons.check_circle, 'Completed On', 
            'In Progress', 0xFF10B981),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(responsive, Icons.calendar_today, 'Deadline', 
            DateFormat('dd MMM yyyy, hh:mm a').format(deadline), 0xFFA855F7),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(responsive, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
        ],
      ),
    );
  }

  Widget _buildTimingItem(ResponsiveHelper responsive, IconData icon, String label, String value, int colorValue) {
    Color color = Color(colorValue);
    bool showEditButton = (label == 'Deadline') && _formId != null;

    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
                  if (showEditButton) ...[
                    SizedBox(width: responsive.getSpacing(8)),
                    GestureDetector(
                      onTap: _editDeadline,
                      child: Icon(Icons.edit, size: responsive.getIconSize(14), color: const Color(0xFF3B82F6)),
                    ),
                  ],
                ],
              ),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w500, color: const Color(0xFF6B7280))),
            ],
          ),
        ),
      ],
    );
  }
  Future<void> _editDeadline() async {


    // Use the site measurement _id from the response as formId
    final stageId = _formId ?? _siteMeasurements?['_id'];
    print('  Final stageId: $stageId');

    if (stageId == null) {
      ToastHelper.showError('Site measurement ID not available. Please refresh the page.');
      return;
    }

    final currentDeadline = _siteTimer != null && _siteTimer!['deadLine'] != null
        ? DateTime.parse(_siteTimer!['deadLine'])
        : DateTime.now().add(const Duration(days: 15));

    final now = DateTime.now();
    DateTime selectedDateTime = currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Deadline'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Deadline: ${currentDeadline.toString().substring(0, 16)}'),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  Text('Selected: ${selectedDateTime.toString().substring(0, 16)}'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime.isBefore(now) ? now : selectedDateTime,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                    child: const Text('Select Date & Time'),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                print('📅 Making API call with:');
                print('  Project ID: ${widget.project.id}');
                print('  Stage ID: $stageId');
                print('  New Deadline: $selectedDateTime');

                final response = await SiteMeasurementService.updateSiteMeasurementDeadline(
                  projectId: widget.project.id,
                  formId: stageId,
                  deadLine: selectedDateTime,
                );

                if (response.success) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                  // Add small delay to ensure backend is updated
                  await Future.delayed(Duration(milliseconds: 500));
                  await _loadingStageInfo;
                  // Force UI rebuild
                  setState(() {});
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                ToastHelper.showError('Failed to update deadline');
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }





  Widget _buildErrorBox(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: const Color(0xFFDC2626), size: responsive.getIconSize(24)),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Error Occurred', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFFDC2626))),
                SizedBox(height: responsive.getSpacing(2)),
                Text('Site measurement not completed', style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFFA5161D))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(60)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.home_outlined, size: responsive.getIconSize(60), color: const Color(0xFFB3E5FC)),
            SizedBox(height: responsive.getSpacing(16)),
            Text(
              'No Rooms Added Yet',
              style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937)),
            ),
            SizedBox(height: responsive.getSpacing(8)),
            Text(
              'Start by adding a room to upload design files',
              style: TextStyle(fontSize: responsive.getFontSize(13), color: const Color(0xFF6B7280)),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            ElevatedButton.icon(
              onPressed: _addRoom,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              icon: Icon(Icons.add, size: responsive.getIconSize(18)),
              label: Text('Add Your First Room', style: TextStyle(fontSize: responsive.getFontSize(13), fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomsList(ResponsiveHelper responsive, bool isCompleted) {
    return Column(
      children: _rooms.map((room) => _buildRoomCard(room, responsive, isCompleted)).toList(),
    );
  }

  Widget _buildRoomCard(ProjectRoom room, ResponsiveHelper responsive, bool isCompleted) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isCompleted ? const Color(0xFF10B981) : const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        leading: Container(
          width: responsive.getIconContainerSize(40),
          height: responsive.getIconContainerSize(40),
          decoration: BoxDecoration(
            color: isCompleted ? const Color(0xFFF0FDF4) : const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.door_sliding,
            color: isCompleted ? const Color(0xFF10B981) : const Color(0xFF2563EB),
            size: responsive.getIconSize(20),
          ),
        ),
        title: Text(
          room.roomName,
          style: TextStyle(
            fontSize: responsive.getFontSize(16),
            fontWeight: FontWeight.w600,
            color: isCompleted ? const Color(0xFF10B981) : const Color(0xFF1F2937),
          ),
        ),
        subtitle: Text(
          '${room.files.length} files uploaded',
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            color: const Color(0xFF6B7280),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isCompleted)
              Icon(Icons.check_circle, color: const Color(0xFF10B981), size: responsive.getIconSize(20))
            else
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red, size: responsive.getIconSize(20)),
                onPressed: () => _showDeleteConfirmation(room),
              ),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            child: Column(
              children: [
                // Sample Design File Upload Widget
                SampleDesignFileUpload(
                  projectId: widget.project.id,
                  roomName: room.roomName,
                  initialFiles: room.files,
                  onFilesUpdated: (files) => _updateRoomFiles(room, files),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(ProjectRoom room) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Room'),
        content: Text('Are you sure you want to delete "${room.roomName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteRoom(room);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRoom(ProjectRoom room) async {
    final response = await SampleDesignService.deleteRoom(
      projectId: widget.project.id,
      roomId: room.id,
    );
    
    if (response.success) {
      await _loadRooms();
      ToastHelper.showSuccess('Room deleted');
    } else {
      ToastHelper.showError(response.message);
    }
  }

  void _updateRoomFiles(ProjectRoom room, List<UploadedFile> files) {
    final roomIndex = _rooms.indexWhere((r) => r.id == room.id);
    if (roomIndex != -1) {
      if (mounted) {
        setState(() {
          _rooms[roomIndex] = ProjectRoom(
            id: room.id,
            roomName: room.roomName,
            items: room.items,
            files: files,
            createdAt: room.createdAt,
          );
        });
      }
    }
  }
  
  Widget _buildCompletedEmptyState(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(60)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.check_circle, size: responsive.getIconSize(60), color: const Color(0xFF10B981)),
            SizedBox(height: responsive.getSpacing(16)),
            Text(
              'Stage Completed',
              style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: const Color(0xFF10B981)),
            ),
            SizedBox(height: responsive.getSpacing(8)),
            Text(
              'Sample Design stage has been marked as complete',
              style: TextStyle(fontSize: responsive.getFontSize(13), color: const Color(0xFF6B7280)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionBanner(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF10B981)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: const Color(0xFF10B981), size: responsive.getIconSize(24)),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stage Completed',
                  style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFF10B981)),
                ),
                SizedBox(height: responsive.getSpacing(2)),
                Text(
                  'You can still add more rooms if needed',
                  style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFF059669)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSiteMeasurementErrorBox(ResponsiveHelper responsive) {
    return StageErrorBox(
      title: 'Site Measurement Not Completed',
      message: 'Site measurement must be completed before starting sample design.',
      icon: Icons.straighten_outlined,
      actionText: 'Back to Site Measurement',
      onActionPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SiteMeasurementPage(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole,
              prerequisitesCompleted: true,
            ),
          ),
        );
      },
    );
  }
}
