// import 'dart:io';

// import 'package:dio/dio.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:url_launcher/url_launcher.dart';

// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/views/project/cleaning_sanitation.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/services/project/project_delivery_apis.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/services/cleaning_apis.dart';
// import 'package:vertical_living/services/quality/quality_check_apis.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';
// import 'package:vertical_living/widgets/image_gallery_viewer.dart';
// import 'package:vertical_living/services/staff/staff assignment service.dart';

// class ProjectDeliveryPage extends StatefulWidget {
//   final Project project;
//   final UserRole userRole;
//   final Organization organizationId;

//   const ProjectDeliveryPage({
//     Key? key,
//     required this.project,
//     required this.userRole,
//     required this.organizationId,
//   }) : super(key: key);

//   @override
//   State<ProjectDeliveryPage> createState() => _ProjectDeliveryPageState();
// }

// class _ProjectDeliveryPageState extends State<ProjectDeliveryPage> {
//   Map<String, dynamic>? _details;
//   Map<String, dynamic>? _cleaningDetails;
//   Map<String, dynamic>? _qualityCheckDetails;
//   bool _loading = true;
//   bool _loadingStatuses = true;
//   bool _updating = false;
//   bool _uploading = false;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   ScaffoldMessengerState? _scaffoldMessenger;

//   bool get _isOwner => widget.userRole == UserRole.owner;
//   bool get _isCTO => widget.userRole == UserRole.cto;
//   bool get _isStaff => widget.userRole == UserRole.staff;
//   bool get _isClient => widget.userRole == UserRole.client;

//   bool get _canManage => _isOwner || _isCTO || _isStaff;

//   @override
//   void initState() {
//     super.initState();
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _loadStatuses();
//     _loadDetails();
//     _loadAssignedStaff();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _scaffoldMessenger = ScaffoldMessenger.of(context);
//   }

//   Future<void> _loadStatuses() async {
//     setState(() => _loadingStatuses = true);
//     try {
//       final results = await Future.wait([
//         CleaningApi.getProjectCleaning(widget.project.id),
//         QualityCheckApi.fetchDetails(widget.project.id),
//       ]);

//       _cleaningDetails = results[0];
//       _qualityCheckDetails = results[1];

//     } catch (e) {

//       _cleaningDetails = {};
//       _qualityCheckDetails = {};
//     }
//     setState(() => _loadingStatuses = false);
//   }

//   bool _hasCleaningCompleted() {
//     return _cleaningDetails?['status'] == 'completed';
//   }

//   bool _isQualityCheckCompleted() {
//     return _qualityCheckDetails?['timer']?['completedAt'] != null;
//   }

//   Future<void> _loadDetails() async {
//     setState(() => _loading = true);
//     try {
//       final data =
//       await ProjectDeliveryApiService.getDetails(widget.project.id);
//       if (mounted) setState(() => _details = data);
//     } catch (e) {
//       if (mounted) {
//         _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
//       }
//     }
//     if (mounted) setState(() => _loading = false);
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'ProjectDeliveryModel',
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

//   // ---------------- Stage Timings ----------------

//   Widget _buildStageTimings(ResponsiveHelper r) {
//     final timer = _details?['timer'] ?? {};
//     final startedAtStr = timer['startedAt'] as String?;
//     final deadLineStr = timer['deadLine'] as String?;
//     final completedAtStr = timer['completedAt'] as String?;
//     final now = DateTime.now();

//     final startedAt =
//     startedAtStr != null ? DateTime.parse(startedAtStr) : null;
//     final completedAt =
//     completedAtStr != null ? DateTime.parse(completedAtStr) : null;
//     final deadline = deadLineStr != null
//         ? DateTime.parse(deadLineStr)
//         : now.add(const Duration(days: 15));

//     final remaining = deadline.difference(now);
//     final remainingText = remaining.isNegative
//         ? 'Overdue'
//         : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

//     String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFF2563EB), width: 2),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           )
//         ],
//       ),
//       padding: EdgeInsets.all(r.getSpacing(14)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.schedule,
//                   color: const Color(0xFF2563EB), size: r.getIconSize(24)),
//               SizedBox(width: r.getSpacing(12)),
//               Text(
//                 'Stage Timings',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(16),
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(8)),
//           _stageRow(
//             r,
//             Icons.play_circle,
//             'Started On',
//             startedAt != null ? fmt(startedAt) : 'In Progress',
//             0xFF3B82F6,
//           ),
//           _stageRow(
//             r,
//             Icons.check_circle,
//             'Completed On',
//             completedAt != null ? fmt(completedAt) : 'In Progress',
//             0xFF10B981,
//           ),
//           _stageRow(
//             r,
//             Icons.calendar_today,
//             'Deadline',
//             fmt(deadline),
//             0xFFA855F7,
//             onEdit: _canManage ? _editDeadline : null,
//           ),
//           _stageRow(
//             r,
//             Icons.access_time,
//             'Remaining',
//             remainingText,
//             0xFFF59E0B,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _stageRow(
//       ResponsiveHelper r,
//       IconData icon,
//       String label,
//       String value,
//       int color, {
//         VoidCallback? onEdit,
//       }) {
//     return Padding(
//       padding: EdgeInsets.only(top: r.getSpacing(8)),
//       child: Row(
//         children: [
//           Icon(icon, size: r.getIconSize(19), color: Color(color)),
//           SizedBox(width: r.getSpacing(10)),
//           Expanded(
//             child: Text.rich(
//               TextSpan(
//                 text: '$label: ',
//                 style: TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: r.getFontSize(12),
//                 ),
//                 children: [
//                   TextSpan(
//                     text: value,
//                     style: TextStyle(
//                       fontWeight: FontWeight.normal,
//                       color: Colors.grey[800],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (onEdit != null)
//             IconButton(
//               tooltip: 'Edit',
//               icon: Icon(Icons.edit,
//                   size: r.getIconSize(16), color: Colors.blue[700]),
//               onPressed: onEdit,
//             ),
//         ],
//       ),
//     );
//   }

