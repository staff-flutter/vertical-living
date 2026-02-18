import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/project/project_delivery.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/services/cleaning_apis.dart';
import 'package:vertical_living/services/quality/quality_check_apis.dart';
import 'package:vertical_living/services/installation_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import '../../bloc/project_stage/project_stage_state.dart';
import '../../services/staff/staff assignment service.dart';
import '../../widgets/staff_assignment_widget.dart';
import '../../widgets/stage_guideline_widget.dart';
import '../../widgets/image_gallery_viewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'Quality_check_page.dart';

class CleaningOverviewPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole; // 'owner', 'staff', 'CTO', 'worker'
  final bool qualityCheckCompleted;
  const CleaningOverviewPage({Key? key, required this.project, required this.userRole, required this.organization, this.qualityCheckCompleted = false}) : super(key: key);

  @override
  State<CleaningOverviewPage> createState() => _CleaningOverviewPageState();
}

class _CleaningOverviewPageState extends State<CleaningOverviewPage> {
  Map<String, dynamic>? data;
  Map<String, dynamic>? _qualityCheckDetails;
  Map<String, dynamic>? _installationDetails;
  bool loading = true, updating = false;
  bool _loadingStatuses = true;
  String? error;
  String? _assignedStaffId;
  String? _assignedStaffName;

  @override
  void initState() {
    super.initState();

    _loadStatuses();
    _load();
    _loadAssignedStaff();
  }

  Future<void> _loadStatuses() async {
    setState(() => _loadingStatuses = true);
    try {
      // Only fetch quality check details to validate completion status
      _qualityCheckDetails = await QualityCheckApi.fetchDetails(widget.project.id);

      // Installation details are not required for cleaning access, so we can skip it if it fails
      try {
        _installationDetails = await InstallationApiService.fetchAllDetails(widget.project.id);
        
      } catch (e) {
        
        _installationDetails = {};
      }
    } catch (e) {
      
      _qualityCheckDetails = {};
      _installationDetails = {};
    }
    setState(() => _loadingStatuses = false);
  }

  bool _hasQualityCheckCompleted() {
    // Check both API response and status
    final hasCompletedAt = _qualityCheckDetails?['timer']?['completedAt'] != null;
    final hasCompletedStatus = _qualityCheckDetails?['status'] == 'completed';
    final isCompleted = hasCompletedAt || hasCompletedStatus;

    return isCompleted;
  }

  bool _isInstallationCompleted() {
    return _installationDetails?['timer']?['completedAt'] != null;
  }
  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'CleaningAndSanitationModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  bool _canEdit() {
    final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
    final canEdit = ['owner', 'staff', 'cto'].contains(roleStr);
    
