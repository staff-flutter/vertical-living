// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:dio/dio.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/views/project/project_delivery.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/services/cleaning_apis.dart';
// import 'package:vertical_living/services/quality/quality_check_apis.dart';
// import 'package:vertical_living/services/installation_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import '../../bloc/project_stage/project_stage_state.dart';
// import '../../services/staff/staff assignment service.dart';
// import '../../widgets/staff_assignment_widget.dart';
// import '../../widgets/stage_guideline_widget.dart';
// import '../../widgets/image_gallery_viewer.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'Quality_check_page.dart';

// class CleaningOverviewPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole; // 'owner', 'staff', 'CTO', 'worker'
//   final bool qualityCheckCompleted;
//   const CleaningOverviewPage({Key? key, required this.project, required this.userRole, required this.organization, this.qualityCheckCompleted = false}) : super(key: key);

//   @override
//   State<CleaningOverviewPage> createState() => _CleaningOverviewPageState();
// }

// class _CleaningOverviewPageState extends State<CleaningOverviewPage> {
//   Map<String, dynamic>? data;
//   Map<String, dynamic>? _qualityCheckDetails;
//   Map<String, dynamic>? _installationDetails;
//   bool loading = true, updating = false;
//   bool _loadingStatuses = true;
//   String? error;
//   String? _assignedStaffId;
//   String? _assignedStaffName;

//   @override
//   void initState() {
//     super.initState();

//     _loadStatuses();
//     _load();
//     _loadAssignedStaff();
//   }

//   Future<void> _loadStatuses() async {
//     setState(() => _loadingStatuses = true);
//     try {
//       // Only fetch quality check details to validate completion status
//       _qualityCheckDetails = await QualityCheckApi.fetchDetails(widget.project.id);

//       // Installation details are not required for cleaning access, so we can skip it if it fails
//       try {
//         _installationDetails = await InstallationApiService.fetchAllDetails(widget.project.id);

//       } catch (e) {

//         _installationDetails = {};
//       }
//     } catch (e) {

//       _qualityCheckDetails = {};
//       _installationDetails = {};
//     }
//     setState(() => _loadingStatuses = false);
//   }

//   bool _hasQualityCheckCompleted() {
//     // Check both API response and status
//     final hasCompletedAt = _qualityCheckDetails?['timer']?['completedAt'] != null;
//     final hasCompletedStatus = _qualityCheckDetails?['status'] == 'completed';
//     final isCompleted = hasCompletedAt || hasCompletedStatus;

//     return isCompleted;
//   }

//   bool _isInstallationCompleted() {
//     return _installationDetails?['timer']?['completedAt'] != null;
//   }
//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'CleaningAndSanitationModel',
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

//   bool _canEdit() {
//     final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
//     final canEdit = ['owner', 'staff', 'cto'].contains(roleStr);

//     return canEdit;
//   }

//   bool _canView() {
//     final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
//     final canView = ['owner', 'staff', 'cto', 'worker'].contains(roleStr);

//     return canView;
//   }

//   Future<void> _load() async {
//     if (!_canView()) {

//       setState(() {
//         loading = false;
//         error = 'Access denied. You do not have permission to view cleaning data.';
//       });
//       return;
//     }

//     setState(() => loading = true);
//     try {

//       data = await CleaningApi.getProjectCleaning(widget.project.id);

//     } catch (e) {

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error loading cleaning data: $e'))
//       );
//     }
//     setState(() => loading = false);
//   }

//   Widget _buildStageTimings(double scale) {
//     final timer = data?['timer'] ?? {};
//     final startedAt = timer['startedAt'] != null ? DateTime.parse(timer['startedAt']) : null;
//     final completedAt = timer['completedAt'] != null ? DateTime.parse(timer['completedAt']) : null;
//     final deadline = timer['deadLine'] != null ? DateTime.parse(timer['deadLine']) : DateTime.now().add(Duration(days: 15));
//     final remaining = deadline.difference(DateTime.now());
//     final remainingText = remaining.isNegative ? 'Overdue'
//         : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';
//     String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

//     return Container(
//       margin: EdgeInsets.only(bottom: 13 * scale),
//       padding: EdgeInsets.all(14 * scale),
//       decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: Color(0xFF2563EB), width: 2),
//           boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: Offset(0, 2))]
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(children: [
//             Icon(Icons.schedule, color: Color(0xFF2563EB), size: 24 * scale),
//             SizedBox(width: 12 * scale),
//             Text('Stage Timings', style: TextStyle(fontSize: 16 * scale, fontWeight: FontWeight.w700, color: Color(0xFF1F2937))),
//           ]),
//           SizedBox(height: 8 * scale),
//           _stageRow(scale, Icons.play_circle, 'Started On', startedAt != null ? fmt(startedAt) : 'Not Started', 0xFF3B82F6),
//           _stageRow(scale, Icons.check_circle, 'Completed On', completedAt != null ? fmt(completedAt) : 'Mark as Complete', 0xFF10B981),
//           _stageRow(scale, Icons.calendar_today, 'Deadline', fmt(deadline), 0xFFA855F7, onEdit: _canEdit() ? _editDeadline : null),
//           _stageRow(scale, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
//         ],
//       ),
//     );
//   }

//   Widget _stageRow(double scale, IconData icon, String label, String value, int color, {VoidCallback? onEdit}) {
//     return Padding(
//       padding: EdgeInsets.only(top: 8 * scale),
//       child: Row(
//         children: [
//           Icon(icon, size: 19 * scale, color: Color(color)),
//           SizedBox(width: 10 * scale),
//           Expanded(
//             child: Text.rich(
//               TextSpan(
//                 text: '$label: ',
//                 style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12 * scale),
//                 children: [TextSpan(text: value, style: TextStyle(fontWeight: FontWeight.normal, color: Colors.grey[800]))],
//               ),
//             ),
//           ),
//           if (onEdit != null)
//             IconButton(
//               tooltip: 'Edit',
//               icon: Icon(Icons.edit, size: 16 * scale, color: Colors.blue[700]),
//               onPressed: onEdit,
//             ),
//         ],
//       ),
//     );
//   }

//   Future<void> _editDeadline() async {
//     if (!_canEdit()) return;
//     final now = DateTime.now();
//     final timer = data?['timer'] ?? {};
//     final deadline = timer['deadLine'] != null ? DateTime.parse(timer['deadLine']) : now.add(Duration(days: 15));
//     DateTime selected = deadline;

//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text('Edit Deadline'),
//         content: StatefulBuilder(builder: (context, setDialog) => Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text('Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(selected)}'),
//             SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () async {
//                 final d = await showDatePicker(
//                   context: context,
//                   initialDate: selected,
//                   firstDate: now,
//                   lastDate: now.add(Duration(days: 360))
//                 );
//                 if (d != null) {
//                   final t = await showTimePicker(
//                     context: context,
//                     initialTime: TimeOfDay.fromDateTime(selected)
//                   );
//                   if (t != null) {
//                     setDialog(() {
//                       selected = DateTime(d.year, d.month, d.day, t.hour, t.minute);
//                     });
//                   }
//                 }
//               },
//               child: Text('Pick Date & Time'),
//             ),
//           ],
//         )),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(ctx), child: Text("Cancel")),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               setState(() => updating = true);
//               try {
//                 await CleaningApi.updateDeadline(
//                   widget.project.id,
//                   data!['_id'],
//                   selected,
//                 );
//                 await _load();
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('Deadline updated successfully'))
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text(e.toString()))
//                 );
//               }
//               setState(() => updating = false);
//             },
//             child: Text("Update"),
//           )
//         ],
//       ),
//     );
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
//             stageName: 'cleaning',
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

