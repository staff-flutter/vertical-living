// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/services/installation_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/views/project/material_check.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/image_gallery_viewer.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';
// import 'package:vertical_living/services/staff/staff assignment service.dart';
// import '../../bloc/project_stage/project_stage_state.dart';
// import 'Quality_check_page.dart';

// class InstallationPage extends StatefulWidget {
//   final Project project;
//   final UserRole userRole;
//   final Organization organization;

//   const InstallationPage({
//     Key? key,
//     required this.project,
//     required this.userRole,
//     required this.organization,
//   }) : super(key: key);

//   @override
//   State<InstallationPage> createState() => _InstallationPageState();
// }

// class _InstallationPageState extends State<InstallationPage> {
//   Map<String, dynamic>? details;
//   bool loading = true;
//   bool updating = false;
//   String? error;
//   String? _assignedStaffId;
//   String? _assignedStaffName;

//   @override
//   void initState() {
//     super.initState();
//     _loadDetails();
//     _loadAssignedStaff();
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'InstallationModel',
//       );
//       if (assignment != null && mounted) {
//         setState(() {
//           _assignedStaffId = assignment['staffId'];
//           _assignedStaffName = assignment['staffName'];
//         });
//       }
//     } catch (e) {
//       // Handle error silently
//     }
//   }

//   bool _hasAccess() {
//     return widget.userRole == UserRole.owner ||
//         widget.userRole == UserRole.cto ||
//         widget.userRole == UserRole.staff;
//   }

//   Future<void> _loadDetails() async {
//     setState(() => {loading = true, error = null});
//     try {
//       final response = await ApiService.getInstallationDetails(
//         projectId: widget.project.id,
//       );
//       if (response.success && response.data != null) {
//         details = response.data;
//         error = null;
//       } else {
//         details = null;
//         error = response.message;
//       }
//     } catch (e) {
//       details = null;
//       error = e.toString();
//     }
//     setState(() => loading = false);
//   }

//   Future<void> _markStageComplete() async {
//     if (!_hasAccess()) return;

//     setState(() => updating = true);
//     try {
//       await InstallationApiService.markCompleted(widget.project.id);
//       context.read<ProjectStageBloc>().add(
//         CompleteStage(widget.project.id, 11),
//       ); // Dispatch bloc event
//       ToastHelper.showSuccess('Installation stage completed');

//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => QualityCheckOverviewPage(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),
//         ),
//       );
//     } catch (e) {
//       ToastHelper.showError('Failed to complete stage');
//     } finally {
//       setState(() => updating = false);
//     }
//   }

//   Future<void> _editDeadline() async {
//     if (!_hasAccess()) return;
//     final now = DateTime.now();
//     final timer = details?['timer'] ?? {};
//     final currentDeadline = timer['deadLine'] != null
//         ? DateTime.parse(timer['deadLine'])
//         : now.add(const Duration(days: 15));
//     DateTime selectedDeadline = currentDeadline;

