import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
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
import 'package:vertical_living/widgets/stage_timing_widget.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/utils/reset_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_completion_button.dart';
import 'package:vertical_living/widgets/stage_error_box.dart';
import 'package:vertical_living/widgets/reset_stage_button.dart';
import 'package:vertical_living/widgets/stage_timings_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';

import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/widgets/file_upload_widget.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'dart:io';
import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';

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

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadStageInfo();
    _loadAllData();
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

  Future<void> _openPdf(String url) async {
    try {

      final uri = Uri.parse(url);

      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) {
          ToastHelper.showSuccess('PDF opened');
        } else {
          ToastHelper.showError('Failed to open PDF');
        }
      } else {
        ToastHelper.showError('Cannot open PDF - no app available');
      }
    } catch (e) {

      ToastHelper.showError('Failed to open PDF: ${e.toString()}');
    }
  }// =
  Future<void> _loadSiteMeasurement() async {
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(projectId: widget.project.id);

      if (mounted) {
        setState(() {
          if (response.success && response.data != null && response.data!.isNotEmpty) {
            _siteMeasurements = response.data;
            // Get site measurement completion time if available
            final completedAtStr = response.data!['completedAt'] as String?;
            _siteCompletedAt = completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;

            // Load assigned staff information
            final assignedTo = response.data!['assignedTo'] as Map<String, dynamic>?;
            if (assignedTo != null) {
              _assignedStaffId = assignedTo['_id'] as String?;
              _assignedStaffName = assignedTo['staffName'] as String?;
            }
          } else {
            _siteMeasurements = null;
            _siteCompletedAt = null;
            _assignedStaffId = null;
            _assignedStaffName = null;
          }
        });
      }
    } catch (e) {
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
      final response = await RequirementFormService.getRequirementForm(projectId: widget.project.id);

      if (mounted && response.success && response.data != null) {
        setState(() {
          _siteTimer = response.data!['timer'] as Map<String, dynamic>?;
        });

      }
    } catch (e) {

    }
  }

  Future<void> _loadRooms() async {
    try {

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

            }
          }
        }
      }

      // Always check requirement form for rooms to display
      final reqResponse = await RequirementFormService.getRequirementForm(projectId: widget.project.id);
      if (reqResponse.success && reqResponse.data != null) {
        final reqRooms = reqResponse.data!['rooms'] as List?;
        if (reqRooms != null && reqRooms.isNotEmpty) {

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

                  }
                }
              }
            }
          } else {
            // Display existing rooms from site measurement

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

        if (rooms.isEmpty) {

        }
      }
    } catch (e) {

    }
  }

  Future<void> _loadCommonFiles() async {
    try {
      final response = await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );

      if (response.success && response.data != null) {
        final formData = response.data!;
        final commonFiles = ((formData['uploads'] as List?) ?? [])
            .whereType<Map>()
            .map((f) => UploadedFile.fromMap(Map<String, dynamic>.from(f)))
            .toList();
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

  Widget _buildActionButtons(ResponsiveHelper responsive, bool canAccess) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isCompleted = false;
        if (state is ProjectStageLoaded) {
          isCompleted = state.stageState.siteMeasurementCompleted;
        }

        final completedAt = _stageInfo?['completedAt'] != null
            ? DateTime.parse(_stageInfo!['completedAt'])
            : null;
        final isStageCompleted = completedAt != null;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: !canAccess
                          ? null
                          : _loadingStageInfo
                          ? null
                          : () async {
                        if (isStageCompleted) {
                          Navigator.push(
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
                          final response = await SiteMeasurementService.completeSiteMeasurement(projectId: widget.project.id);
                          if (response.success) {
                            context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 2));
                            await _loadStageInfo();
                            ToastHelper.showSuccess('Site Measurement marked as complete');
                            Navigator.push(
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
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isStageCompleted
                            ? const Color(0xFF059669)
                            : !canAccess
                            ? const Color(0xFFD1D5DB)
                            : const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: _loadingStageInfo
                          ? SizedBox(
                        width: responsive.getIconSize(18),
                        height: responsive.getIconSize(18),
                        child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : Icon(
                        isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                        size: responsive.getIconSize(20),
                      ),
                      label: Text(
                        _loadingStageInfo
                            ? 'Loading...'
                            : isStageCompleted
                            ? 'Completed'
                            : 'Mark Complete',
                        style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () async {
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
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.restart_alt, size: responsive.getIconSize(20)),
                      label: Text('Reset Stage', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () => ToastHelper.showSuccess('Will Update Soon...') : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.share, size: responsive.getIconSize(20)),
                      label: Text('Share Doc', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () => _showGuidelinesDialog() : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.help_outline, size: responsive.getIconSize(20)),
                      label: Text('Guidelines', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
              ],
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
                  Navigator.push(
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
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _loadAllData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildActionButtons(responsive, canAccess),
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
                            onPdfTap: (url,fileName)=>_openPdf(url),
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AddSiteDetailsDialog(
        projectId: widget.project.id,
        onSaved: (siteMeasurements) {
          setState(() => _siteMeasurements = siteMeasurements);
          ToastHelper.showSuccess('Site details saved!');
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
    final imageFiles = room.files.where((f) => f.fileType.toLowerCase().contains('image')).toList();
    final imageUrls = imageFiles.map((file) => file.fileUrl).toList();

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
              Expanded(
                child: Text(
                  '${room.roomName} Files (${room.files.length})',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _uploadRoomImage(room.id),
                icon: const Icon(Icons.add_photo_alternate),
                tooltip: 'Upload Images',
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          if (imageUrls.isNotEmpty) ...[
            Text(
              'Images (${imageUrls.length})',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: imageUrls.length,
                itemBuilder: (context, index) {
                  return _ImageTile(
                    imageUrl: imageUrls[index],
                    onTap: () => _viewImages(imageUrls, index),
                    onDownload: () => _downloadImage(imageUrls[index]),
                    onDelete: () => _deleteRoomFile(room, imageFiles[index]),
                  );
                },
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
          ],
          if (room.files.isEmpty)
            Text(
              'No files available',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF9CA3AF),
              ),
            )
          else if (room.files.length > imageFiles.length)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Other Files (${room.files.length - imageFiles.length})',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF6B7280),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                ...room.files.where((f) => !f.fileType.toLowerCase().contains('image')).map((file) => Container(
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
        await _loadAllData();
        ToastHelper.showSuccess('File deleted successfully');
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete file');
    }
  }

  void _showAddRoomDialog() {
    String? selectedRoomType;
    final List<String> roomTypes = [
      'Living Room',
      'Bedroom',
      'Kitchen',
      'Dining Room',
      'Balcony',
      'Foyer Area',
      'Terrace',
      'Study Room',
      'Car Parking',
      'Garden',
      'Storage Room',
      'Entertainment Room',
      'Home Gym',
    ];
    final lengthController = TextEditingController();
    final breadthController = TextEditingController();
    final heightController = TextEditingController();
    List<File> selectedImages = [];
    bool isCreating = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Room'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedRoomType,
                  decoration: const InputDecoration(
                    labelText: 'Select Room Type',
                    border: OutlineInputBorder(),
                  ),
                  items: roomTypes.map((type) => DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  )).toList(),
                  onChanged: (value) {
                    setState(() => selectedRoomType = value);
                  },
                ),
                const SizedBox(height: 12),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles(
                          type: FileType.image,
                          allowMultiple: true,
                        );
                        if (result != null) {
                          setState(() {
                            selectedImages.addAll(
                              result.paths.map((path) => File(path!)).toList(),
                            );
                          });
                        }
                      },
                      icon: const Icon(Icons.add_photo_alternate),
                      label: const Text('Add Images'),
                    ),
                    const SizedBox(width: 8),
                    Text('${selectedImages.length} selected'),
                  ],
                ),
                if (selectedImages.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: selectedImages.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(
                                  selectedImages[index],
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedImages.removeAt(index);
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isCreating || selectedRoomType == null ? null : () async {
                setState(() => isCreating = true);
                Navigator.pop(ctx);
                await _createRoomWithImages(
                  selectedRoomType!,
                  double.tryParse(lengthController.text) ?? 0,
                  double.tryParse(breadthController.text) ?? 0,
                  double.tryParse(heightController.text) ?? 0,
                  selectedImages,
                );
              },
              child: isCreating
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Text('Add'),
            ),
          ],
        ),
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

  Future<void> _createRoomWithImages(String name, double length, double breadth, double height, List<File> images) async {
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

        // Find the newly created room and upload images
        if (images.isNotEmpty) {
          final newRoom = _rooms.firstWhere(
                (room) => room.roomName == name,
            orElse: () => _rooms.last,
          );

          for (final image in images) {
            await SiteMeasurementService.uploadRoomFiles(
              projectId: widget.project.id,
              roomId: newRoom.id,
              files: [image],
            );
          }
          await _loadAllData();
        }

        ToastHelper.showSuccess('Room created successfully');
      } else {
        final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, response.statusCode);
        ToastHelper.showError(userFriendlyError);
      }
    } catch (e) {
      final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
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
        final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, response.statusCode);
        ToastHelper.showError(userFriendlyError);
      }
    } catch (e) {
      final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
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

                final response = await SiteMeasurementService.deleteRoom(
                  projectId: widget.project.id,
                  roomId: room.id,
                );

                if (response.success) {
                  await _loadAllData();
                  ToastHelper.showSuccess('Room deleted successfully');
                } else {

                  final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, response.statusCode);
                  ToastHelper.showError(userFriendlyError);
                }
              } catch (e) {

                final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
                ToastHelper.showError(userFriendlyError);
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
        final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, response.statusCode);
        ToastHelper.showError(userFriendlyError);
      }
    } catch (e) {
      final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
      ToastHelper.showError(userFriendlyError);
    }
  }

  Future<void> _uploadRoomImage(String roomId) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: true,
    );

    if (result != null) {
      for (final path in result.paths) {
        if (path != null) {
          final file = File(path);
          final response = await SiteMeasurementService.uploadRoomFiles(
            projectId: widget.project.id,
            roomId: roomId,
            files: [file],
          );

          if (response.success) {
            ToastHelper.showSuccess('Image uploaded successfully');
          } else {
            ToastHelper.showError('Failed to upload image: ${response.message}');
          }
        }
      }
      await _loadAllData();
    }
  }

  Future<void> _downloadImage(String imageUrl) async {
    try {
      final uri = Uri.parse(imageUrl);
      final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;

      final response = await WorkScheduleService.getDownloadUrl(key);

      if (response.success) {
        final downloadUrl = response.data?['url'];
        if (downloadUrl != null) {
          ToastHelper.showSuccess('Download started');
        } else {
          ToastHelper.showError('No download URL available');
        }
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Download failed');
    }
  }

  void _viewImages(List<String> imageUrls, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ImageGalleryViewer(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stage Guidelines'),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'sitemeasurement',
            onGuidelinesUpdated: () {
              // No need to reload requirement form for guidelines
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _editDeadline() async {

    // Use the site measurement _id from the response as formId
    final stageId = _formId ?? _siteMeasurements?['_id'];

    if (stageId == null) {
      ToastHelper.showError('Site measurement ID not available. Please refresh the page and try again.');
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

                final response = await SiteMeasurementService.updateSiteMeasurementDeadline(
                  projectId: widget.project.id,
                  formId: stageId,
                  deadLine: selectedDateTime,
                );

                if (response.success) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                  // Reload both stage info and timer data
                  await _loadStageInfo();
                  await _loadTimerData();
                } else {
                  final userFriendlyError = ErrorHelper.getSiteMeasurementError(response.message, null);
                  ToastHelper.showError(userFriendlyError);
                }
              } catch (e) {
                final userFriendlyError = ErrorHelper.getSiteMeasurementError(e.toString(), null);
                ToastHelper.showError(userFriendlyError);
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }
}

class _ImageTile extends StatefulWidget {
  final String imageUrl;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _ImageTile({
    required this.imageUrl,
    required this.onTap,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  State<_ImageTile> createState() => _ImageTileState();
}

class _ImageTileState extends State<_ImageTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: MouseRegion(
        onEnter: (_) {

          setState(() => _isHovered = true);
        },
        onExit: (_) {

          setState(() => _isHovered = false);
        },
        child: Stack(
          children: [
            GestureDetector(
              onTap: widget.onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  widget.imageUrl,
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: 100,
                      height: 100,
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 100,
                      height: 100,
                      color: Colors.grey[200],
                      child: const Icon(Icons.error),
                    );
                  },
                ),
              ),
            ),
            // Always show buttons for testing - remove this later
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                decoration: BoxDecoration(
                  color: _isHovered ? Colors.black.withOpacity(0.7) : Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () {

                        widget.onDownload();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.download,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {

                        widget.onDelete();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}