//   Future<void> _editDeadline() async {
//     if (!_canManage || _details == null) return;
//     final now = DateTime.now();
//     final timer = _details!['timer'] ?? {};
//     final currentDeadline = timer['deadLine'] != null
//         ? DateTime.parse(timer['deadLine'])
//         : now.add(const Duration(days: 15));

//     DateTime selected = currentDeadline;

//     await showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Edit Deadline'),
//         content: StatefulBuilder(
//           builder: (context, setDialog) => Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(selected)}',
//               ),
//               const SizedBox(height: 8),
//               ElevatedButton(
//                 onPressed: () async {
//                   final d = await showDatePicker(
//                     context: context,
//                     initialDate: selected,
//                     firstDate: now,
//                     lastDate: now.add(const Duration(days: 365)),
//                   );
//                   if (d != null) {
//                     final t = await showTimePicker(
//                       context: context,
//                       initialTime: TimeOfDay.fromDateTime(selected),
//                     );
//                     if (t != null) {
//                       setDialog(() {
//                         selected = DateTime(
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
//                 child: const Text('Set Time'),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               setState(() => _updating = true);
//               try {
//                 await ProjectDeliveryApiService.updateDeadline(
//                   projectId: widget.project.id,
//                   formId: _details!['_id'],
//                   deadLine: selected,
//                 );
//                 await _loadDetails();
//                 if (mounted) {
//                   _scaffoldMessenger?.showSnackBar(
//                     const SnackBar(
//                         content: Text('Deadline updated successfully')),
//                   );
//                 }
//               } catch (e) {
//                 if (mounted) {
//                   _scaffoldMessenger?.showSnackBar(
//                     SnackBar(content: Text(e.toString())),
//                   );
//                 }
//               }
//               if (mounted) setState(() => _updating = false);
//             },
//             child: const Text('Update'),
//           ),
//         ],
//       ),
//     );
//   }

//   // ---------------- Files ----------------

//   Future<void> _pickAndUploadFiles() async {
//     if (!_canManage || _details == null) return;
//     final result = await FilePicker.platform
//         .pickFiles(allowMultiple: true, type: FileType.any);
//     if (result == null || result.files.isEmpty) return;

//     try {
//       setState(() => _uploading = true);
//       final files = <MultipartFile>[];
//       for (final f in result.files) {
//         if (f.path == null) continue;
//         files.add(
//           await MultipartFile.fromFile(
//             f.path!,
//             filename: f.name,
//           ),
//         );
//       }
//       await ProjectDeliveryApiService.uploadFiles(
//         projectId: widget.project.id,
//         files: files,
//       );
//       await _loadDetails();
//       if (mounted) {
//         _scaffoldMessenger?.showSnackBar(
//           const SnackBar(content: Text('Files uploaded successfully')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
//       }
//     }
//     if (mounted) setState(() => _uploading = false);
//   }

//   Future<void> _deleteFile(String fileId) async {
//     if (!_canManage) return;
//     try {
//       setState(() => _updating = true);
//       await ProjectDeliveryApiService.deleteFile(
//         projectId: widget.project.id,
//         fileId: fileId,
//       );
//       await _loadDetails();
//     } catch (e) {
//       if (mounted) {
//         _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
//       }
//     }
//     if (mounted) setState(() => _updating = false);
//   }

//   // ---------------- Confirmations ----------------

//   Future<void> _toggleOwnerConfirm() async {
//     if (!_isOwner || _details == null) return;
//     final current = _details?['ownerConfirmation'] == true;
//     try {
//       setState(() => _updating = true);
//       await ProjectDeliveryApiService.updateOwnerConfirmation(
//         projectId: widget.project.id,
//         confirmed: !current,
//       );
//       await _loadDetails();
//     } catch (e) {
//       if (mounted) {
//         _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
//       }
//     }
//     if (mounted) setState(() => _updating = false);
//   }

//   Future<void> _toggleClientConfirm() async {
//     if (!_isClient || _details == null) return;
//     final current = _details?['clientConfirmation'] == true;
//     try {
//       setState(() => _updating = true);
//       final updated =
//       await ProjectDeliveryApiService.updateClientConfirmation(
//         projectId: widget.project.id,
//         confirmed: !current,
//       );
//       setState(() => _details = updated);
//     } catch (e) {
//       if (mounted) {
//         _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
//       }
//     }
//     if (mounted) setState(() => _updating = false);
//   }

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Stage Guidelines'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organizationId.id,
//             stageName: 'projectdelivery',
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

//   // ---------------- Stage Actions (Bloc) ----------------

//   Widget _buildActions(ResponsiveHelper responsive) {
//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool isCompleted = false;
//         if (state is ProjectStageLoaded) {
//           isCompleted = state.stageState.productDeliveryCompleted;
//         }