//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text('Edit Deadline'),
//         content: StatefulBuilder(
//           builder: (context, setDialog) => Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(selectedDeadline)}',
//               ),
//               SizedBox(height: 16),
//               ElevatedButton(
//                 onPressed: () async {
//                   final d = await showDatePicker(
//                     context: context,
//                     initialDate: selectedDeadline,
//                     firstDate: now,
//                     lastDate: now.add(Duration(days: 365)),
//                   );
//                   if (d != null) {
//                     final t = await showTimePicker(
//                       context: context,
//                       initialTime: TimeOfDay.fromDateTime(selectedDeadline),
//                     );
//                     if (t != null) {
//                       setDialog(() {
//                         selectedDeadline = DateTime(
//                           d.year,
//                           d.month,
//                           d.day,
//                           t.hour,
//                           t.minute,
//                         );
//                       });
//                     }
//                   }
//                 },
//                 child: Text('Pick Date & Time'),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               setState(() => updating = true);
//               try {
//                 await InstallationApiService.updateDeadline(
//                   projectId: widget.project.id,
//                   formId: details!['_id'],
//                   deadLine: selectedDeadline,
//                 );
//                 await _loadDetails();
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('Deadline updated successfully')),
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('Failed to update deadline')),
//                 );
//               }
//               setState(() => updating = false);
//             },
//             child: Text("Update"),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _updateTaskStatus(String taskId, String newStatus) async {
//     setState(() => updating = true);
//     await InstallationApiService.updateTaskStatus(
//       projectId: widget.project.id,
//       taskId: taskId,
//       status: newStatus,
//     );
//     await _loadDetails();
//     setState(() => updating = false);
//   }

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Stage Guidelines'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'installation',
//             onGuidelinesUpdated: () {},
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return SafeArea(
//       child: Scaffold(
//         drawer: ProjectDetailPageDrawer(
//           project: widget.project,
//           organization: widget.organization,
//           userRole: widget.userRole,
//         ),
//         appBar: AppBar(
//           elevation: 1,
//           backgroundColor: Colors.white,
//           leading: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//             builder: (context, state) {
//               bool orderMaterialCompleted = false;
//               if (state is ProjectStageLoaded) {
//                 orderMaterialCompleted =
//                     state.stageState.orderingMaterialCompleted;
//               }
//               return IconButton(
//                 icon: Icon(Icons.arrow_back, color: const Color(0xFF374151)),
//                 onPressed: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => MaterialCheckPage(
//                       project: widget.project,
//                       organization: widget.organization,
//                       userRole: widget.userRole,
//                       ordermaterailCompleted: orderMaterialCompleted,
//                     ),
//                   ),
//                 ),
//               );
//             },
//           ),
//           titleSpacing: 0,
//           title: Row(
//             children: [
//               Icon(
//                 Icons.construction,
//                 color: const Color(0xFF2563EB),
//                 size: 22,
//               ),
//               SizedBox(width: 10),
//               Text(
//                 'Installation',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(18),
//                   fontWeight: FontWeight.w800,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             Builder(
//               builder: (context) => IconButton(
//                 icon: Icon(Icons.menu, color: const Color(0xFF374151)),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),
//           ],
//         ),
//         body: loading
//             ? Center(child: CircularProgressIndicator())
//             : error != null
//             ? _buildErrorBox(responsive)
//             : details == null
//             ? _buildInstallationNotFoundErrorBox(responsive)
//             : RefreshIndicator(
//                 onRefresh: _loadDetails,
//                 child: SingleChildScrollView(
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   padding: EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildActionButtons(responsive),
//                       SizedBox(height: 16),
//                       StaffAssignmentWidget(
//                         project: widget.project,
//                         organization: widget.organization,
//                         userRole: widget.userRole,
//                         stageName: 'InstallationModel',
//                         assignedStaffId: _assignedStaffId,
//                         assignedStaffName: _assignedStaffName,
//                         onStaffAssigned: (staffId, staffName) {
//                           setState(() {
//                             _assignedStaffId = staffId;
//                             _assignedStaffName = staffName;
//                           });
//                         },
//                       ),
//                       SizedBox(height: 16),
//                       _buildStageTimings(),
//                       SizedBox(height: 16),
//                       Text(
//                         "Installation Progress Gallery",
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: responsive.getFontSize(18),
//                         ),
//                       ),
//                       SizedBox(height: 8),
//                       ..._buildTaskCards(),
//                     ],
//                   ),
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget _buildInstallationNotFoundErrorBox(ResponsiveHelper r) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(r.getSpacing(16)),
//         padding: EdgeInsets.all(r.getSpacing(20)),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFEE2E2),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFFFCA5A5)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.red.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.error_outline,
//               color: const Color(0xFFDC2626),
//               size: r.getIconSize(32),
//             ),
//             SizedBox(width: r.getSpacing(16)),
//             Expanded(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Installation Record Not Found',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'Installation record could not be found for this project. Please contact support.',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       color: const Color(0xFF991B1B),
//                       height: 1.4,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildErrorBox(ResponsiveHelper r) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(r.getSpacing(16)),
//         padding: EdgeInsets.all(r.getSpacing(20)),
//         decoration: BoxDecoration(
//           color: const Color(0xFFFEE2E2),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFFFCA5A5)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.red.withOpacity(0.1),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               Icons.error_outline,
//               color: const Color(0xFFDC2626),
//               size: r.getIconSize(32),
//             ),
//             SizedBox(width: r.getSpacing(16)),
//             Expanded(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Error',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       fontWeight: FontWeight.w600,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     error ?? 'An error occurred',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(12),
//                       color: const Color(0xFFA5161D),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildActionButtons(ResponsiveHelper r) {
//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool isCompleted = false;
//         if (state is ProjectStageLoaded) {
//           isCompleted = state.stageState.installationCompleted;
//         }

//         final completedAt = details?['timer']?['completedAt'] != null
//             ? DateTime.parse(details!['timer']['completedAt'])
//             : null;
//         final isStageCompleted = completedAt != null;

//         return Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: r.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: !_hasAccess()
//                           ? null
//                           : updating || loading
//                           ? null
//                           : _markStageComplete,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isStageCompleted
//                             ? const Color(0xFF059669)
//                             : !_hasAccess()
//                             ? const Color(0xFFD1D5DB)
//                             : const Color(0xFF10B981),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: updating
//                           ? SizedBox(
//                               width: r.getIconSize(18),
//                               height: r.getIconSize(18),
//                               child: const CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : Icon(
//                               isStageCompleted
//                                   ? Icons.check_circle
//                                   : Icons.check_circle_outline,
//                               size: r.getIconSize(20),
//                             ),
//                       label: Text(
//                         updating
//                             ? 'Processing...'
//                             : loading
//                             ? 'Loading...'
//                             : isStageCompleted
//                             ? 'Completed'
//                             : 'Mark Complete',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(12)),
//                 Expanded(
//                   child: SizedBox(
//                     height: r.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: _hasAccess()
//                           ? () {
//                               context.read<ProjectStageBloc>().add(
//                                 ResetStage(widget.project.id, 11),
//                               );
//                               ToastHelper.showSuccess(
//                                 'Installation stage reset',
//                               );
//                             }
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _hasAccess()
//                             ? const Color(0xFFDC2626)
//                             : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
//                       label: Text(
//                         'Reset Stage',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: r.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: _hasAccess()
//                           ? () => ToastHelper.showSuccess('Will Update Soon...')
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _hasAccess()
//                             ? const Color(0xFF10B981)
//                             : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.share, size: r.getIconSize(20)),
//                       label: Text(
//                         'Share Doc',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(12)),
//                 Expanded(
//                   child: SizedBox(
//                     height: r.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: _hasAccess()
//                           ? () => _showGuidelinesDialog()
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _hasAccess()
//                             ? const Color(0xFF7C3AED)
//                             : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.help_outline, size: r.getIconSize(20)),
//                       label: Text(
//                         'Guidelines',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildStageTimings() {
//     final timer = details?['timer'] as Map<String, dynamic>? ?? {};
//     String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);
//     final now = DateTime.now();
//     final startedAt = timer['startedAt'] != null
//         ? DateTime.parse(timer['startedAt'])
//         : null;
//     final completedAt = timer['completedAt'] != null
//         ? DateTime.parse(timer['completedAt'])
//         : null;
//     final deadline = timer['deadLine'] != null
//         ? DateTime.parse(timer['deadLine'])
//         : now.add(const Duration(days: 15));
//     final remaining = deadline.difference(now);
//     final remainingText = remaining.isNegative
//         ? 'Overdue'
//         : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.blue, width: 2),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.schedule, color: Colors.blue, size: 24),
//               SizedBox(width: 12),
//               Text(
//                 'Stage Timings',
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
//               ),
//             ],
//           ),
//           SizedBox(height: 16),
//           _stageRow(
//             Icons.play_circle,
//             'Started On',
//             startedAt != null ? fmt(startedAt) : 'Not Started',
//             Colors.blue,
//           ),
//           SizedBox(height: 12),
//           _stageRow(
//             Icons.check_circle,
//             'Completed On',
//             completedAt != null ? fmt(completedAt) : 'Not Completed',
//             Colors.green,
//           ),
//           SizedBox(height: 12),
//           _stageRow(
//             Icons.calendar_today,
//             'Deadline',
//             fmt(deadline),
//             Colors.purple,
//             onEdit: _hasAccess() ? _editDeadline : null,
//           ),
//           SizedBox(height: 12),
//           _stageRow(
//             Icons.access_time,
//             'Remaining',
//             remainingText,
//             Colors.orange,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _stageRow(
//     IconData icon,
//     String label,
//     String value,
//     Color color, {
//     VoidCallback? onEdit,
//   }) {
//     return Row(
//       children: [
//         Icon(icon, size: 20, color: color),
//         SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Text(
//                     label,
//                     style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
//                   ),
//                   if (onEdit != null) ...[
//                     SizedBox(width: 8),
//                     IconButton(
//                       tooltip: 'Edit',
//                       icon: Icon(Icons.edit, size: 18, color: Colors.blue),
//                       onPressed: onEdit,
//                     ),
//                   ],
//                 ],
//               ),
//               SizedBox(height: 2),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.grey[600],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   List<Widget> _buildTaskCards() {
//     final tasks = details?['tasks'] as List? ?? [];
//     if (tasks.isEmpty) {
//       return [
//         Container(
//           padding: EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: Colors.grey[50],
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.grey[300]!),
//           ),
//           child: Center(
//             child: Column(
//               children: [
//                 Icon(Icons.construction, size: 48, color: Colors.grey[400]),
//                 SizedBox(height: 12),
//                 Text(
//                   'No Installation Tasks Yet',
//                   style: TextStyle(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//                 Text(
//                   'Tasks will appear here once they are created',
//                   style: TextStyle(fontSize: 14, color: Colors.grey[500]),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ];
//     }