//   Future<void> _markCompleted() async {

//     setState(() => updating = true);
//     try {
//       await CleaningApi.markCompleted(widget.project.id);

//       await _load();
//       Navigator.push(context, MaterialPageRoute(builder: (_)=>ProjectDeliveryPage(project: widget.project,userRole: widget.userRole, organizationId: widget.organization)));
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Cleaning stage marked as completed'))
//       );
//     } catch (e) {

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e'))
//       );
//     } finally {
//       setState(() => updating = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//     final width = size.width;
//     final height = size.height;
//     final isWide = width > 640;
//     final scale = width > 420 ? 1.1 : 1.0;
//     final rooms = (data?['rooms'] as List?) ?? [];
//     final completed = data?['timer']?['completedAt'] != null;
//     final ResponsiveHelper r =ResponsiveHelper(context);
//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading:Padding(
//             padding: EdgeInsets.only(left: r.getSpacing(12)),
//             child: BackButtonWidget(
//               color: const Color(0xFF374151),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => QualityCheckOverviewPage(
//                       project: widget.project,
//                       organization: widget.organization,
//                       userRole: widget.userRole,

//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           title: Text(
//             "Cleaning & Sanitation",
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: isWide ? 20 : 18
//             )
//           ),
//           actions: [
//             Builder(
//               builder: (context) => IconButton(
//                 icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(24)),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),
//           ],),
//         drawer:ProjectDetailPageDrawer(
//             project: widget.project, organization: widget.organization, userRole: widget.userRole),

//         body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//           builder: (context, state) {
//             // Show loading first while statuses are being loaded
//             if (_loadingStatuses || loading) {
//               return Center(child: CircularProgressIndicator());
//             }

//             bool blocQualityCheckCompleted = false;
//             if (state is ProjectStageLoaded) {
//               blocQualityCheckCompleted =
//                   state.stageState.QualityCheckCompleted;
//             }

//             final apiQualityCheckCompleted = _hasQualityCheckCompleted();
//             final overallQualityCheckCompleted = blocQualityCheckCompleted ||
//                 apiQualityCheckCompleted;

//             // Show error box only after loading is complete
//             if (!overallQualityCheckCompleted) {
//               return RefreshIndicator(
//                 onRefresh: _load,
//                 child: SingleChildScrollView(
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   child: Container(
//                     height: MediaQuery.of(context).size.height - 200,
//                     child: _buildQualityCheckErrorBox(r),
//                   ),
//                 ),
//               );
//             }

//             // Show error if there's an error after loading
//             if (error != null) {
//               return RefreshIndicator(
//                 onRefresh: _load,
//                 child: SingleChildScrollView(
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   child: Container(
//                     height: MediaQuery.of(context).size.height - 200,
//                     child: Center(
//                       child: Padding(
//                         padding: EdgeInsets.all(16),
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(Icons.error_outline, size: 64, color: Colors.red),
//                             SizedBox(height: 16),
//                             Text(error!, textAlign: TextAlign.center,
//                                 style: TextStyle(fontSize: 16)),
//                             SizedBox(height: 16),
//                             ElevatedButton(
//                               onPressed: _load,
//                               child: Text('Retry'),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               );
//             }

//             // Show main content
//             return Column(
//               children: [
//                 // Action Buttons Section
//                 Container(
//                   width: double.infinity,
//                   padding: EdgeInsets.all(isWide ? 16 : 12),
//                   child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//                     builder: (context, state) {
//                       bool isCompleted = false;
//                       if (state is ProjectStageLoaded) {
//                         isCompleted = state.stageState.CleaningCompleted;
//                       }

//                       final completedAt = data?['timer']?['completedAt'] != null
//                           ? DateTime.parse(data!['timer']['completedAt'])
//                           : null;
//                       final isStageCompleted = completedAt != null;

//                       return Column(
//                         children: [
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: SizedBox(
//                                   height: r.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: !_canEdit()
//                                         ? null
//                                         : updating || loading
//                                         ? null
//                                         : () async {
//                                       if (StageCompletionHelper.checkAndShowIfCompleted(
//                                           context, 13, onNavigateNext: () {
//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) => CleaningOverviewPage(
//                                                 project: widget.project,
//                                                 organization: widget.organization,
//                                                 userRole: widget.userRole,
//                                                 qualityCheckCompleted: widget.qualityCheckCompleted),
//                                           ),
//                                         );
//                                       })) return;

//                                       try {
//                                         await CleaningApi.markCompleted(widget.project.id);
//                                         context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 13));
//                                         ToastHelper.showSuccess('Cleaning Stage Marked As Completed');
//                                         Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) => ProjectDeliveryPage(
//                                                 project: widget.project,
//                                                 organizationId: widget.organization,
//                                                 userRole: widget.userRole),
//                                           ),
//                                         );
//                                       } catch (e) {
//                                         ToastHelper.showError('Failed to complete stage');
//                                       }
//                                     },
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: isStageCompleted
//                                           ? const Color(0xFF059669)
//                                           : !_canEdit()
//                                           ? const Color(0xFFD1D5DB)
//                                           : const Color(0xFF10B981),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                       elevation: 0,
//                                     ),
//                                     icon: updating
//                                         ? SizedBox(
//                                       width: r.getIconSize(18),
//                                       height: r.getIconSize(18),
//                                       child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
//                                     )
//                                         : Icon(
//                                       isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
//                                       size: r.getIconSize(20),
//                                     ),
//                                     label: Text(
//                                       updating
//                                           ? 'Processing...'
//                                           : loading
//                                           ? 'Loading...'
//                                           : isStageCompleted
//                                           ? 'Completed'
//                                           : 'Mark Complete',
//                                       style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: r.getSpacing(12)),
//                               Expanded(
//                                 child: SizedBox(
//                                   height: r.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: _canEdit() ? () {
//                                       context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 13));
//                                       ToastHelper.showSuccess('Cleaning stage reset');
//                                     } : null,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: _canEdit() ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                       elevation: 0,
//                                     ),
//                                     icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
//                                     label: Text('Reset Stage', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: r.getSpacing(12)),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: SizedBox(
//                                   height: r.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: _canEdit() ? () => ToastHelper.showSuccess('Will Update Soon..') : null,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: _canEdit() ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                       elevation: 0,
//                                     ),
//                                     icon: Icon(Icons.share, size: r.getIconSize(20)),
//                                     label: Text('Share Doc', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(width: r.getSpacing(12)),
//                               Expanded(
//                                 child: SizedBox(
//                                   height: r.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: _canEdit() ? () => _showGuidelinesDialog() : null,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: _canEdit() ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                                       elevation: 0,
//                                     ),
//                                     icon: Icon(Icons.help_outline, size: r.getIconSize(20)),
//                                     label: Text('Guidelines', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//                 SizedBox(height: r.getSpacing(16)),
//                 StaffAssignmentWidget(
//                   project: widget.project,
//                   organization: widget.organization,
//                   userRole: widget.userRole,
//                   stageName: 'CleaningAndSanitationModel',
//                   assignedStaffId: _assignedStaffId,
//                   assignedStaffName: _assignedStaffName,
//                   onStaffAssigned: (staffId, staffName) {
//                     setState(() {
//                       _assignedStaffId = staffId;
//                       _assignedStaffName = staffName;
//                     });
//                   },
//                 ),
//                 SizedBox(height: r.getSpacing(16)),
//                 // Content Section
//                 Expanded(
//                   child: RefreshIndicator(
//                     onRefresh: _load,
//                     child: SingleChildScrollView(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       padding: EdgeInsets.symmetric(
//                           horizontal: isWide ? 16 : 8,
//                           vertical: 8
//                       ),
//                       child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildStageTimings(scale),
//                         SizedBox(height: 16),
//                         Text(
//                             "Rooms",
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: isWide ? 18 : 16
//                             )
//                         ),
//                         SizedBox(height: 12),
//                         LayoutBuilder(
//                           builder: (context, constraints) {
//                             final crossAxisCount = constraints.maxWidth > 800
//                                 ? 4
//                                 :
//                             constraints.maxWidth > 600 ? 3 :
//                             constraints.maxWidth > 400 ? 2 : 1;
//                             return GridView.builder(
//                               shrinkWrap: true,
//                               physics: NeverScrollableScrollPhysics(),
//                               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: crossAxisCount,
//                                 crossAxisSpacing: 12,
//                                 mainAxisSpacing: 12,
//                                 childAspectRatio: 1.2,
//                               ),
//                               itemCount: rooms.length,
//                               itemBuilder: (context, index) {
//                                 final room = rooms[index];
//                                 return _RoomCard(
//                                   room: room,
//                                   onTap: () async {
//                                     await Navigator.of(context).push(
//                                         MaterialPageRoute(
//                                           builder: (_) =>
//                                               CleaningRoomDetailPage(
//                                                 projectId: widget.project.id,
//                                                 roomId: room['_id'],
//                                                 roomName: room['roomName'],
//                                                 userRole: widget.userRole,
//                                               ),
//                                         ));
//                                     _load(); // Refresh after return
//                                   },
//                                 );
//                               },
//                             );
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 ),
//               ],
//             );
//           }),
//     ));
//   }

//   Widget _buildQualityCheckErrorBox(ResponsiveHelper r) {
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
//               Icons.verified_outlined,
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
//                     'Quality Check Not Completed',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'Quality check must be completed before starting cleaning.',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       color: const Color(0xFF991B1B),
//                       height: 1.4,
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(12)),
//                   SizedBox(
//                     width: double.infinity,
//                     height: r.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => QualityCheckOverviewPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,

//                             ),
//                           ),
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF3B82F6),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                       ),
//                       icon: Icon(Icons.arrow_back, size: r.getIconSize(18)),
//                       label: Text(
//                         'Back to Quality Check',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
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
// }