//         final completedAt = _details?['timer']?['completedAt'] != null
//             ? DateTime.parse(_details!['timer']['completedAt'])
//             : null;
//         final isStageCompleted = completedAt != null;

//         return Column(
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: !_canManage
//                           ? null
//                           : _updating || _loading
//                           ? null
//                           : () async {
//                         if (isStageCompleted) {
//                           return;
//                         }
//                         setState(() => _updating = true);
//                         try {
//                           await ProjectDeliveryApiService.markCompleted(
//                             organizationId: widget.organizationId.id,
//                             projectId: widget.project.id,
//                           );
//                           context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 12));
//                           await _loadDetails();
//                           if (mounted) {
//                             _scaffoldMessenger?.showSnackBar(
//                               const SnackBar(content: Text('Project Delivery marked as complete')),
//                             );
//                           }
//                         } catch (e) {
//                           if (mounted) {
//                             _scaffoldMessenger?.showSnackBar(
//                               SnackBar(content: Text(e.toString())),
//                             );
//                           }
//                         } finally {
//                           if (mounted) setState(() => _updating = false);
//                         }
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isStageCompleted
//                             ? const Color(0xFF059669)
//                             : !_canManage
//                             ? const Color(0xFFD1D5DB)
//                             : const Color(0xFF10B981),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         elevation: 0,
//                       ),
//                       icon: _updating
//                           ? SizedBox(
//                         width: responsive.getIconSize(18),
//                         height: responsive.getIconSize(18),
//                         child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
//                       )
//                           : Icon(
//                         isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
//                         size: responsive.getIconSize(20),
//                       ),
//                       label: Text(
//                         _updating
//                             ? 'Processing...'
//                             : _loading
//                             ? 'Loading...'
//                             : isStageCompleted
//                             ? 'Completed'
//                             : 'Mark Complete',
//                         style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: responsive.getSpacing(12)),
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: _canManage ? () {
//                         context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 12));
//                         ToastHelper.showSuccess('Project Delivery stage reset');
//                       } : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _canManage ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.restart_alt, size: responsive.getIconSize(20)),
//                       label: Text('Reset Stage', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: responsive.getSpacing(12)),
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: _canManage ? () => ToastHelper.showSuccess('Will Update Soon...') : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _canManage ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.share, size: responsive.getIconSize(20)),
//                       label: Text('Share Doc', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: responsive.getSpacing(12)),
//                 Expanded(
//                   child: SizedBox(
//                     height: responsive.getButtonHeight(),
//                     child: ElevatedButton.icon(
//                       onPressed: _canManage ? () => _showGuidelinesDialog() : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: _canManage ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         elevation: 0,
//                       ),
//                       icon: Icon(Icons.help_outline, size: responsive.getIconSize(20)),
//                       label: Text('Guidelines', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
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

//   Widget _filesCard(
//       String title,
//       List files,
//       bool isImage,
//       ResponsiveHelper r,
//       ) {
//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: EdgeInsets.all(r.getSpacing(12)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               title,
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: r.getFontSize(16),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             if (files.isEmpty)
//               Padding(
//                 padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
//                 child: Center(
//                   child: Text(
//                     'No ${title.toLowerCase()} uploaded.',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       color: Colors.grey[600],
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                 ),
//               )
//             else
//               isImage
//                   ? _buildImageGrid(files, r)
//                   : _buildPdfList(files, r),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildImageGrid(List files, ResponsiveHelper r) {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final crossAxisCount = constraints.maxWidth > 600
//             ? 3
//             : constraints.maxWidth > 400
//                 ? 2
//                 : 1;

//         return GridView.builder(
//           shrinkWrap: true,
//           physics: NeverScrollableScrollPhysics(),
//           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: crossAxisCount,
//             crossAxisSpacing: r.getSpacing(8),
//             mainAxisSpacing: r.getSpacing(8),
//             childAspectRatio: 1,
//           ),
//           itemCount: files.length,
//           itemBuilder: (context, index) {
//             final file = files[index];
//             final url = file['url'] ?? '';
//             final name = file['fileName'] ?? file['originalName'] ?? 'Image';

//             return GestureDetector(
//               onTap: () => _showImageGallery(files, index),
//               child: Stack(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.grey[200],
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     child: url.isNotEmpty
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: Image.network(
//                               url,
//                               fit: BoxFit.cover,
//                               width: double.infinity,
//                               height: double.infinity,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return Center(
//                                   child: Icon(
//                                     Icons.image,
//                                     size: r.getIconSize(40),
//                                     color: Colors.grey[400],
//                                   ),
//                                 );
//                               },
//                             ),
//                           )
//                         : Center(
//                             child: Icon(
//                               Icons.image,
//                               size: r.getIconSize(40),
//                               color: Colors.grey[400],
//                             ),
//                           ),
//                   ),
//                   if (_canManage)
//                     Positioned(
//                       top: 4,
//                       right: 4,
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.8),
//                           shape: BoxShape.circle,
//                         ),
//                         child: IconButton(
//                           icon: Icon(
//                             Icons.delete,
//                             color: Colors.white,
//                             size: r.getIconSize(16),
//                           ),
//                           onPressed: () => _deleteFile(file['_id']),
//                           padding: EdgeInsets.all(4),
//                           constraints: BoxConstraints(
//                             minWidth: 28,
//                             minHeight: 28,
//                           ),
//                         ),
//                       ),
//                     ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildPdfList(List files, ResponsiveHelper r) {
//     return ListView.separated(
//       shrinkWrap: true,
//       physics: NeverScrollableScrollPhysics(),
//       itemCount: files.length,
//       separatorBuilder: (_, __) => SizedBox(height: r.getSpacing(8)),
//       itemBuilder: (context, index) {
//         final file = files[index];
//         final id = file['_id'] as String;
//         final name = (file['fileName'] ?? file['originalName'] ?? 'PDF').toString();
//         final url = file['url'] ?? '';

