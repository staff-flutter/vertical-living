import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/project/sample_design_file_page.dart';
import 'package:vertical_living/widgets/add_site_details_dialog.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'client_requirments.dart';
import 'package:vertical_living/widgets/site_measurements_display.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/project_progress_bar.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/services/stage/stage_reset_service.dart';
import 'package:vertical_living/services/stage/stage_management_service.dart';
import 'package:vertical_living/utils/reset_helper.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_completion_button.dart';
import 'package:vertical_living/widgets/stage_error_box.dart';
import 'package:vertical_living/widgets/reset_stage_button.dart';
import 'package:vertical_living/widgets/stage_timings_widget.dart';

import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/widgets/file_upload_widget.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'dart:io';
import 'dart:async';


class SiteMeasurementPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool prerequisitesCompleted;

  const SiteMeasurementPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.prerequisitesCompleted = false,
  }) : super(key: key);

  @override
  State<SiteMeasurementPage> createState() => _SiteMeasurementPageState();
}

class _SiteMeasurementPageState extends State<SiteMeasurementPage> {


  Map<String, dynamic>? _siteMeasurements;
  List<ProjectRoom> _rooms = [];
  List<UploadedFile> _commonFiles = [];
  String? _formId;
  Map<String, dynamic>? _siteTimer;
  DateTime? _siteCompletedAt;
  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;
  bool _submittingComplete = false;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    // Force fresh data load to bypass cache
    _loadStageInfoFresh();
    _loadAllData();
  }
  
  Future<void> _loadStageInfoFresh() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
      if (mounted && response.success && response.data != null) {
        setState(() {
          _stageInfo = response.data;
          _loadingStageInfo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingStageInfo = false);
      }
    }
  }
  
  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
      if (mounted && response.success && response.data != null) {
        setState(() {
          _stageInfo = response.data;
          _loadingStageInfo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingStageInfo = false);
      }
    }
  }

  Future<void> _loadAllData() async {
    await Future.wait([
      _loadSiteMeasurement(),
      _loadRooms(),
      _loadCommonFiles(),
      _loadTimerData(),
    ]);
  }

  Future<void> _loadSiteMeasurement() async {
    print('🔄 [LoadSiteMeasurement] Starting load...');
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
      print('📥 [LoadSiteMeasurement] API Response:');
      print('📥 [LoadSiteMeasurement] Success: ${response.success}');
      print('📥 [LoadSiteMeasurement] Data: ${response.data}');
      print('📥 [LoadSiteMeasurement] Data Type: ${response.data.runtimeType}');
      
      if (mounted) {
        setState(() {
          if (response.success && response.data != null && response.data is Map) {
            print('✅ [LoadSiteMeasurement] Setting _siteMeasurements');
            _siteMeasurements = response.data;
            
            // Get site measurement completion time if available
            print('🕰️ [LoadSiteMeasurement] Processing completedAt...');
            final completedAtStr = response.data!['completedAt']?.toString();
            _siteCompletedAt = completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;
            print('🕰️ [LoadSiteMeasurement] Completed at: $_siteCompletedAt');
            
            // Load assigned staff information
            print('👥 [LoadSiteMeasurement] Processing assignedTo...');
            final assignedTo = response.data!['assignedTo'];
            print('👥 [LoadSiteMeasurement] AssignedTo: $assignedTo (${assignedTo.runtimeType})');
            if (assignedTo is Map<String, dynamic>) {
              _assignedStaffId = assignedTo['_id']?.toString();
              _assignedStaffName = assignedTo['staffName']?.toString();
              print('👥 [LoadSiteMeasurement] Staff ID: $_assignedStaffId, Name: $_assignedStaffName');
            }
          } else {
            print('⚠️ [LoadSiteMeasurement] No valid data, clearing state');
            _siteMeasurements = null;
            _siteCompletedAt = null;
            _assignedStaffId = null;
            _assignedStaffName = null;
          }
        });
      }
    } catch (e, stackTrace) {
      print('💥 [LoadSiteMeasurement] Exception:');
      print('💥 [LoadSiteMeasurement] Error: $e');
      print('💥 [LoadSiteMeasurement] Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _siteMeasurements = null;
          _siteCompletedAt = null;
        });
      }
    }
  }

  Future<void> _loadTimerData() async {
    try {
      // Try to get timer data from site measurement itself, not client requirements
      final response = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
      print('🔄 Site measurement timer response: ${response.data}');
      
      if (mounted && response.success && response.data != null) {
        setState(() {
          // Look for timer in site measurement data
          _siteTimer = response.data!['timer'] as Map<String, dynamic>?;
        });
        print('✅ Updated _siteTimer from site measurement: $_siteTimer');
      }
    } catch (e) {
      print('Site measurement timer loading failed: $e');
    }
  }

  Future<void> _loadRooms() async {
    try {
      print('Loading rooms...');
      
      // First try to get rooms from site measurement
      final siteResponse = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
      List<ProjectRoom> rooms = [];
      String? formId;
      
      if (siteResponse.success && siteResponse.data != null) {
        final roomsData = siteResponse.data!['rooms'];
        if (roomsData is List && roomsData.isNotEmpty) {
          for (var roomData in roomsData) {
            try {
              if (roomData is Map) {
                final room = ProjectRoom.fromMap(Map<String, dynamic>.from(roomData));
                rooms.add(room);
              }
            } catch (e) {
              print('Error parsing room: $e');
            }
          }
        }
      }
      
      // Always check requirement form for rooms to display
      final reqResponse = await RequirementFormService.getRequirementForm(projectId: widget.project.id);
      if (reqResponse.success && reqResponse.data != null) {
        final reqRooms = reqResponse.data!['rooms'] as List?;
        if (reqRooms != null && reqRooms.isNotEmpty) {
          print('Found ${reqRooms.length} rooms in requirement form');
          
          // If no rooms in site measurement, create them
          if (rooms.isEmpty) {
            for (var roomData in reqRooms) {
              try {
                if (roomData is Map) {
                  final roomName = roomData['roomName'] ?? 'Unknown Room';
                  await SiteMeasurementService.createRoom(
                    projectId: widget.project.id,
                    name: roomName,
                    length: 0.0,
                    breadth: 0.0,
                    height: 0.0,
                  );
                }
              } catch (e) {
                print('Error creating room: $e');
              }
            }
            
            // Reload after creating rooms
            await Future.delayed(Duration(milliseconds: 1000));
            final retryResponse = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);
            if (retryResponse.success && retryResponse.data != null) {
              final roomsData = retryResponse.data!['rooms'];
              if (roomsData is List) {
                rooms.clear();
                for (var roomData in roomsData) {
                  try {
                    if (roomData is Map) {
                      final room = ProjectRoom.fromMap(Map<String, dynamic>.from(roomData));
                      rooms.add(room);
                    }
                  } catch (e) {
                    print('Error parsing room: $e');
                  }
                }
              }
            }
          } else {
            // Display existing rooms from site measurement
            print('Using existing ${rooms.length} rooms from site measurement');
          }
        }
      }
      
      // Get form ID from site measurement response
      if (siteResponse.success && siteResponse.data != null) {
        formId = siteResponse.data!['_id'] as String?;
      }
      
      if (mounted) {
        setState(() {
          _rooms = rooms;
          _formId = formId;
        });
        print('Loaded ${rooms.length} rooms');
        if (rooms.isEmpty) {
          print('Still no rooms found. Response data structure: ${siteResponse.data}');
        }
      }
    } catch (e) {
      print('Error loading rooms: $e');
    }
  }

  Future<void> _loadCommonFiles() async {
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );
      
      if (response.success && response.data != null) {
        final formData = response.data!;
        final uploadsData = formData['uploads'];
        final commonFiles = <UploadedFile>[];
        if (uploadsData is List) {
          for (var item in uploadsData) {
            if (item is Map<String, dynamic>) {
              try {
                commonFiles.add(UploadedFile.fromMap(item));
              } catch (e) {
                print('Error parsing upload file: $e');
              }
            }
          }
        }
        if (mounted) {
          setState(() => _commonFiles = commonFiles);
        }
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _refreshAllData() async {
    await Future.wait([
      _loadSiteMeasurement(),
      _loadRooms(),
      _loadCommonFiles(),
    ]);
  }


  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = true;
        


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
                  builder: (context) => ClientRequirementPage(
                    project: widget.project,
                    organization: widget.organization,
                    userRole: widget.userRole,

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
            Icon(Icons.straighten, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
            SizedBox(width: responsive.getSpacing(12)),
            Text(
              'Site Measurement',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                // Action Buttons
                BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
                  builder: (context, stageState) {
                    bool isCompleted = false;
                    if (stageState is ProjectStageLoaded) {
                      isCompleted = stageState.stageState.siteMeasurementCompleted;
                    }
                    
                    // Use ONLY fresh API data for button state, ignore cached bloc state
                    final timer = _stageInfo?['timer'] as Map<String, dynamic>?;
                    final apiCompletedAt = timer?['completedAt'];
                    final apiStatus = _stageInfo?['status'];
                    final isStageCompleted = apiCompletedAt != null || apiStatus == 'completed';
                    
                    print('🔍 [SiteMeasurement] Button state debug:');
                    print('🔍 [SiteMeasurement] isCompleted (from bloc - IGNORED): $isCompleted');
                    print('🔍 [SiteMeasurement] apiCompletedAt: $apiCompletedAt');
                    print('🔍 [SiteMeasurement] apiStatus: $apiStatus');
                    print('🔍 [SiteMeasurement] isStageCompleted (API-only): $isStageCompleted');

                    return SizedBox(
                      width: double.infinity,
                      height: responsive.getButtonHeight(),
                      child: ElevatedButton(
                        onPressed: _submittingComplete ? null : (isStageCompleted ? () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SampleDesignFilesPage(
                                project: widget.project,
                                organization: widget.organization,
                                userRole: widget.userRole,
                                siteMeasurementCompleted: true,
                              ),
                            ),
                          );
                        } : () async {
                          if (_submittingComplete) return;
                          setState(() => _submittingComplete = true);

                          try {
                            final response = await SiteMeasurementService.completeSiteMeasurement(projectId: widget.project.id);

                            if (response.success) {
                              context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 2));

                              await _loadStageInfo();
                              ToastHelper.showSuccess('Site Measurement marked as complete');

                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SampleDesignFilesPage(
                                    project: widget.project,
                                    organization: widget.organization,
                                    userRole: widget.userRole,
                                    siteMeasurementCompleted: true,
                                    ),
                                  ),
                                );
                              } else {
                                ToastHelper.showError(response.message);
                              }
                            } catch (e) {
                              ToastHelper.showError('Failed to complete site measurement: ${e.toString()}');
                            } finally {
                              setState(() => _submittingComplete = false);
                            }
                        }),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _submittingComplete
                              ? const Color(0xFFD1D5DB)
                              : isStageCompleted
                                  ? const Color(0xFF059669)
                                  : const Color(0xFF10B981),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                              size: responsive.getIconSize(20),
                            ),
                            SizedBox(width: responsive.getSpacing(8)),
                            Text(
                              isStageCompleted
                                  ? 'Completed ✓'
                                  : 'Mark Complete',
                              style: TextStyle(
                                fontSize: responsive.getFontSize(16),
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: responsive.getSpacing(12)),
                ResetStageButton(
                  canAccess: canAccess,
                  onPressed: () async {
                    final success = await ResetHelper.resetWithConfirmation(
                      context,
                      widget.project.id,
                      2,
                      'Site Measurement',
                    );
                    
                    if (success) {
                      context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 2));
                      setState(() {
                        _siteMeasurements = null;
                        _commonFiles = [];
                        _rooms = [];
                      });
                      await _loadAllData();
                    }
                  },
                ),
                SizedBox(height: responsive.getSpacing(12)),
                SizedBox(
                  width: double.infinity,
                  height: responsive.getButtonHeight(),
                  child: ElevatedButton.icon(
                    onPressed: !canAccess ? null : () => ToastHelper.showSuccess('Shared'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: !canAccess ? const Color(0xFFD1D5DB) : const Color(0xFF10B981),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: Icon(Icons.share, size: responsive.getIconSize(20)),
                    label: Text(
                      'Share Doc',
                      style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(16)),

                // Error State
                if (!canAccess)
                  _buildErrorBox(responsive, 'Previous stages not completed', 'Please complete prerequisites and client requirements first')
                else
                  Column(
                    children: [

                      StageTimingsWidget(
                        responsive: responsive,
                        timer: _siteTimer,
                        stageInfo: _stageInfo,
                        formId: _formId,
                        onDeadlineEdit: _editDeadline,
                      ),
                      SizedBox(height: responsive.getSpacing(16)),
                      _buildStaffMember(responsive),
                      SizedBox(height: responsive.getSpacing(16)),

                      FileUploadWidget(
                        key: const ValueKey('site_measurement_files'),
                        projectId: widget.project.id,
                        formId: _formId,
                        sectionName: 'site_measurement',
                        initialFiles: _commonFiles,
                        onFilesUpdated: (files) {
                          setState(() => _commonFiles = files);
                        },
                        title: 'Site Measurement Files',
                      ),
                      SizedBox(height: responsive.getSpacing(20)),

                      // Site Details Section
                      Container(
                        key: ValueKey('site_details_${_siteMeasurements?.hashCode ?? 'null'}'),
                        child: _buildSiteDetailsSection(responsive),
                      ),
                      SizedBox(height: responsive.getSpacing(20)),

                      // Room Measurements Section
                      _buildRoomMeasurementsSection(responsive),
                      SizedBox(height: responsive.getSpacing(40)),
                    ],
                  ),
                  ],
                ),
              ),
            ),
          ),
          if (_submittingComplete)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(responsive.getSpacing(24)),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: const Color(0xFF10B981),
                      ),
                      SizedBox(height: responsive.getSpacing(16)),
                      Text(
                        'Marking as Complete...',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(16),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
      },
    );
  }

  Widget _buildErrorBox(ResponsiveHelper responsive, String title, String message) {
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
                Text(title, style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFFDC2626))),
                SizedBox(height: responsive.getSpacing(2)),
                Text(message, style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFFA5161D))),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildStaffMember(ResponsiveHelper responsive) {
    return StaffAssignmentWidget(
      project: widget.project,
      organization: widget.organization,
      userRole: widget.userRole,
      stageName: 'SiteMeasurementModel',
      assignedStaffId: _assignedStaffId,
      assignedStaffName: _assignedStaffName,
      onStaffAssigned: (staffId, staffName) {
        setState(() {
          _assignedStaffId = staffId;
          _assignedStaffName = staffName;
        });
      },
    );
  }









  Widget _buildSiteDetailsSection(ResponsiveHelper responsive) {
    void _editSiteDetailsDialog() {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AddSiteDetailsDialog(
          projectId: widget.project.id,
          // pass current values to prefill (see step 3)
          initialData: _siteMeasurements,
          onSaved: (siteMeasurements) {
            setState(() => _siteMeasurements = siteMeasurements);
            ToastHelper.showSuccess('Site details updated!');
          },
        ),
      );
    }

    void _confirmDeleteSiteDetails() {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Delete Site Details'),
          content: const Text('Are you sure you want to delete the saved site measurements?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _siteMeasurements = null);
                ToastHelper.showSuccess('Site details deleted');
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    }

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Site Details', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
              ElevatedButton.icon(
                onPressed: _openAddSiteDetailsDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                icon: Icon(Icons.add, size: responsive.getIconSize(18)),
                label: Text('Add Details', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),

          if (_siteMeasurements == null)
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
                  'No site details added yet.',
                  style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF)),
                ),
              ),
            )
          else
            SiteMeasurementsDisplay(
              siteMeasurements: _siteMeasurements!,
              onEdit: _editSiteDetailsDialog,
              onDelete: _confirmDeleteSiteDetails,
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(ResponsiveHelper responsive, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: responsive.getSpacing(120),
            child: Text(label, style: TextStyle(fontSize: responsive.getFontSize(12), fontWeight: FontWeight.w600, color: const Color(0xFF6B7280))),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: responsive.getFontSize(12), color: const Color(0xFF1F2937))),
          ),
        ],
      ),
    );
  }

  void _openAddSiteDetailsDialog() {
    print('📝 [SiteMeasurement] Opening Add Site Details Dialog');
    print('📝 [SiteMeasurement] Project ID: ${widget.project.id}');
    print('📝 [SiteMeasurement] Current _siteMeasurements: $_siteMeasurements');
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AddSiteDetailsDialog(
        projectId: widget.project.id,
        onSaved: (siteMeasurements) {
          print('💾 [SiteMeasurement] onSaved callback triggered');
          print('💾 [SiteMeasurement] Received data: $siteMeasurements');
          print('💾 [SiteMeasurement] Data type: ${siteMeasurements.runtimeType}');
          
          try {
            setState(() => _siteMeasurements = siteMeasurements);
            print('✅ [SiteMeasurement] State updated successfully');
            ToastHelper.showSuccess('Site details saved!');
          } catch (e, stackTrace) {
            print('💥 [SiteMeasurement] Error in onSaved callback:');
            print('💥 [SiteMeasurement] Error: $e');
            print('💥 [SiteMeasurement] Stack trace: $stackTrace');
            ToastHelper.showError('Error updating UI: ${e.toString()}');
          }
        },
      ),
    );
  }




  Widget _buildRoomMeasurementsSection(ResponsiveHelper responsive) {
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
              Icon(Icons.meeting_room, color: const Color(0xFF2563EB), size: responsive.getIconSize(20)),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: Text('Room Measurements', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddRoomDialog(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  padding: EdgeInsets.symmetric(horizontal: responsive.getSpacing(8), vertical: responsive.getSpacing(4)),
                ),
                icon: Icon(Icons.add, size: responsive.getIconSize(14)),
                label: Text('Add', style: TextStyle(fontSize: responsive.getFontSize(12))),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          if (_rooms.isEmpty)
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
                  'No rooms added yet. Click "Add Room" to create one.',
                  style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF)),
                ),
              ),
            )
          else
            ...(_rooms.map((room) => _buildRoomMeasurementCard(room, responsive)).toList()),
        ],
      ),
    );
  }

  Widget _buildRoomMeasurementCard(ProjectRoom room, ResponsiveHelper responsive) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ExpansionTile(
        leading: Container(
          width: responsive.getIconContainerSize(40),
          height: responsive.getIconContainerSize(40),
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.door_sliding,
            color: const Color(0xFF2563EB),
            size: responsive.getIconSize(20),
          ),
        ),
        title: Text(
          room.roomName,
          style: TextStyle(
            fontSize: responsive.getFontSize(14),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1F2937),
          ),
        ),
        subtitle: Text(
          '${room.files.length} files',
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            color: const Color(0xFF6B7280),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () => _showEditRoomDialog(room),
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(8)),
                child: Icon(Icons.edit, color: const Color(0xFF2563EB), size: responsive.getIconSize(16)),
              ),
            ),
            GestureDetector(
              onTap: () => _deleteRoom(room),
              child: Padding(
                padding: EdgeInsets.all(responsive.getSpacing(8)),
                child: Icon(Icons.delete, color: Colors.red, size: responsive.getIconSize(16)),
              ),
            ),
            Icon(Icons.expand_more, size: responsive.getIconSize(16)),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            child: Column(
              children: [
                // Room File Upload Section - Use site measurement room upload
                _buildRoomFileUpload(room, responsive),
                SizedBox(height: responsive.getSpacing(12)),
                // Site Dimensions Section
                _buildSiteDimensionsSection(room, responsive),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomImagesSection(ProjectRoom room, ResponsiveHelper responsive) {
    final images = room.files.where((f) => f.fileType.toLowerCase().contains('image')).toList();
    
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.image, color: const Color(0xFF10B981), size: responsive.getIconSize(20)),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Room Images (${images.length})',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          if (images.isEmpty)
            Text(
              'No images uploaded yet',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF9CA3AF),
              ),
            )
          else
            ...images.map((file) => Container(
              margin: EdgeInsets.only(bottom: responsive.getSpacing(4)),
              padding: EdgeInsets.all(responsive.getSpacing(8)),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(Icons.image, color: const Color(0xFF10B981), size: responsive.getIconSize(16)),
                  SizedBox(width: responsive.getSpacing(8)),
                  Expanded(
                    child: Text(
                      file.fileName,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF1F2937),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  Widget _buildSiteDimensionsSection(ProjectRoom room, ResponsiveHelper responsive) {
    final area = (room.length ?? 0) * (room.breadth ?? 0);
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.straighten, color: const Color(0xFF8B5CF6), size: responsive.getIconSize(20)),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Room Dimensions',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          Row(
            children: [
              Expanded(
                child: _buildDimensionField('Length', '${room.length ?? 0} ft', responsive),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: _buildDimensionField('Breadth', '${room.breadth ?? 0} ft', responsive),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: _buildDimensionField('Height', '${room.height ?? 0} ft', responsive),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          Container(
            padding: EdgeInsets.all(responsive.getSpacing(8)),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F9FF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Calculated Area: ${area.toStringAsFixed(2)} sq ft',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0369A1),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDimensionField(String label, String value, ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            fontWeight: FontWeight.w500,
            color: const Color(0xFF6B7280),
          ),
        ),
        SizedBox(height: responsive.getSpacing(4)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.getSpacing(8),
            vertical: responsive.getSpacing(6),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: responsive.getFontSize(12),
              color: const Color(0xFF1F2937),
            ),
          ),
        ),
      ],
    );
  }



  void _addRoomDimensions(ProjectRoom room) {
    // Show dialog to add room dimensions
    ToastHelper.showInfo('Room dimensions feature coming soon');
  }

  Widget _buildRoomFileUpload(ProjectRoom room, ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.upload_file, color: const Color(0xFF2563EB), size: responsive.getIconSize(20)),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                '${room.roomName} Files (${room.files.length})',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),

            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          if (room.files.isEmpty)
            Text(
              'No files available',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF9CA3AF),
              ),
            )
          else
            ...room.files.map((file) => Container(
              margin: EdgeInsets.only(bottom: responsive.getSpacing(4)),
              padding: EdgeInsets.all(responsive.getSpacing(8)),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  Icon(Icons.attach_file, size: responsive.getIconSize(16)),
                  SizedBox(width: responsive.getSpacing(8)),
                  Expanded(
                    child: Text(
                      file.fileName,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFF1F2937),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            )).toList(),
        ],
      ),
    );
  }

  Future<void> _deleteRoomFile(ProjectRoom room, UploadedFile file) async {
    try {
      final response = await SiteMeasurementService.deleteRoomFile(
        projectId: widget.project.id,
        roomId: room.id,
        uploadId: file.id,
      );
      
      if (response.success) {
        await _loadRooms();
        ToastHelper.showSuccess('File deleted successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Error deleting file: ${e.toString()}');
    }
  }

  void _showAddRoomDialog() {
    final nameController = TextEditingController();
    final lengthController = TextEditingController();
    final breadthController = TextEditingController();
    final heightController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Room'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Room Name'),
            ),
            TextField(
              controller: lengthController,
              decoration: const InputDecoration(labelText: 'Length (ft)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: breadthController,
              decoration: const InputDecoration(labelText: 'Breadth (ft)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: heightController,
              decoration: const InputDecoration(labelText: 'Height (ft)'),
              keyboardType: TextInputType.number,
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
              if (nameController.text.isNotEmpty) {
                Navigator.pop(ctx);
                await _createRoom(
                  nameController.text,
                  double.tryParse(lengthController.text) ?? 0,
                  double.tryParse(breadthController.text) ?? 0,
                  double.tryParse(heightController.text) ?? 0,
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditRoomDialog(ProjectRoom room) {
    final nameController = TextEditingController(text: room.roomName);
    final lengthController = TextEditingController(text: room.length?.toString() ?? '');
    final breadthController = TextEditingController(text: room.breadth?.toString() ?? '');
    final heightController = TextEditingController(text: room.height?.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Room'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Room Name'),
            ),
            TextField(
              controller: lengthController,
              decoration: const InputDecoration(labelText: 'Length (ft)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: breadthController,
              decoration: const InputDecoration(labelText: 'Breadth (ft)'),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: heightController,
              decoration: const InputDecoration(labelText: 'Height (ft)'),
              keyboardType: TextInputType.number,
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
              if (nameController.text.isNotEmpty) {
                Navigator.pop(ctx);
                await _updateRoom(
                  room.id,
                  nameController.text,
                  double.tryParse(lengthController.text) ?? 0,
                  double.tryParse(breadthController.text) ?? 0,
                  double.tryParse(heightController.text) ?? 0,
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _createRoom(String name, double length, double breadth, double height) async {
    try {
      final response = await SiteMeasurementService.createRoom(
        projectId: widget.project.id,
        name: name,
        length: length,
        breadth: breadth,
        height: height,
      );

      if (response.success) {
        await _loadAllData();
        ToastHelper.showSuccess('Room created successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Error creating room: ${e.toString()}');
    }
  }

  Future<void> _updateRoom(String roomId, String name, double length, double breadth, double height) async {
    try {
      final response = await SiteMeasurementService.updateRoomMeasurement(
        projectId: widget.project.id,
        roomId: roomId,
        name: name,
        length: length,
        breadth: breadth,
        height: height,
      );

      if (response.success) {
        await _loadAllData();
        ToastHelper.showSuccess('Room updated successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      final errorMessage = e is DioException 
          ? ApiService.getDetailedErrorMessage(e)
          : (e.toString().contains('Exception: ') 
              ? e.toString().replaceFirst('Exception: ', '') 
              : 'Error updating room. Please try again.');
      ToastHelper.showError(errorMessage);
    }
  }

  Future<void> _deleteRoom(ProjectRoom room) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Room'),
        content: Text('Are you sure you want to delete "${room.roomName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                print('Starting delete for room: ${room.id} - ${room.roomName}');
                print('Current rooms count: ${_rooms.length}');
                
                final response = await SiteMeasurementService.deleteRoom(
                  projectId: widget.project.id,
                  roomId: room.id,
                );

                print('Delete response success: ${response.success}');
                print('Delete response data: ${response.data}');

                if (response.success) {
                  await _loadAllData();
                  ToastHelper.showSuccess('Room deleted successfully');
                } else {
                  print('Delete failed: ${response.message}');
                  ToastHelper.showError('Failed to delete room: ${response.message}');
                }
              } catch (e) {
                print('Delete room exception: $e');
                final errorMessage = e is DioException 
                    ? ApiService.getDetailedErrorMessage(e)
                    : (e.toString().contains('Exception: ') 
                        ? e.toString().replaceFirst('Exception: ', '') 
                        : 'Error deleting room. Please try again.');
                ToastHelper.showError(errorMessage);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }



  void _showImageCategoryDialog(ProjectRoom room, UploadedFile file) {
    final categoryController = TextEditingController(text: file.fileName.split('.').first);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Image Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('File: ${file.fileName}'),
            SizedBox(height: 16),
            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                hintText: 'e.g., kitchen-1, bedroom-2',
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
              if (categoryController.text.isNotEmpty) {
                Navigator.pop(ctx);
                await _updateImageCategory(room, file, categoryController.text);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateImageCategory(ProjectRoom room, UploadedFile file, String categoryName) async {
    try {
      final response = await SiteMeasurementService.updateImageCategory(
        projectId: widget.project.id,
        roomId: room.id,
        uploadId: file.id,
        categoryName: categoryName,
      );

      if (response.success) {
        await _loadRooms();
        ToastHelper.showSuccess('Image category updated successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Error updating category: ${e.toString()}');
    }
  }

  Future<void> _editDeadline() async {
    print('🔍 Debug deadline edit:');
    print('  _formId: $_formId');
    print('  _siteMeasurements: $_siteMeasurements');
    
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
                  await _loadTimerData();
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
}