    return canEdit;
  }
  
  bool _canView() {
    final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
    final canView = ['owner', 'staff', 'cto', 'worker'].contains(roleStr);
    
    return canView;
  }

  Future<void> _load() async {
    if (!_canView()) {
      
      setState(() {
        loading = false;
        error = 'Access denied. You do not have permission to view cleaning data.';
      });
      return;
    }

    setState(() => loading = true);
    try {
      
      data = await CleaningApi.getProjectCleaning(widget.project.id);

    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading cleaning data: $e'))
      );
    }
    setState(() => loading = false);
  }

  Widget _buildStageTimings(double scale) {
    final timer = data?['timer'] ?? {};
    final startedAt = timer['startedAt'] != null ? DateTime.parse(timer['startedAt']) : null;
    final completedAt = timer['completedAt'] != null ? DateTime.parse(timer['completedAt']) : null;
    final deadline = timer['deadLine'] != null ? DateTime.parse(timer['deadLine']) : DateTime.now().add(Duration(days: 15));
    final remaining = deadline.difference(DateTime.now());
    final remainingText = remaining.isNegative ? 'Overdue'
        : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';
    String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

    return Container(
      margin: EdgeInsets.only(bottom: 13 * scale),
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFF2563EB), width: 2),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.schedule, color: Color(0xFF2563EB), size: 24 * scale),
            SizedBox(width: 12 * scale),
            Text('Stage Timings', style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w700, color: Color(0xFF1F2937))),
          ]),
          SizedBox(height: 8 * scale),
          _stageRow(scale, Icons.play_circle, 'Started On', startedAt != null ? fmt(startedAt) : 'Not Started', 0xFF3B82F6),
          _stageRow(scale, Icons.check_circle, 'Completed On', completedAt != null ? fmt(completedAt) : 'Mark as Complete', 0xFF10B981),
          _stageRow(scale, Icons.calendar_today, 'Deadline', fmt(deadline), 0xFFA855F7, onEdit: _canEdit() ? _editDeadline : null),
          _stageRow(scale, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
        ],
      ),
    );
  }

  Widget _stageRow(double scale, IconData icon, String label, String value, int color, {VoidCallback? onEdit}) {
    return Padding(
      padding: EdgeInsets.only(top: 8 * scale),
      child: Row(
        children: [
          Icon(icon, size: 19 * scale, color: Color(color)),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12 * scale),
                children: [TextSpan(text: value, style: TextStyle(fontWeight: FontWeight.normal, color: Colors.grey[800]))],
              ),
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit',
              icon: Icon(Icons.edit, size: 16 * scale, color: Colors.blue[700]),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }

  Future<void> _editDeadline() async {
    if (!_canEdit()) return;
    final now = DateTime.now();
    final timer = data?['timer'] ?? {};
    final deadline = timer['deadLine'] != null ? DateTime.parse(timer['deadLine']) : now.add(Duration(days: 15));
    DateTime selected = deadline;
    
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Deadline'),
        content: StatefulBuilder(builder: (context, setDialog) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(selected)}'),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context, 
                  initialDate: selected, 
                  firstDate: now, 
                  lastDate: now.add(Duration(days: 360))
                );
                if (d != null) {
                  final t = await showTimePicker(
                    context: context, 
                    initialTime: TimeOfDay.fromDateTime(selected)
                  );
                  if (t != null) {
                    setDialog(() {
                      selected = DateTime(d.year, d.month, d.day, t.hour, t.minute);
                    });
                  }
                }
              },
              child: Text('Pick Date & Time'),
            ),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => updating = true);
              try {
                await CleaningApi.updateDeadline(
                  widget.project.id,
                  data!['_id'],
                  selected,
                );
                await _load();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Deadline updated successfully'))
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString()))
                );
              }
              setState(() => updating = false);
            },
            child: Text("Update"),
          )
        ],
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
            stageName: 'cleaning',
            onGuidelinesUpdated: () {},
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

  Future<void> _markCompleted() async {
    
    setState(() => updating = true);
    try {
      await CleaningApi.markCompleted(widget.project.id);
      
      await _load();
      Navigator.push(context, MaterialPageRoute(builder: (_)=>ProjectDeliveryPage(project: widget.project,userRole: widget.userRole, organizationId: widget.organization)));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cleaning stage marked as completed'))
      );
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'))
      );
    } finally {
      setState(() => updating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isWide = width > 640;
    final scale = width > 420 ? 1.1 : 1.0;
    final rooms = (data?['rooms'] as List?) ?? [];
    final completed = data?['timer']?['completedAt'] != null;
    final ResponsiveHelper r =ResponsiveHelper(context);
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading:Padding(
            padding: EdgeInsets.only(left: r.getSpacing(12)),
            child: BackButtonWidget(
              color: const Color(0xFF374151),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QualityCheckOverviewPage(
                      project: widget.project,
                      organization: widget.organization,
                      userRole: widget.userRole,

                    ),
                  ),
                );
              },
            ),
          ),
          title: Text(
            "Cleaning & Sanitation", 
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: isWide ? 20 : 18
            )
          ),
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(24)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],),
        drawer:ProjectDetailPageDrawer(
            project: widget.project, organization: widget.organization, userRole: widget.userRole),

        body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
          builder: (context, state) {
            // Show loading first while statuses are being loaded
            if (_loadingStatuses || loading) {
              return Center(child: CircularProgressIndicator());
            }

            bool blocQualityCheckCompleted = false;
            if (state is ProjectStageLoaded) {
              blocQualityCheckCompleted =
                  state.stageState.QualityCheckCompleted;
            }

            final apiQualityCheckCompleted = _hasQualityCheckCompleted();
            final overallQualityCheckCompleted = blocQualityCheckCompleted ||
                apiQualityCheckCompleted;

            // Show error box only after loading is complete
            if (!overallQualityCheckCompleted) {
              return RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height - 200,
                    child: _buildQualityCheckErrorBox(r),
                  ),
                ),
              );
            }

            // Show error if there's an error after loading
            if (error != null) {
              return RefreshIndicator(
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height - 200,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: Colors.red),
                            SizedBox(height: 16),
                            Text(error!, textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 16)),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _load,
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            // Show main content
            return Column(
              children: [
                // Action Buttons Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(isWide ? 16 : 12),
                  child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
                    builder: (context, state) {
                      bool isCompleted = false;
                      if (state is ProjectStageLoaded) {
                        isCompleted = state.stageState.CleaningCompleted;
                      }

                      final completedAt = data?['timer']?['completedAt'] != null
                          ? DateTime.parse(data!['timer']['completedAt'])
                          : null;
                      final isStageCompleted = completedAt != null;

                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: r.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: !_canEdit()
                                        ? null
                                        : updating || loading
                                        ? null
                                        : () async {
                                      if (StageCompletionHelper.checkAndShowIfCompleted(
                                          context, 13, onNavigateNext: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => CleaningOverviewPage(
                                                project: widget.project,
                                                organization: widget.organization,
                                                userRole: widget.userRole,
                                                qualityCheckCompleted: widget.qualityCheckCompleted),
                                          ),
                                        );
                                      })) return;

                                      try {
                                        await CleaningApi.markCompleted(widget.project.id);
                                        context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 13));
                                        ToastHelper.showSuccess('Cleaning Stage Marked As Completed');
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ProjectDeliveryPage(
                                                project: widget.project,
                                                organizationId: widget.organization,
                                                userRole: widget.userRole),
                                          ),
                                        );
                                      } catch (e) {
                                        ToastHelper.showError('Failed to complete stage');
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isStageCompleted
                                          ? const Color(0xFF059669)
                                          : !_canEdit()
                                          ? const Color(0xFFD1D5DB)
                                          : const Color(0xFF10B981),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                    icon: updating
                                        ? SizedBox(
                                      width: r.getIconSize(18),
                                      height: r.getIconSize(18),
                                      child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                        : Icon(
                                      isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                                      size: r.getIconSize(20),
                                    ),
                                    label: Text(
                                      updating
                                          ? 'Processing...'
                                          : loading
                                          ? 'Loading...'
                                          : isStageCompleted
                                          ? 'Completed'
                                          : 'Mark Complete',
                                      style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: r.getSpacing(12)),
                              Expanded(
                                child: SizedBox(
                                  height: r.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: _canEdit() ? () {
                                      context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 13));
                                      ToastHelper.showSuccess('Cleaning stage reset');
                                    } : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _canEdit() ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                    icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
                                    label: Text('Reset Stage', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: r.getSpacing(12)),
                          Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: r.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: _canEdit() ? () => ToastHelper.showSuccess('Will Update Soon..') : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _canEdit() ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                    icon: Icon(Icons.share, size: r.getIconSize(20)),
                                    label: Text('Share Doc', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                                  ),
                                ),
                              ),
                              SizedBox(width: r.getSpacing(12)),
                              Expanded(
                                child: SizedBox(
                                  height: r.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: _canEdit() ? () => _showGuidelinesDialog() : null,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _canEdit() ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                    icon: Icon(Icons.help_outline, size: r.getIconSize(20)),
                                    label: Text('Guidelines', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
                SizedBox(height: r.getSpacing(16)),
                StaffAssignmentWidget(
                  project: widget.project,
                  organization: widget.organization,
                  userRole: widget.userRole,
                  stageName: 'CleaningAndSanitationModel',
                  assignedStaffId: _assignedStaffId,
                  assignedStaffName: _assignedStaffName,
                  onStaffAssigned: (staffId, staffName) {
                    setState(() {
                      _assignedStaffId = staffId;
                      _assignedStaffName = staffName;
                    });
                  },
                ),
                SizedBox(height: r.getSpacing(16)),
                // Content Section
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _load,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 16 : 8,
                          vertical: 8
                      ),
                      child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStageTimings(scale),
                        SizedBox(height: 16),
                        Text(
                            "Rooms",
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: isWide ? 18 : 16
                            )
                        ),
                        SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final crossAxisCount = constraints.maxWidth > 800
                                ? 4
                                :
                            constraints.maxWidth > 600 ? 3 :
                            constraints.maxWidth > 400 ? 2 : 1;
                            return GridView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                childAspectRatio: 1.2,
                              ),
                              itemCount: rooms.length,
                              itemBuilder: (context, index) {
                                final room = rooms[index];
                                return _RoomCard(
                                  room: room,
                                  onTap: () async {
                                    await Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              CleaningRoomDetailPage(
                                                projectId: widget.project.id,
                                                roomId: room['_id'],
                                                roomName: room['roomName'],
                                                userRole: widget.userRole,
                                              ),
                                        ));
                                    _load(); // Refresh after return
                                  },
                                );
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                ),
              ],
            );
          }),
    ));
  }

  Widget _buildQualityCheckErrorBox(ResponsiveHelper r) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.verified_outlined,
              color: const Color(0xFFDC2626),
              size: r.getIconSize(32),
            ),
            SizedBox(width: r.getSpacing(16)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quality Check Not Completed',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'Quality check must be completed before starting cleaning.',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      color: const Color(0xFF991B1B),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  SizedBox(
                    width: double.infinity,
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QualityCheckOverviewPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,

                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.arrow_back, size: r.getIconSize(18)),
                      label: Text(
                        'Back to Quality Check',
                        style: TextStyle(
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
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
    );
  }
}