// // --------- Room Card (used in overview) ---------
// class _RoomCard extends StatelessWidget {
//   final Map room;
//   final VoidCallback onTap;
//   const _RoomCard({required this.room, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final cleaned = room['completelyCleaned'] == true;
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(12),
//       child: Card(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         elevation: 2,
//         child: Container(
//           padding: EdgeInsets.all(16),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.meeting_room_rounded,
//                 color: Colors.blue[700],
//                 size: 32
//               ),
//               SizedBox(height: 8),
//               Text(
//                 room['roomName'] ?? '--',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 14
//                 ),
//                 textAlign: TextAlign.center,
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               SizedBox(height: 4),
//               Text(
//                 '${(room['uploads'] as List?)?.length ?? 0} uploads',
//                 style: TextStyle(fontSize: 12, color: Colors.grey[600])
//               ),
//               SizedBox(height: 8),
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: cleaned ? Colors.green[50] : Colors.red[50],
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       cleaned ? Icons.check_circle : Icons.cancel,
//                       size: 16,
//                       color: cleaned ? Colors.green : Colors.red
//                     ),
//                     SizedBox(width: 4),
//                     Text(
//                       cleaned ? 'Cleaned' : 'Not Cleaned',
//                       style: TextStyle(
//                         fontSize: 11,
//                         color: cleaned ? Colors.green : Colors.red,
//                         fontWeight: FontWeight.w500
//                       ),
//                     ),
//                   ],
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Adapter to load and display Cleaning Room Details
// class CleaningRoomDetailPage extends StatefulWidget {
//   final String projectId;
//   final String roomId;
//   final String roomName;
//   final UserRole userRole;
//   const CleaningRoomDetailPage({
//     Key? key,
//     required this.projectId,
//     required this.roomId,
//     required this.roomName,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<CleaningRoomDetailPage> createState() => _CleaningRoomDetailPageState();
// }

// class _CleaningRoomDetailPageState extends State<CleaningRoomDetailPage> {
//   Map<String, dynamic>? room;
//   bool loading = true;
//   bool updating = false;
//   bool _uploading = false;
//   bool editingNotes = false;
//   TextEditingController notesCtrl = TextEditingController();

//   @override
//   void initState() {
//     super.initState();

//     _load();
//   }

//   bool get canEdit {
//     final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
//     final canEdit = ['owner', 'cto', 'staff'].contains(roleStr);

//     return canEdit;
//   }

//   bool get canView {
//     final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
//     final canView = ['owner', 'cto', 'staff', 'worker'].contains(roleStr);

//     return canView;
//   }

//   Future<void> _load() async {
//     if (!canView) {

//       setState(() {
//         loading = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Access denied. You do not have permission to view room data.'))
//       );
//       return;
//     }

//     setState(() => loading = true);
//     try {

//       final data = await CleaningApi.getRoom(widget.projectId, widget.roomId);

//       setState(() {
//         room = data;
//         notesCtrl.text = data['notes'] ?? '';
//       });
//     } catch (e) {

//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
//     }
//     setState(() => loading = false);
//   }

//   Future<void> _saveNotes() async {
//     setState(() => updating = true);
//     try {
//       await CleaningApi.updateRoomNotes(widget.projectId, widget.roomId, notesCtrl.text);
//       setState(() => editingNotes = false);
//       await _load();
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Notes updated",style: TextStyle(color: Colors.white,)),backgroundColor: Colors.green,));
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString(),style: TextStyle(color: Colors.white),),backgroundColor: Colors.red,));
//     }
//     setState(() => updating = false);
//   }

//   Future<void> _markCleaned() async {
//     setState(() => updating = true);
//     try {
//       await CleaningApi.updateRoomCleanedStatus(widget.projectId, widget.roomId, true);
//       await _load();
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Room marked as cleaned")));
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
//     }
//     setState(() => updating = false);
//   }

//   Future<void> _uploadFiles() async {
//     List<XFile> selectedFiles = [];

