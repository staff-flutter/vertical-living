// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';

// import 'package:vertical_living/services/site_measurement_service.dart';
// import 'package:vertical_living/views/schedule/work_schedule_overview_page.dart';

// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import '../../services/core/api_service_auth.dart';
// import '../../services/design/sample_design_service.dart';
// import 'package:dio/dio.dart';
// import '../../services/project/requirement_form_service.dart';
// import '../../services/stage/stage_reset_service.dart';
// import '../common/shortlist_image.dart';
// import 'site_measurement_page.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/widgets/sample_design_file_upload.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_error_box.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';
// import 'dart:async';
// import 'package:vertical_living/theme/app_colors.dart';

// // ─── UI tokens (mirrors site_measurement_page.dart) ──────────────────────────

// // ─────────────────────────────────────────────────────────────────────────────

// class SampleDesignFilesPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool siteMeasurementCompleted;

//   const SampleDesignFilesPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     this.siteMeasurementCompleted = false,
//   }) : super(key: key);

//   @override
//   State<SampleDesignFilesPage> createState() => _SampleDesignFilesPageState();
// }

// class _SampleDesignFilesPageState extends State<SampleDesignFilesPage> {
//   List<ProjectRoom> _rooms = [];
//   String? _formId;
//   Map<String, dynamic>? _stageInfo;
//   bool _loadingStageInfo = true;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   Map<String, dynamic>? _siteMeasurements;
//   bool _loadingSiteMeasurementStatus = true;

//   // For the stage-progress card
//   bool completedBeforeDeadline = false;

//   @override
//   void initState() {
//     super.initState();
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _loadSiteMeasurementStatus();
//     _loadStageInfo();
//     _loadRooms();
//   }

//   // ── Loaders ──────────────────────────────────────────────────────────────

//   Future<void> _loadSiteMeasurementStatus() async {
//     setState(() => _loadingSiteMeasurementStatus = true);
//     try {
//       final r = await SiteMeasurementService.getSiteMeasurements(
//         projectId: widget.project.id,
//       );
//       _loadingSiteMeasurementStatus = false;
//       if (mounted) setState(() {});
//     } catch (_) {
//       if (mounted) setState(() => _loadingSiteMeasurementStatus = false);
//     }
//   }

//   Future<void> _loadStageInfo() async {
//     setState(() => _loadingStageInfo = true);
//     try {
//       final response = await SampleDesignService.getSampleDesign(
//         projectId: widget.project.id,
//       );
//       if (!mounted) return;
//       setState(() {
//         if (response.success && response.data != null) {
//           final data = Map<String, dynamic>.from(response.data! as Map);
//           _stageInfo = data;
//           _siteMeasurements = data;

//           final timer = data['timer'] as Map<String, dynamic>?;
//           final deadline = timer?['deadLine'] != null
//               ? DateTime.tryParse(timer!['deadLine'])
//               : null;
//           final completedAt = timer?['completedAt'] != null
//               ? DateTime.tryParse(timer!['completedAt'])
//               : null;
//           if (deadline != null && completedAt != null) {
//             completedBeforeDeadline = completedAt.isBefore(deadline);
//           }

//           final assignedTo = data['assignedTo'] as Map<String, dynamic>?;
//           if (assignedTo != null) {
//             _assignedStaffId = assignedTo['_id']?.toString();
//             _assignedStaffName = assignedTo['staffName']?.toString();
//           }
//         } else {
//           _stageInfo = null;
//         }
//         _loadingStageInfo = false;
//       });
//     } catch (_) {
//       if (mounted) setState(() => _loadingStageInfo = false);
//     }
//   }

//   Future<void> _loadRooms() async {
//     try {
//       final response = await SampleDesignService.getSampleDesign(
//         projectId: widget.project.id,
//       );
//       List<ProjectRoom> rooms = [];
//       if (response.success && response.data != null && response.data is Map) {
//         final data = response.data! as Map;
//         if (data['_id'] != null) _formId = data['_id'];
//         if (data['rooms'] is List) {
//           rooms = (data['rooms'] as List).map((r) {
//             return ProjectRoom.fromMap(Map<String, dynamic>.from(r as Map));
//           }).toList();
//         }
//       }
//       if (mounted) setState(() => _rooms = rooms);
//     } catch (e) {
//       if (mounted)
//         ToastHelper.showError('Failed to load rooms: ${e.toString()}');
//     }
//   }

//   // ── Add room ──────────────────────────────────────────────────────────────