// --------- Room Card (used in overview) ---------
class _RoomCard extends StatelessWidget {
  final Map room;
  final VoidCallback onTap;
  const _RoomCard({required this.room, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cleaned = room['completelyCleaned'] == true;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Container(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.meeting_room_rounded, 
                color: Colors.blue[700], 
                size: 32
              ),
              SizedBox(height: 8),
              Text(
                room['roomName'] ?? '--', 
                style: TextStyle(
                  fontWeight: FontWeight.bold, 
                  fontSize: 14
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 4),
              Text(
                '${(room['uploads'] as List?)?.length ?? 0} uploads', 
                style: TextStyle(fontSize: 12, color: Colors.grey[600])
              ),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: cleaned ? Colors.green[50] : Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      cleaned ? Icons.check_circle : Icons.cancel, 
                      size: 16, 
                      color: cleaned ? Colors.green : Colors.red
                    ),
                    SizedBox(width: 4),
                    Text(
                      cleaned ? 'Cleaned' : 'Not Cleaned',
                      style: TextStyle(
                        fontSize: 11, 
                        color: cleaned ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w500
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// Adapter to load and display Cleaning Room Details
class CleaningRoomDetailPage extends StatefulWidget {
  final String projectId;
  final String roomId;
  final String roomName;
  final UserRole userRole;
  const CleaningRoomDetailPage({
    Key? key,
    required this.projectId,
    required this.roomId,
    required this.roomName,
    required this.userRole,
  }) : super(key: key);

  @override
  State<CleaningRoomDetailPage> createState() => _CleaningRoomDetailPageState();
}

class _CleaningRoomDetailPageState extends State<CleaningRoomDetailPage> {
  Map<String, dynamic>? room;
  bool loading = true;
  bool updating = false;
  bool _uploading = false;
  bool editingNotes = false;
  TextEditingController notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();

    _load();
  }

  bool get canEdit {
    final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
    final canEdit = ['owner', 'cto', 'staff'].contains(roleStr);
    
    return canEdit;
  }
  
  bool get canView {
    final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
    final canView = ['owner', 'cto', 'staff', 'worker'].contains(roleStr);
    
    return canView;
  }

  Future<void> _load() async {
    if (!canView) {
      
      setState(() {
        loading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Access denied. You do not have permission to view room data.'))
      );
      return;
    }

    setState(() => loading = true);
    try {
      
      final data = await CleaningApi.getRoom(widget.projectId, widget.roomId);

      setState(() {
        room = data;
        notesCtrl.text = data['notes'] ?? '';
      });
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => loading = false);
  }

  Future<void> _saveNotes() async {
    setState(() => updating = true);
    try {
      await CleaningApi.updateRoomNotes(widget.projectId, widget.roomId, notesCtrl.text);
      setState(() => editingNotes = false);
      await _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Notes updated",style: TextStyle(color: Colors.white,)),backgroundColor: Colors.green,));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString(),style: TextStyle(color: Colors.white),),backgroundColor: Colors.red,));
    }
    setState(() => updating = false);
  }

  Future<void> _markCleaned() async {
    setState(() => updating = true);
    try {
      await CleaningApi.updateRoomCleanedStatus(widget.projectId, widget.roomId, true);
      await _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Room marked as cleaned")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => updating = false);
  }

  Future<void> _uploadFiles() async {
    List<XFile> selectedFiles = [];
    
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            title: Text('Upload Files'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selectedFiles.isEmpty)
                    Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          'No files selected',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ),
                    )
                  else
                    Container(
                      constraints: BoxConstraints(maxHeight: 200),
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: selectedFiles.asMap().entries.map((entry) {
                            final index = entry.key;
                            final file = entry.value;
                            return Container(
                              width: 120,
                              height: 80,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.image, size: 24, color: Colors.blue),
                                        SizedBox(height: 4),
                                        Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 4),
                                          child: Text(
                                            file.name,
                                            style: TextStyle(fontSize: 9),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: GestureDetector(
                                      onTap: () {
                                        setDialogState(() {
                                          selectedFiles.removeAt(index);
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          size: 12,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            try {
                              final ImagePicker picker = ImagePicker();
                              final List<XFile> images = await picker.pickMultipleMedia();
                              if (images.isNotEmpty) {
                                setDialogState(() {
                                  selectedFiles.addAll(images);
                                });
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error selecting files: $e'))
                              );
                            }
                          },
                          icon: Icon(Icons.add_photo_alternate),
                          label: Text('Select Files'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: selectedFiles.isEmpty ? null : () async {
                  Navigator.pop(ctx);
                  await _performUpload(selectedFiles);
                },
                child: Text('Upload'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Future<void> _performUpload(List<XFile> files) async {
    setState(() => _uploading = true);
    try {
      // Convert XFile to MultipartFile
      List<MultipartFile> multipartFiles = [];
      for (XFile file in files) {
        final multipartFile = await MultipartFile.fromFile(
          file.path,
          filename: file.name,
        );
        multipartFiles.add(multipartFile);
      }

      await CleaningApi.uploadFiles(widget.projectId, widget.roomId, multipartFiles);
      
      // Force a complete rebuild by clearing room data first
      setState(() {
        room = null;
        _uploading = false;
      });
      
      // Then reload the data
      await _load();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Files uploaded successfully!'))
        );
      }
    } catch (e) {
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e'))
        );
      }
      setState(() => _uploading = false);
    }
  }

  Future<void> _deleteFile(String fileId) async {
    setState(() => updating = true);
    try {
      await CleaningApi.deleteFile(widget.projectId, widget.roomId, fileId);
      await _load();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("File deleted")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => updating = false);
  }

  @override
  Widget build(BuildContext context) {
    final uploads = (room?['uploads'] as List?) ?? [];

    // Debug each upload to see its structure
    uploads.forEach((upload) {

    });
    
    final pdfs = uploads.where((f) {
      final type = (f['type'] ?? '').toString().toLowerCase();
      final mimeType = (f['mimeType'] ?? '').toString().toLowerCase();
      final fileName = (f['fileName'] ?? f['originalName'] ?? '').toString().toLowerCase();
      final isPdf = type == 'pdf' || mimeType.contains('pdf') || fileName.endsWith('.pdf');
      
      return isPdf;
    }).toList();
    
    final images = uploads.where((f) {
      final type = (f['type'] ?? '').toString().toLowerCase();
      final mimeType = (f['mimeType'] ?? '').toString().toLowerCase();
      final fileName = (f['fileName'] ?? f['originalName'] ?? '').toString().toLowerCase();
      final isImage = type == 'image' || mimeType.startsWith('image/') || 
             fileName.endsWith('.jpg') || 
             fileName.endsWith('.jpeg') || 
             fileName.endsWith('.png') || 
             fileName.endsWith('.gif') || 
             fileName.endsWith('.webp');
      
      return isImage;
    }).toList();

    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;
    final isWide = width > 680;
    final cleaned = room?['completelyCleaned'] ?? false;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: BackButton(),
          title: Text(
            '${widget.roomName}',
            style: TextStyle(
              fontWeight: FontWeight.bold, 
              fontSize: isWide ? 18 : 16
            )
          ),
        ),
        body: Column(
          children: [
            // Action Buttons Section
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(isWide ? 16 : 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: canEdit && !cleaned ? _markCleaned : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: cleaned ? Colors.green[700] : (canEdit ? Colors.blue[700] : Colors.grey),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: Icon(Icons.check_circle, size: 18),
                      label: Text(
                        cleaned ? 'Cleaned ✓' : 'Mark as Cleaned',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: canEdit && !_uploading ? _uploadFiles : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _uploading ? Colors.grey : (canEdit ? Colors.orange[600] : Colors.grey),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: _uploading 
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(Icons.upload, size: 18),
                      label: Text(
                        _uploading ? 'Uploading...' : 'Upload Files',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Content Section
            Expanded(
              child: loading || room == null
                  ? Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 16 : 8, 
                          vertical: 8
                        ),
                        child: Column(
                          children: [
                            _notesAndUploadCard(),
                            SizedBox(height: 16),
                            _uploadsCard(images, pdfs),
                          ],
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notesAndUploadCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text("Notes", style: TextStyle(fontWeight: FontWeight.bold)),
                    Spacer(),
                    if (canEdit)
                      ElevatedButton(
                        onPressed: () => setState(() => editingNotes = !editingNotes),
                        child: Text(editingNotes ? "Cancel" : "Edit"),
                      )
                  ],
                ),
                SizedBox(height: 8),
                if (editingNotes)
                  Column(
                    children: [
                      TextField(
                        controller: notesCtrl,
                        minLines: 2,
                        maxLines: 4,
                        decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Add notes"),
                      ),
                      SizedBox(height: 5),
                      Row(
                        children: [
                          ElevatedButton(
                            onPressed: updating ? null : _saveNotes,
                            child: Text("Save"),
                          ),
                        ],
                      )
                    ],
                  )
                else
                  Text(room?['notes']?.toString() ?? "No notes present.", style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ),
        SizedBox(height: 14),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Upload Images or PDFs:", style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: Text("Choose Files (not implemented)"),
                    ),
                    ElevatedButton(
                      onPressed: _uploading ? null : _uploadFiles,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _uploading ? Colors.grey : null,
                      ),
                      child: _uploading
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text("Uploading..."),
                              ],
                            )
                          : Text("Upload file(s)"),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _uploadsCard(List images, List pdfs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _showFilesGrid(images, "Images", true),
        SizedBox(height: 16),
        _showFilesGrid(pdfs, "PDFs", false),
      ],
    );
  }

  Widget _showFilesGrid(List files, String label, bool isImage) {
    final responsive = ResponsiveHelper(context);
    
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: responsive.getFontSize(16)
            )),
            SizedBox(height: responsive.getSpacing(8)),
            if (files.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(16)),
                child: Center(
                  child: Text(
                    "No ${label.toLowerCase()} uploaded.",
                    style: TextStyle(
                      color: Colors.grey[600], 
                      fontStyle: FontStyle.italic,
                      fontSize: responsive.getFontSize(14)
                    )
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = isImage 
                    ? (constraints.maxWidth > 600 ? 3 : constraints.maxWidth > 400 ? 2 : 1)
                    : 1;
                  
                  return GridView.count(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: responsive.getSpacing(10),
                    crossAxisSpacing: responsive.getSpacing(10),
                    childAspectRatio: isImage ? 1 : 3,
                    children: files.map<Widget>((file) {
                      final fileId = file['_id'];
                      final fileUrl = file['url'];
                      final fileName = file['fileName'] ?? file['originalName'] ?? 'Unknown';
                      
                      return Stack(
                        alignment: Alignment.topRight,
                        children: [
                          isImage
                              ? GestureDetector(
                                  onTap: () => _showImageGalleryViewer(files, files.indexOf(file)),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: fileUrl != null
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.network(
                                              fileUrl,
                                              fit: BoxFit.cover,
                                              width: double.infinity,
                                              height: double.infinity,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Center(
                                                  child: Icon(Icons.image, 
                                                    size: responsive.getIconSize(38), 
                                                    color: Colors.grey[400]
                                                  )
                                                );
                                              },
                                            ),
                                          )
                                        : Center(
                                            child: Icon(Icons.image, 
                                              size: responsive.getIconSize(38), 
                                              color: Colors.grey[400]
                                            )
                                          ),
                                  ),
                                )
                              : Container(
                                  padding: EdgeInsets.all(responsive.getSpacing(8)),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.picture_as_pdf, 
                                        color: Colors.blue, 
                                        size: responsive.getIconSize(28)
                                      ),
                                      SizedBox(width: responsive.getSpacing(8)),
                                      Expanded(
                                        child: Text(
                                          fileName,
                                          maxLines: 2, 
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: responsive.getFontSize(12),
                                            fontWeight: FontWeight.w500
                                          )
                                        ),
                                      ),
                                      SizedBox(width: responsive.getSpacing(8)),
                                      IconButton(
                                        onPressed: () => _downloadPdf(fileUrl, fileName),
                                        icon: Icon(Icons.download, 
                                          color: Colors.green,
                                          size: responsive.getIconSize(20)
                                        ),
                                        tooltip: 'Download',
                                        padding: EdgeInsets.all(4),
                                        constraints: BoxConstraints(
                                          minWidth: 32, 
                                          minHeight: 32
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                          if (canEdit)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.red.withOpacity(0.8),
                                  shape: BoxShape.circle,
                                ),
                                child: IconButton(
                                  icon: Icon(Icons.delete, 
                                    color: Colors.white, 
                                    size: responsive.getIconSize(16)
                                  ),
                                  onPressed: updating ? null : () => _deleteFile(fileId),
                                  padding: EdgeInsets.all(4),
                                  constraints: BoxConstraints(
                                    minWidth: 28, 
                                    minHeight: 28
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
  
  void _showImageGalleryViewer(List images, int initialIndex) {
    final imageUrls = images
        .map((img) => img['url'] as String?)
        .where((url) => url != null)
        .cast<String>()
        .toList();
    
    final imageTitles = images
        .map((img) => img['fileName'] ?? img['originalName'] ?? 'Image')
        .cast<String>()
        .toList();
    
    if (imageUrls.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageGalleryViewer(
            imageUrls: imageUrls,
            initialIndex: initialIndex.clamp(0, imageUrls.length - 1),
            imageTitles: imageTitles,
          ),
        ),
      );
    }
  }
  
  Future<void> _downloadPdf(String? pdfUrl, String fileName) async {
    if (pdfUrl == null || pdfUrl.isEmpty) {
      ToastHelper.showError('PDF URL not available');
      return;
    }
    
    try {
      final uri = Uri.parse(pdfUrl);
      final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
      
      final response = await WorkScheduleService.getDownloadUrl(key);
      
      if (response.success && response.data?['url'] != null) {
        await launchUrl(Uri.parse(response.data!['url']));
        ToastHelper.showSuccess('Download started');
      } else {
        await launchUrl(Uri.parse(pdfUrl));
        ToastHelper.showSuccess('Download started');
      }
    } catch (e) {
      ToastHelper.showError('Failed to download PDF: $e');
    }
  }
}