//     return tasks
//         .map<Widget>(
//           (task) => _TaskCard(task: task, onStatusUpdate: _updateTaskStatus),
//         )
//         .toList();
//   }
// }

// class _TaskCard extends StatefulWidget {
//   final Map<String, dynamic> task;
//   final Function(String, String) onStatusUpdate;

//   const _TaskCard({required this.task, required this.onStatusUpdate});

//   @override
//   State<_TaskCard> createState() => _TaskCardState();
// }

// class _TaskCardState extends State<_TaskCard> {
//   bool _isExpanded = false;

//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'pending':
//         return Colors.orange;
//       case 'in progress':
//         return Colors.blue;
//       case 'submitted':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final task = widget.task;
//     final images = task['images'] as List? ?? [];
//     final status = task['status'] ?? 'pending';
//     final workName = task['workName']?.toString().trim();
//     final displayName = (workName?.isEmpty ?? true)
//         ? 'Installation Task'
//         : workName!;

//     return Container(
//       margin: EdgeInsets.only(bottom: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           InkWell(
//             onTap: () => setState(() => _isExpanded = !_isExpanded),
//             borderRadius: BorderRadius.circular(12),
//             child: Padding(
//               padding: EdgeInsets.all(16),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: _getStatusColor(status).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: Icon(
//                       Icons.construction,
//                       color: _getStatusColor(status),
//                       size: 20,
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           displayName,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         SizedBox(height: 4),
//                         Row(
//                           children: [
//                             Container(
//                               padding: EdgeInsets.symmetric(
//                                 horizontal: 8,
//                                 vertical: 4,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: _getStatusColor(status).withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               child: Text(
//                                 status.toUpperCase(),
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w600,
//                                   color: _getStatusColor(status),
//                                 ),
//                               ),
//                             ),
//                             SizedBox(width: 8),
//                             Text(
//                               '${images.length} images',
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[600],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                   Icon(
//                     _isExpanded ? Icons.expand_less : Icons.expand_more,
//                     color: Colors.grey[600],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_isExpanded) ...[
//             Divider(height: 1),
//             Padding(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Text(
//                         'Status:',
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.grey[700],
//                         ),
//                       ),
//                       SizedBox(width: 12),
//                       Expanded(
//                         child: DropdownButtonFormField<String>(
//                           value: status,
//                           decoration: InputDecoration(
//                             contentPadding: EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 8,
//                             ),
//                             border: OutlineInputBorder(
//                               borderRadius: BorderRadius.circular(8),
//                               borderSide: BorderSide(color: Colors.grey[300]!),
//                             ),
//                           ),
//                           items: ['pending', 'in progress', 'submitted']
//                               .map(
//                                 (s) => DropdownMenuItem(
//                                   value: s,
//                                   child: Text(
//                                     s.toUpperCase(),
//                                     style: TextStyle(
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ),
//                               )
//                               .toList(),
//                           onChanged: (newStatus) {
//                             if (newStatus != null && newStatus != status) {
//                               widget.onStatusUpdate(task['_id'], newStatus);
//                             }
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 16),
//                   Text(
//                     'Images (${images.length})',
//                     style: TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.grey[700],
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   if (images.isEmpty)
//                     Container(
//                       padding: EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         borderRadius: BorderRadius.circular(8),
//                         border: Border.all(color: Colors.grey[200]!),
//                       ),
//                       child: Center(
//                         child: Column(
//                           children: [
//                             Icon(
//                               Icons.image_outlined,
//                               size: 32,
//                               color: Colors.grey[400],
//                             ),
//                             SizedBox(height: 8),
//                             Text(
//                               'No images uploaded yet',
//                               style: TextStyle(
//                                 fontSize: 14,
//                                 color: Colors.grey[500],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                   else
//                     Container(
//                       height: 100,
//                       child: ListView.builder(
//                         scrollDirection: Axis.horizontal,
//                         itemCount: images.length,
//                         itemBuilder: (context, index) => GestureDetector(
//                           onTap: () {
//                             final imageUrls = images
//                                 .map<String>((img) => img['url'] as String)
//                                 .toList();
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => ImageGalleryViewer(
//                                   imageUrls: imageUrls,
//                                   initialIndex: index,
//                                 ),
//                               ),
//                             );
//                           },
//                           child: Container(
//                             width: 100,
//                             margin: EdgeInsets.only(right: 8),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(8),
//                               border: Border.all(color: Colors.grey[300]!),
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(8),
//                               child: Image.network(
//                                 images[index]['url'],
//                                 fit: BoxFit.cover,
//                                 loadingBuilder:
//                                     (context, child, loadingProgress) {
//                                       if (loadingProgress == null) return child;
//                                       return Center(
//                                         child: CircularProgressIndicator(
//                                           strokeWidth: 2,
//                                         ),
//                                       );
//                                     },
//                                 errorBuilder: (context, error, stackTrace) {
//                                   return Container(
//                                     color: Colors.grey[200],
//                                     child: Icon(
//                                       Icons.image,
//                                       color: Colors.grey[400],
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
// }

// //
// // List<Widget> _buildTaskCards() {
// //     final tasks = details?['tasks'] as List? ?? [];
// //     if (tasks.isEmpty) {
// //       return [
// //         Container(
// //           padding: EdgeInsets.all(24),
// //           decoration: BoxDecoration(
// //             color: Colors.grey[50],
// //             borderRadius: BorderRadius.circular(12),
// //             border: Border.all(color: Colors.grey[300]!),
// //           ),
// //           child: Center(
// //             child: Column(
// //               children: [
// //                 Icon(Icons.construction, size: 48, color: Colors.grey[400]),
// //                 SizedBox(height: 12),
// //                 Text('No Installation Tasks Yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey[600])),
// //                 Text('Tasks will appear here once they are created', style: TextStyle(fontSize: 14, color: Colors.grey[500])),
// //               ],
// //             ),
// //           ),
// //         )
// //       ];
// //     }
// //
// //     return tasks.map<Widget>((task) => _TaskCard(task: task, onStatusUpdate: _updateTaskStatus)).toList();
// //   }
// // }
// //
// // class _TaskCard extends StatefulWidget {
// //   final Map<String, dynamic> task;
// //   final Function(String, String) onStatusUpdate;
// //
// //   const _TaskCard({required this.task, required this.onStatusUpdate});
// //
// //   @override
// //   State<_TaskCard> createState() => _TaskCardState();
// // }
// //
// // class _TaskCardState extends State<_TaskCard> {
// //   bool _isExpanded = false;
// //
// //   Color _getStatusColor(String status) {
// //     switch (status) {
// //       case 'pending': return Colors.orange;
// //       case 'in progress': return Colors.blue;
// //       case 'submitted': return Colors.green;
// //       default: return Colors.grey;
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final task = widget.task;
// //     final images = task['images'] as List? ?? [];
// //     final status = task['status'] ?? 'pending';
// //     final workName = task['workName']?.toString().trim();
// //     final displayName = (workName?.isEmpty ?? true) ? 'Installation Task' : workName!;
// //
// //     return Container(
// //       margin: EdgeInsets.only(bottom: 12),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(12),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.05),
// //             blurRadius: 8,
// //             offset: Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         children: [
// //           InkWell(
// //             onTap: () => setState(() => _isExpanded = !_isExpanded),
// //             borderRadius: BorderRadius.circular(12),
// //             child: Padding(
// //               padding: EdgeInsets.all(16),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     padding: EdgeInsets.all(8),
// //                     decoration: BoxDecoration(
// //                       color: _getStatusColor(status).withOpacity(0.1),
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     child: Icon(
// //                       Icons.construction,
// //                       color: _getStatusColor(status),
// //                       size: 20,
// //                     ),
// //                   ),
// //                   SizedBox(width: 12),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           displayName,
// //                           style: TextStyle(
// //                             fontSize: 16,
// //                             fontWeight: FontWeight.w600,
// //                             color: Colors.black87,
// //                           ),
// //                         ),
// //                         SizedBox(height: 4),
// //                         Row(
// //                           children: [
// //                             Container(
// //                               padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
// //                               decoration: BoxDecoration(
// //                                 color: _getStatusColor(status).withOpacity(0.1),
// //                                 borderRadius: BorderRadius.circular(12),
// //                               ),
// //                               child: Text(
// //                                 status.toUpperCase(),
// //                                 style: TextStyle(
// //                                   fontSize: 12,
// //                                   fontWeight: FontWeight.w600,
// //                                   color: _getStatusColor(status),
// //                                 ),
// //                               ),
// //                             ),
// //                             SizedBox(width: 8),
// //                             Text(
// //                               '${images.length} images',
// //                               style: TextStyle(
// //                                 fontSize: 12,
// //                                 color: Colors.grey[600],
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                   Icon(
// //                     _isExpanded ? Icons.expand_less : Icons.expand_more,
// //                     color: Colors.grey[600],
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           if (_isExpanded) ...[
// //             Divider(height: 1),
// //             Padding(
// //               padding: EdgeInsets.all(16),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Row(
// //                     children: [
// //                       Text(
// //                         'Status:',
// //                         style: TextStyle(
// //                           fontSize: 14,
// //                           fontWeight: FontWeight.w600,
// //                           color: Colors.grey[700],
// //                         ),
// //                       ),
// //                       SizedBox(width: 12),
// //                       Expanded(
// //                         child: DropdownButtonFormField<String>(
// //                           value: status,
// //                           decoration: InputDecoration(
// //                             contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// //                             border: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(8),
// //                               borderSide: BorderSide(color: Colors.grey[300]!),
// //                             ),
// //                           ),
// //                           items: ['pending', 'in progress', 'submitted']
// //                               .map((s) => DropdownMenuItem(
// //                             value: s,
// //                             child: Text(
// //                               s.toUpperCase(),
// //                               style: TextStyle(
// //                                 fontSize: 14,
// //                                 fontWeight: FontWeight.w500,
// //                               ),
// //                             ),
// //                           ))
// //                               .toList(),
// //                           onChanged: (newStatus) {
// //                             if (newStatus != null && newStatus != status) {
// //                               widget.onStatusUpdate(task['_id'], newStatus);
// //                             }
// //                           },
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                   SizedBox(height: 16),
// //                   Text(
// //                     'Images (${images.length})',
// //                     style: TextStyle(
// //                       fontSize: 14,
// //                       fontWeight: FontWeight.w600,
// //                       color: Colors.grey[700],
// //                     ),
// //                   ),
// //                   SizedBox(height: 8),
// //                   if (images.isEmpty)
// //                     Container(
// //                       padding: EdgeInsets.all(20),
// //                       decoration: BoxDecoration(
// //                         color: Colors.grey[50],
// //                         borderRadius: BorderRadius.circular(8),
// //                         border: Border.all(color: Colors.grey[200]!),
// //                       ),
// //                       child: Center(
// //                         child: Column(
// //                           children: [
// //                             Icon(Icons.image_outlined, size: 32, color: Colors.grey[400]),
// //                             SizedBox(height: 8),
// //                             Text(
// //                               'No images uploaded yet',
// //                               style: TextStyle(
// //                                 fontSize: 14,
// //                                 color: Colors.grey[500],
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     )
// //                   else
// //                     Container(
// //                       height: 100,
// //                       child: ListView.builder(
// //                         scrollDirection: Axis.horizontal,
// //                         itemCount: images.length,
// //                         itemBuilder: (context, index) => GestureDetector(
// //                           onTap: () {
// //                             final imageUrls = images.map<String>((img) => img['url'] as String).toList();
// //                             Navigator.push(
// //                               context,
// //                               MaterialPageRoute(
// //                                 builder: (context) => ImageGalleryViewer(
// //                                   imageUrls: imageUrls,
// //                                   initialIndex: index,
// //                                 ),
// //                               ),
// //                             );
// //                           },
// //                           child: Container(
// //                             width: 100,
// //                             margin: EdgeInsets.only(right: 8),
// //                             decoration: BoxDecoration(
// //                               borderRadius: BorderRadius.circular(8),
// //                               border: Border.all(color: Colors.grey[300]!),
// //                             ),
// //                             child: ClipRRect(
// //                               borderRadius: BorderRadius.circular(8),
// //                               child: Image.network(
// //                                 images[index]['url'],
// //                                 fit: BoxFit.cover,
// //                                 loadingBuilder: (context, child, loadingProgress) {
// //                                   if (loadingProgress == null) return child;
// //                                   return Center(child: CircularProgressIndicator(strokeWidth: 2));
// //                                 },
// //                                 errorBuilder: (context, error, stackTrace) {
// //                                   return Container(
// //                                     color: Colors.grey[200],
// //                                     child: Icon(Icons.image, color: Colors.grey[400]),
// //                                   );
// //                                 },
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ],
// //       ),
// //     );
// //   }
// // }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/services/installation_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/views/project/material_check.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';
import '../../bloc/project_stage/project_stage_state.dart';
import 'Quality_check_page.dart';

// ─── UI tokens ────────────────────────────────────────────────────────────────
const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
);
const _accentBlue = Color(0xFF5B89FF);
const _textPrimary = Color(0xFF343D49);
const _textSecond = Color(0xFF64748B);
const _textMuted = Color(0xFF94A3B8);
const _bgCard = Color(0xFFF8FAFF);
const _bgItem = Color(0xFFF1F5FF);
const _borderColor = Color(0xFF5B89FF);
// ─────────────────────────────────────────────────────────────────────────────

class InstallationPage extends StatefulWidget {
  final Project project;
  final UserRole userRole;
  final Organization organization;

  const InstallationPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.organization,
  }) : super(key: key);

  @override
  State<InstallationPage> createState() => _InstallationPageState();
}

