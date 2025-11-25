import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../bloc/project_stage/project_stage_bloc.dart';
import '../bloc/project_stage/project_stage_event.dart';
import '../bloc/project_stage/project_stage_state.dart';
import '../models/project.dart';
import '../models/organization.dart';
import '../models/user_role.dart';
import '../utiils/responsive_helper.dart';
import '../utiils/toast_helper.dart';
import '../utils/stage_completion_helper.dart';
import '../widgets/stage_timings_card.dart';
import '../widgets/staff_assignment_widget.dart';
import '../widgets/project_detail_page_drawer.dart';
import '../services/staff assignment service.dart';

class MaterialCheckPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  const MaterialCheckPage({Key? key, required this.project, required this.organization, required this.userRole}) : super(key: key);

  @override
  State<MaterialCheckPage> createState() => _MaterialCheckPageState();
}

class _MaterialCheckPageState extends State<MaterialCheckPage> {
  String? _assignedStaffId;
  String? _assignedStaffName;

  @override
  void initState() {
    super.initState();
    _loadAssignedStaff();
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'MaterialArrivalModel',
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

  void _showProjectCompletionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.green, size: 24),
            SizedBox(width: 12),
            Text('Project Completed!'),
          ],
        ),
        content: Text('Congratulations! All project stages have been completed successfully.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
            },
            child: Text('Stay Here'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              // Navigator.popUntil(context, (route) => route.isFirst); // Go to projects list
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Back to Projects', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;
        
        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.orderingMaterialCompleted;
          isCompleted = state.stageState.materialArrivalCompleted;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          drawer: ProjectDetailPageDrawer(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),
          appBar: AppBar(
            elevation: 1,
            backgroundColor: Colors.white,
            leading: Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(22)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                Icon(Icons.assignment_turned_in, color: const Color(0xFF2563EB), size: r.getIconSize(22)),
                SizedBox(width: r.getSpacing(10)),
                Text('Material Check', style: TextStyle(fontSize: r.getFontSize(18), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StageCompletionHelper.buildCompletionButton(
                  context: context,
                  stageIndex: 9,
                  canAccess: canAccess,
                  onPressed: () {
                    if (StageCompletionHelper.checkAndShowIfCompleted(context, 9, onNavigateNext: () {
                      _showProjectCompletionDialog(context);
                    })) return;
                    
                    context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 9));
                    ToastHelper.showSuccess('Material Arrival stage completed');
                    _showProjectCompletionDialog(context);
                  },
                  height: r.getButtonHeight(),
                  fontSize: r.getFontSize(16),
                  iconSize: r.getIconSize(20),
                ),
                SizedBox(height: r.getSpacing(12)),
                SizedBox(
                  width: double.infinity,
                  height: r.getButtonHeight(),
                  child: ElevatedButton.icon(
                    onPressed: canAccess ? () {
                      context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 9));
                      ToastHelper.showSuccess('Material Arrival stage reset');
                    } : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
                    label: Text('Reset Stage', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                ),
            SizedBox(height: r.getSpacing(20)),
            
            // Stage Timing
                SizedBox(height: r.getSpacing(16)),
                
                if (!canAccess)
                  _buildErrorBox(r)
                else ...[
                  StaffAssignmentWidget(
                    project: widget.project,
                    organization: widget.organization,
                    userRole: widget.userRole,
                    stageName: 'MaterialArrivalModel',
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
                  StageTimingsCard(
                    stageName: 'Material Arrival',
                    projectId: widget.project.id,
                    startedAt: DateTime.now(),
                    deadline: DateTime.now().add(const Duration(days: 15)),
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  _VerificationCenter(r: r, itemCount: 0, onAddRow: () {}, onImport: () {}, onGenerateLink: () {}),
                  SizedBox(height: r.getSpacing(12)),
                  _GenerateShareableLinkCard(r: r, onGenerate: () {}),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorBox(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: const Color(0xFFDC2626), size: r.getIconSize(24)),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Previous Stage Required', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFFDC2626))),
                SizedBox(height: r.getSpacing(2)),
                Text('Please complete Order Material stage first', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFFA5161D))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



class _VerificationCenter extends StatelessWidget {
  final ResponsiveHelper r;
  final int itemCount;
  final VoidCallback onAddRow;
  final VoidCallback onImport;
  final VoidCallback onGenerateLink;

  const _VerificationCenter({
    Key? key,
    required this.r,
    required this.itemCount,
    required this.onAddRow,
    required this.onImport,
    required this.onGenerateLink,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF0F172A), Color(
            0xFF0B1224)
        ], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8)
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(r.getSpacing(12)),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12), topRight: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(Icons.verified, color: Colors.white),
                SizedBox(width: r.getSpacing(8)),
                Expanded(
                  child: Text('Material Verification Center', style: TextStyle(
                      color: Colors.white,
                      fontSize: r.getFontSize(14),
                      fontWeight: FontWeight.w800)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(
                          Icons.format_list_numbered, color: Colors.white,
                          size: 16),
                      SizedBox(width: r.getSpacing(6)),
                      Text('$itemCount', style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700)),
                      const SizedBox(width: 6),
                      const Text('Total Items',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Table header
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(12), vertical: r.getSpacing(10)),
            child: Row(
              children: [
                _th('Item Name', flex: 3),
                _th('Quantity'),
                _th('Image'),
                _th('Actions', alignEnd: true),
              ],
            ),
          ),
          // Empty state
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: r.getSpacing(36)),
            child: Column(
              children: [
                Icon(Icons.inbox_outlined, size: r.getIconSize(42),
                    color: const Color(0xFFCBD5E1)),
                SizedBox(height: r.getSpacing(8)),
                Text('No Materials Found', style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: r.getFontSize(14),
                    color: const Color(0xFF111827))),
                SizedBox(height: r.getSpacing(4)),
                Text(
                    'Material data will appear here once available. Check back later.',
                    style: TextStyle(fontSize: r.getFontSize(12),
                        color: const Color(0xFF6B7280))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _th(String text, {int flex = 2, bool alignEnd = false}) {
    return Expanded(
      flex: flex,
      child: Align(
        alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
        child: Text(
          text,
          textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          style: const TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

  class _GenerateShareableLinkCard extends StatelessWidget {
  final ResponsiveHelper r;
  final VoidCallback onGenerate;
  const _GenerateShareableLinkCard({Key? key, required this.r, required this.onGenerate}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFBFDBFE))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.link, color: const Color(0xFF2563EB)),
            SizedBox(width: r.getSpacing(8)),
            Text('Generate Shareable Link', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
          ]),
          SizedBox(height: r.getSpacing(10)),
          SizedBox(
            height: 38,
            child: ElevatedButton(
              onPressed: onGenerate,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: const Text('Generate Link'),
            ),
          ),
        ],
      ),
    );
  }
}
