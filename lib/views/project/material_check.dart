// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/views/installation_page.dart';
// import 'package:vertical_living/views/project/order_material.dart';

// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';

// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';

// import '../../services/material/material_arrival_apis.dart';
// import '../../services/staff/staff assignment service.dart';
// import '../../widgets/image_gallery_viewer.dart';
// import '../../services/material/material_arrival_service.dart';
// import 'package:image_picker/image_picker.dart';

// class MaterialCheckPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool ordermaterailCompleted;

//   const MaterialCheckPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//     required this.ordermaterailCompleted,
//   }) : super(key: key);

//   @override
//   State<MaterialCheckPage> createState() => _MaterialCheckPageState();
// }

// class _MaterialCheckPageState extends State<MaterialCheckPage> {
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   String? _arrivalid;
//   Map<String, dynamic>? _arrivalData;
//   Map<String, dynamic>? _orders; // ✅ Added missing variable
//   String? _shareableLink;
//   bool _isLoading = true;
//   bool _loadingOrderServiceDetailsStatus = false; // ✅ Added missing variable
//   // bool _loadingMaterialStatus = false; // reserved for future material loading state
//   MaterialcheckService? _materialArrivalService;
//   MaterialArrivalService? _detailService;
//   final ImagePicker _picker = ImagePicker();
//   Map<String, TextEditingController> _quantityControllers = {};
//   Map<String, bool> _expandedCards = {};
//   String? error;

//   @override
//   void initState() {
//     super.initState();
//     _materialArrivalService = MaterialcheckService();
//     _detailService = MaterialArrivalService(ApiService.dio);
//     _checkUserRole();
//     _loadData();
//     _initializeControllers();
//   }

//   void _checkUserRole() {
//     final allowedRoles = ['staff', 'owner', 'cto'];
//     if (!allowedRoles.contains(
//       widget.userRole.toString().split('.').last.toLowerCase(),
//     )) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         ToastHelper.showError(
//           'Access denied. Only staff, owner, or CTO can access this page.',
//         );
//         Navigator.pop(context);
//       });
//     }
//   }

//   bool loading = true;

//   Future<void> _loadOrderServiceDetailsStatus() async {
//     setState(() => _loadingOrderServiceDetailsStatus = true);

//     try {
//       final response = await ApiService.getOrderingMaterialDetails(
//         projectId: widget.project.id,
//       );
//       if (response.success && response.data != null) {
//         _orders = response.data;
//       } else {
//         _orders = null;
//       }
//     } catch (e) {
//       _orders = null;
//     }

//     setState(() => _loadingOrderServiceDetailsStatus = false);
//   }

//   Future<void> _loadData() async {
//     await Future.wait([
//       _loadAssignedStaff(),
//       _loadArrivalDetails(),
//       _loadOrderServiceDetailsStatus(),
//     ]);
//     if (mounted) {
//       setState(() {
//         _isLoading = false;
//         // loading = false;
//       });
//     }
//   }

//   Future<void> _loadArrivalDetails() async {
//     try {
//       final response = await ApiService.getMaterialArrivalDetails(
//         projectId: widget.project.id,
//       );

//       if (response.success && response.data != null) {
//         final data = response.data!;
//         if (mounted) {
//           setState(() {
//             _arrivalData = data;
//             _arrivalid = data['_id'];
//             _shareableLink = data['generatedLink'];
//             error = null;
//           });
//         }
//       } else {
//         if (mounted) {
//           setState(() {
//             _arrivalData = null;
//             _arrivalid = null;
//             _shareableLink = null;
//             error = 'Material Arrival API Error: ${response.message}';
//           });
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _arrivalData = null;
//           _arrivalid = null;
//           _shareableLink = null;
//           error = 'Material Arrival Exception: ${e.toString()}';
//         });
//       }
//     }
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'MaterialArrivalModel',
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

//   Future<void> _generateShareableLink() async {
//     try {
//       final result = await _materialArrivalService!.generateShareableLink(
//         widget.project.id,
//       );

//       if (result['ok'] == true && result['data'] != null && mounted) {
//         setState(() {
//           _shareableLink = result['data']['shareableUrl'];
//         });
//         ToastHelper.showSuccess('Link generated successfully');
//       } else {
//         ToastHelper.showError('Failed to generate link');
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to generate link');
//     }
//   }

//   Future<void> _updateDeadline(DateTime deadline) async {
//     if (_arrivalid == null) return;

//     try {
//       await _materialArrivalService!.updateDeadline(
//         projectId: widget.project.id,
//         formId: _arrivalid.toString(),
//         deadline: deadline,
//       );
//       ToastHelper.showSuccess('Deadline updated successfully');
//       await _loadArrivalDetails();
//     } catch (e) {
//       ToastHelper.showError('Failed to update deadline');
//     }
//   }

//   void _showProjectCompletionDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => AlertDialog(
//         title: Row(
//           children: [
//             Icon(Icons.celebration, color: Colors.green, size: 24),
//             SizedBox(width: 12),
//             Text('Project Completed!'),
//           ],
//         ),
//         content: Text(
//           'Congratulations! All project stages have been completed successfully.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: Text('Stay Here'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//             child: Text(
//               'Back to Projects',
//               style: TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     if (_isLoading || _loadingOrderServiceDetailsStatus) {
//       return Scaffold(
//         backgroundColor: const Color(0xFFF5F7FA),
//         appBar: AppBar(
//           elevation: 1,
//           backgroundColor: Colors.white,
//           leading: Padding(
//             padding: EdgeInsets.only(left: r.getSpacing(12)),
//             child: IconButton(
//               icon: Icon(
//                 Icons.arrow_back,
//                 color: const Color(0xFF374151),
//                 size: r.getIconSize(24),
//               ),
//               onPressed: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => OrderMaterialPage(
//                     project: widget.project,
//                     organization: widget.organization,
//                     userRole: widget.userRole,
//                     paymentCompleted: true,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           titleSpacing: 0,
//           actions: [
//             Builder(
//               builder: (context) => IconButton(
//                 icon: Icon(
//                   Icons.menu,
//                   color: const Color(0xFF374151),
//                   size: r.getIconSize(24),
//                 ),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),
//           ],
//           title: Text(
//             'Material Check',
//             style: TextStyle(
//               fontSize: r.getFontSize(18),
//               fontWeight: FontWeight.w800,
//               color: const Color(0xFF1F2937),
//             ),
//           ),
//         ),
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         bool canAccess = false;
//         bool isCompleted = false;

//         if (state is ProjectStageLoaded) {
//           canAccess = state.stageState.orderingMaterialCompleted;
//           isCompleted = state.stageState.paymentCompleted;
//         }

//         return Scaffold(
//           backgroundColor: const Color(0xFFF5F7FA),
//           drawer: ProjectDetailPageDrawer(
//             project: widget.project,
//             organization: widget.organization,
//             userRole: widget.userRole,
//           ),
//           appBar: AppBar(
//             elevation: 1,
//             backgroundColor: Colors.white,
//             leading: Padding(
//               padding: EdgeInsets.only(left: r.getSpacing(12)),
//               child: IconButton(
//                 icon: Icon(
//                   Icons.arrow_back,
//                   color: const Color(0xFF374151),
//                   size: r.getIconSize(24),
//                 ),
//                 onPressed: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => OrderMaterialPage(
//                       project: widget.project,
//                       organization: widget.organization,
//                       userRole: widget.userRole,
//                       paymentCompleted: isCompleted,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             titleSpacing: 0,
//             actions: [
//               Builder(
//                 builder: (context) => IconButton(
//                   icon: Icon(
//                     Icons.menu,
//                     color: const Color(0xFF374151),
//                     size: r.getIconSize(24),
//                   ),
//                   onPressed: () => Scaffold.of(context).openDrawer(),
//                 ),
//               ),
//             ],
//             title: Row(
//               children: [
//                 Icon(
//                   Icons.assignment_turned_in,
//                   color: const Color(0xFF2563EB),
//                   size: r.getIconSize(22),
//                 ),
//                 SizedBox(width: r.getSpacing(10)),
//                 Text(
//                   'Material Check',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(18),
//                     fontWeight: FontWeight.w800,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           body: _buildBody(r, canAccess, context),
//         );
//       },
//     );
//   }