//     await showDialog(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (dialogContext, setDialogState) {
//           return AlertDialog(
//             title: Text('Upload Files'),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   if (selectedFiles.isEmpty)
//                     Container(
//                       height: 100,
//                       width: double.infinity,
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey[300]!),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Center(
//                         child: Text(
//                           'No files selected',
//                           style: TextStyle(color: Colors.grey[600]),
//                         ),
//                       ),
//                     )
//                   else
//                     Container(
//                       constraints: BoxConstraints(maxHeight: 200),
//                       child: SingleChildScrollView(
//                         child: Wrap(
//                           spacing: 8,
//                           runSpacing: 8,
//                           children: selectedFiles.asMap().entries.map((entry) {
//                             final index = entry.key;
//                             final file = entry.value;
//                             return Container(
//                               width: 120,
//                               height: 80,
//                               decoration: BoxDecoration(
//                                 border: Border.all(color: Colors.grey[300]!),
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: Stack(
//                                 children: [
//                                   Center(
//                                     child: Column(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         Icon(Icons.image, size: 24, color: Colors.blue),
//                                         SizedBox(height: 4),
//                                         Padding(
//                                           padding: EdgeInsets.symmetric(horizontal: 4),
//                                           child: Text(
//                                             file.name,
//                                             style: TextStyle(fontSize: 9),
//                                             maxLines: 2,
//                                             overflow: TextOverflow.ellipsis,
//                                             textAlign: TextAlign.center,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   Positioned(
//                                     top: 2,
//                                     right: 2,
//                                     child: GestureDetector(
//                                       onTap: () {
//                                         setDialogState(() {
//                                           selectedFiles.removeAt(index);
//                                         });
//                                       },
//                                       child: Container(
//                                         padding: EdgeInsets.all(2),
//                                         decoration: BoxDecoration(
//                                           color: Colors.red,
//                                           shape: BoxShape.circle,
//                                         ),
//                                         child: Icon(
//                                           Icons.close,
//                                           size: 12,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }).toList(),
//                         ),
//                       ),
//                     ),
//                   SizedBox(height: 16),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton.icon(
//                           onPressed: () async {
//                             try {
//                               final ImagePicker picker = ImagePicker();
//                               final List<XFile> images = await picker.pickMultipleMedia();
//                               if (images.isNotEmpty) {
//                                 setDialogState(() {
//                                   selectedFiles.addAll(images);
//                                 });
//                               }
//                             } catch (e) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(content: Text('Error selecting files: $e'))
//                               );
//                             }
//                           },
//                           icon: Icon(Icons.add_photo_alternate),
//                           label: Text('Select Files'),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.blue,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(ctx),
//                 child: Text('Cancel'),
//               ),
//               ElevatedButton(
//                 onPressed: selectedFiles.isEmpty ? null : () async {
//                   Navigator.pop(ctx);
//                   await _performUpload(selectedFiles);
//                 },
//                 child: Text('Upload'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Future<void> _performUpload(List<XFile> files) async {
//     setState(() => _uploading = true);
//     try {
//       // Convert XFile to MultipartFile
//       List<MultipartFile> multipartFiles = [];
//       for (XFile file in files) {
//         final multipartFile = await MultipartFile.fromFile(
//           file.path,
//           filename: file.name,
//         );
//         multipartFiles.add(multipartFile);
//       }

//       await CleaningApi.uploadFiles(widget.projectId, widget.roomId, multipartFiles);

//       // Force a complete rebuild by clearing room data first
//       setState(() {
//         room = null;
//         _uploading = false;
//       });

//       // Then reload the data
//       await _load();

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Files uploaded successfully!'))
//         );
//       }
//     } catch (e) {

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Upload failed: $e'))
//         );
//       }
//       setState(() => _uploading = false);
//     }
//   }

//   Future<void> _deleteFile(String fileId) async {
//     setState(() => updating = true);
//     try {
//       await CleaningApi.deleteFile(widget.projectId, widget.roomId, fileId);
//       await _load();
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("File deleted")));
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
//     }
//     setState(() => updating = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final uploads = (room?['uploads'] as List?) ?? [];

//     // Debug each upload to see its structure
//     uploads.forEach((upload) {

//     });

//     final pdfs = uploads.where((f) {
//       final type = (f['type'] ?? '').toString().toLowerCase();
//       final mimeType = (f['mimeType'] ?? '').toString().toLowerCase();
//       final fileName = (f['fileName'] ?? f['originalName'] ?? '').toString().toLowerCase();
//       final isPdf = type == 'pdf' || mimeType.contains('pdf') || fileName.endsWith('.pdf');

//       return isPdf;
//     }).toList();

//     final images = uploads.where((f) {
//       final type = (f['type'] ?? '').toString().toLowerCase();
//       final mimeType = (f['mimeType'] ?? '').toString().toLowerCase();
//       final fileName = (f['fileName'] ?? f['originalName'] ?? '').toString().toLowerCase();
//       final isImage = type == 'image' || mimeType.startsWith('image/') ||
//              fileName.endsWith('.jpg') ||
//              fileName.endsWith('.jpeg') ||
//              fileName.endsWith('.png') ||
//              fileName.endsWith('.gif') ||
//              fileName.endsWith('.webp');

//       return isImage;
//     }).toList();

//     final size = MediaQuery.of(context).size;
//     final width = size.width;
//     final height = size.height;
//     final isWide = width > 680;
//     final cleaned = room?['completelyCleaned'] ?? false;

//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading: BackButton(),
//           title: Text(
//             '${widget.roomName}',
//             style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: isWide ? 18 : 16
//             )
//           ),
//         ),
//         body: Column(
//           children: [
//             // Action Buttons Section
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.all(isWide ? 16 : 12),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       onPressed: canEdit && !cleaned ? _markCleaned : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: cleaned ? Colors.green[700] : (canEdit ? Colors.blue[700] : Colors.grey),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                         padding: EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       icon: Icon(Icons.check_circle, size: 18),
//                       label: Text(
//                         cleaned ? 'Cleaned ✓' : 'Mark as Cleaned',
//                         style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       onPressed: canEdit && !_uploading ? _uploadFiles : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _uploading ? Colors.grey : (canEdit ? Colors.orange[600] : Colors.grey),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                         padding: EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       icon: _uploading
//                           ? SizedBox(
//                               width: 18,
//                               height: 18,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : Icon(Icons.upload, size: 18),
//                       label: Text(
//                         _uploading ? 'Uploading...' : 'Upload Files',
//                         style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // Content Section
//             Expanded(
//               child: loading || room == null
//                   ? Center(child: CircularProgressIndicator())
//                   : RefreshIndicator(
//                       onRefresh: _load,
//                       child: SingleChildScrollView(
//                         physics: const AlwaysScrollableScrollPhysics(),
//                         padding: EdgeInsets.symmetric(
//                           horizontal: isWide ? 16 : 8,
//                           vertical: 8
//                         ),
//                         child: Column(
//                           children: [
//                             _notesAndUploadCard(),
//                             SizedBox(height: 16),
//                             _uploadsCard(images, pdfs),
//                           ],
//                         ),
//                       ),
//                     ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _notesAndUploadCard() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Card(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
//           child: Padding(
//             padding: EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Text("Notes", style: TextStyle(fontWeight: FontWeight.bold)),
//                     Spacer(),
//                     if (canEdit)
//                       ElevatedButton(
//                         onPressed: () => setState(() => editingNotes = !editingNotes),
//                         child: Text(editingNotes ? "Cancel" : "Edit"),
//                       )
//                   ],
//                 ),
//                 SizedBox(height: 8),
//                 if (editingNotes)
//                   Column(
//                     children: [
//                       TextField(
//                         controller: notesCtrl,
//                         minLines: 2,
//                         maxLines: 4,
//                         decoration: InputDecoration(border: OutlineInputBorder(), labelText: "Add notes"),
//                       ),
//                       SizedBox(height: 5),
//                       Row(
//                         children: [
//                           ElevatedButton(
//                             onPressed: updating ? null : _saveNotes,
//                             child: Text("Save"),
//                           ),
//                         ],
//                       )
//                     ],
//                   )
//                 else
//                   Text(room?['notes']?.toString() ?? "No notes present.", style: TextStyle(color: Colors.grey[600])),
//               ],
//             ),
//           ),
//         ),
//         SizedBox(height: 14),
//         Card(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
//           child: Padding(
//             padding: EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text("Upload Images or PDFs:", style: TextStyle(fontWeight: FontWeight.bold)),
//                 SizedBox(height: 7),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text("Choose Files (not implemented)"),
//                     ),
//                     ElevatedButton(
//                       onPressed: _uploading ? null : _uploadFiles,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _uploading ? Colors.grey : null,
//                       ),
//                       child: _uploading
//                           ? Row(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 SizedBox(
//                                   width: 16,
//                                   height: 16,
//                                   child: CircularProgressIndicator(
//                                     strokeWidth: 2,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 SizedBox(width: 8),
//                                 Text("Uploading..."),
//                               ],
//                             )
//                           : Text("Upload file(s)"),
//                     )
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _uploadsCard(List images, List pdfs) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _showFilesGrid(images, "Images", true),
//         SizedBox(height: 16),
//         _showFilesGrid(pdfs, "PDFs", false),
//       ],
//     );
//   }