//   Future<void> _addRoom() async {
//     final controller = TextEditingController();
//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: _gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Add Room',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//               GestureDetector(
//                 onTap: () => Navigator.pop(ctx),
//                 child: const Icon(Icons.close, color: Colors.white, size: 18),
//               ),
//             ],
//           ),
//         ),
//         content: TextField(
//           controller: controller,
//           style: const TextStyle(fontFamily: 'Poppins', color: _textPrimary),
//           decoration: InputDecoration(
//             labelText: 'Room name',
//             labelStyle: const TextStyle(
//               fontFamily: 'Poppins',
//               color: _textSecond,
//             ),
//             filled: true,
//             fillColor: _bgItem,
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//           GestureDetector(
//             onTap: () async {
//               final name = controller.text.trim();
//               if (name.isEmpty) return;
//               if (_rooms.any(
//                 (r) => r.roomName.toLowerCase() == name.toLowerCase(),
//               )) {
//                 ToastHelper.showError('Room "$name" already exists');
//                 return;
//               }
//               Navigator.pop(ctx);
//               final res = await SampleDesignService.createRoom(
//                 projectId: widget.project.id,
//                 roomName: name,
//               );
//               if (res.success) {
//                 await _loadRooms();
//                 ToastHelper.showSuccess('Room added');
//               } else {
//                 ToastHelper.showError(res.message);
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               decoration: const BoxDecoration(
//                 gradient: _gradient,
//                 borderRadius: BorderRadius.all(Radius.circular(10)),
//               ),
//               child: const Text(
//                 'Add',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Delete room ───────────────────────────────────────────────────────────

//   void _showDeleteConfirmation(ProjectRoom room) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Delete Room',
//           style: TextStyle(fontFamily: 'Poppins', color: _textPrimary),
//         ),
//         content: Text(
//           'Are you sure you want to delete "${room.roomName}"?',
//           style: const TextStyle(fontFamily: 'Poppins', color: _textSecond),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               _deleteRoom(room);
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text(
//               'Delete',
//               style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _deleteRoom(ProjectRoom room) async {
//     final res = await SampleDesignService.deleteRoom(
//       projectId: widget.project.id,
//       roomId: room.id,
//     );
//     if (res.success) {
//       await _loadRooms();
//       ToastHelper.showSuccess('Room deleted');
//     } else {
//       ToastHelper.showError(res.message);
//     }
//   }

//   void _updateRoomFiles(ProjectRoom room, List<UploadedFile> files) {
//     final idx = _rooms.indexWhere((r) => r.id == room.id);
//     if (idx != -1 && mounted) {
//       setState(() {
//         _rooms[idx] = ProjectRoom(
//           id: room.id,
//           roomName: room.roomName,
//           items: room.items,
//           files: files,
//           createdAt: room.createdAt,
//         );
//       });
//     }
//   }

//   // ── Edit deadline ─────────────────────────────────────────────────────────

//   Future<void> _editDeadline() async {
//     final stageId = _formId ?? _siteMeasurements?['_id'];
//     if (stageId == null) {
//       ToastHelper.showError('Stage ID not available. Please refresh.');
//       return;
//     }
//     final stageTimer = _stageInfo?['timer'] as Map<String, dynamic>?;
//     final currentDeadline = stageTimer?['deadLine'] != null
//         ? DateTime.parse(stageTimer!['deadLine'])
//         : DateTime.now().add(const Duration(days: 15));
//     final now = DateTime.now();
//     DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: const Text(
//           'Edit Deadline',
//           style: TextStyle(fontFamily: 'Poppins', color: _textPrimary),
//         ),
//         content: StatefulBuilder(
//           builder: (context, ss) => Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: _bgItem,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(
//                   'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     color: _textSecond,
//                     fontSize: 12,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   color: _textPrimary,
//                   fontSize: 13,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               GestureDetector(
//                 onTap: () async {
//                   final date = await showDatePicker(
//                     context: context,
//                     initialDate: sel.isBefore(now) ? now : sel,
//                     firstDate: now,
//                     lastDate: now.add(const Duration(days: 365)),
//                   );
//                   if (date != null) {
//                     final time = await showTimePicker(
//                       context: context,
//                       initialTime: TimeOfDay.fromDateTime(sel),
//                     );
//                     if (time != null) {
//                       ss(
//                         () => sel = DateTime(
//                           date.year,
//                           date.month,
//                           date.day,
//                           time.hour,
//                           time.minute,
//                         ),
//                       );
//                     }
//                   }
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: const BoxDecoration(
//                     gradient: _gradient,
//                     borderRadius: BorderRadius.all(Radius.circular(10)),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(
//                         Icons.edit_calendar_outlined,
//                         color: Colors.white,
//                         size: 16,
//                       ),
//                       SizedBox(width: 6),
//                       Text(
//                         'Select Date & Time',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               final res = await SampleDesignService.updateDeadline(
//                 projectId: widget.project.id,
//                 formId: stageId,
//                 deadline: sel,
//               );
//               if (res.success) {
//                 ToastHelper.showSuccess('Deadline updated');
//                 await _loadStageInfo();
//               } else {
//                 ToastHelper.showError(res.message);
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: _accentBlue),
//             child: const Text(
//               'Update',
//               style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Guidelines ────────────────────────────────────────────────────────────

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         backgroundColor: _bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text(
//           'Stage Guidelines',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: 16,
//             color: _textPrimary,
//           ),
//         ),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'sampledesign',
//             onGuidelinesUpdated: () {},
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text(
//               'Close',
//               style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  BUILD
//   // ═══════════════════════════════════════════════════════════════════════════

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = false;
//         bool isLoading = state is ProjectStageLoading;

//         if (state is ProjectStageLoaded) {
//           canAccess = state.stageState.siteMeasurementCompleted;
//         }

//         return Scaffold(
//           backgroundColor: _bgItem,

//           // ── AppBar ────────────────────────────────────────────────────────
//           appBar: AppBar(
//             backgroundColor: _bgItem,
//             elevation: 0,
//             leading: Builder(
//               builder: (ctx) => IconButton(
//                 icon: const Icon(Icons.menu, color: _textSecond),
//                 onPressed: () => Scaffold.of(ctx).openDrawer(),
//               ),
//             ),
//             titleSpacing: 0,
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Sample Design Files',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(17),
//                     fontWeight: FontWeight.w500,
//                     color: _textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Row(
//                   children: [
//                     Container(
//                       width: 6,
//                       height: 6,
//                       decoration: const BoxDecoration(
//                         gradient: _gradient,
//                         shape: BoxShape.circle,
//                       ),
//                     ),
//                     const SizedBox(width: 6),
//                     ShaderMask(
//                       shaderCallback: (b) => _gradient.createShader(b),
//                       child: Text(
//                         'Stage Active',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(11),
//                           color: Colors.white,
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             actions: [
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: GestureDetector(
//                   onTap: canAccess ? _showGuidelinesDialog : null,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: _bgItem,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: _borderColor.withOpacity(0.25),
//                         width: 1,
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         ShaderMask(
//                           shaderCallback: (b) => _gradient.createShader(b),
//                           child: const Icon(
//                             Icons.lightbulb_outline,
//                             size: 15,
//                             color: Colors.white,
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                         ShaderMask(
//                           shaderCallback: (b) => _gradient.createShader(b),
//                           child: Text(
//                             'Guidelines',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: responsive.getFontSize(12),
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),

//           // ── Bottom bar — Mark as Complete ─────────────────────────────────
//           bottomNavigationBar: Padding(
//             padding: const EdgeInsets.all(16),
//             child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//               builder: (context, state) {
//                 bool isCompleted = false;
//                 if (state is ProjectStageLoaded) {
//                   isCompleted = state.stageState.sampleDesignCompleted;
//                 }

//                 return GestureDetector(
//                   onTap: isCompleted
//                       ? null
//                       : () async {
//                           final response =
//                               await SampleDesignService.markCompleted(
//                                 projectId: widget.project.id,
//                               );
//                           if (response.success || response.statusCode == 400) {
//                             context.read<ProjectStageBloc>().add(
//                               CompleteStage(widget.project.id, 3),
//                             );
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (_) => WorkScheduleOverviewPage(
//                                   project: widget.project,
//                                   organization: widget.organization,
//                                   userRole: widget.userRole,
//                                   sampleDesignCompleted: true,
//                                 ),
//                               ),
//                             );
//                           } else {
//                             ToastHelper.showError(
//                               response.message ?? 'Failed to complete stage',
//                             );
//                           }
//                         },
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     height: 56,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(16),
//                       gradient: isCompleted
//                           ? const LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 Color(0xFF3D6ADB),
//                                 Color(0xFF7A96E8),
//                                 Color(0xFF8FA8F0),
//                               ],
//                               stops: [0.0, 0.5, 1.0],
//                             )
//                           : const LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 Color(0xFF5887FF),
//                                 Color(0xFFA0B6FF),
//                                 Color(0xFFA4B9FF),
//                               ],
//                               stops: [0.0, 0.5, 1.0],
//                             ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: const Color(0xFF5887FF).withOpacity(0.30),
//                           blurRadius: 18,
//                           spreadRadius: 1,
//                           offset: const Offset(0, 8),
//                         ),
//                       ],
//                     ),
//                     child: Center(
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(
//                             isCompleted ? Icons.check_circle : Icons.done,
//                             color: Colors.white,
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             isCompleted ? 'Completed' : 'Mark as Complete',
//                             style: const TextStyle(
//                               fontFamily: 'Poppins',
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),

//           // ── Body ──────────────────────────────────────────────────────────
//           body: SafeArea(
//             child: isLoading || _loadingSiteMeasurementStatus
//                 ? const Center(
//                     child: CircularProgressIndicator(color: _accentBlue),
//                   )
//                 : !canAccess
//                 ? _buildAccessErrorBox(responsive)
//                 : RefreshIndicator(
//                     color: _accentBlue,
//                     onRefresh: () async {
//                       await Future.wait([_loadStageInfo(), _loadRooms()]);
//                     },
//                     child: SingleChildScrollView(
//                       physics: const AlwaysScrollableScrollPhysics(),
//                       padding: EdgeInsets.all(responsive.getSpacing(16)),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // ── Stage Progress Card ──────────────────────
//                           _buildStageProgressCard(responsive),

//                           SizedBox(height: responsive.getSpacing(16)),

//                           // ── Staff ────────────────────────────────────
//                           _buildStaffMember(responsive),

//                           SizedBox(height: responsive.getSpacing(16)),

//                           // ── Shortlist Designs ────────────────────────
//                           _buildShortlistTile(responsive),

//                           SizedBox(height: responsive.getSpacing(16)),

//                           // ── Rooms Section ────────────────────────────
//                           _buildRoomsSection(responsive),

//                           const SizedBox(height: 80),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         );
//       },
//     );
//   }

//   // ═══════════════════════════════════════════════════════════════════════════
//   //  STAGE PROGRESS CARD  (mirrors SiteMeasurementPage._buildStageTimingsCard)
//   // ═══════════════════════════════════════════════════════════════════════════

//   Widget _buildStageProgressCard(ResponsiveHelper r) {
//     final timer = _stageInfo?['timer'] as Map<String, dynamic>?;

//     final startedAt = timer?['startedAt'] != null
//         ? _parseSafe(timer!['startedAt'])
//         : null;
//     final deadline = timer?['deadLine'] != null
//         ? _parseSafe(timer!['deadLine'])
//         : null;
//     final completedAt = timer?['completedAt'] != null
//         ? _parseSafe(timer!['completedAt'])
//         : null;

//     int step = 0;
//     if (startedAt != null) step = 1;
//     if (deadline != null) step = 2;
//     if (completedAt != null) step = 3;

//     String fmt(DateTime? d) =>
//         d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         gradient: const LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   const Icon(Icons.access_time, color: Colors.white, size: 17),
//                   const SizedBox(width: 6),
//                   Text(
//                     'Stage Progress',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.w500,
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(13),
//                     ),
//                   ),
//                 ],
//               ),
//               GestureDetector(
//                 onTap: _editDeadline,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.20),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(color: Colors.white.withOpacity(0.28)),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(
//                         Icons.edit_calendar_outlined,
//                         size: 13,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 5),
//                       Text(
//                         'Edit',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(11),
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           const SizedBox(height: 14),

//           // Progress line
//           Row(
//             children: [
//               _circle(step >= 1, r),
//               _line(step >= 2),
//               _circle(step >= 2, r),
//               _line(step >= 3),
//               _circle(step >= 3, r),
//             ],
//           ),

//           const SizedBox(height: 10),

//           // Labels
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               _stageLabel('Started', fmt(startedAt), r),
//               _stageLabel('Completed', fmt(completedAt), r),
//               _stageLabel('Deadline', fmt(deadline), r),
//             ],
//           ),

//           const SizedBox(height: 14),

//           // Info boxes
//           Row(
//             children: [
//               Expanded(
//                 child: _infoBox(
//                   'Days taken',
//                   _calcDays(startedAt, completedAt),
//                   r,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: _infoBox(
//                   'Status',
//                   completedBeforeDeadline ? 'Early' : 'Delayed',
//                   r,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   DateTime _parseSafe(String s) {
//     final p = DateTime.parse(s);
//     if (!s.endsWith('Z') && !s.contains('+')) return p;
//     return p.toLocal();
//   }

//   Widget _circle(bool active, ResponsiveHelper r) => Container(
//     width: r.getSpacing(26),
//     height: r.getSpacing(26),
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       color: Colors.white.withOpacity(active ? 1.0 : 0.28),
//     ),
//     child: active
//         ? Icon(
//             Icons.check,
//             size: r.getIconSize(14),
//             color: const Color(0xFF5E84D8),
//           )
//         : null,
//   );

//   Widget _line(bool active) => Expanded(
//     child: Container(
//       height: 2,
//       color: Colors.white.withOpacity(active ? 0.80 : 0.30),
//     ),
//   );

//   Widget _stageLabel(String title, String date, ResponsiveHelper r) => Column(
//     children: [
//       Text(
//         title,
//         style: TextStyle(
//           color: Colors.white,
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(11),
//           fontWeight: FontWeight.w400,
//         ),
//       ),
//       SizedBox(height: r.getSpacing(4)),
//       Text(
//         date,
//         style: TextStyle(
//           color: Colors.white.withOpacity(0.75),
//           fontFamily: 'Poppins',
//           fontSize: r.getFontSize(10),
//         ),
//       ),
//     ],
//   );

//   Widget _infoBox(String title, String value, ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: Colors.white.withOpacity(0.16),
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: Colors.white.withOpacity(0.20)),
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.80),
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(11),
//             fontWeight: FontWeight.w400,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: TextStyle(
//             color: Colors.white,
//             fontFamily: 'Poppins',
//             fontWeight: FontWeight.w500,
//             fontSize: r.getFontSize(14),
//           ),
//         ),
//       ],
//     ),
//   );

//   String _calcDays(DateTime? start, DateTime? end) {
//     if (start == null) return '0 days';
//     return '${(end ?? DateTime.now()).difference(start).inDays} days';
//   }

//   // ── Staff ─────────────────────────────────────────────────────────────────

//   Widget _buildStaffMember(ResponsiveHelper responsive) {
//     return StaffAssignmentWidget(
//       project: widget.project,
//       organization: widget.organization,
//       userRole: widget.userRole,
//       stageName: 'SampleDesignModel',
//       assignedStaffId: _assignedStaffId,
//       assignedStaffName: _assignedStaffName,
//       onStaffAssigned: (id, name) {
//         setState(() {
//           _assignedStaffId = id;
//           _assignedStaffName = name;
//         });
//       },
//     );
//   }

//   // ── Shortlist tile ────────────────────────────────────────────────────────

//   Widget _buildShortlistTile(ResponsiveHelper responsive) {
//     return GestureDetector(
//       onTap: () => Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ShortlistingPage(
//             projectId: widget.project.id,
//             organizationId: widget.organization.id,
//           ),
//         ),
//       ),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.04),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 36,
//               height: 36,
//               decoration: BoxDecoration(
//                 gradient: _gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Center(
//                 child: Icon(Icons.auto_awesome, color: Colors.white, size: 18),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Shortlist Designs',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: responsive.getFontSize(14),
//                       fontWeight: FontWeight.w600,
//                       color: _textPrimary,
//                     ),
//                   ),
//                   Text(
//                     'Browse and shortlist design options',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: responsive.getFontSize(11),
//                       color: _textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const Icon(Icons.arrow_forward_ios, size: 14, color: _textMuted),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Rooms section ─────────────────────────────────────────────────────────

//   Widget _buildRoomsSection(ResponsiveHelper responsive) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header row
//           Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: const Center(
//                   child: Icon(
//                     Icons.meeting_room,
//                     color: Colors.white,
//                     size: 18,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Text(
//                   'Rooms',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                     color: _textPrimary,
//                   ),
//                 ),
//               ),
//               GestureDetector(
//                 onTap: _addRoom,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 6,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: _gradient,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.add, color: Colors.white, size: 14),
//                       const SizedBox(width: 4),
//                       Text(
//                         'Add',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: responsive.getFontSize(12),
//                           color: Colors.white,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: responsive.getSpacing(14)),

//           // Rooms list / empty state
//           BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//             builder: (ctx, state) {
//               bool isCompleted = false;
//               if (state is ProjectStageLoaded) {
//                 isCompleted = state.stageState.sampleDesignCompleted;
//               }

//               if (_rooms.isEmpty && !isCompleted) {
//                 return _buildEmptyState(responsive);
//               } else if (_rooms.isEmpty && isCompleted) {
//                 return _buildCompletedEmptyState(responsive);
//               } else {
//                 return Column(
//                   children: _rooms
//                       .map((r) => _buildRoomCard(r, responsive, isCompleted))
//                       .toList(),
//                 );
//               }
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Room card ─────────────────────────────────────────────────────────────

//   Widget _buildRoomCard(
//     ProjectRoom room,
//     ResponsiveHelper responsive,
//     bool isCompleted,
//   ) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: _bgItem,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _borderColor.withOpacity(0.15)),
//       ),
//       child: Theme(
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//           childrenPadding: EdgeInsets.zero,
//           leading: Container(
//             width: responsive.getIconContainerSize(40),
//             height: responsive.getIconContainerSize(40),
//             decoration: BoxDecoration(
//               gradient: _gradient,
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Center(
//               child: Icon(
//                 Icons.door_sliding,
//                 color: Colors.white,
//                 size: responsive.getIconSize(20),
//               ),
//             ),
//           ),
//           title: Text(
//             room.roomName,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: responsive.getFontSize(13),
//               fontWeight: FontWeight.w600,
//               color: _textPrimary,
//             ),
//           ),
//           subtitle: Text(
//             '${room.files.length} files uploaded',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: responsive.getFontSize(11),
//               color: _textSecond,
//             ),
//           ),
//           trailing: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               GestureDetector(
//                 onTap: () => _showDeleteConfirmation(room),
//                 child: Padding(
//                   padding: EdgeInsets.all(responsive.getSpacing(6)),
//                   child: Icon(
//                     Icons.delete,
//                     color: const Color(0xFFEF4444),
//                     size: responsive.getIconSize(16),
//                   ),
//                 ),
//               ),
//               Icon(
//                 Icons.expand_more,
//                 size: responsive.getIconSize(16),
//                 color: _textSecond,
//               ),
//             ],
//           ),
//           children: [
//             Padding(
//               padding: EdgeInsets.fromLTRB(
//                 responsive.getSpacing(12),
//                 0,
//                 responsive.getSpacing(12),
//                 responsive.getSpacing(14),
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: _borderColor.withOpacity(0.12)),
//                 ),
//                 padding: EdgeInsets.all(responsive.getSpacing(12)),
//                 child: SampleDesignFileUpload(
//                   projectId: widget.project.id,
//                   roomName: room.roomName,
//                   initialFiles: room.files,
//                   onFilesUpdated: (files) => _updateRoomFiles(room, files),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Empty / completed states ──────────────────────────────────────────────

//   Widget _buildEmptyState(ResponsiveHelper responsive) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
//       decoration: BoxDecoration(
//         color: _bgItem,
//         borderRadius: BorderRadius.circular(10),
//       ),
//       child: Center(
//         child: Column(
//           children: [
//             ShaderMask(
//               shaderCallback: (b) => _gradient.createShader(b),
//               child: Icon(
//                 Icons.home_outlined,
//                 size: responsive.getIconSize(52),
//                 color: Colors.white,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'No Rooms Added Yet',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.w600,
//                 color: _textPrimary,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(6)),
//             Text(
//               'Start by adding a room to upload design files',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(12),
//                 color: _textMuted,
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(14)),
//             GestureDetector(
//               onTap: _addRoom,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 10,
//                 ),
//                 decoration: const BoxDecoration(
//                   gradient: _gradient,
//                   borderRadius: BorderRadius.all(Radius.circular(10)),
//                 ),
//                 child: const Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.add, color: Colors.white, size: 16),
//                     SizedBox(width: 6),
//                     Text(
//                       'Add Your First Room',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         color: Colors.white,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCompletedEmptyState(ResponsiveHelper responsive) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
//       decoration: BoxDecoration(
//         color: _bgItem,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
//       ),
//       child: Center(
//         child: Column(
//           children: [
//             const Icon(Icons.check_circle, size: 52, color: Color(0xFF10B981)),
//             SizedBox(height: responsive.getSpacing(12)),
//             Text(
//               'Stage Completed',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(14),
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF10B981),
//               ),
//             ),
//             SizedBox(height: responsive.getSpacing(6)),
//             Text(
//               'Sample Design stage has been marked as complete',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: responsive.getFontSize(12),
//                 color: _textMuted,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Access error ──────────────────────────────────────────────────────────

//   Widget _buildAccessErrorBox(ResponsiveHelper responsive) {
//     return Padding(
//       padding: EdgeInsets.all(responsive.getSpacing(16)),
//       child: StageErrorBox(
//         title: 'Site Measurement Not Completed',
//         message:
//             'Site measurement must be completed before starting sample design.',
//         icon: Icons.straighten_outlined,
//         actionText: 'Back to Site Measurement',
//         onActionPressed: () => Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => SiteMeasurementPage(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//               prerequisitesCompleted: true,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';

import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/views/schedule/work_schedule_overview_page.dart';

import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import '../../services/core/api_service_auth.dart';
import '../../services/design/sample_design_service.dart';
import 'package:dio/dio.dart';
import '../../services/project/requirement_form_service.dart';
import '../../services/stage/stage_reset_service.dart';
import '../common/shortlist_image.dart';
import 'site_measurement_page.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/widgets/sample_design_file_upload.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_error_box.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'dart:async';
import 'package:vertical_living/theme/app_colors.dart';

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
  String? _formId;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;
  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _siteMeasurements;
  bool _loadingSiteMeasurementStatus = true;

  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadSiteMeasurementStatus();
    _loadStageInfo();
    _loadRooms();
  }

  Future<void> _loadSiteMeasurementStatus() async {
    setState(() => _loadingSiteMeasurementStatus = true);
    try {
      await SiteMeasurementService.getSiteMeasurements(
        projectId: widget.project.id,
      );
      _loadingSiteMeasurementStatus = false;
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _loadingSiteMeasurementStatus = false);
    }
  }

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final response = await SampleDesignService.getSampleDesign(
        projectId: widget.project.id,
      );
      if (!mounted) return;
      setState(() {
        if (response.success && response.data != null) {
          final data = Map<String, dynamic>.from(response.data! as Map);
          _stageInfo = data;
          _siteMeasurements = data;

          final timer = data['timer'] as Map<String, dynamic>?;
          final deadline = timer?['deadLine'] != null
              ? DateTime.tryParse(timer!['deadLine'])
              : null;
          final completedAt = timer?['completedAt'] != null
              ? DateTime.tryParse(timer!['completedAt'])
              : null;
          if (deadline != null && completedAt != null) {
            completedBeforeDeadline = completedAt.isBefore(deadline);
          }

          final assignedTo = data['assignedTo'] as Map<String, dynamic>?;
          if (assignedTo != null) {
            _assignedStaffId = assignedTo['_id']?.toString();
            _assignedStaffName = assignedTo['staffName']?.toString();
          }
        } else {
          _stageInfo = null;
        }
        _loadingStageInfo = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingStageInfo = false);
    }
  }

  Future<void> _loadRooms() async {
    try {
      final response = await SampleDesignService.getSampleDesign(
        projectId: widget.project.id,
      );
      List<ProjectRoom> rooms = [];
      if (response.success && response.data != null && response.data is Map) {
        final data = response.data! as Map;
        if (data['_id'] != null) _formId = data['_id'];
        if (data['rooms'] is List) {
          rooms = (data['rooms'] as List).map((r) {
            return ProjectRoom.fromMap(Map<String, dynamic>.from(r as Map));
          }).toList();
        }
      }
      if (mounted) setState(() => _rooms = rooms);
    } catch (e) {
      if (mounted)
        ToastHelper.showError('Failed to load rooms: ${e.toString()}');
    }
  }

  Future<void> _addRoom() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Add Room',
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
        content: TextField(
          controller: controller,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            labelText: 'Room name',
            labelStyle: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
            ),
            filled: true,
            fillColor: AppColors.bgItem,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              if (_rooms.any(
                (r) => r.roomName.toLowerCase() == name.toLowerCase(),
              )) {
                ToastHelper.showError('Room "$name" already exists');
                return;
              }
              Navigator.pop(ctx);
              final res = await SampleDesignService.createRoom(
                projectId: widget.project.id,
                roomName: name,
              );
              if (res.success) {
                await _loadRooms();
                ToastHelper.showSuccess('Room added');
              } else {
                ToastHelper.showError(res.message);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
              child: const Text(
                'Add',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(ProjectRoom room) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Room',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
        content: Text(
          'Are you sure you want to delete "${room.roomName}"?',
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteRoom(room);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteRoom(ProjectRoom room) async {
    final res = await SampleDesignService.deleteRoom(
      projectId: widget.project.id,
      roomId: room.id,
    );
    if (res.success) {
      await _loadRooms();
      ToastHelper.showSuccess('Room deleted');
    } else {
      ToastHelper.showError(res.message);
    }
  }

  void _updateRoomFiles(ProjectRoom room, List<UploadedFile> files) {
    final idx = _rooms.indexWhere((r) => r.id == room.id);
    if (idx != -1 && mounted) {
      setState(() {
        _rooms[idx] = ProjectRoom(
          id: room.id,
          roomName: room.roomName,
          items: room.items,
          files: files,
          createdAt: room.createdAt,
        );
      });
    }
  }

  Future<void> _editDeadline() async {
    final stageId = _formId ?? _siteMeasurements?['_id'];
    if (stageId == null) {
      ToastHelper.showError('Stage ID not available. Please refresh.');
      return;
    }
    final stageTimer = _stageInfo?['timer'] as Map<String, dynamic>?;
    final currentDeadline = stageTimer?['deadLine'] != null
        ? DateTime.parse(stageTimer!['deadLine'])
        : DateTime.now().add(const Duration(days: 15));
    final now = DateTime.now();
    DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Deadline',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
        content: StatefulBuilder(
          builder: (context, ss) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(currentDeadline)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textSecond,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: sel.isBefore(now) ? now : sel,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(sel),
                    );
                    if (time != null) {
                      ss(
                        () => sel = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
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
                    gradient: AppColors.gradient,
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
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final res = await SampleDesignService.updateDeadline(
                projectId: widget.project.id,
                formId: stageId,
                deadline: sel,
              );
              if (res.success) {
                ToastHelper.showSuccess('Deadline updated');
                await _loadStageInfo();
              } else {
                ToastHelper.showError(res.message);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentBlue,
            ),
            child: const Text(
              'Update',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Stage Guidelines',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'sampledesign',
            onGuidelinesUpdated: () {},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
        ],
      ),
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
        }

        return Scaffold(
          backgroundColor: AppColors.bgItem,
          appBar: AppBar(
            backgroundColor: AppColors.bgItem,
            elevation: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu, color: AppColors.textSecond),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sample Design Files',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: responsive.getFontSize(17),
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradient,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: Text(
                        'Stage Active',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: responsive.getFontSize(11),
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
                  onTap: canAccess ? _showGuidelinesDialog : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.lightbulb_outline,
                            size: 15,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 5),
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: Text(
                            'Guidelines',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: responsive.getFontSize(12),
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
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
              builder: (context, state) {
                bool isCompleted = false;
                if (state is ProjectStageLoaded) {
                  isCompleted = state.stageState.sampleDesignCompleted;
                }

                return GestureDetector(
                  onTap: isCompleted
                      ? null
                      : () async {
                          final response =
                              await SampleDesignService.markCompleted(
                                projectId: widget.project.id,
                              );
                          if (response.success || response.statusCode == 400) {
                            context.read<ProjectStageBloc>().add(
                              CompleteStage(widget.project.id, 3),
                            );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => WorkScheduleOverviewPage(
                                  project: widget.project,
                                  organization: widget.organization,
                                  userRole: widget.userRole,
                                  sampleDesignCompleted: true,
                                ),
                              ),
                            );
                          } else {
                            ToastHelper.showError(
                              response.message ?? 'Failed to complete stage',
                            );
                          }
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: isCompleted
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isCompleted ? Icons.check_circle : Icons.done,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isCompleted ? 'Completed' : 'Mark as Complete',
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
          body: SafeArea(
            child: isLoading || _loadingSiteMeasurementStatus
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  )
                : !canAccess
                ? _buildAccessErrorBox(responsive)
                : RefreshIndicator(
                    color: AppColors.accentBlue,
                    onRefresh: () async {
                      await Future.wait([_loadStageInfo(), _loadRooms()]);
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(responsive.getSpacing(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStageProgressCard(responsive),
                          SizedBox(height: responsive.getSpacing(16)),
                          _buildStaffMember(responsive),
                          SizedBox(height: responsive.getSpacing(16)),
                          _buildShortlistTile(responsive),
                          SizedBox(height: responsive.getSpacing(16)),
                          _buildRoomsSection(responsive),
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

  Widget _buildStageProgressCard(ResponsiveHelper r) {
    final timer = _stageInfo?['timer'] as Map<String, dynamic>?;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stageLabel('Started', fmt(startedAt), r),
              _stageLabel('Completed', fmt(completedAt), r),
              _stageLabel('Deadline', fmt(deadline), r),
            ],
          ),
          const SizedBox(height: 14),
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
                  completedBeforeDeadline ? 'Early' : 'Delayed',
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

  String _calcDays(DateTime? start, DateTime? end) {
    if (start == null) return '0 days';
    return '${(end ?? DateTime.now()).difference(start).inDays} days';
  }

  Widget _buildStaffMember(ResponsiveHelper responsive) {
    return StaffAssignmentWidget(
      project: widget.project,
      organization: widget.organization,
      userRole: widget.userRole,
      stageName: 'SampleDesignModel',
      assignedStaffId: _assignedStaffId,
      assignedStaffName: _assignedStaffName,
      onStaffAssigned: (id, name) {
        setState(() {
          _assignedStaffId = id;
          _assignedStaffName = name;
        });
      },
    );
  }

  Widget _buildShortlistTile(ResponsiveHelper responsive) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ShortlistingPage(
            projectId: widget.project.id,
            organizationId: widget.organization.id,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(Icons.auto_awesome, color: Colors.white, size: 18),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shortlist Designs',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Browse and shortlist design options',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: responsive.getFontSize(11),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomsSection(ResponsiveHelper responsive) {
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
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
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
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: _addRoom,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: responsive.getFontSize(12),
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
          SizedBox(height: responsive.getSpacing(14)),
          BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
            builder: (ctx, state) {
              bool isCompleted = false;
              if (state is ProjectStageLoaded) {
                isCompleted = state.stageState.sampleDesignCompleted;
              }

              if (_rooms.isEmpty && !isCompleted) {
                return _buildEmptyState(responsive);
              } else if (_rooms.isEmpty && isCompleted) {
                return _buildCompletedEmptyState(responsive);
              } else {
                return Column(
                  children: _rooms
                      .map((r) => _buildRoomCard(r, responsive, isCompleted))
                      .toList(),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(
    ProjectRoom room,
    ResponsiveHelper responsive,
    bool isCompleted,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          childrenPadding: EdgeInsets.zero,
          leading: Container(
            width: responsive.getIconContainerSize(40),
            height: responsive.getIconContainerSize(40),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                Icons.door_sliding,
                color: Colors.white,
                size: responsive.getIconSize(20),
              ),
            ),
          ),
          title: Text(
            room.roomName,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: responsive.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            '${room.files.length} files uploaded',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: responsive.getFontSize(11),
              color: AppColors.textSecond,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _showDeleteConfirmation(room),
                child: Padding(
                  padding: EdgeInsets.all(responsive.getSpacing(6)),
                  child: Icon(
                    Icons.delete,
                    color: const Color(0xFFEF4444),
                    size: responsive.getIconSize(16),
                  ),
                ),
              ),
              Icon(
                Icons.expand_more,
                size: responsive.getIconSize(16),
                color: AppColors.textSecond,
              ),
            ],
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.getSpacing(12),
                0,
                responsive.getSpacing(12),
                responsive.getSpacing(14),
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.12),
                  ),
                ),
                padding: EdgeInsets.all(responsive.getSpacing(12)),
                child: SampleDesignFileUpload(
                  projectId: widget.project.id,
                  roomName: room.roomName,
                  initialFiles: room.files,
                  onFilesUpdated: (files) => _updateRoomFiles(room, files),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: Icon(
                Icons.home_outlined,
                size: responsive.getIconSize(52),
                color: Colors.white,
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              'No Rooms Added Yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: responsive.getSpacing(6)),
            Text(
              'Start by adding a room to upload design files',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(12),
                color: AppColors.textMuted,
              ),
            ),
            SizedBox(height: responsive.getSpacing(14)),
            GestureDetector(
              onTap: _addRoom,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Add Your First Room',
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
    );
  }

  Widget _buildCompletedEmptyState(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(40)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF10B981).withOpacity(0.4)),
      ),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.check_circle, size: 52, color: Color(0xFF10B981)),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              'Stage Completed',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF10B981),
              ),
            ),
            SizedBox(height: responsive.getSpacing(6)),
            Text(
              'Sample Design stage has been marked as complete',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: responsive.getFontSize(12),
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessErrorBox(ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: StageErrorBox(
        title: 'Site Measurement Not Completed',
        message:
            'Site measurement must be completed before starting sample design.',
        icon: Icons.straighten_outlined,
        actionText: 'Back to Site Measurement',
        onActionPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SiteMeasurementPage(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole,
              prerequisitesCompleted: true,
            ),
          ),
        ),
      ),
    );
  }
}
