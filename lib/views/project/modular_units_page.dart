import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/views/project/payment_page.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/stage_timings_card.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';
import 'order_material.dart' hide StageTimingsCard;

class ModularUnitsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const ModularUnitsPage({Key? key, required this.project, required this.organization, required this.userRole}) : super(key: key);

  @override
  State<ModularUnitsPage> createState() => _ModularUnitsPageState();
}

class _ModularUnitsPageState extends State<ModularUnitsPage> {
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
        stageName: 'InstallationModel',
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

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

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
                  builder: (context) => PaymentPage(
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

        title: Text(
          'Modular Units',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
      ),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          children: [
// StageCompletionHelper.buildCompletionButton(
//               context: context,
//               stageIndex: 7,
//               canAccess: true,
//               onPressed: () {
//                 if (StageCompletionHelper.checkAndShowIfCompleted(context, 7, onNavigateNext: () {
//                   Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OrderMaterialPage(project: widget.project, organization: widget.organization, userRole: widget.userRole, paymentCompleted: true,)));
//                 })) return;
//
//                 // context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 7));
//                 ToastHelper.showSuccess('Modular Units stage completed');
//                 // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => OrderMaterialPage(project: widget.project, organization: widget.organization, userRole: widget.userRole)));
//               },
//               height: responsive.getButtonHeight(),
//               fontSize: responsive.getFontSize(16),
//               iconSize: responsive.getIconSize(20),
//             ),
            SizedBox(height: responsive.getSpacing(20)),
            
            // Staff Assignment
            StaffAssignmentWidget(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole,
              stageName: 'InstallationModel',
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
            
            // Stage Timing
            StageTimingsCard(
              stageName: 'Modular Units',
              projectId: widget.project.id,
              startedAt: DateTime.now(),
              deadline: DateTime.now().add(const Duration(days: 10)),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(20)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.view_module,
                    size: responsive.getIconSize(48),
                    color: const Color(0xFF2563EB),
                  ),
                  SizedBox(height: responsive.getSpacing(16)),
                  Text(
                    'Modular Units Management',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(18),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  Text(
                    'Configure and manage modular units for the project',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      color: const Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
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