//   // ✅ All other widgets remain the same - _buildErrorBox, _buildMaterialArrivalListCard, etc.
//   // [Include all the widget methods from your original code - they were correct]

//   Widget _buildBody(ResponsiveHelper r, bool canAccess, BuildContext context) {
//     if (_isLoading || _loadingOrderServiceDetailsStatus) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     if (error != null && _arrivalData == null) {
//       return _buildErrorBox(r);
//     }

//     // Check if order material is actually completed from our loaded data
//     final orderMaterialCompleted =
//         widget.ordermaterailCompleted || (_orders?['status'] == 'completed');

//     if (!orderMaterialCompleted) {
//       return _buildAccessDeniedBox(r);
//     }

//     return RefreshIndicator(
//       onRefresh: _loadData,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: EdgeInsets.all(r.getSpacing(12)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildActionButtons(r, orderMaterialCompleted, context),
//             SizedBox(height: r.getSpacing(20)),
//             StaffAssignmentWidget(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//               stageName: 'MaterialArrivalModel',
//               assignedStaffId: _assignedStaffId,
//               assignedStaffName: _assignedStaffName,
//               onStaffAssigned: (staffId, staffName) {
//                 setState(() {
//                   _assignedStaffId = staffId;
//                   _assignedStaffName = staffName;
//                 });
//               },
//             ),
//             SizedBox(height: r.getSpacing(16)),
//             _buildStageTimings(r),
//             SizedBox(height: r.getSpacing(12)),
//             _buildMaterialVerificationCenter(r),
//             SizedBox(height: r.getSpacing(12)),
//             _buildMaterialArrivalListCard(r),
//             SizedBox(height: r.getSpacing(12)),
//             _buildGenerateShareableLinkCard(r),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildErrorBox(ResponsiveHelper r) {
//     final errorMessage = error != null
//         ? (error!.contains('API Error') || error!.contains('Exception')
//               ? error!
//                     .replaceAll('Material Arrival API Error: ', '')
//                     .replaceAll('Material Arrival Exception: ', '')
//               : error!)
//         : 'An error occurred while loading material arrival data';

//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(r.getSpacing(16)),
//         padding: EdgeInsets.all(r.getSpacing(24)),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               const Color(0xFFFEE2E2),
//               const Color(0xFFFEE2E2).withOpacity(0.8),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: const Color(0xFFFCA5A5), width: 1.5),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.red.withOpacity(0.15),
//               blurRadius: 20,
//               offset: const Offset(0, 8),
//               spreadRadius: 2,
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFDC2626).withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.error_outline_rounded,
//                 color: const Color(0xFFDC2626),
//                 size: r.getIconSize(48),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(20)),
//             Text(
//               'Oops! Something went wrong',
//               style: TextStyle(
//                 fontSize: r.getFontSize(20),
//                 fontWeight: FontWeight.w800,
//                 color: const Color(0xFFDC2626),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.7),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: const Color(0xFFFCA5A5).withOpacity(0.3),
//                 ),
//               ),
//               child: Text(
//                 errorMessage,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   color: const Color(0xFF991B1B),
//                   height: 1.5,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(24)),
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton.icon(
//                     onPressed: () => _loadData(),
//                     icon: Icon(Icons.refresh_rounded, size: r.getIconSize(18)),
//                     label: Text(
//                       'Retry',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     style: OutlinedButton.styleFrom(
//                       foregroundColor: const Color(0xFFDC2626),
//                       side: BorderSide(
//                         color: const Color(0xFFDC2626),
//                         width: 1.5,
//                       ),
//                       padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: r.getSpacing(12)),
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     onPressed: () => Navigator.pop(context),
//                     icon: Icon(
//                       Icons.arrow_back_rounded,
//                       size: r.getIconSize(18),
//                     ),
//                     label: Text(
//                       'Go Back',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFFDC2626),
//                       foregroundColor: Colors.white,
//                       padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       elevation: 0,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(16)),
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(12)),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFFCA5A5).withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.info_outline_rounded,
//                     color: const Color(0xFF991B1B),
//                     size: r.getIconSize(20),
//                   ),
//                   SizedBox(width: r.getSpacing(8)),
//                   Expanded(
//                     child: Text(
//                       'If this issue persists, please contact support for assistance.',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(12),
//                         color: const Color(0xFF991B1B),
//                         fontStyle: FontStyle.italic,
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

//   Widget _buildAccessDeniedBox(ResponsiveHelper r) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.all(r.getSpacing(16)),
//         padding: EdgeInsets.all(r.getSpacing(24)),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               const Color(0xFFFEF3C7),
//               const Color(0xFFFEF3C7).withOpacity(0.8),
//             ],
//           ),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.orange.withOpacity(0.15),
//               blurRadius: 20,
//               offset: const Offset(0, 8),
//               spreadRadius: 2,
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFD97706).withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.lock_outline_rounded,
//                 color: const Color(0xFFD97706),
//                 size: r.getIconSize(48),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(20)),
//             Text(
//               'Access Restricted',
//               style: TextStyle(
//                 fontSize: r.getFontSize(20),
//                 fontWeight: FontWeight.w800,
//                 color: const Color(0xFFD97706),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: r.getSpacing(12)),
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.7),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: const Color(0xFFFCD34D).withOpacity(0.3),
//                 ),
//               ),
//               child: Text(
//                 'You need to complete the Order Material stage before accessing Material Check.',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   color: const Color(0xFF92400E),
//                   height: 1.5,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
//             SizedBox(height: r.getSpacing(24)),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//                 onPressed: () => Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => OrderMaterialPage(
//                       project: widget.project,
//                       organization: widget.organization,
//                       userRole: widget.userRole,
//                       paymentCompleted: true,
//                     ),
//                   ),
//                 ),
//                 icon: Icon(Icons.arrow_back_rounded, size: r.getIconSize(18)),
//                 label: Text(
//                   'Go to Order Material',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFFD97706),
//                   foregroundColor: Colors.white,
//                   padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   elevation: 0,
//                 ),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(16)),
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(12)),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFFCD34D).withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.info_outline_rounded,
//                     color: const Color(0xFF92400E),
//                     size: r.getIconSize(20),
//                   ),
//                   SizedBox(width: r.getSpacing(8)),
//                   Expanded(
//                     child: Text(
//                       'Complete all previous stages to unlock this feature.',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(12),
//                         color: const Color(0xFF92400E),
//                         fontStyle: FontStyle.italic,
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

//   // [Include all other widget methods: _buildMaterialArrivalListCard, _buildStageTimings, etc.]
//   // They were all correct in your original code

//   Widget _buildMaterialArrivalListCard(ResponsiveHelper r) {
//     final materialList = _arrivalData?['materialArrivalList'] ?? [];

//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.inventory_2,
//                 color: const Color(0xFF2563EB),
//                 size: r.getIconSize(20),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Material Arrival List',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(16),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//               Spacer(),
//               IconButton(
//                 onPressed: () async {
//                   await _loadArrivalDetails();
//                   ToastHelper.showSuccess('Material list refreshed');
//                 },
//                 icon: Icon(
//                   Icons.refresh,
//                   color: const Color(0xFF2563EB),
//                   size: r.getIconSize(20),
//                 ),
//                 tooltip: 'Refresh Material List',
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           if (materialList.isEmpty)
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(20)),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF9FAFB),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: const Color(0xFFE5E7EB)),
//               ),
//               child: Center(
//                 child: Column(
//                   children: [
//                     Icon(
//                       Icons.inbox,
//                       color: const Color(0xFF9CA3AF),
//                       size: r.getIconSize(32),
//                     ),
//                     SizedBox(height: r.getSpacing(8)),
//                     Text(
//                       'No materials ordered yet',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         color: const Color(0xFF6B7280),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           else
//             ...materialList
//                 .where((material) => material is Map<String, dynamic>)
//                 .map<Widget>((material) {
//                   final materialMap = material as Map<String, dynamic>;
//                   return _buildMaterialCard(r, materialMap);
//                 })
//                 .toList(),
//         ],
//       ),
//     );
//   }