//   Widget _showFilesGrid(List files, String label, bool isImage) {
//     final responsive = ResponsiveHelper(context);

//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
//       child: Padding(
//         padding: EdgeInsets.all(responsive.getSpacing(12)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(label, style: TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: responsive.getFontSize(16)
//             )),
//             SizedBox(height: responsive.getSpacing(8)),
//             if (files.isEmpty)
//               Padding(
//                 padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(16)),
//                 child: Center(
//                   child: Text(
//                     "No ${label.toLowerCase()} uploaded.",
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                       fontStyle: FontStyle.italic,
//                       fontSize: responsive.getFontSize(14)
//                     )
//                   ),
//                 ),
//               )
//             else
//               LayoutBuilder(
//                 builder: (context, constraints) {
//                   final crossAxisCount = isImage
//                     ? (constraints.maxWidth > 600 ? 3 : constraints.maxWidth > 400 ? 2 : 1)
//                     : 1;

//                   return GridView.count(
//                     shrinkWrap: true,
//                     physics: NeverScrollableScrollPhysics(),
//                     crossAxisCount: crossAxisCount,
//                     mainAxisSpacing: responsive.getSpacing(10),
//                     crossAxisSpacing: responsive.getSpacing(10),
//                     childAspectRatio: isImage ? 1 : 3,
//                     children: files.map<Widget>((file) {
//                       final fileId = file['_id'];
//                       final fileUrl = file['url'];
//                       final fileName = file['fileName'] ?? file['originalName'] ?? 'Unknown';