//         return Container(
//           padding: EdgeInsets.all(r.getSpacing(12)),
//           decoration: BoxDecoration(
//             color: Colors.blue.shade50,
//             borderRadius: BorderRadius.circular(8),
//             border: Border.all(color: Colors.blue.shade200),
//           ),
//           child: Row(
//             children: [
//               Icon(
//                 Icons.picture_as_pdf,
//                 color: Colors.red,
//                 size: r.getIconSize(24),
//               ),
//               SizedBox(width: r.getSpacing(12)),
//               Expanded(
//                 child: Text(
//                   name,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               IconButton(
//                 onPressed: url.isEmpty ? null : () => _downloadPdf(url, name),
//                 icon: Icon(
//                   Icons.download,
//                   color: Colors.green,
//                   size: r.getIconSize(20),
//                 ),
//                 tooltip: 'Download',
//               ),
//               if (_canManage)
//                 IconButton(
//                   onPressed: () => _deleteFile(id),
//                   icon: Icon(
//                     Icons.delete,
//                     color: Colors.red,
//                     size: r.getIconSize(20),
//                   ),
//                   tooltip: 'Delete',
//                 ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   void _showImageGallery(List files, int initialIndex) {
//     final imageUrls = files
//         .map((file) => file['url'] as String?)
//         .where((url) => url != null && url.isNotEmpty)
//         .cast<String>()
//         .toList();

//     final imageTitles = files
//         .map((file) => file['fileName'] ?? file['originalName'] ?? 'Image')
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

//   Future<void> _downloadPdf(String pdfUrl, String fileName) async {
//     if (pdfUrl.isEmpty) {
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

//   // ---------------- Build ----------------

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     final uploads = (_details?['uploads'] as List?) ?? [];

//     bool _isPdf(dynamic f) {
//       final mime = (f['mimeType'] ?? f['type'] ?? '').toString().toLowerCase();
//       final name =
//       (f['fileName'] ?? f['originalName'] ?? '').toString().toLowerCase();
//       return mime.contains('pdf') || name.endsWith('.pdf');
//     }

//     final pdfs = uploads.where(_isPdf).toList();
//     final images = uploads.where((f) => !_isPdf(f)).toList();

//     final ownerConfirmed = _details?['ownerConfirmation'] == true;
//     final clientConfirmed = _details?['clientConfirmation'] == true;
//     final clientConfirmedAt = _details?['clientAcceptedAt'] as String?;