//   Widget _buildStageTimings(ResponsiveHelper r) {
//     final timer = _arrivalData?['timer'] as Map<String, dynamic>?;
//     final startedAtStr = timer?['startedAt'] as String?;
//     final deadLineStr = timer?['deadLine'] as String?;
//     final completedAtStr = timer?['completedAt'] as String?;

//     final now = DateTime.now();
//     final startedAt = startedAtStr != null
//         ? DateTime.parse(startedAtStr)
//         : null;
//     final completedAt = completedAtStr != null
//         ? DateTime.parse(completedAtStr)
//         : null;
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
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.schedule,
//                 color: const Color(0xFF2563EB),
//                 size: r.getIconSize(24),
//               ),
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
//           SizedBox(height: r.getSpacing(16)),
//           _stageRow(
//             r,
//             Icons.play_circle,
//             'Started On',
//             startedAt != null ? fmt(startedAt) : 'Not Started',
//             0xFF3B82F6,
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           _stageRow(
//             r,
//             Icons.check_circle,
//             'Completed On',
//             completedAt != null ? fmt(completedAt) : 'Not Available',
//             0xFF10B981,
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           _stageRow(
//             r,
//             Icons.calendar_today,
//             'Deadline',
//             fmt(deadline),
//             0xFFA855F7,
//             onEdit: _editDeadline,
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           _stageRow(
//             r,
//             Icons.access_time,
//             'Remaining',
//             remainingText,
//             0xFFF59E0B,
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           _stageRow(
//             r,
//             Icons.verified,
//             'Verified Items',
//             '${_getVerifiedCount()}/${_getTotalCount()}',
//             0xFF10B981,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _stageRow(
//     ResponsiveHelper r,
//     IconData icon,
//     String label,
//     String value,
//     int color, {
//     VoidCallback? onEdit,
//   }) {
//     return Row(
//       children: [
//         Icon(icon, size: r.getIconSize(20), color: Color(color)),
//         SizedBox(width: r.getSpacing(12)),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(12),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//               SizedBox(height: r.getSpacing(2)),
//               Text(
//                 value,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(13),
//                   fontWeight: FontWeight.w500,
//                   color: const Color(0xFF6B7280),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (onEdit != null)
//           IconButton(
//             tooltip: 'Edit',
//             icon: Icon(
//               Icons.edit,
//               size: r.getIconSize(18),
//               color: const Color(0xFF2563EB),
//             ),
//             onPressed: onEdit,
//           ),
//       ],
//     );
//   }

//   int _getVerifiedCount() {
//     final materialList = _arrivalData?['materialArrivalList'] ?? [];
//     int verifiedCount = 0;
//     for (var material in materialList) {
//       final subItems = material['subItems'] as List? ?? [];
//       verifiedCount += subItems
//           .where((subItem) => subItem['isVerified'] == true)
//           .length;
//     }
//     return verifiedCount;
//   }

//   int _getTotalCount() {
//     final materialList = _arrivalData?['materialArrivalList'] ?? [];
//     int totalCount = 0;
//     for (var material in materialList) {
//       final subItems = material['subItems'] as List? ?? [];
//       totalCount += subItems.length;
//     }
//     return totalCount;
//   }

//   Widget _buildMaterialVerificationCenter(ResponsiveHelper r) {
//     final verifiedCount = _getVerifiedCount();
//     final totalCount = _getTotalCount();
//     final progress = totalCount > 0 ? verifiedCount / totalCount : 0.0;

//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.verified_user,
//                 color: const Color(0xFF2563EB),
//                 size: r.getIconSize(20),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Material Verification Center',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(16),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Verified: $verifiedCount',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         fontWeight: FontWeight.w500,
//                         color: Colors.green,
//                       ),
//                     ),
//                     Text(
//                       'Pending: ${totalCount - verifiedCount}',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         fontWeight: FontWeight.w500,
//                         color: Colors.orange,
//                       ),
//                     ),
//                     Text(
//                       'Total: $totalCount',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(14),
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(16)),
//               Container(
//                 width: 80,
//                 height: 80,
//                 child: Stack(
//                   children: [
//                     CircularProgressIndicator(
//                       value: progress,
//                       strokeWidth: 8,
//                       backgroundColor: Colors.grey[300],
//                       valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
//                     ),
//                     Center(
//                       child: Text(
//                         '${(progress * 100).toInt()}%',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(14),
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(16)),
//           LinearProgressIndicator(
//             value: progress,
//             backgroundColor: Colors.grey[300],
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
//             minHeight: 8,
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _editDeadline() async {
//     if (_arrivalid == null) {
//       ToastHelper.showError(
//         'Arrival stage ID not available. Please refresh the page.',
//       );
//       return;
//     }

//     final now = DateTime.now();
//     final currentDeadline = _arrivalData?['timer']?['deadLine'] != null
//         ? DateTime.parse(_arrivalData!['timer']['deadLine'])
//         : now.add(const Duration(days: 15));
//     DateTime selectedDateTime = currentDeadline.isBefore(now)
//         ? now
//         : currentDeadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Edit Deadline'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               'Current Deadline: ${currentDeadline.toString().substring(0, 16)}',
//             ),
//             const SizedBox(height: 16),
//             StatefulBuilder(
//               builder: (context, setState) => Column(
//                 children: [
//                   Text(
//                     'Selected: ${selectedDateTime.toString().substring(0, 16)}',
//                   ),
//                   const SizedBox(height: 8),
//                   ElevatedButton(
//                     onPressed: () async {
//                       final date = await showDatePicker(
//                         context: context,
//                         initialDate: selectedDateTime.isBefore(now)
//                             ? now
//                             : selectedDateTime,
//                         firstDate: now,
//                         lastDate: now.add(const Duration(days: 365)),
//                       );
//                       if (date != null) {
//                         final time = await showTimePicker(
//                           context: context,
//                           initialTime: TimeOfDay.fromDateTime(selectedDateTime),
//                         );
//                         if (time != null) {
//                           setState(() {
//                             selectedDateTime = DateTime(
//                               date.year,
//                               date.month,
//                               date.day,
//                               time.hour,
//                               time.minute,
//                             );
//                           });
//                         }
//                       }
//                     },
//                     child: const Text('Select Date & Time'),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(ctx);
//               await _updateDeadline(selectedDateTime);
//             },
//             child: const Text('Update Deadline'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMaterialCard(
//     ResponsiveHelper r,
//     Map<String, dynamic> materialMap,
//   ) {
//     final subItems = materialMap['subItems'] as List? ?? [];
//     final materialId =
//         materialMap['_id'] ?? materialMap['materialArrivalDeptNumber'] ?? '';
//     final isExpanded = _expandedCards[materialId] ?? false;

//     return Card(
//       margin: EdgeInsets.only(bottom: r.getSpacing(16)),
//       elevation: 2,
//       child: Column(
//         children: [
//           InkWell(
//             onTap: () {
//               setState(() {
//                 _expandedCards[materialId] = !isExpanded;
//               });
//             },
//             child: Container(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           materialMap['materialArrivalDeptNumber'] ??
//                               'Material Order',
//                           style: TextStyle(
//                             fontSize: r.getFontSize(16),
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Text(
//                           'Order Material (${materialMap['orderMaterialDeptNumber'] ?? 'Unknown'})',
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: r.getFontSize(12),
//                           ),
//                         ),
//                         SizedBox(height: r.getSpacing(4)),
//                         Text(
//                           'Verified: ${_getSubItemVerifiedCount(subItems)}/${subItems.length}',
//                           style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: r.getFontSize(14),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Container(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: r.getSpacing(8),
//                       vertical: r.getSpacing(4),
//                     ),
//                     decoration: BoxDecoration(
//                       color: _isSubItemsFullyVerified(subItems)
//                           ? Colors.green[50]
//                           : (subItems.isEmpty
//                                 ? Colors.grey[100]
//                                 : Colors.blue[50]),
//                       borderRadius: BorderRadius.circular(r.getSpacing(12)),
//                     ),
//                     child: Text(
//                       _isSubItemsFullyVerified(subItems)
//                           ? 'Verified'
//                           : (subItems.isEmpty
//                                 ? 'No Items'
//                                 : '${_getSubItemVerifiedCount(subItems)}/${subItems.length}'),
//                       style: TextStyle(
//                         color: _isSubItemsFullyVerified(subItems)
//                             ? Colors.green[700]
//                             : (subItems.isEmpty
//                                   ? Colors.grey[600]
//                                   : Colors.blue[700]),
//                         fontSize: r.getFontSize(12),
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: r.getSpacing(8)),
//                   Icon(
//                     isExpanded ? Icons.expand_less : Icons.expand_more,
//                     color: Colors.grey[600],
//                     size: r.getIconSize(24),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (isExpanded) ...[
//             Divider(height: 1),
//             if (subItems.isEmpty)
//               Container(
//                 padding: EdgeInsets.all(r.getSpacing(32)),
//                 child: Column(
//                   children: [
//                     Icon(
//                       Icons.inventory_2_outlined,
//                       size: r.getIconSize(48),
//                       color: Colors.grey[400],
//                     ),
//                     SizedBox(height: r.getSpacing(8)),
//                     Text(
//                       'No sub-items available',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontSize: r.getFontSize(14),
//                       ),
//                     ),
//                   ],
//                 ),
//               )
//             else
//               Padding(
//                 padding: EdgeInsets.all(r.getSpacing(16)),
//                 child: Column(
//                   children: subItems
//                       .map(
//                         (subItem) => _buildSubItemCard(r, materialMap, subItem),
//                       )
//                       .toList(),
//                 ),
//               ),
//           ],
//         ],
//       ),
//     );
//   }

//   Widget _buildGenerateShareableLinkCard(ResponsiveHelper r) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.link,
//                 color: const Color(0xFF2563EB),
//                 size: r.getIconSize(20),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Shareable Link',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(16),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           if (_shareableLink != null) ...[
//             Container(
//               padding: EdgeInsets.all(r.getSpacing(12)),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF0F9FF),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: const Color(0xFFBAE6FD)),
//               ),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       _shareableLink!,
//                       style: TextStyle(
//                         fontSize: r.getFontSize(12),
//                         color: const Color(0xFF0369A1),
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () async {
//                       await Clipboard.setData(
//                         ClipboardData(text: _shareableLink!),
//                       );
//                       ToastHelper.showSuccess('Link copied to clipboard');
//                     },
//                     icon: Icon(
//                       Icons.copy,
//                       size: r.getIconSize(16),
//                       color: const Color(0xFF0369A1),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: r.getSpacing(12)),
//           ],
//           SizedBox(
//             width: double.infinity,
//             height: r.getButtonHeight(),
//             child: ElevatedButton.icon(
//               onPressed: _generateShareableLink,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 elevation: 0,
//               ),
//               icon: Icon(Icons.link, size: r.getIconSize(18)),
//               label: Text(
//                 _shareableLink != null ? 'Regenerate Link' : 'Generate Link',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _initializeControllers() {
//     final materialList = _arrivalData?['materialArrivalList'] as List? ?? [];
//     for (var material in materialList) {
//       final subItems = material['subItems'] as List? ?? [];
//       for (var subItem in subItems) {
//         _quantityControllers[subItem['_id']] = TextEditingController(
//           text: subItem['arrivedQuantity']?.toString() ?? '0',
//         );
//       }
//     }
//   }

//   int _getSubItemVerifiedCount(List subItems) {
//     return subItems.where((item) => item['isVerified'] == true).length;
//   }

//   bool _isSubItemsFullyVerified(List subItems) {
//     if (subItems.isEmpty) return false;
//     return subItems.every((item) => item['isVerified'] == true);
//   }

//   Widget _buildSubItemCard(
//     ResponsiveHelper r,
//     Map<String, dynamic> material,
//     Map<String, dynamic> subItem,
//   ) {
//     final controller = _quantityControllers[subItem['_id']];
//     final images = subItem['images'] as List? ?? [];

//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(12)),
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey[300]!),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       subItem['subItemName'] ?? 'Unnamed Item',
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: r.getFontSize(14),
//                       ),
//                     ),
//                     Text(
//                       'Ref: ${subItem['refId'] ?? 'No Reference'}',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontSize: r.getFontSize(12),
//                       ),
//                     ),
//                     Text(
//                       'Ordered: ${subItem['orderedQuantity']} ${subItem['unit']}',
//                       style: TextStyle(fontSize: r.getFontSize(12)),
//                     ),
//                   ],
//                 ),
//               ),
//               _buildSubItemVerificationButton(material, subItem),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),

//           Row(
//             children: [
//               Expanded(
//                 child: TextFormField(
//                   controller: controller,
//                   keyboardType: TextInputType.number,
//                   style: TextStyle(fontSize: r.getFontSize(14)),
//                   decoration: InputDecoration(
//                     labelText: 'Arrived Quantity',
//                     labelStyle: TextStyle(fontSize: r.getFontSize(12)),
//                     border: OutlineInputBorder(),
//                     contentPadding: EdgeInsets.symmetric(
//                       horizontal: r.getSpacing(12),
//                       vertical: r.getSpacing(8),
//                     ),
//                   ),
//                   onFieldSubmitted: (value) =>
//                       _updateSubItemQuantity(material, subItem, value),
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               ElevatedButton(
//                 onPressed: () => _updateSubItemQuantity(
//                   material,
//                   subItem,
//                   controller?.text ?? '0',
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   minimumSize: Size(80, r.getButtonHeight()),
//                 ),
//                 child: Text(
//                   'Update',
//                   style: TextStyle(fontSize: r.getFontSize(12)),
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: r.getSpacing(12)),

//           if (images.isNotEmpty) ...[
//             Text(
//               'Images:',
//               style: TextStyle(
//                 fontWeight: FontWeight.bold,
//                 fontSize: r.getFontSize(14),
//               ),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//             Wrap(
//               children: images
//                   .where(
//                     (image) => image != null && image is Map<String, dynamic>,
//                   )
//                   .map(
//                     (image) => _buildSubItemImageThumbnail(
//                       r,
//                       image as Map<String, dynamic>,
//                     ),
//                   )
//                   .toList(),
//             ),
//             SizedBox(height: r.getSpacing(8)),
//           ],

//           OutlinedButton.icon(
//             onPressed: _uploadingImage
//                 ? null
//                 : () => _uploadSubItemImage(material, subItem),
//             icon: _uploadingImage
//                 ? SizedBox(
//                     width: r.getIconSize(16),
//                     height: r.getIconSize(16),
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                 : Icon(
//                     images.isNotEmpty ? Icons.refresh : Icons.camera_alt,
//                     size: r.getIconSize(16),
//                   ),
//             label: Text(
//               _uploadingImage
//                   ? 'Uploading...'
//                   : (images.isNotEmpty ? 'Replace Image' : 'Upload Image'),
//               style: TextStyle(fontSize: r.getFontSize(12)),
//             ),
//             style: OutlinedButton.styleFrom(
//               minimumSize: Size(120, r.getButtonHeight()),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubItemVerificationButton(
//     Map<String, dynamic> material,
//     Map<String, dynamic> subItem,
//   ) {
//     final isVerified = subItem['isVerified'] ?? false;

//     return ElevatedButton.icon(
//       onPressed: () => _toggleSubItemVerification(material, subItem),
//       icon: Icon(
//         isVerified ? Icons.verified : Icons.check_circle_outline,
//         size: ResponsiveHelper(context).getIconSize(16),
//       ),
//       label: Text(
//         isVerified ? 'Verified' : 'Verify',
//         style: TextStyle(fontSize: ResponsiveHelper(context).getFontSize(12)),
//       ),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: isVerified ? Colors.green : Colors.grey,
//         foregroundColor: Colors.white,
//         minimumSize: Size(90, ResponsiveHelper(context).getButtonHeight()),
//       ),
//     );
//   }

//   Widget _buildSubItemImageThumbnail(
//     ResponsiveHelper r,
//     Map<String, dynamic> image,
//   ) {
//     final thumbnailSize = r.getSpacing(60);
//     final imageUrl = image['url'] as String?;

//     return GestureDetector(
//       onTap: () {
//         if (imageUrl != null && imageUrl.isNotEmpty) {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) =>
//                   ImageGalleryViewer(imageUrls: [imageUrl], initialIndex: 0),
//             ),
//           );
//         }
//       },
//       child: Container(
//         width: thumbnailSize,
//         height: thumbnailSize,
//         margin: EdgeInsets.only(
//           right: r.getSpacing(8),
//           bottom: r.getSpacing(8),
//         ),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(r.getSpacing(8)),
//           border: Border.all(color: Colors.grey[300]!),
//         ),
//         child: ClipRRect(
//           borderRadius: BorderRadius.circular(r.getSpacing(8)),
//           child: imageUrl != null && imageUrl.isNotEmpty
//               ? Image.network(
//                   imageUrl,
//                   fit: BoxFit.cover,
//                   errorBuilder: (context, error, stackTrace) =>
//                       Icon(Icons.error, size: r.getIconSize(24)),
//                 )
//               : Icon(
//                   Icons.image_not_supported,
//                   size: r.getIconSize(24),
//                   color: Colors.grey,
//                 ),
//         ),
//       ),
//     );
//   }

//   Future<void> _updateSubItemQuantity(
//     Map<String, dynamic> material,
//     Map<String, dynamic> subItem,
//     String quantity,
//   ) async {
//     try {
//       await _detailService!.updateQuantity(
//         widget.project.id,
//         material['orderMaterialDeptNumber'] ?? '',
//         subItem['_id'],
//         {'arrivedQuantity': int.tryParse(quantity) ?? 0},
//       );

//       setState(() {
//         subItem['arrivedQuantity'] = int.tryParse(quantity) ?? 0;
//       });

//       ToastHelper.showSuccess('Quantity updated successfully');
//     } catch (e) {
//       ToastHelper.showError('Failed to update quantity');
//     }
//   }

//   Future<void> _toggleSubItemVerification(
//     Map<String, dynamic> material,
//     Map<String, dynamic> subItem,
//   ) async {
//     try {
//       final newStatus = !(subItem['isVerified'] ?? false);

//       await _detailService!.updateVerification(
//         widget.project.id,
//         material['orderMaterialDeptNumber'] ?? '',
//         subItem['_id'],
//         {'isVerified': newStatus},
//       );

//       setState(() {
//         subItem['isVerified'] = newStatus;
//         if (_isSubItemsFullyVerified(material['subItems'] as List? ?? [])) {
//           material['isVerified'] = true;
//         }
//       });

//       ToastHelper.showSuccess('Verification status updated');
//     } catch (e) {
//       ToastHelper.showError('Failed to update verification');
//     }
//   }

//   bool _uploadingImage = false;

//   Future<void> _uploadSubItemImage(
//     Map<String, dynamic> material,
//     Map<String, dynamic> subItem,
//   ) async {
//     try {
//       final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
//       if (image == null) return;

//       setState(() => _uploadingImage = true);

//       final multipartFile = await MultipartFile.fromFile(
//         image.path,
//         filename: image.name,
//       );

//       await _detailService!.uploadImage(
//         widget.project.id,
//         material['orderMaterialDeptNumber'] ?? '',
//         subItem['_id'],
//         multipartFile,
//       );

//       ToastHelper.showSuccess('Image uploaded successfully');
//       await _loadArrivalDetails();
//     } catch (e) {
//       ToastHelper.showError('Failed to upload image');
//     } finally {
//       setState(() => _uploadingImage = false);
//     }
//   }

//   Widget _buildActionButtons(
//     ResponsiveHelper r,
//     bool canAccess,
//     BuildContext context,
//   ) {
//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         final completedAt = _arrivalData?['timer']?['completedAt'] != null
//             ? DateTime.parse(_arrivalData!['timer']['completedAt'])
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
//                       onPressed: !canAccess || error != null
//                           ? null
//                           : _isLoading
//                           ? null
//                           : () async {
//                               if (StageCompletionHelper.checkAndShowIfCompleted(
//                                 context,
//                                 9,
//                                 onNavigateNext: () {
//                                   _showProjectCompletionDialog(context);
//                                 },
//                               ))
//                                 return;

//                               try {
//                                 await _materialArrivalService?.completeStage(
//                                   projectId: widget.project.id,
//                                 );
//                                 if (mounted) {
//                                   context.read<ProjectStageBloc>().add(
//                                     CompleteStage(widget.project.id, 9),
//                                   );
//                                   ToastHelper.showSuccess(
//                                     'Material Arrival stage completed',
//                                   );
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) => InstallationPage(
//                                         project: widget.project,
//                                         userRole: widget.userRole,
//                                         organization: widget.organization,
//                                       ),
//                                     ),
//                                   );
//                                 }
//                               } catch (e) {
//                                 ToastHelper.showError(
//                                   'Failed to complete stage',
//                                 );
//                               }
//                             },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: isStageCompleted
//                             ? const Color(0xFF059669)
//                             : !canAccess || error != null
//                             ? const Color(0xFFD1D5DB)
//                             : const Color(0xFF10B981),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       icon: Icon(
//                         isStageCompleted
//                             ? Icons.check_circle
//                             : Icons.check_circle_outline,
//                         size: r.getIconSize(20),
//                       ),
//                       label: Text(
//                         _isLoading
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
//                       onPressed: canAccess
//                           ? () {
//                               context.read<ProjectStageBloc>().add(
//                                 ResetStage(widget.project.id, 9),
//                               );
//                               ToastHelper.showSuccess(
//                                 'Material Arrival stage reset',
//                               );
//                             }
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: canAccess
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
//                       onPressed: canAccess
//                           ? () => ToastHelper.showSuccess('Will Update Soon...')
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: canAccess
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
//                       onPressed: canAccess
//                           ? () => _showGuidelinesDialog()
//                           : null,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: canAccess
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

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Stage Guidelines'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'materialcheck',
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
// }
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
//import 'package:vertical_living/views/installation_page.dart';
import 'package:vertical_living/views/project/installation_page.dart';
import 'package:vertical_living/views/project/order_material.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';

import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';

import '../../services/material/material_arrival_apis.dart';
import '../../services/staff/staff assignment service.dart';
import '../../widgets/image_gallery_viewer.dart';
import '../../services/material/material_arrival_service.dart';
import 'package:image_picker/image_picker.dart';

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

class MaterialCheckPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool ordermaterailCompleted;

  const MaterialCheckPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    required this.ordermaterailCompleted,
  }) : super(key: key);

  @override
  State<MaterialCheckPage> createState() => _MaterialCheckPageState();
}

class _MaterialCheckPageState extends State<MaterialCheckPage> {
  String? _assignedStaffId;
  String? _assignedStaffName;
  String? _arrivalid;
  Map<String, dynamic>? _arrivalData;
  Map<String, dynamic>? _orders;
  String? _shareableLink;
  bool _isLoading = true;
  bool _loadingOrderServiceDetailsStatus = false;
  MaterialcheckService? _materialArrivalService;
  MaterialArrivalService? _detailService;
  final ImagePicker _picker = ImagePicker();

  // FIX: key is always String (from subItem['_id'].toString())
  final Map<String, TextEditingController> _quantityControllers = {};
  bool _uploadingImage = false;
  bool completedBeforeDeadline = false;
  String? error;

  // ─── lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _materialArrivalService = MaterialcheckService();
    _detailService = MaterialArrivalService(ApiService.dio);
    _checkUserRole();
    _loadData();
    // NOTE: _initializeControllers() is called INSIDE _loadArrivalDetails()
    //       after data is available, NOT here directly.
  }

  @override
  void dispose() {
    for (final c in _quantityControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  // ─── role check ─────────────────────────────────────────────────────────────

  void _checkUserRole() {
    const allowedRoles = ['staff', 'owner', 'cto'];
    if (!allowedRoles.contains(
      widget.userRole.toString().split('.').last.toLowerCase(),
    )) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ToastHelper.showError(
          'Access denied. Only staff, owner, or CTO can access this page.',
        );
        Navigator.pop(context);
      });
    }
  }

  // ─── data loading ───────────────────────────────────────────────────────────

  Future<void> _loadData() async {
    if (mounted) setState(() => _isLoading = true);
    await Future.wait([
      _loadAssignedStaff(),
      _loadArrivalDetails(),
      _loadOrderServiceDetailsStatus(),
    ]);
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _loadOrderServiceDetailsStatus() async {
    if (mounted) setState(() => _loadingOrderServiceDetailsStatus = true);
    try {
      final response = await ApiService.getOrderingMaterialDetails(
        projectId: widget.project.id,
      );
      _orders = (response.success && response.data != null)
          ? response.data
          : null;
    } catch (_) {
      _orders = null;
    }
    if (mounted) setState(() => _loadingOrderServiceDetailsStatus = false);
  }

  Future<void> _loadArrivalDetails() async {
    try {
      final response = await ApiService.getMaterialArrivalDetails(
        projectId: widget.project.id,
      );

      if (response.success && response.data != null) {
        final data = response.data! as Map<String, dynamic>;

        final timer = data['timer'] as Map<String, dynamic>?;
        final deadline = timer?['deadLine'] != null
            ? DateTime.tryParse(timer!['deadLine'])
            : null;
        final completedAt = timer?['completedAt'] != null
            ? DateTime.tryParse(timer!['completedAt'])
            : null;

        if (mounted) {
          setState(() {
            _arrivalData = data;
            _arrivalid = data['_id']?.toString();
            _shareableLink = data['generatedLink']?.toString();
            completedBeforeDeadline = (deadline != null && completedAt != null)
                ? completedAt.isBefore(deadline)
                : false;
            error = null;
          });
          // FIX: controllers are built right after data is available
          _initializeControllers();
        }
      } else {
        if (mounted) {
          setState(() {
            _arrivalData = null;
            _arrivalid = null;
            _shareableLink = null;
            error = 'Material Arrival API Error: ${response.message}';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _arrivalData = null;
          _arrivalid = null;
          _shareableLink = null;
          error = 'Material Arrival Exception: ${e.toString()}';
        });
      }
    }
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
          _assignedStaffId = assignment['staffId']?.toString();
          _assignedStaffName = assignment['staffName']?.toString();
        });
      }
    } catch (_) {}
  }

  // ─── controllers ────────────────────────────────────────────────────────────

  /// FIX: always uses `.toString()` on the id so the map key is reliably String.
  void _initializeControllers() {
    final materialList = _arrivalData?['materialArrivalList'] as List? ?? [];
    for (final material in materialList) {
      if (material is! Map<String, dynamic>) continue;
      final subItems = material['subItems'] as List? ?? [];
      for (final raw in subItems) {
        if (raw is! Map<String, dynamic>) continue;
        final id = raw['_id']?.toString() ?? '';
        if (id.isEmpty) continue;
        // Don't overwrite an existing controller (keeps user edits on refresh)
        if (!_quantityControllers.containsKey(id)) {
          _quantityControllers[id] = TextEditingController(
            text: raw['arrivedQuantity']?.toString() ?? '0',
          );
        }
      }
    }
  }

  // ─── api actions ────────────────────────────────────────────────────────────

  Future<void> _generateShareableLink() async {
    try {
      final result = await _materialArrivalService!.generateShareableLink(
        widget.project.id,
      );
      if (result['ok'] == true && result['data'] != null && mounted) {
        setState(
          () => _shareableLink = result['data']['shareableUrl']?.toString(),
        );
        ToastHelper.showSuccess('Link generated successfully');
      } else {
        ToastHelper.showError('Failed to generate link');
      }
    } catch (_) {
      ToastHelper.showError('Failed to generate link');
    }
  }

  Future<void> _updateDeadline(DateTime deadline) async {
    if (_arrivalid == null) return;
    try {
      await _materialArrivalService!.updateDeadline(
        projectId: widget.project.id,
        formId: _arrivalid!,
        deadline: deadline,
      );
      ToastHelper.showSuccess('Deadline updated successfully');
      await _loadArrivalDetails();
    } catch (_) {
      ToastHelper.showError('Failed to update deadline');
    }
  }

  Future<void> _updateSubItemQuantity(
    Map<String, dynamic> material,
    Map<String, dynamic> subItem,
    String quantity,
  ) async {
    try {
      final id = subItem['_id']?.toString() ?? '';
      await _detailService!.updateQuantity(
        widget.project.id,
        material['orderMaterialDeptNumber']?.toString() ?? '',
        id,
        {'arrivedQuantity': int.tryParse(quantity) ?? 0},
      );
      if (mounted) {
        setState(
          () => subItem['arrivedQuantity'] = int.tryParse(quantity) ?? 0,
        );
      }
      ToastHelper.showSuccess('Quantity updated successfully');
    } catch (_) {
      ToastHelper.showError('Failed to update quantity');
    }
  }

  Future<void> _toggleSubItemVerification(
    Map<String, dynamic> material,
    Map<String, dynamic> subItem,
  ) async {
    try {
      final newStatus = !(subItem['isVerified'] == true);
      final id = subItem['_id']?.toString() ?? '';

      await _detailService!.updateVerification(
        widget.project.id,
        material['orderMaterialDeptNumber']?.toString() ?? '',
        id,
        {'isVerified': newStatus},
      );

      if (mounted) {
        setState(() {
          subItem['isVerified'] = newStatus;
          final subItems = material['subItems'] as List? ?? [];
          if (_isSubItemsFullyVerified(subItems)) {
            material['isVerified'] = true;
          }
        });
      }
      ToastHelper.showSuccess('Verification status updated');
    } catch (_) {
      ToastHelper.showError('Failed to update verification');
    }
  }

  Future<void> _uploadSubItemImage(
    Map<String, dynamic> material,
    Map<String, dynamic> subItem,
  ) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      if (mounted) setState(() => _uploadingImage = true);

      final multipartFile = await MultipartFile.fromFile(
        image.path,
        filename: image.name,
      );

      await _detailService!.uploadImage(
        widget.project.id,
        material['orderMaterialDeptNumber']?.toString() ?? '',
        subItem['_id']?.toString() ?? '',
        multipartFile,
      );

      ToastHelper.showSuccess('Image uploaded successfully');
      await _loadArrivalDetails();
    } catch (_) {
      ToastHelper.showError('Failed to upload image');
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  // ─── helpers ────────────────────────────────────────────────────────────────

  int _getVerifiedCount() {
    final list = _arrivalData?['materialArrivalList'] as List? ?? [];
    int count = 0;
    for (final m in list) {
      if (m is! Map<String, dynamic>) continue;
      final subs = m['subItems'] as List? ?? [];
      count += subs.where((s) => s is Map && s['isVerified'] == true).length;
    }
    return count;
  }

  int _getTotalCount() {
    final list = _arrivalData?['materialArrivalList'] as List? ?? [];
    int count = 0;
    for (final m in list) {
      if (m is! Map<String, dynamic>) continue;
      count += (m['subItems'] as List? ?? []).length;
    }
    return count;
  }

  int _getSubItemVerifiedCount(List subItems) =>
      subItems.where((s) => s is Map && s['isVerified'] == true).length;

  bool _isSubItemsFullyVerified(List subItems) {
    if (subItems.isEmpty) return false;
    return subItems.every((s) => s is Map && s['isVerified'] == true);
  }

  DateTime _parseSafe(String s) {
    final p = DateTime.parse(s);
    if (!s.endsWith('Z') && !s.contains('+')) return p;
    return p.toLocal();
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;
        final isLoading = state is ProjectStageLoading;

        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.orderingMaterialCompleted;
          isCompleted = state.stageState.materialArrivalCompleted;
        }

        final orderMaterialCompleted =
            widget.ordermaterailCompleted ||
            (_orders?['status'] == 'completed');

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
                  'Material Check',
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
                  onTap: canAccess ? _showGuidelinesDialog : null,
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
            child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
              builder: (context, state) {
                bool stageCompleted = false;
                bool stageCanAccess = false;
                if (state is ProjectStageLoaded) {
                  stageCompleted = state.stageState.materialArrivalCompleted;
                  stageCanAccess = state.stageState.orderingMaterialCompleted;
                }

                return GestureDetector(
                  onTap: stageCompleted || !stageCanAccess || error != null
                      ? null
                      : () async {
                          if (StageCompletionHelper.checkAndShowIfCompleted(
                            context,
                            9,
                            onNavigateNext: () =>
                                _showProjectCompletionDialog(context),
                          ))
                            return;
                          try {
                            await _materialArrivalService?.completeStage(
                              projectId: widget.project.id,
                            );
                            if (mounted) {
                              context.read<ProjectStageBloc>().add(
                                CompleteStage(widget.project.id, 9),
                              );
                              ToastHelper.showSuccess(
                                'Material Arrival stage completed',
                              );
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => InstallationPage(
                                    project: widget.project,
                                    userRole: widget.userRole,
                                    organization: widget.organization,
                                  ),
                                ),
                              );
                            }
                          } catch (_) {
                            ToastHelper.showError('Failed to complete stage');
                          }
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: stageCompleted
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
                          : (!stageCanAccess || error != null)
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            stageCompleted ? Icons.check_circle : Icons.done,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            stageCompleted ? 'Completed' : 'Mark as Complete',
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

          // ── Body ─────────────────────────────────────────────────────────
          body: SafeArea(
            child: _isLoading || _loadingOrderServiceDetailsStatus || isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: _accentBlue),
                  )
                : !orderMaterialCompleted
                ? _buildAccessDeniedBox(r)
                : error != null && _arrivalData == null
                ? _buildErrorBox(r)
                : RefreshIndicator(
                    color: _accentBlue,
                    onRefresh: _loadData,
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
                          _buildMaterialVerificationCenter(r),
                          SizedBox(height: r.getSpacing(16)),
                          _buildMaterialArrivalListCard(r),
                          SizedBox(height: r.getSpacing(16)),
                          _buildGenerateShareableLinkCard(r),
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
    final timer = _arrivalData?['timer'] as Map<String, dynamic>?;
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
                  'Verified Items',
                  '${_getVerifiedCount()}/${_getTotalCount()}',
                  r,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _infoBox(
                  'Status',
                  completedBeforeDeadline ? 'Early' : 'On Track',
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

  // ═══════════════════════════════════════════════════════════════════════════
  //  STAFF MEMBER
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildStaffMember(ResponsiveHelper r) {
    return StaffAssignmentWidget(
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
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  MATERIAL VERIFICATION CENTER
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildMaterialVerificationCenter(ResponsiveHelper r) {
    final verifiedCount = _getVerifiedCount();
    final totalCount = _getTotalCount();
    final progress = totalCount > 0 ? verifiedCount / totalCount : 0.0;

    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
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
                    Icons.verified_user,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Material Verification Center',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _verifyStatRow(
                      Icons.check_circle,
                      'Verified',
                      '$verifiedCount',
                      const Color(0xFF10B981),
                      r,
                    ),
                    SizedBox(height: r.getSpacing(6)),
                    _verifyStatRow(
                      Icons.hourglass_bottom,
                      'Pending',
                      '${totalCount - verifiedCount}',
                      const Color(0xFFF59E0B),
                      r,
                    ),
                    SizedBox(height: r.getSpacing(6)),
                    _verifyStatRow(
                      Icons.inventory_2,
                      'Total',
                      '$totalCount',
                      _accentBlue,
                      r,
                    ),
                  ],
                ),
              ),
              SizedBox(width: r.getSpacing(16)),
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: _bgItem,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF10B981),
                      ),
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(14)),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: _bgItem,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF10B981),
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verifyStatRow(
    IconData icon,
    String label,
    String value,
    Color color,
    ResponsiveHelper r,
  ) {
    return Row(
      children: [
        Icon(icon, size: r.getIconSize(14), color: color),
        SizedBox(width: r.getSpacing(6)),
        Text(
          '$label: ',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            color: _textSecond,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  MATERIAL ARRIVAL LIST CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildMaterialArrivalListCard(ResponsiveHelper r) {
    final materialList = _arrivalData?['materialArrivalList'] as List? ?? [];

    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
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
                  child: Icon(Icons.inventory_2, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Material Arrival List',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await _loadArrivalDetails();
                  ToastHelper.showSuccess('Material list refreshed');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.refresh, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Refresh',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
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
          SizedBox(height: r.getSpacing(14)),
          if (materialList.isEmpty)
            Container(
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
                        Icons.inbox,
                        size: r.getIconSize(52),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: r.getSpacing(12)),
                    Text(
                      'No Materials Ordered Yet',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: _textPrimary,
                      ),
                    ),
                    SizedBox(height: r.getSpacing(6)),
                    Text(
                      'Materials will appear once ordered',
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
            // FIX: whereType<Map<String, dynamic>>() ensures subItem is always typed
            ...materialList
                .whereType<Map<String, dynamic>>()
                .map<Widget>((m) => _buildMaterialCard(r, m))
                .toList(),
        ],
      ),
    );
  }

  Widget _buildMaterialCard(
    ResponsiveHelper r,
    Map<String, dynamic> materialMap,
  ) {
    // FIX: whereType used inside the card too for sub-items
    final subItems = (materialMap['subItems'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final materialId =
        materialMap['_id']?.toString() ??
        materialMap['materialArrivalDeptNumber']?.toString() ??
        '';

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
              gradient: _gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(
                Icons.category,
                color: Colors.white,
                size: r.getIconSize(20),
              ),
            ),
          ),
          title: Text(
            materialMap['materialArrivalDeptNumber']?.toString() ??
                'Material Order',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: _textPrimary,
            ),
          ),
          subtitle: Text(
            'Order: ${materialMap['orderMaterialDeptNumber']?.toString() ?? 'Unknown'} · ${_getSubItemVerifiedCount(subItems)}/${subItems.length} verified',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(11),
              color: _textSecond,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: r.getSpacing(8),
                  vertical: r.getSpacing(4),
                ),
                decoration: BoxDecoration(
                  color: _isSubItemsFullyVerified(subItems)
                      ? const Color(0xFF10B981).withOpacity(0.1)
                      : subItems.isEmpty
                      ? _bgItem
                      : _accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _isSubItemsFullyVerified(subItems)
                      ? 'Verified'
                      : subItems.isEmpty
                      ? 'No Items'
                      : '${_getSubItemVerifiedCount(subItems)}/${subItems.length}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: _isSubItemsFullyVerified(subItems)
                        ? const Color(0xFF10B981)
                        : subItems.isEmpty
                        ? _textMuted
                        : _accentBlue,
                    fontSize: r.getFontSize(11),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.expand_more,
                size: r.getIconSize(16),
                color: _textSecond,
              ),
            ],
          ),
          children: [
            if (subItems.isEmpty)
              Container(
                padding: EdgeInsets.all(r.getSpacing(32)),
                child: Column(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: r.getIconSize(48),
                      color: _textMuted,
                    ),
                    SizedBox(height: r.getSpacing(8)),
                    Text(
                      'No sub-items available',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: _textSecond,
                        fontSize: r.getFontSize(14),
                      ),
                    ),
                  ],
                ),
              )
            else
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
                    // FIX: subItems is already List<Map<String, dynamic>> here
                    children: subItems
                        .map(
                          (subItem) =>
                              _buildSubItemCard(r, materialMap, subItem),
                        )
                        .toList(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  SUB-ITEM CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildSubItemCard(
    ResponsiveHelper r,
    Map<String, dynamic> material,
    Map<String, dynamic> subItem, // FIX: always Map<String, dynamic>
  ) {
    // FIX: always look up controller with toString() on the id
    final id = subItem['_id']?.toString() ?? '';
    final controller = _quantityControllers[id];
    final images = subItem['images'] as List? ?? [];
    final isVerified = subItem['isVerified'] == true;

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        border: Border.all(
          color: isVerified
              ? const Color(0xFF10B981).withOpacity(0.3)
              : _borderColor.withOpacity(0.15),
        ),
        borderRadius: BorderRadius.circular(10),
        color: isVerified
            ? const Color(0xFF10B981).withOpacity(0.04)
            : Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subItem['subItemName']?.toString() ?? 'Unnamed Item',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        fontSize: r.getFontSize(13),
                        color: _textPrimary,
                      ),
                    ),
                    Text(
                      'Ref: ${subItem['refId']?.toString() ?? 'No Reference'}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: _textMuted,
                        fontSize: r.getFontSize(11),
                      ),
                    ),
                    Text(
                      'Ordered: ${subItem['orderedQuantity']} ${subItem['unit']}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: _textSecond,
                      ),
                    ),
                  ],
                ),
              ),
              // ── Verify button ──────────────────────────────────────────
              GestureDetector(
                onTap: () => _toggleSubItemVerification(material, subItem),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: isVerified
                        ? const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF34D399)],
                          )
                        : _gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isVerified
                            ? Icons.verified
                            : Icons.check_circle_outline,
                        color: Colors.white,
                        size: r.getIconSize(14),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isVerified ? 'Verified' : 'Verify',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontSize: r.getFontSize(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: r.getSpacing(12)),

          // ── Quantity row ─────────────────────────────────────────────────
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    color: _textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Arrived Quantity',
                    labelStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: _textSecond,
                    ),
                    filled: true,
                    fillColor: _bgItem,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: r.getSpacing(12),
                      vertical: r.getSpacing(10),
                    ),
                  ),
                  onFieldSubmitted: (value) =>
                      _updateSubItemQuantity(material, subItem, value),
                ),
              ),
              SizedBox(width: r.getSpacing(8)),
              GestureDetector(
                onTap: () => _updateSubItemQuantity(
                  material,
                  subItem,
                  controller?.text ?? '0',
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Text(
                    'Update',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ── Images ───────────────────────────────────────────────────────
          if (images.isNotEmpty) ...[
            SizedBox(height: r.getSpacing(12)),
            Text(
              'Images',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: r.getFontSize(13),
                color: _textPrimary,
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            Wrap(
              children: images
                  .whereType<Map<String, dynamic>>()
                  .map((img) => _buildSubItemImageThumbnail(r, img))
                  .toList(),
            ),
          ],

          SizedBox(height: r.getSpacing(12)),

          // ── Upload button ─────────────────────────────────────────────────
          GestureDetector(
            onTap: _uploadingImage
                ? null
                : () => _uploadSubItemImage(material, subItem),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _borderColor.withOpacity(0.25)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_uploadingImage)
                    SizedBox(
                      width: r.getIconSize(14),
                      height: r.getIconSize(14),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: _accentBlue,
                      ),
                    )
                  else
                    ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: Icon(
                        images.isNotEmpty ? Icons.refresh : Icons.camera_alt,
                        size: r.getIconSize(14),
                        color: Colors.white,
                      ),
                    ),
                  const SizedBox(width: 6),
                  ShaderMask(
                    shaderCallback: (b) => _gradient.createShader(b),
                    child: Text(
                      _uploadingImage
                          ? 'Uploading...'
                          : images.isNotEmpty
                          ? 'Replace Image'
                          : 'Upload Image',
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
        ],
      ),
    );
  }

  Widget _buildSubItemImageThumbnail(
    ResponsiveHelper r,
    Map<String, dynamic> image,
  ) {
    final thumbnailSize = r.getSpacing(60);
    final imageUrl = image['url']?.toString();

    return GestureDetector(
      onTap: () {
        if (imageUrl != null && imageUrl.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ImageGalleryViewer(imageUrls: [imageUrl], initialIndex: 0),
            ),
          );
        }
      },
      child: Container(
        width: thumbnailSize,
        height: thumbnailSize,
        margin: EdgeInsets.only(
          right: r.getSpacing(8),
          bottom: r.getSpacing(8),
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r.getSpacing(8)),
          border: Border.all(color: _borderColor.withOpacity(0.2)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(r.getSpacing(8)),
          child: imageUrl != null && imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.error,
                    size: r.getIconSize(24),
                    color: _textMuted,
                  ),
                )
              : Icon(
                  Icons.image_not_supported,
                  size: r.getIconSize(24),
                  color: _textMuted,
                ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  SHAREABLE LINK CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildGenerateShareableLinkCard(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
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
                  child: Icon(Icons.link, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Shareable Link',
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
          if (_shareableLink != null) ...[
            Container(
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: _bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _borderColor.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _shareableLink!,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(12),
                        color: _accentBlue,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: _shareableLink!),
                      );
                      ToastHelper.showSuccess('Link copied to clipboard');
                    },
                    child: ShaderMask(
                      shaderCallback: (b) => _gradient.createShader(b),
                      child: Icon(
                        Icons.copy,
                        size: r.getIconSize(18),
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
          ],
          GestureDetector(
            onTap: _generateShareableLink,
            child: Container(
              width: double.infinity,
              height: r.getButtonHeight(),
              decoration: const BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.link,
                      color: Colors.white,
                      size: r.getIconSize(18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _shareableLink != null
                          ? 'Regenerate Link'
                          : 'Generate Link',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w500,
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
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  ACCESS DENIED BOX
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildAccessDeniedBox(ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Center(
        child: Container(
          padding: EdgeInsets.all(r.getSpacing(24)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFCD34D).withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.08),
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
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFFD97706),
                    size: 32,
                  ),
                ),
              ),
              SizedBox(height: r.getSpacing(16)),
              Text(
                'Access Restricted',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFD97706),
                ),
              ),
              SizedBox(height: r.getSpacing(10)),
              Text(
                'Complete the Order Material stage before accessing Material Check.',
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
                    builder: (_) => OrderMaterialPage(
                      project: widget.project,
                      organization: widget.organization,
                      userRole: widget.userRole,
                      paymentCompleted: true,
                    ),
                  ),
                ),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: r.getSpacing(14)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFFCD34D)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Go to Order Material',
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
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  ERROR BOX
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildErrorBox(ResponsiveHelper r) {
    final errorMessage =
        (error ?? 'An error occurred while loading material arrival data')
            .replaceAll('Material Arrival API Error: ', '')
            .replaceAll('Material Arrival Exception: ', '');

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
                  errorMessage,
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
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: r.getSpacing(12),
                        ),
                        decoration: BoxDecoration(
                          color: _bgItem,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _borderColor.withOpacity(0.25),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Go Back',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(13),
                              fontWeight: FontWeight.w500,
                              color: _textSecond,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: r.getSpacing(12)),
                  Expanded(
                    child: GestureDetector(
                      onTap: _loadData,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: r.getSpacing(12),
                        ),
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
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  EDIT DEADLINE DIALOG
  // ═══════════════════════════════════════════════════════════════════════════

  Future<void> _editDeadline() async {
    if (_arrivalid == null) {
      ToastHelper.showError(
        'Arrival stage ID not available. Please refresh the page.',
      );
      return;
    }

    final now = DateTime.now();
    final currentDeadline = _arrivalData?['timer']?['deadLine'] != null
        ? DateTime.parse(_arrivalData!['timer']['deadLine'].toString())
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
              await _updateDeadline(sel);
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

  // ═══════════════════════════════════════════════════════════════════════════
  //  GUIDELINES DIALOG
  // ═══════════════════════════════════════════════════════════════════════════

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
            stageName: 'materialcheck',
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
  //  PROJECT COMPLETION DIALOG
  // ═══════════════════════════════════════════════════════════════════════════

  void _showProjectCompletionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.celebration,
                color: Color(0xFF10B981),
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Project Completed!',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
          ],
        ),
        content: const Text(
          'Congratulations! All project stages have been completed successfully.',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: _textSecond,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Stay Here',
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: _accentBlue),
            child: const Text(
              'Back to Projects',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