//                       return Stack(
//                         alignment: Alignment.topRight,
//                         children: [
//                           isImage
//                               ? GestureDetector(
//                                   onTap: () => _showImageGalleryViewer(files, files.indexOf(file)),
//                                   child: Container(
//                                     decoration: BoxDecoration(
//                                       color: Colors.grey[200],
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: fileUrl != null
//                                         ? ClipRRect(
//                                             borderRadius: BorderRadius.circular(8),
//                                             child: Image.network(
//                                               fileUrl,
//                                               fit: BoxFit.cover,
//                                               width: double.infinity,
//                                               height: double.infinity,
//                                               errorBuilder: (context, error, stackTrace) {
//                                                 return Center(
//                                                   child: Icon(Icons.image,
//                                                     size: responsive.getIconSize(38),
//                                                     color: Colors.grey[400]
//                                                   )
//                                                 );
//                                               },
//                                             ),
//                                           )
//                                         : Center(
//                                             child: Icon(Icons.image,
//                                               size: responsive.getIconSize(38),
//                                               color: Colors.grey[400]
//                                             )
//                                           ),
//                                   ),
//                                 )
//                               : Container(
//                                   padding: EdgeInsets.all(responsive.getSpacing(8)),
//                                   decoration: BoxDecoration(
//                                     color: Colors.blue[50],
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Icon(Icons.picture_as_pdf,
//                                         color: Colors.blue,
//                                         size: responsive.getIconSize(28)
//                                       ),
//                                       SizedBox(width: responsive.getSpacing(8)),
//                                       Expanded(
//                                         child: Text(
//                                           fileName,
//                                           maxLines: 2,
//                                           overflow: TextOverflow.ellipsis,
//                                           style: TextStyle(
//                                             fontSize: responsive.getFontSize(12),
//                                             fontWeight: FontWeight.w500
//                                           )
//                                         ),
//                                       ),
//                                       SizedBox(width: responsive.getSpacing(8)),
//                                       IconButton(
//                                         onPressed: () => _downloadPdf(fileUrl, fileName),
//                                         icon: Icon(Icons.download,
//                                           color: Colors.green,
//                                           size: responsive.getIconSize(20)
//                                         ),
//                                         tooltip: 'Download',
//                                         padding: EdgeInsets.all(4),
//                                         constraints: BoxConstraints(
//                                           minWidth: 32,
//                                           minHeight: 32
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                           if (canEdit)
//                             Positioned(
//                               top: 4,
//                               right: 4,
//                               child: Container(
//                                 decoration: BoxDecoration(
//                                   color: Colors.red.withOpacity(0.8),
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: IconButton(
//                                   icon: Icon(Icons.delete,
//                                     color: Colors.white,
//                                     size: responsive.getIconSize(16)
//                                   ),
//                                   onPressed: updating ? null : () => _deleteFile(fileId),
//                                   padding: EdgeInsets.all(4),
//                                   constraints: BoxConstraints(
//                                     minWidth: 28,
//                                     minHeight: 28
//                                   ),
//                                 ),
//                               ),
//                             ),
//                         ],
//                       );
//                     }).toList(),
//                   );
//                 },
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showImageGalleryViewer(List images, int initialIndex) {
//     final imageUrls = images
//         .map((img) => img['url'] as String?)
//         .where((url) => url != null)
//         .cast<String>()
//         .toList();

//     final imageTitles = images
//         .map((img) => img['fileName'] ?? img['originalName'] ?? 'Image')
//         .cast<String>()
//         .toList();

//     if (imageUrls.isNotEmpty) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (context) => ImageGalleryViewer(
//             imageUrls: imageUrls,
//             initialIndex: initialIndex.clamp(0, imageUrls.length - 1),
//             imageTitles: imageTitles,
//           ),
//         ),
//       );
//     }
//   }

//   Future<void> _downloadPdf(String? pdfUrl, String fileName) async {
//     if (pdfUrl == null || pdfUrl.isEmpty) {
//       ToastHelper.showError('PDF URL not available');
//       return;
//     }

//     try {
//       final uri = Uri.parse(pdfUrl);
//       final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;

//       final response = await WorkScheduleService.getDownloadUrl(key);

//       if (response.success && response.data?['url'] != null) {
//         await launchUrl(Uri.parse(response.data!['url']));
//         ToastHelper.showSuccess('Download started');
//       } else {
//         await launchUrl(Uri.parse(pdfUrl));
//         ToastHelper.showSuccess('Download started');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to download PDF: $e');
//     }
//   }
// }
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
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import '../../bloc/project_stage/project_stage_state.dart';
import '../../services/staff/staff assignment service.dart';
import '../../widgets/staff_assignment_widget.dart';
import '../../widgets/stage_guideline_widget.dart';
import '../../widgets/image_gallery_viewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'Quality_check_page.dart';

// ── UI tokens (mirrors Quality_check_page.dart) ───────────────────────────────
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

class CleaningOverviewPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool qualityCheckCompleted;

  const CleaningOverviewPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.organization,
    this.qualityCheckCompleted = false,
  }) : super(key: key);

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
  bool completedBeforeDeadline = false;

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
      _qualityCheckDetails = await QualityCheckApi.fetchDetails(
        widget.project.id,
      );
      try {
        _installationDetails = await InstallationApiService.fetchAllDetails(
          widget.project.id,
        );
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
    final hasCompletedAt =
        _qualityCheckDetails?['timer']?['completedAt'] != null;
    final hasCompletedStatus = _qualityCheckDetails?['status'] == 'completed';
    return hasCompletedAt || hasCompletedStatus;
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
    return ['owner', 'staff', 'cto'].contains(roleStr);
  }

  bool _canView() {
    final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
    return ['owner', 'staff', 'cto', 'worker'].contains(roleStr);
  }

  Future<void> _load() async {
    if (!_canView()) {
      setState(() {
        loading = false;
        error =
            'Access denied. You do not have permission to view cleaning data.';
      });
      return;
    }
    setState(() => loading = true);
    try {
      data = await CleaningApi.getProjectCleaning(widget.project.id);

      // Calculate completedBeforeDeadline
      final timer = data?['timer'] as Map<String, dynamic>?;
      final deadline = timer?['deadLine'] != null
          ? DateTime.tryParse(timer!['deadLine'])
          : null;
      final completedAt = timer?['completedAt'] != null
          ? DateTime.tryParse(timer!['completedAt'])
          : null;
      if (deadline != null && completedAt != null) {
        completedBeforeDeadline = completedAt.isBefore(deadline);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading cleaning data: $e')),
      );
    }
    setState(() => loading = false);
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  DateTime _parseSafe(String s) {
    final p = DateTime.parse(s);
    if (!s.endsWith('Z') && !s.contains('+')) return p;
    return p.toLocal();
  }

  String _fmt(DateTime? d) =>
      d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

  String _calcDays(DateTime? start, DateTime? end) {
    if (start == null) return '0 days';
    return '${(end ?? DateTime.now()).difference(start).inDays} days';
  }

  // ── Edit deadline ─────────────────────────────────────────────────────────

  Future<void> _editDeadline() async {
    if (!_canEdit()) return;
    final now = DateTime.now();
    final timer = data?['timer'] ?? {};
    final deadline = timer['deadLine'] != null
        ? DateTime.parse(timer['deadLine'])
        : now.add(const Duration(days: 15));
    DateTime sel = deadline.isBefore(now) ? now : deadline;

    await showDialog(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(deadline)}',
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
                    lastDate: now.add(const Duration(days: 360)),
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
              setState(() => updating = true);
              try {
                await CleaningApi.updateDeadline(
                  widget.project.id,
                  data!['_id'],
                  sel,
                );
                await _load();
                ToastHelper.showSuccess('Deadline updated successfully');
              } catch (e) {
                ToastHelper.showError(e.toString());
              }
              setState(() => updating = false);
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

  // ── Guidelines ────────────────────────────────────────────────────────────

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
            stageName: 'cleaning',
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

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 640;

    return SafeArea(
      child: Scaffold(
        backgroundColor: _bgItem,

        // ── AppBar ──────────────────────────────────────────────────────────
        appBar: AppBar(
          backgroundColor: _bgItem,
          elevation: 0,
          automaticallyImplyLeading: false,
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
                'Cleaning & Sanitation',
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
                onTap: _canEdit() ? _showGuidelinesDialog : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _bgItem,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _borderColor.withOpacity(0.25),
                      width: 1,
                    ),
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

        // ── Bottom bar — Mark as Complete ───────────────────────────────────
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
            builder: (context, state) {
              bool isCompleted = false;
              if (state is ProjectStageLoaded) {
                isCompleted = state.stageState.CleaningCompleted;
              }
              final completedAt = data?['timer']?['completedAt'];
              final isStageCompleted = completedAt != null;
              final displayCompleted = isCompleted || isStageCompleted;

              return GestureDetector(
                onTap: displayCompleted || !_canEdit() || updating
                    ? null
                    : () async {
                        if (StageCompletionHelper.checkAndShowIfCompleted(
                          context,
                          13,
                          onNavigateNext: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CleaningOverviewPage(
                                  project: widget.project,
                                  organization: widget.organization,
                                  userRole: widget.userRole,
                                  qualityCheckCompleted:
                                      widget.qualityCheckCompleted,
                                ),
                              ),
                            );
                          },
                        ))
                          return;

                        setState(() => updating = true);
                        try {
                          await CleaningApi.markCompleted(widget.project.id);
                          context.read<ProjectStageBloc>().add(
                            CompleteStage(widget.project.id, 13),
                          );
                          ToastHelper.showSuccess(
                            'Cleaning Stage Marked As Completed',
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectDeliveryPage(
                                project: widget.project,
                                organizationId: widget.organization,
                                userRole: widget.userRole,
                              ),
                            ),
                          );
                        } catch (e) {
                          ToastHelper.showError('Failed to complete stage');
                        } finally {
                          setState(() => updating = false);
                        }
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: displayCompleted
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
                                displayCompleted
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                displayCompleted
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
              );
            },
          ),
        ),

        // ── Body ────────────────────────────────────────────────────────────
        body: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
          builder: (context, state) {
            if (_loadingStatuses || loading) {
              return const Center(
                child: CircularProgressIndicator(color: _accentBlue),
              );
            }

            bool blocQualityCheckCompleted = false;
            if (state is ProjectStageLoaded) {
              blocQualityCheckCompleted =
                  state.stageState.QualityCheckCompleted;
            }

            final apiQualityCheckCompleted = _hasQualityCheckCompleted();
            final overallQualityCheckCompleted =
                blocQualityCheckCompleted || apiQualityCheckCompleted;

            if (!overallQualityCheckCompleted) {
              return RefreshIndicator(
                color: _accentBlue,
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height - 200,
                    child: _buildQualityCheckErrorBox(r),
                  ),
                ),
              );
            }

            if (error != null) {
              return RefreshIndicator(
                color: _accentBlue,
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height - 200,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 64,
                              color: Colors.red,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _load,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _accentBlue,
                              ),
                              child: const Text(
                                'Retry',
                                style: TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              color: _accentBlue,
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: isWide ? 24 : 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stage Progress Card
                    _buildStageProgressCard(r),
                    const SizedBox(height: 16),

                    // Staff Assignment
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
                    const SizedBox(height: 16),

                    // Rooms Section
                    _buildRoomsSection(r, isWide),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  STAGE PROGRESS CARD
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStageProgressCard(ResponsiveHelper r) {
    final timer = data?['timer'] as Map<String, dynamic>?;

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

    return Container(
      padding: const EdgeInsets.all(14),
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
              if (_canEdit())
                GestureDetector(
                  onTap: _editDeadline,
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
              _stageLabel('Started', _fmt(startedAt), r),
              _stageLabel('Completed', _fmt(completedAt), r),
              _stageLabel('Deadline', _fmt(deadline), r),
            ],
          ),

          const SizedBox(height: 14),

          // Info boxes
          Row(
            children: [
              Expanded(
                child: _infoBox(
                  'Days taken',
                  _calcDays(startedAt, completedAt),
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

  // ══════════════════════════════════════════════════════════════════════════
  //  ROOMS SECTION
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildRoomsSection(ResponsiveHelper r, bool isWide) {
    final rooms = (data?['rooms'] as List?) ?? [];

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
          // Section header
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
                    Icons.meeting_room,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Rooms',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
              if (rooms.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _bgItem,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderColor.withOpacity(0.2)),
                  ),
                  child: Text(
                    '${rooms.length} rooms',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w500,
                      color: _accentBlue,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          if (rooms.isEmpty)
            _buildEmptyRooms(r)
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 130,
              ),
              itemCount: rooms.length,
              itemBuilder: (_, i) {
                final room = rooms[i];
                return _buildRoomCard(room, r);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(dynamic room, ResponsiveHelper r) {
    final cleaned = room['completelyCleaned'] == true;
    final uploads = (room['uploads'] as List?) ?? [];
    final uploadCount = uploads.length;

    Color accentColor;
    Color accentBg;
    Color accentText;
    if (cleaned) {
      accentColor = const Color(0xFF1D9E75);
      accentBg = const Color(0xFFE1F5EE);
      accentText = const Color(0xFF085041);
    } else {
      accentColor = const Color(0xFFEF9F27);
      accentBg = const Color(0xFFFAEEDA);
      accentText = const Color(0xFF633806);
    }

    return GestureDetector(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CleaningRoomDetailPage(
              projectId: widget.project.id,
              roomId: room['_id'],
              roomName: room['roomName'],
              userRole: widget.userRole,
            ),
          ),
        );
        _load();
      },
      child: Container(
        decoration: BoxDecoration(
          color: _bgItem,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor.withOpacity(0.15)),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            // Icon + badge row
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.meeting_room_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cleaned ? 'Cleaned' : 'Pending',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(10),
                      fontWeight: FontWeight.w600,
                      color: accentText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Room name
            Text(
              room['roomName'] ?? 'Room',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: r.getFontSize(12),
                color: _textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '$uploadCount uploads',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(10),
                color: _textSecond,
              ),
            ),
            const Spacer(),
            // Progress indicator bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: cleaned ? 1.0 : 0.0,
                minHeight: 4,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRooms(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(36)),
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
                Icons.meeting_room,
                size: r.getIconSize(48),
                color: Colors.white,
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
            Text(
              'No Rooms Found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: r.getSpacing(6)),
            Text(
              'Rooms will appear here once added',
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

  // ── Quality Check Error Box ───────────────────────────────────────────────

  Widget _buildQualityCheckErrorBox(ResponsiveHelper r) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(20)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: _accentBlue.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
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
              child: Icon(
                Icons.verified_outlined,
                color: const Color(0xFFDC2626),
                size: r.getIconSize(32),
              ),
            ),
            SizedBox(height: r.getSpacing(16)),
            Text(
              'Quality Check Not Completed',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: r.getSpacing(8)),
            Text(
              'Quality check must be completed before starting cleaning.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(13),
                color: _textSecond,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: r.getSpacing(20)),
            GestureDetector(
              onTap: () {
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
              },
              child: Container(
                width: double.infinity,
                height: r.getButtonHeight(),
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _accentBlue.withOpacity(0.30),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Back to Quality Check',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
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

// ════════════════════════════════════════════════════════════════════════════
//  CLEANING ROOM DETAIL PAGE
// ════════════════════════════════════════════════════════════════════════════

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
    return ['owner', 'cto', 'staff'].contains(roleStr);
  }

  bool get canView {
    final roleStr = widget.userRole.toString().split('.').last.toLowerCase();
    return ['owner', 'cto', 'staff', 'worker'].contains(roleStr);
  }

  Future<void> _load() async {
    if (!canView) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Access denied. You do not have permission to view room data.',
          ),
        ),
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => loading = false);
  }

  Future<void> _saveNotes() async {
    setState(() => updating = true);
    try {
      await CleaningApi.updateRoomNotes(
        widget.projectId,
        widget.roomId,
        notesCtrl.text,
      );
      setState(() => editingNotes = false);
      await _load();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notes updated', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
    setState(() => updating = false);
  }

  Future<void> _markCleaned() async {
    setState(() => updating = true);
    try {
      await CleaningApi.updateRoomCleanedStatus(
        widget.projectId,
        widget.roomId,
        true,
      );
      await _load();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Room marked as cleaned')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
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
            backgroundColor: _bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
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
                    'Upload Files',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selectedFiles.isEmpty)
                    Container(
                      height: 100,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: _bgItem,
                        border: Border.all(
                          color: _borderColor.withOpacity(0.2),
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ShaderMask(
                              shaderCallback: (b) => _gradient.createShader(b),
                              child: const Icon(
                                Icons.cloud_upload_outlined,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'No files selected',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: _textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: selectedFiles.asMap().entries.map((entry) {
                            final index = entry.key;
                            final file = entry.value;
                            return Container(
                              width: 100,
                              height: 80,
                              decoration: BoxDecoration(
                                color: _bgItem,
                                border: Border.all(
                                  color: _borderColor.withOpacity(0.2),
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Stack(
                                children: [
                                  Center(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        ShaderMask(
                                          shaderCallback: (b) =>
                                              _gradient.createShader(b),
                                          child: const Icon(
                                            Icons.image,
                                            size: 24,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          child: Text(
                                            file.name,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 9,
                                            ),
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
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          size: 10,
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
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () async {
                      try {
                        final ImagePicker picker = ImagePicker();
                        final List<XFile> images = await picker
                            .pickMultipleMedia();
                        if (images.isNotEmpty) {
                          setDialogState(() {
                            selectedFiles.addAll(images);
                          });
                        }
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error selecting files: $e')),
                        );
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: _gradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Select Files',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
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
              GestureDetector(
                onTap: selectedFiles.isEmpty
                    ? null
                    : () async {
                        Navigator.pop(ctx);
                        await _performUpload(selectedFiles);
                      },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: selectedFiles.isEmpty ? null : _gradient,
                    color: selectedFiles.isEmpty ? Colors.grey[300] : null,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Upload',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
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
      List<MultipartFile> multipartFiles = [];
      for (XFile file in files) {
        final multipartFile = await MultipartFile.fromFile(
          file.path,
          filename: file.name,
        );
        multipartFiles.add(multipartFile);
      }
      await CleaningApi.uploadFiles(
        widget.projectId,
        widget.roomId,
        multipartFiles,
      );
      setState(() {
        room = null;
        _uploading = false;
      });
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Files uploaded successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
      }
      setState(() => _uploading = false);
    }
  }

  Future<void> _deleteFile(String fileId) async {
    setState(() => updating = true);
    try {
      await CleaningApi.deleteFile(widget.projectId, widget.roomId, fileId);
      await _load();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('File deleted')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
    setState(() => updating = false);
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 680;
    final uploads = (room?['uploads'] as List?) ?? [];
    final cleaned = room?['completelyCleaned'] ?? false;

    final pdfs = uploads.where((f) {
      final type = (f['type'] ?? '').toString().toLowerCase();
      final mimeType = (f['mimeType'] ?? '').toString().toLowerCase();
      final fileName = (f['fileName'] ?? f['originalName'] ?? '')
          .toString()
          .toLowerCase();
      return type == 'pdf' ||
          mimeType.contains('pdf') ||
          fileName.endsWith('.pdf');
    }).toList();

    final images = uploads.where((f) {
      final type = (f['type'] ?? '').toString().toLowerCase();
      final mimeType = (f['mimeType'] ?? '').toString().toLowerCase();
      final fileName = (f['fileName'] ?? f['originalName'] ?? '')
          .toString()
          .toLowerCase();
      return type == 'image' ||
          mimeType.startsWith('image/') ||
          fileName.endsWith('.jpg') ||
          fileName.endsWith('.jpeg') ||
          fileName.endsWith('.png') ||
          fileName.endsWith('.gif') ||
          fileName.endsWith('.webp');
    }).toList();

    return SafeArea(
      child: Scaffold(
        backgroundColor: _bgItem,
        appBar: AppBar(
          backgroundColor: _bgItem,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: _textSecond,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.roomName,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w500,
                  fontSize: r.getFontSize(17),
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
                      'Cleaning Details',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── Bottom bar ──────────────────────────────────────────────────────
        bottomNavigationBar: canEdit
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: !cleaned && !updating ? _markCleaned : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: cleaned
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF1D9E75),
                                      Color(0xFF5CC8A4),
                                    ],
                                  )
                                : const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFF5887FF),
                                      Color(0xFFA4B9FF),
                                    ],
                                  ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(
                                  0xFF5887FF,
                                ).withOpacity(0.25),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  cleaned
                                      ? Icons.check_circle
                                      : Icons.check_circle_outline,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cleaned ? 'Cleaned ✓' : 'Mark as Cleaned',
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
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: !_uploading ? _uploadFiles : null,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: Colors.white,
                            border: Border.all(
                              color: _borderColor.withOpacity(0.3),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _uploading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: _accentBlue,
                                        ),
                                      )
                                    : ShaderMask(
                                        shaderCallback: (b) =>
                                            _gradient.createShader(b),
                                        child: const Icon(
                                          Icons.upload,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                const SizedBox(width: 8),
                                ShaderMask(
                                  shaderCallback: (b) =>
                                      _gradient.createShader(b),
                                  child: Text(
                                    _uploading
                                        ? 'Uploading...'
                                        : 'Upload Files',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: r.getFontSize(13),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : null,

        body: loading || room == null
            ? const Center(child: CircularProgressIndicator(color: _accentBlue))
            : RefreshIndicator(
                color: _accentBlue,
                onRefresh: _load,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide ? 20 : 12,
                    vertical: 13,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildNotesCard(r),
                      const SizedBox(height: 16),
                      _buildUploadsSection(images, pdfs, r),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildNotesCard(ResponsiveHelper r) {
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
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Icon(Icons.notes, color: Colors.white, size: 16),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Notes',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              const Spacer(),
              if (canEdit)
                GestureDetector(
                  onTap: () => setState(() => editingNotes = !editingNotes),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: editingNotes ? _bgItem : _bgItem,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _borderColor.withOpacity(0.25)),
                    ),
                    child: ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: Text(
                        editingNotes ? 'Cancel' : 'Edit',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (editingNotes) ...[
            TextField(
              controller: notesCtrl,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: _textPrimary,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: 'Add notes...',
                hintStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  color: _textMuted,
                ),
                filled: true,
                fillColor: _bgItem,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: updating ? null : _saveNotes,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    updating ? 'Saving...' : 'Save Notes',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ] else
            Text(
              room?['notes']?.toString().isNotEmpty == true
                  ? room!['notes'].toString()
                  : 'No notes present.',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(13),
                color: room?['notes']?.toString().isNotEmpty == true
                    ? _textSecond
                    : _textMuted,
                fontStyle: room?['notes']?.toString().isNotEmpty == true
                    ? FontStyle.normal
                    : FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildUploadsSection(List images, List pdfs, ResponsiveHelper r) {
    return Column(
      children: [
        _showFilesGrid(images, 'Images', true, r),
        const SizedBox(height: 16),
        _showFilesGrid(pdfs, 'PDFs', false, r),
      ],
    );
  }

  Widget _showFilesGrid(
    List files,
    String label,
    bool isImage,
    ResponsiveHelper r,
  ) {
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
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    isImage ? Icons.photo_library : Icons.picture_as_pdf,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
              const Spacer(),
              if (files.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _bgItem,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderColor.withOpacity(0.2)),
                  ),
                  child: Text(
                    '${files.length}',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w500,
                      color: _accentBlue,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          if (files.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(20)),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  'No ${label.toLowerCase()} uploaded.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: _textMuted,
                    fontStyle: FontStyle.italic,
                    fontSize: r.getFontSize(13),
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = isImage
                    ? (constraints.maxWidth > 600
                          ? 3
                          : constraints.maxWidth > 400
                          ? 2
                          : 1)
                    : 1;
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: r.getSpacing(10),
                  crossAxisSpacing: r.getSpacing(10),
                  childAspectRatio: isImage ? 1 : 3.5,
                  children: files.map<Widget>((file) {
                    final fileId = file['_id'];
                    final fileUrl = file['url'];
                    final fileName =
                        file['fileName'] ?? file['originalName'] ?? 'Unknown';

                    return Stack(
                      alignment: Alignment.topRight,
                      children: [
                        isImage
                            ? GestureDetector(
                                onTap: () => _showImageGalleryViewer(
                                  files,
                                  files.indexOf(file),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _bgItem,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: _borderColor.withOpacity(0.15),
                                    ),
                                  ),
                                  child: fileUrl != null
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          child: Image.network(
                                            fileUrl,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            height: double.infinity,
                                            errorBuilder:
                                                (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) => Center(
                                                  child: ShaderMask(
                                                    shaderCallback: (b) =>
                                                        _gradient.createShader(
                                                          b,
                                                        ),
                                                    child: Icon(
                                                      Icons.image,
                                                      size: r.getIconSize(38),
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                          ),
                                        )
                                      : Center(
                                          child: ShaderMask(
                                            shaderCallback: (b) =>
                                                _gradient.createShader(b),
                                            child: Icon(
                                              Icons.image,
                                              size: r.getIconSize(38),
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                ),
                              )
                            : Container(
                                padding: EdgeInsets.all(r.getSpacing(10)),
                                decoration: BoxDecoration(
                                  color: _bgItem,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _borderColor.withOpacity(0.15),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    ShaderMask(
                                      shaderCallback: (b) =>
                                          _gradient.createShader(b),
                                      child: Icon(
                                        Icons.picture_as_pdf,
                                        size: r.getIconSize(26),
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(width: r.getSpacing(10)),
                                    Expanded(
                                      child: Text(
                                        fileName,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: r.getFontSize(12),
                                          fontWeight: FontWeight.w500,
                                          color: _textPrimary,
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: r.getSpacing(6)),
                                    GestureDetector(
                                      onTap: () =>
                                          _downloadPdf(fileUrl, fileName),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          gradient: _gradient,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.download,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                        if (canEdit)
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: updating
                                  ? null
                                  : () => _deleteFile(fileId),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                  size: r.getIconSize(14),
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
          builder: (_) => ImageGalleryViewer(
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