//     return SafeArea(
//       child: Scaffold(
//         appBar: AppBar(
//           toolbarHeight: responsive.getAppBarHeight(),
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back,
//                 color: const Color(0xFF374151),
//                 size: responsive.getIconSize(22)),
//             onPressed: () => Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (_) => CleaningOverviewPage(
//                   project: widget.project,
//                   userRole: widget.userRole,
//                   organization: widget.organizationId,
//                   qualityCheckCompleted: _isQualityCheckCompleted(),
//                 ),
//               ),
//             ),
//           ),
//           titleSpacing: 0,
//           title: Row(
//             children: [
//               Icon(Icons.delivery_dining,
//                   color: const Color(0xFF2563EB),
//                   size: responsive.getIconSize(22)),
//               SizedBox(width: responsive.getSpacing(8)),
//               Text(
//                 'Project Delivery',
//                 style: TextStyle(
//                   fontWeight: FontWeight.w800,
//                   fontSize: responsive.getFontSize(18),
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             Builder(
//               builder: (context) => IconButton(
//                 icon: Icon(Icons.menu,
//                     color: const Color(0xFF374151),
//                     size: responsive.getIconSize(24)),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),
//           ],
//         ),
//         drawer: ProjectDetailPageDrawer(
//           project: widget.project,
//           organization: widget.organizationId,
//           userRole: widget.userRole,
//         ),
//         body: _loadingStatuses
//             ? const Center(child: CircularProgressIndicator())
//             : !_hasCleaningCompleted()
//             ? _buildCleaningErrorBox(responsive)
//             : _loading
//             ? const Center(child: CircularProgressIndicator())
//             : SafeArea(
//                 child: RefreshIndicator(
//                   onRefresh: _loadDetails,
//                   child: SingleChildScrollView(
//                     physics: const AlwaysScrollableScrollPhysics(),
//                     padding: responsive.getPagePadding(),
//                     child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildActions(responsive),
//                       SizedBox(height: responsive.getSpacing(14)),
//                       StaffAssignmentWidget(
//                         project: widget.project,
//                         organization: widget.organizationId,
//                         userRole: widget.userRole,
//                         stageName: 'ProjectDeliveryModel',
//                         assignedStaffId: _assignedStaffId,
//                         assignedStaffName: _assignedStaffName,
//                         onStaffAssigned: (staffId, staffName) {
//                           setState(() {
//                             _assignedStaffId = staffId;
//                             _assignedStaffName = staffName;
//                           });
//                         },
//                       ),
//                       SizedBox(height: responsive.getSpacing(14)),
//                       _buildStageTimings(responsive),
//               SizedBox(height: responsive.getSpacing(14)),
//               Card(
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//                 child: Padding(
//                   padding: EdgeInsets.all(responsive.getSpacing(12)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(Icons.upload_file,
//                               color: Colors.blue,
//                               size: responsive.getIconSize(20)),
//                           SizedBox(
//                               width: responsive.getSpacing(6)),
//                           Text(
//                             'Upload Files',
//                             style: TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize:
//                                 responsive.getFontSize(15)),
//                           ),
//                         ],
//                       ),
//                       SizedBox(
//                           height: responsive.getSpacing(8)),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Container(
//                               padding:
//                               const EdgeInsets.symmetric(
//                                   horizontal: 10,
//                                   vertical: 10),
//                               decoration: BoxDecoration(
//                                 border: Border.all(
//                                     color: Colors.grey.shade300),
//                                 borderRadius:
//                                 BorderRadius.circular(8),
//                               ),
//                               child: Text(
//                                 'Choose files (images or PDFs)',
//                                 style: TextStyle(
//                                     fontSize: responsive
//                                         .getFontSize(13),
//                                     color: Colors.grey),
//                               ),
//                             ),
//                           ),
//                           SizedBox(
//                               width: responsive.getSpacing(8)),
//                           ElevatedButton(
//                             onPressed: _canManage && !_uploading
//                                 ? _pickAndUploadFiles
//                                 : null,
//                             style: ElevatedButton.styleFrom(
//                                 backgroundColor: _uploading ? Colors.grey : Colors.blue),
//                             child: _uploading
//                                 ? Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       SizedBox(
//                                         width: 16,
//                                         height: 16,
//                                         child: CircularProgressIndicator(
//                                           strokeWidth: 2,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                       SizedBox(width: 8),
//                                       Text(
//                                         'Uploading...',
//                                         style: TextStyle(
//                                             fontSize: responsive
//                                                 .getFontSize(13)),
//                                       ),
//                                     ],
//                                   )
//                                 : Text(
//                                     'Upload Files',
//                                     style: TextStyle(
//                                         fontSize: responsive
//                                             .getFontSize(13)),
//                                   ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(
//                           height: responsive.getSpacing(14)),
//                       Column(
//                         crossAxisAlignment:
//                         CrossAxisAlignment.start,
//                         children: [
//                           _filesCard('Image Files',
//                               images, true, responsive),
//                           SizedBox(
//                               height:
//                               responsive.getSpacing(16)),
//                           _filesCard('PDF Files',
//                               pdfs, false, responsive),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//               SizedBox(height: responsive.getSpacing(16)),
//               Wrap(
//                 runSpacing: responsive.getSpacing(8),
//                 spacing: responsive.getSpacing(8),
//                 children: [
//                   ElevatedButton.icon(
//                     onPressed:
//                     _isClient ? _toggleClientConfirm : null,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: clientConfirmed
//                           ? const Color(0xFF16A34A)
//                           : const Color(0xFFDC2626),
//                       minimumSize: Size(
//                           140, responsive.getButtonHeight()),
//                       shape: RoundedRectangleBorder(
//                           borderRadius:
//                           BorderRadius.circular(12)),
//                       elevation: 0,
//                     ),
//                     icon: Icon(Icons.person,
//                         size: responsive.getIconSize(18)),
//                     label: Text(
//                       clientConfirmed
//                           ? 'Client confirmed'
//                           : 'Client not confirmed',
//                       style: TextStyle(
//                           fontSize:
//                           responsive.getFontSize(13)),
//                     ),
//                   ),
//                   ElevatedButton.icon(
//                     onPressed:
//                     _isOwner ? _toggleOwnerConfirm : null,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: ownerConfirmed
//                           ? const Color(0xFF16A34A)
//                           : const Color(0xFFDC2626),
//                       minimumSize: Size(
//                           140, responsive.getButtonHeight()),
//                       shape: RoundedRectangleBorder(
//                           borderRadius:
//                           BorderRadius.circular(12)),
//                       elevation: 0,
//                     ),
//                     icon: Icon(Icons.verified_user,
//                         size: responsive.getIconSize(18)),
//                     label: Text(
//                       ownerConfirmed
//                           ? 'Owner confirmed'
//                           : 'Owner not confirmed',
//                       style: TextStyle(
//                           fontSize:
//                           responsive.getFontSize(13)),
//                     ),
//                   ),
//                   Container(
//                     padding: EdgeInsets.symmetric(
//                         horizontal: responsive.getSpacing(10),
//                         vertical: responsive.getSpacing(8)),
//                     decoration: BoxDecoration(
//                       color: Colors.blue.shade50,
//                       borderRadius:
//                       BorderRadius.circular(10),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.person_outline,
//                             color: Colors.blue,
//                             size: responsive.getIconSize(18)),
//                         SizedBox(
//                             width: responsive.getSpacing(6)),
//                         Text(
//                           clientConfirmedAt != null
//                               ? 'Client Confirmed At: ${clientConfirmedAt.substring(0, 16)}'
//                               : 'Client Confirmed At: Not Confirmed Yet',
//                           style: TextStyle(
//                             fontSize: responsive
//                                 .getFontSize(12),
//                             color: Colors.blue,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           ),
//       ),
//     );
//   }

//   Widget _buildCleaningErrorBox(ResponsiveHelper r) {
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
//               Icons.cleaning_services_outlined,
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
//                     'Cleaning Not Completed',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(16),
//                       fontWeight: FontWeight.w700,
//                       color: const Color(0xFFDC2626),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'Cleaning page must be completed before accessing project delivery.',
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
//                             builder: (context) => CleaningOverviewPage(
//                               project: widget.project,
//                               organization: widget.organizationId,
//                               userRole: widget.userRole,
//                               qualityCheckCompleted: _isQualityCheckCompleted(),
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
//                         'Back to Cleaning',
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
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/services/project/project_delivery_apis.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/services/cleaning_apis.dart';
import 'package:vertical_living/services/quality/quality_check_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';

// ── UI tokens ─────────────────────────────────────────────────────────────────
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

class ProjectDeliveryPage extends StatefulWidget {
  final Project project;
  final UserRole userRole;
  final Organization organizationId;

  const ProjectDeliveryPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.organizationId,
  }) : super(key: key);

  @override
  State<ProjectDeliveryPage> createState() => _ProjectDeliveryPageState();
}