class _InstallationPageState extends State<InstallationPage> {
  Map<String, dynamic>? details;
  bool loading = true;
  bool updating = false;
  String? error;
  String? _assignedStaffId;
  String? _assignedStaffName;

  // For stage-progress card
  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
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
          _assignedStaffId = assignment['staffId']?.toString();
          _assignedStaffName = assignment['staffName']?.toString();
        });
      }
    } catch (_) {}
  }

  bool _hasAccess() {
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  Future<void> _loadDetails() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }
    try {
      final response = await ApiService.getInstallationDetails(
        projectId: widget.project.id,
      );
      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;

        final timer = data['timer'] as Map<String, dynamic>?;
        final deadline = timer?['deadLine'] != null
            ? DateTime.tryParse(timer!['deadLine'])
            : null;
        final completedAt = timer?['completedAt'] != null
            ? DateTime.tryParse(timer!['completedAt'])
            : null;

        if (mounted) {
          setState(() {
            details = data;
            error = null;
            completedBeforeDeadline = (deadline != null && completedAt != null)
                ? completedAt.isBefore(deadline)
                : false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            details = null;
            error = response.message;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          details = null;
          error = e.toString();
        });
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> _markStageComplete() async {
    if (!_hasAccess()) return;
    if (mounted) setState(() => updating = true);
    try {
      await InstallationApiService.markCompleted(widget.project.id);
      if (mounted) {
        context.read<ProjectStageBloc>().add(
          CompleteStage(widget.project.id, 11),
        );
        ToastHelper.showSuccess('Installation stage completed');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => QualityCheckOverviewPage(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole,
            ),
          ),
        );
      }
    } catch (_) {
      ToastHelper.showError('Failed to complete stage');
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }

  Future<void> _editDeadline() async {
    if (!_hasAccess()) return;
    final now = DateTime.now();
    final timer = details?['timer'] as Map<String, dynamic>? ?? {};
    final currentDeadline = timer['deadLine'] != null
        ? DateTime.parse(timer['deadLine'].toString())
        : now.add(const Duration(days: 15));
    DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Deadline',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: StatefulBuilder(
          builder: (context, ss) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: _textSecond,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: _textPrimary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: sel.isBefore(now) ? now : sel,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (d != null) {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(sel),
                    );
                    if (t != null) {
                      ss(
                        () => sel = DateTime(
                          d.year,
                          d.month,
                          d.day,
                          t.hour,
                          t.minute,
                        ),
                      );
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_calendar_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Select Date & Time',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (mounted) setState(() => updating = true);
              try {
                await InstallationApiService.updateDeadline(
                  projectId: widget.project.id,
                  formId: details!['_id']?.toString() ?? '',
                  deadLine: sel,
                );
                await _loadDetails();
                ToastHelper.showSuccess('Deadline updated successfully');
              } catch (_) {
                ToastHelper.showError('Failed to update deadline');
              }
              if (mounted) setState(() => updating = false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: _accentBlue),
            child: const Text(
              'Update',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTaskStatus(String taskId, String newStatus) async {
    if (mounted) setState(() => updating = true);
    try {
      await InstallationApiService.updateTaskStatus(
        projectId: widget.project.id,
        taskId: taskId,
        status: newStatus,
      );
      await _loadDetails();
    } catch (_) {
      ToastHelper.showError('Failed to update task status');
    }
    if (mounted) setState(() => updating = false);
  }

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Stage Guidelines',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: _textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'installation',
            onGuidelinesUpdated: () {},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isStageCompleted = false;
        final isLoading = state is ProjectStageLoading;

        if (state is ProjectStageLoaded) {
          isStageCompleted = state.stageState.installationCompleted;
        }

        return Scaffold(
          backgroundColor: _bgItem,

          // ── AppBar ──────────────────────────────────────────────────────
          appBar: AppBar(
            backgroundColor: _bgItem,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: _textSecond),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Installation',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(17),
                    fontWeight: FontWeight.w500,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        gradient: _gradient,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: Text(
                        'Stage Active',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: _hasAccess() ? _showGuidelinesDialog : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _bgItem,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _borderColor.withOpacity(0.25)),
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) => _gradient.createShader(b),
                          child: const Icon(
                            Icons.lightbulb_outline,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 5),
                        ShaderMask(
                          shaderCallback: (b) => _gradient.createShader(b),
                          child: Text(
                            'Guidelines',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          drawer: ProjectDetailPageDrawer(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),

          // ── Bottom Bar ───────────────────────────────────────────────────
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: isStageCompleted || !_hasAccess() || updating || loading
                  ? null
                  : _markStageComplete,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: isStageCompleted
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF3D6ADB),
                            Color(0xFF7A96E8),
                            Color(0xFF8FA8F0),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        )
                      : !_hasAccess()
                      ? const LinearGradient(
                          colors: [Color(0xFFB0BEC5), Color(0xFFCFD8DC)],
                        )
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF5887FF),
                            Color(0xFFA0B6FF),
                            Color(0xFFA4B9FF),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF5887FF).withOpacity(0.30),
                      blurRadius: 18,
                      spreadRadius: 1,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: updating
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isStageCompleted
                                  ? Icons.check_circle
                                  : Icons.done,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              loading
                                  ? 'Loading...'
                                  : isStageCompleted
                                  ? 'Completed'
                                  : 'Mark as Complete',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),

          // ── Body ─────────────────────────────────────────────────────────
          body: SafeArea(
            child: loading || isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _accentBlue),
                  )
                : error != null
                ? _buildErrorBox(r)
                : details == null
                ? _buildNotFoundBox(r)
                : RefreshIndicator(
                    color: _accentBlue,
                    onRefresh: _loadDetails,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(r.getSpacing(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStageProgressCard(r),
                          SizedBox(height: r.getSpacing(16)),
                          _buildStaffMember(r),
                          SizedBox(height: r.getSpacing(16)),
                          _buildTasksSection(r),
                          const SizedBox(height: 80),
                        ],
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  STAGE PROGRESS CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildStageProgressCard(ResponsiveHelper r) {
    final timer = details?['timer'] as Map<String, dynamic>?;
    final startedAt = timer?['startedAt'] != null
        ? _parseSafe(timer!['startedAt'])
        : null;
    final deadline = timer?['deadLine'] != null
        ? _parseSafe(timer!['deadLine'])
        : null;
    final completedAt = timer?['completedAt'] != null
        ? _parseSafe(timer!['completedAt'])
        : null;

    int step = 0;
    if (startedAt != null) step = 1;
    if (deadline != null) step = 2;
    if (completedAt != null) step = 3;

    String fmt(DateTime? d) =>
        d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

    String calcDays(DateTime? start, DateTime? end) {
      if (start == null) return '0 days';
      return '${(end ?? DateTime.now()).difference(start).inDays} days';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.white, size: 17),
                  const SizedBox(width: 6),
                  Text(
                    'Stage Progress',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _hasAccess() ? _editDeadline : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.28)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.edit_calendar_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Edit',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Progress line
          Row(
            children: [
              _circle(step >= 1, r),
              _line(step >= 2),
              _circle(step >= 2, r),
              _line(step >= 3),
              _circle(step >= 3, r),
            ],
          ),

          const SizedBox(height: 10),

          // Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stageLabel('Started', fmt(startedAt), r),
              _stageLabel('Completed', fmt(completedAt), r),
              _stageLabel('Deadline', fmt(deadline), r),
            ],
          ),

          const SizedBox(height: 14),

          // Info boxes
          Row(
            children: [
              Expanded(
                child: _infoBox(
                  'Days Taken',
                  calcDays(startedAt, completedAt),
                  r,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _infoBox(
                  'Status',
                  completedAt != null
                      ? (completedBeforeDeadline ? 'Early' : 'Delayed')
                      : 'In Progress',
                  r,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  DateTime _parseSafe(String s) {
    final p = DateTime.parse(s);
    if (!s.endsWith('Z') && !s.contains('+')) return p;
    return p.toLocal();
  }

  Widget _circle(bool active, ResponsiveHelper r) => Container(
    width: r.getSpacing(26),
    height: r.getSpacing(26),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(active ? 1.0 : 0.28),
    ),
    child: active
        ? Icon(
            Icons.check,
            size: r.getIconSize(14),
            color: const Color(0xFF5E84D8),
          )
        : null,
  );

  Widget _line(bool active) => Expanded(
    child: Container(
      height: 2,
      color: Colors.white.withOpacity(active ? 0.80 : 0.30),
    ),
  );

  Widget _stageLabel(String title, String date, ResponsiveHelper r) => Column(
    children: [
      Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(11),
          fontWeight: FontWeight.w400,
        ),
      ),
      SizedBox(height: r.getSpacing(4)),
      Text(
        date,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(10),
        ),
      ),
    ],
  );

  Widget _infoBox(String title, String value, ResponsiveHelper r) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.16),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white.withOpacity(0.20)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.80),
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(11),
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: r.getFontSize(14),
          ),
        ),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════════════
  //  STAFF MEMBER
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildStaffMember(ResponsiveHelper r) {
    return StaffAssignmentWidget(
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
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  TASKS SECTION
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildTasksSection(ResponsiveHelper r) {
    final tasks = details?['tasks'] as List? ?? [];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.construction,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Installation Progress Gallery',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(14)),
          if (tasks.isEmpty)
            _buildEmptyTasksState(r)
          else
            // FIX: whereType ensures tasks are always properly typed
            ...tasks.whereType<Map<String, dynamic>>().map<Widget>(
              (task) => _TaskCard(
                task: task,
                onStatusUpdate: _updateTaskStatus,
                r: r,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyTasksState(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(40)),
      decoration: BoxDecoration(
        color: _bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => _gradient.createShader(b),
              child: Icon(
                Icons.construction,
                size: r.getIconSize(52),
                color: Colors.white,
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
            Text(
              'No Installation Tasks Yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: r.getSpacing(6)),
            Text(
              'Tasks will appear here once they are created',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: _textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  ERROR / NOT FOUND BOXES
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildErrorBox(ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(r.getSpacing(24)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFCA5A5).withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: Color(0xFFDC2626),
                    size: 32,
                  ),
                ),
              ),
              SizedBox(height: r.getSpacing(16)),
              Text(
                'Something Went Wrong',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFDC2626),
                ),
              ),
              SizedBox(height: r.getSpacing(10)),
              Container(
                padding: EdgeInsets.all(r.getSpacing(12)),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  error ?? 'An error occurred',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    color: _textSecond,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: r.getSpacing(20)),
              GestureDetector(
                onTap: _loadDetails,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEF4444), Color(0xFFF87171)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Retry',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotFoundBox(ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(r.getSpacing(24)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFCA5A5).withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.red.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(
                    Icons.search_off_rounded,
                    color: Color(0xFFDC2626),
                    size: 32,
                  ),
                ),
              ),
              SizedBox(height: r.getSpacing(16)),
              Text(
                'Record Not Found',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFDC2626),
                ),
              ),
              SizedBox(height: r.getSpacing(10)),
              Text(
                'Installation record could not be found for this project. Please contact support.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  color: _textSecond,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  _TaskCard
// ═══════════════════════════════════════════════════════════════════════════════

class _TaskCard extends StatefulWidget {
  final Map<String, dynamic> task;
  final Function(String, String) onStatusUpdate;
  final ResponsiveHelper r;

  const _TaskCard({
    required this.task,
    required this.onStatusUpdate,
    required this.r,
  });

  @override
  State<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<_TaskCard> {
  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'in progress':
        return _accentBlue;
      case 'submitted':
        return const Color(0xFF10B981);
      default:
        return _textMuted;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.hourglass_bottom;
      case 'in progress':
        return Icons.autorenew;
      case 'submitted':
        return Icons.check_circle;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final task = widget.task;
    final images = task['images'] as List? ?? [];
    final status = task['status']?.toString() ?? 'pending';
    final workName = task['workName']?.toString().trim();
    final displayName = (workName?.isEmpty ?? true)
        ? 'Installation Task'
        : workName!;

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: _bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor.withOpacity(0.15)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: r.getIconContainerSize(40),
            height: r.getIconContainerSize(40),
            decoration: BoxDecoration(
              color: _statusColor(status).withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                _statusIcon(status),
                color: _statusColor(status),
                size: r.getIconSize(20),
              ),
            ),
          ),
          title: Text(
            displayName,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          subtitle: Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: r.getSpacing(8),
                  vertical: r.getSpacing(3),
                ),
                decoration: BoxDecoration(
                  color: _statusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(10),
                    fontWeight: FontWeight.w600,
                    color: _statusColor(status),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${images.length} images',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(11),
                  color: _textMuted,
                ),
              ),
            ],
          ),
          trailing: Icon(
            Icons.expand_more,
            size: r.getIconSize(16),
            color: _textSecond,
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                r.getSpacing(12),
                0,
                r.getSpacing(12),
                r.getSpacing(14),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _borderColor.withOpacity(0.12)),
                ),
                padding: EdgeInsets.all(r.getSpacing(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status dropdown header
                    Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) => _gradient.createShader(b),
                          child: Icon(
                            Icons.tune,
                            size: r.getIconSize(16),
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Update Status',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w600,
                            color: _textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.getSpacing(8)),

                    // Status dropdown
                    DropdownButtonFormField<String>(
                      value: status,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        filled: true,
                        fillColor: _bgItem,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: _textPrimary,
                      ),
                      items: ['pending', 'in progress', 'submitted']
                          .map(
                            (s) => DropdownMenuItem(
                              value: s,
                              child: Text(s.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (newStatus) {
                        if (newStatus != null && newStatus != status) {
                          // FIX: use toString() on _id to avoid dynamic key issues
                          widget.onStatusUpdate(
                            task['_id']?.toString() ?? '',
                            newStatus,
                          );
                        }
                      },
                    ),

                    SizedBox(height: r.getSpacing(16)),

                    // Images header
                    Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) => _gradient.createShader(b),
                          child: Icon(
                            Icons.photo_library,
                            size: r.getIconSize(16),
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Images (${images.length})',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w600,
                            color: _textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.getSpacing(10)),

                    if (images.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: r.getSpacing(24),
                        ),
                        decoration: BoxDecoration(
                          color: _bgItem,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              ShaderMask(
                                shaderCallback: (b) =>
                                    _gradient.createShader(b),
                                child: Icon(
                                  Icons.image_outlined,
                                  size: r.getIconSize(36),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: r.getSpacing(8)),
                              Text(
                                'No images uploaded yet',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(12),
                                  color: _textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 100,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: images.length,
                          itemBuilder: (context, index) {
                            // FIX: safely cast each image entry
                            final img = images[index];
                            final imageUrl = img is Map
                                ? img['url']?.toString()
                                : null;
                            if (imageUrl == null)
                              return const SizedBox.shrink();

                            return GestureDetector(
                              onTap: () {
                                final imageUrls = images
                                    .whereType<Map>()
                                    .map((i) => i['url']?.toString() ?? '')
                                    .where((u) => u.isNotEmpty)
                                    .toList();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ImageGalleryViewer(
                                      imageUrls: imageUrls,
                                      initialIndex: index,
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                width: 100,
                                margin: EdgeInsets.only(right: r.getSpacing(8)),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _borderColor.withOpacity(0.2),
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    loadingBuilder: (_, child, progress) =>
                                        progress == null
                                        ? child
                                        : const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: _accentBlue,
                                            ),
                                          ),
                                    errorBuilder: (_, __, ___) => Container(
                                      color: _bgItem,
                                      child: const Icon(
                                        Icons.image,
                                        color: _textMuted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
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