class _ProjectDeliveryPageState extends State<ProjectDeliveryPage> {
  Map<String, dynamic>? _details;
  Map<String, dynamic>? _cleaningDetails;
  Map<String, dynamic>? _qualityCheckDetails;
  bool _loading = true;
  bool _loadingStatuses = true;
  bool _updating = false;
  bool _uploading = false;
  String? _assignedStaffId;
  String? _assignedStaffName;
  bool completedBeforeDeadline = false;
  ScaffoldMessengerState? _scaffoldMessenger;

  bool get _isOwner => widget.userRole == UserRole.owner;
  bool get _isCTO => widget.userRole == UserRole.cto;
  bool get _isStaff => widget.userRole == UserRole.staff;
  bool get _isClient => widget.userRole == UserRole.client;
  bool get _canManage => _isOwner || _isCTO || _isStaff;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadStatuses();
    _loadDetails();
    _loadAssignedStaff();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  Future<void> _loadStatuses() async {
    setState(() => _loadingStatuses = true);
    try {
      final results = await Future.wait([
        CleaningApi.getProjectCleaning(widget.project.id),
        QualityCheckApi.fetchDetails(widget.project.id),
      ]);
      _cleaningDetails = results[0];
      _qualityCheckDetails = results[1];
    } catch (e) {
      _cleaningDetails = {};
      _qualityCheckDetails = {};
    }
    setState(() => _loadingStatuses = false);
  }

  bool _hasCleaningCompleted() => _cleaningDetails?['status'] == 'completed';

  bool _isQualityCheckCompleted() =>
      _qualityCheckDetails?['timer']?['completedAt'] != null;

  Future<void> _loadDetails() async {
    setState(() => _loading = true);
    try {
      final data = await ProjectDeliveryApiService.getDetails(
        widget.project.id,
      );
      if (mounted) {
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
        setState(() => _details = data);
      }
    } catch (e) {
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'ProjectDeliveryModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (e) {}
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
    if (!_canManage || _details == null) return;
    final now = DateTime.now();
    final timer = _details!['timer'] ?? {};
    final currentDeadline = timer['deadLine'] != null
        ? DateTime.parse(timer['deadLine'])
        : now.add(const Duration(days: 15));
    DateTime sel = currentDeadline.isBefore(now) ? now : currentDeadline;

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
              setState(() => _updating = true);
              try {
                await ProjectDeliveryApiService.updateDeadline(
                  projectId: widget.project.id,
                  formId: _details!['_id'],
                  deadLine: sel,
                );
                await _loadDetails();
                if (mounted) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                }
              } catch (e) {
                if (mounted) ToastHelper.showError(e.toString());
              }
              if (mounted) setState(() => _updating = false);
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
            organizationId: widget.organizationId.id,
            stageName: 'projectdelivery',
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

  // ── Files ─────────────────────────────────────────────────────────────────

  Future<void> _pickAndUploadFiles() async {
    if (!_canManage || _details == null) return;
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    if (result == null || result.files.isEmpty) return;
    try {
      setState(() => _uploading = true);
      final files = <MultipartFile>[];
      for (final f in result.files) {
        if (f.path == null) continue;
        files.add(await MultipartFile.fromFile(f.path!, filename: f.name));
      }
      await ProjectDeliveryApiService.uploadFiles(
        projectId: widget.project.id,
        files: files,
      );
      await _loadDetails();
      if (mounted) ToastHelper.showSuccess('Files uploaded successfully');
    } catch (e) {
      if (mounted) ToastHelper.showError(e.toString());
    }
    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _deleteFile(String fileId) async {
    if (!_canManage) return;
    try {
      setState(() => _updating = true);
      await ProjectDeliveryApiService.deleteFile(
        projectId: widget.project.id,
        fileId: fileId,
      );
      await _loadDetails();
    } catch (e) {
      if (mounted) ToastHelper.showError(e.toString());
    }
    if (mounted) setState(() => _updating = false);
  }

  // ── Confirmations ─────────────────────────────────────────────────────────

  Future<void> _toggleOwnerConfirm() async {
    if (!_isOwner || _details == null) return;
    final current = _details?['ownerConfirmation'] == true;
    try {
      setState(() => _updating = true);
      await ProjectDeliveryApiService.updateOwnerConfirmation(
        projectId: widget.project.id,
        confirmed: !current,
      );
      await _loadDetails();
    } catch (e) {
      if (mounted) ToastHelper.showError(e.toString());
    }
    if (mounted) setState(() => _updating = false);
  }

  Future<void> _toggleClientConfirm() async {
    if (!_isClient || _details == null) return;
    final current = _details?['clientConfirmation'] == true;
    try {
      setState(() => _updating = true);
      final updated = await ProjectDeliveryApiService.updateClientConfirmation(
        projectId: widget.project.id,
        confirmed: !current,
      );
      setState(() => _details = updated);
    } catch (e) {
      if (mounted) ToastHelper.showError(e.toString());
    }
    if (mounted) setState(() => _updating = false);
  }

  Future<void> _downloadPdf(String pdfUrl, String fileName) async {
    if (pdfUrl.isEmpty) {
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

  void _showImageGallery(List files, int initialIndex) {
    final imageUrls = files
        .map((f) => f['url'] as String?)
        .where((u) => u != null && u.isNotEmpty)
        .cast<String>()
        .toList();
    final imageTitles = files
        .map((f) => f['fileName'] ?? f['originalName'] ?? 'Image')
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

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 640;

    bool isPdf(dynamic f) {
      final mime = (f['mimeType'] ?? f['type'] ?? '').toString().toLowerCase();
      final name = (f['fileName'] ?? f['originalName'] ?? '')
          .toString()
          .toLowerCase();
      return mime.contains('pdf') || name.endsWith('.pdf');
    }

    final uploads = (_details?['uploads'] as List?) ?? [];
    final pdfs = uploads.where(isPdf).toList();
    final images = uploads.where((f) => !isPdf(f)).toList();

    final ownerConfirmed = _details?['ownerConfirmation'] == true;
    final clientConfirmed = _details?['clientConfirmation'] == true;
    final clientConfirmedAt = _details?['clientAcceptedAt'] as String?;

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
                'Project Delivery',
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
                onTap: _canManage ? _showGuidelinesDialog : null,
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
          organization: widget.organizationId,
          userRole: widget.userRole,
        ),

        // ── Bottom bar ──────────────────────────────────────────────────────
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
            builder: (context, state) {
              bool isCompleted = false;
              if (state is ProjectStageLoaded) {
                isCompleted = state.stageState.productDeliveryCompleted;
              }
              final completedAt = _details?['timer']?['completedAt'];
              final isStageCompleted = completedAt != null;
              final displayCompleted = isCompleted || isStageCompleted;

              return GestureDetector(
                onTap: displayCompleted || !_canManage || _updating
                    ? null
                    : () async {
                        setState(() => _updating = true);
                        try {
                          await ProjectDeliveryApiService.markCompleted(
                            organizationId: widget.organizationId.id,
                            projectId: widget.project.id,
                          );
                          context.read<ProjectStageBloc>().add(
                            CompleteStage(widget.project.id, 12),
                          );
                          await _loadDetails();
                          if (mounted) {
                            ToastHelper.showSuccess(
                              'Project Delivery marked as complete',
                            );
                          }
                        } catch (e) {
                          if (mounted) ToastHelper.showError(e.toString());
                        } finally {
                          if (mounted) setState(() => _updating = false);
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
                    child: _updating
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
        body: _loadingStatuses
            ? const Center(child: CircularProgressIndicator(color: _accentBlue))
            : !_hasCleaningCompleted()
            ? _buildCleaningErrorBox(r)
            : _loading
            ? const Center(child: CircularProgressIndicator(color: _accentBlue))
            : RefreshIndicator(
                color: _accentBlue,
                onRefresh: _loadDetails,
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
                        organization: widget.organizationId,
                        userRole: widget.userRole,
                        stageName: 'ProjectDeliveryModel',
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

                      // Upload Files Card
                      _buildUploadCard(r),
                      const SizedBox(height: 16),

                      // Image Files
                      _buildFilesCard('Image Files', images, true, r),
                      const SizedBox(height: 16),

                      // PDF Files
                      _buildFilesCard('PDF Files', pdfs, false, r),
                      const SizedBox(height: 16),

                      // Confirmations Card
                      _buildConfirmationsCard(
                        r,
                        ownerConfirmed,
                        clientConfirmed,
                        clientConfirmedAt,
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  STAGE PROGRESS CARD
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildStageProgressCard(ResponsiveHelper r) {
    final timer = _details?['timer'] as Map<String, dynamic>?;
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
              if (_canManage)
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
              _stageLabel('Started', _fmt(startedAt), r),
              _stageLabel('Completed', _fmt(completedAt), r),
              _stageLabel('Deadline', _fmt(deadline), r),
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
  //  UPLOAD CARD
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildUploadCard(ResponsiveHelper r) {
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
                  child: Icon(Icons.upload_file, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Upload Files',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _canManage && !_uploading ? _pickAndUploadFiles : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _borderColor.withOpacity(0.25),
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  if (_uploading) ...[
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _accentBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Uploading...',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: _accentBlue,
                      ),
                    ),
                  ] else ...[
                    ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: const Icon(
                        Icons.cloud_upload_outlined,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: Text(
                        _canManage
                            ? 'Tap to choose images or PDFs'
                            : 'No upload permission',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(13),
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  FILES CARD
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildFilesCard(
    String title,
    List files,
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
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    isImage ? Icons.photo_library : Icons.picture_as_pdf,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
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
                  'No ${title.toLowerCase()} uploaded.',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: _textMuted,
                    fontStyle: FontStyle.italic,
                    fontSize: r.getFontSize(13),
                  ),
                ),
              ),
            )
          else if (isImage)
            _buildImageGrid(files, r)
          else
            _buildPdfList(files, r),
        ],
      ),
    );
  }

  Widget _buildImageGrid(List files, ResponsiveHelper r) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600
            ? 3
            : constraints.maxWidth > 400
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: r.getSpacing(8),
            mainAxisSpacing: r.getSpacing(8),
            childAspectRatio: 1,
          ),
          itemCount: files.length,
          itemBuilder: (context, index) {
            final file = files[index];
            final url = file['url'] ?? '';
            return GestureDetector(
              onTap: () => _showImageGallery(files, index),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: _bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _borderColor.withOpacity(0.15)),
                    ),
                    child: url.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (_, __, ___) => Center(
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
                        : Center(
                            child: ShaderMask(
                              shaderCallback: (b) => _gradient.createShader(b),
                              child: Icon(
                                Icons.image,
                                size: r.getIconSize(38),
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                  if (_canManage)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => _deleteFile(file['_id']),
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
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPdfList(List files, ResponsiveHelper r) {
    return Column(
      children: files.asMap().entries.map((entry) {
        final index = entry.key;
        final file = entry.value;
        final id = file['_id'] as String;
        final name = (file['fileName'] ?? file['originalName'] ?? 'PDF')
            .toString();
        final url = file['url'] ?? '';

        return Container(
          margin: EdgeInsets.only(
            bottom: index < files.length - 1 ? r.getSpacing(8) : 0,
          ),
          padding: EdgeInsets.all(r.getSpacing(12)),
          decoration: BoxDecoration(
            color: _bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _borderColor.withOpacity(0.15)),
          ),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => _gradient.createShader(b),
                child: Icon(
                  Icons.picture_as_pdf,
                  size: r.getIconSize(26),
                  color: Colors.white,
                ),
              ),
              SizedBox(width: r.getSpacing(10)),
              Expanded(
                child: Text(
                  name,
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
                onTap: url.isEmpty ? null : () => _downloadPdf(url, name),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.download,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
              if (_canManage) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => _deleteFile(id),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  CONFIRMATIONS CARD
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildConfirmationsCard(
    ResponsiveHelper r,
    bool ownerConfirmed,
    bool clientConfirmed,
    String? clientConfirmedAt,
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
          // Header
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
                    Icons.verified_user,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Confirmations',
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

          // Client confirmation row
          _buildConfirmRow(
            r,
            icon: Icons.person,
            label: 'Client Confirmation',
            confirmed: clientConfirmed,
            canToggle: _isClient,
            onToggle: _toggleClientConfirm,
          ),

          SizedBox(height: r.getSpacing(10)),

          // Owner confirmation row
          _buildConfirmRow(
            r,
            icon: Icons.verified_user,
            label: 'Owner Confirmation',
            confirmed: ownerConfirmed,
            canToggle: _isOwner,
            onToggle: _toggleOwnerConfirm,
          ),

          if (clientConfirmedAt != null) ...[
            SizedBox(height: r.getSpacing(12)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _borderColor.withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => _gradient.createShader(b),
                    child: const Icon(
                      Icons.access_time,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Client confirmed at: ${clientConfirmedAt.length > 16 ? clientConfirmedAt.substring(0, 16) : clientConfirmedAt}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(12),
                        color: _textSecond,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildConfirmRow(
    ResponsiveHelper r, {
    required IconData icon,
    required String label,
    required bool confirmed,
    required bool canToggle,
    required VoidCallback onToggle,
  }) {
    final Color accentColor = confirmed
        ? const Color(0xFF1D9E75)
        : const Color(0xFFEF9F27);
    final Color accentBg = confirmed
        ? const Color(0xFFE1F5EE)
        : const Color(0xFFFAEEDA);
    final Color accentText = confirmed
        ? const Color(0xFF085041)
        : const Color(0xFF633806);

    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        color: _bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: _gradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: Icon(icon, color: Colors.white, size: 16)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(13),
                fontWeight: FontWeight.w500,
                color: _textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: canToggle ? onToggle : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    confirmed ? Icons.check_circle : Icons.cancel,
                    size: 14,
                    color: accentText,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    confirmed ? 'Confirmed' : 'Pending',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w600,
                      color: accentText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  CLEANING ERROR BOX
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildCleaningErrorBox(ResponsiveHelper r) {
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
                Icons.cleaning_services_outlined,
                color: const Color(0xFFDC2626),
                size: r.getIconSize(32),
              ),
            ),
            SizedBox(height: r.getSpacing(16)),
            Text(
              'Cleaning Not Completed',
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
              'Cleaning must be completed before accessing project delivery.',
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
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CleaningOverviewPage(
                    project: widget.project,
                    organization: widget.organizationId,
                    userRole: widget.userRole,
                    qualityCheckCompleted: _isQualityCheckCompleted(),
                  ),
                ),
              ),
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
                      'Back to Cleaning',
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
