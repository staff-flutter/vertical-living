// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/services/accounting/accounts_service.dart';
// import 'package:vertical_living/views/project/modular_units_page.dart';
// import 'package:vertical_living/views/project/view_order_materials.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/services/material/ordering_material.dart';
// import 'package:vertical_living/services/work/work_schedule_apis.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:dio/dio.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/stage_completion_helper.dart';
// import 'package:vertical_living/views/shopLibrary.dart';
// import 'package:vertical_living/widgets/back_button_widget.dart';
// import 'package:vertical_living/widgets/stage_timings_card.dart';
// import 'package:vertical_living/widgets/staff_assignment_widget.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/widgets/your_order_card.dart';
// import 'package:vertical_living/widgets/image_gallery_viewer.dart';
// import '../../services/staff/staff assignment service.dart';
// import 'material_check.dart';
// import 'package:vertical_living/widgets/stage_guideline_widget.dart';

// class OrderMaterialPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;
//   final bool paymentCompleted;
//   const OrderMaterialPage({
//     Key? key,
//     required this.paymentCompleted,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<OrderMaterialPage> createState() => _OrderMaterialPageState();
// }

// class _OrderMaterialPageState extends State<OrderMaterialPage> {
//   late DateTime _startDate;
//   late DateTime _deadline;
//   String? _assignedStaffId;
//   String? _assignedStaffName;
//   bool _ispaymentCompleted = false;
//   Map<String, dynamic>? _currentShop;
//   Map<String, dynamic> _orderDetails = {};
//   late OrderMaterialService _orderService;
//   bool _submittingComplete = false;
//   String? error;
//   bool loading = true;
//   final ImagePicker _imagePicker = ImagePicker();
//   bool _uploadingImages = false;
//   bool _showStageTimings = false;

//   @override
//   void initState() {
//     super.initState();
//     _ispaymentCompleted = widget.paymentCompleted;
//     _orderService = OrderMaterialService(ApiService.dio);
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//     _startDate = widget.project.startDate ?? DateTime.now();
//     _deadline =
//         widget.project.dueDate ?? DateTime.now().add(const Duration(days: 15));
//     print("🔥 INIT CALLED");
//     _loadAssignedStaff();
//     _loadCurrentShop();
//     _loadOrderDetails();
//   }

//   Future<void> _loadCurrentShop() async {
//     final response = await AccountsService.getAllVendors(
//       organizationId: widget.organization.id,
//     );

//     print("🔥 VENDOR RESPONSE: ${response.data}");

//     if (response.success && response.data != null) {
//       final vendorList = response.data?['vendors'] ?? [];

//       setState(() {
//         _currentShop = vendorList.isNotEmpty ? vendorList[0] : null;
//       });
//     }
//   }

//   // ✅ FIXED: Correct vendor field mappings throughout the dialog
//   void _showShopEditDialog(BuildContext context) async {
//     final response = await AccountsService.getAllVendors(
//       organizationId: widget.organization.id,
//     );

//     final shopList = response.success ? (response.data?['vendors'] ?? []) : [];

//     Map<String, dynamic> selectedShop = _currentShop != null
//         ? (shopList.firstWhere(
//             (s) => s['_id'] == _currentShop!['_id'],
//             orElse: () => shopList.isNotEmpty ? shopList[0] : {},
//           ))
//         : (shopList.isNotEmpty ? shopList[0] : {});

//     final shopNameController = TextEditingController(
//       text:
//           (selectedShop['shopDisplayName'] != null &&
//               selectedShop['shopDisplayName'].toString().isNotEmpty)
//           ? selectedShop['shopDisplayName']
//           : selectedShop['firstName'] ?? '',
//     );
//     final contactPersonController = TextEditingController(
//       text: selectedShop['firstName'] ?? '',
//     );
//     final phoneNumberController = TextEditingController(
//       text: selectedShop['phone']?['mobile'] ?? '',
//     );
//     final addressController = TextEditingController(
//       text: selectedShop['shopFullAddress'] ?? '',
//     );

//     final formKey = GlobalKey<FormState>();

//     await showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setDialogState) {
//           // ✅ renamed to setDialogState
//           return AlertDialog(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             content: SingleChildScrollView(
//               child: Form(
//                 key: formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         const Icon(Icons.store, color: Color(0xFF2563EB)),
//                         const SizedBox(width: 8),
//                         Flexible(
//                           child: Text(
//                             'Vendor Details',
//                             style: TextStyle(fontWeight: FontWeight.bold),
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Flexible(
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.end,
//                             children: [
//                               Text('Assignee:', style: TextStyle(fontSize: 14)),
//                               SizedBox(width: 6),
//                               Flexible(
//                                 child: DropdownButton<Map<String, dynamic>>(
//                                   isExpanded: true,
//                                   value: selectedShop,
//                                   items: shopList
//                                       .map<
//                                         DropdownMenuItem<Map<String, dynamic>>
//                                       >((s) {
//                                         final displayName =
//                                             (s['shopDisplayName'] != null &&
//                                                 s['shopDisplayName']
//                                                     .toString()
//                                                     .isNotEmpty)
//                                             ? s['shopDisplayName']
//                                             : s['firstName'] ?? '';
//                                         return DropdownMenuItem<
//                                           Map<String, dynamic>
//                                         >(
//                                           value: s,
//                                           child: Text(
//                                             displayName,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         );
//                                       })
//                                       .toList(),
//                                   onChanged: (newShop) {
//                                     // ✅ use setDialogState for dropdown changes
//                                     setDialogState(() {
//                                       selectedShop = newShop!;
//                                       shopNameController.text =
//                                           (selectedShop['shopDisplayName'] !=
//                                                   null &&
//                                               selectedShop['shopDisplayName']
//                                                   .toString()
//                                                   .isNotEmpty)
//                                           ? selectedShop['shopDisplayName']
//                                           : selectedShop['firstName'] ?? '';
//                                       contactPersonController.text =
//                                           selectedShop['firstName'] ?? '';
//                                       phoneNumberController.text =
//                                           selectedShop['phone']?['mobile'] ??
//                                           '';
//                                       addressController.text =
//                                           selectedShop['shopFullAddress'] ?? '';
//                                     });
//                                   },
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 12),
//                     TextFormField(
//                       controller: shopNameController,
//                       decoration: InputDecoration(
//                         labelText: 'Vendor Name *',
//                         prefixIcon: Icon(Icons.store),
//                       ),
//                       validator: (val) => (val == null || val.trim().isEmpty)
//                           ? 'Required'
//                           : null,
//                     ),
//                     SizedBox(height: 12),
//                     TextFormField(
//                       controller: contactPersonController,
//                       decoration: InputDecoration(
//                         labelText: 'Contact Person',
//                         prefixIcon: Icon(Icons.person),
//                       ),
//                     ),
//                     SizedBox(height: 12),
//                     TextFormField(
//                       controller: phoneNumberController,
//                       decoration: InputDecoration(
//                         labelText: 'Phone Number',
//                         prefixIcon: Icon(Icons.phone),
//                       ),
//                       keyboardType: TextInputType.phone,
//                     ),
//                     SizedBox(height: 12),
//                     TextFormField(
//                       controller: addressController,
//                       decoration: InputDecoration(
//                         labelText: 'Address',
//                         prefixIcon: Icon(Icons.location_on),
//                       ),
//                       maxLines: 2,
//                     ),
//                     SizedBox(height: 16),
//                     Divider(),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: OutlinedButton.icon(
//                             icon: Icon(Icons.clear, color: Colors.grey),
//                             label: Text('Cancel'),
//                             onPressed: () => Navigator.pop(context),
//                             style: OutlinedButton.styleFrom(
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             icon: Icon(Icons.save, color: Colors.white),
//                             label: Text('Save'),
//                             onPressed: () async {
//                               if (!formKey.currentState!.validate()) return;

//                               try {
//                                 final updateResponse =
//                                     await AccountsService.updateShopData(
//                                       projectId: widget.project.id,
//                                       shopName: shopNameController.text.trim(),
//                                       address: addressController.text.trim(),
//                                       contactPerson: contactPersonController
//                                           .text
//                                           .trim(),
//                                       phoneNumber: phoneNumberController.text
//                                           .trim(),
//                                     );

//                                 print('SUCCESS: ${updateResponse.success}');
//                                 print('MESSAGE: ${updateResponse.message}');

//                                 if (updateResponse.success) {
//                                   Navigator.pop(context);

//                                   // ✅ THIS updates the parent screen UI
//                                   if (mounted) {
//                                     setState(() {
//                                       _currentShop = {
//                                         ...selectedShop,
//                                         'shopDisplayName': shopNameController
//                                             .text
//                                             .trim(),
//                                         'firstName': contactPersonController
//                                             .text
//                                             .trim(),
//                                         'phone': {
//                                           'mobile': phoneNumberController.text
//                                               .trim(),
//                                         },
//                                         'shopFullAddress': addressController
//                                             .text
//                                             .trim(),
//                                       };
//                                     });
//                                   }

//                                   ToastHelper.showSuccess(
//                                     'Vendor updated successfully',
//                                   );
//                                 } else {
//                                   ToastHelper.showError(
//                                     updateResponse.message ??
//                                         'Failed to update vendor',
//                                   );
//                                 }
//                               } catch (e) {
//                                 print("ERROR: $e");
//                                 ToastHelper.showError('Something went wrong');
//                               }
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Color(0xFF2563EB),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Future<void> _loadOrderDetails() async {
//     setState(() => {loading = true, error = null});
//     try {
//       final response = await ApiService.getOrderingMaterialDetails(
//         projectId: widget.project.id,
//       );

//       if (response.success && response.data != null) {
//         _orderDetails = response.data!;
//         error = null;
//         if (response.data!['timer']?['deadLine'] != null) {
//           _deadline = DateTime.parse(response.data!['timer']['deadLine']);
//         }
//         if (response.data!['timer']?['startedAt'] != null) {
//           _startDate = DateTime.parse(response.data!['timer']['startedAt']);
//         }
//       } else if (response.data != null) {
//         _orderDetails = response.data!;
//         error = null;
//         if (response.data!['timer']?['deadLine'] != null) {
//           _deadline = DateTime.parse(response.data!['timer']['deadLine']);
//         }
//         if (response.data!['timer']?['startedAt'] != null) {
//           _startDate = DateTime.parse(response.data!['timer']['startedAt']);
//         }
//       } else {
//         _orderDetails = {};
//         error = response.message.isNotEmpty
//             ? response.message
//             : 'Failed to load order material details. Please try again.';
//       }
//     } catch (e) {
//       _orderDetails = {};
//       if (e is DioException) {
//         error = ApiService.getDetailedErrorMessage(e);
//       } else {
//         error = e.toString().contains('Exception: ')
//             ? e.toString().replaceFirst('Exception: ', '')
//             : 'Error loading order material details. Please try again.';
//       }
//     }
//     setState(() => loading = false);
//   }

//   Future<void> _refreshOrderDetails() async {
//     await _loadOrderDetails();
//   }

//   Future<void> _deleteAllSubItems() async {
//     try {
//       final response = await _orderService.deleteAllSubUnits(
//         projectId: widget.project.id,
//       );
//       if (response) {
//         ToastHelper.showSuccess('All sub-items deleted successfully');
//         await _loadOrderDetails();
//       }
//     } catch (e) {
//       String errorMessage = 'Failed to delete sub-items';
//       if (e.toString().contains('Access denied')) {
//         errorMessage = 'Access denied: you\'re not assigned to this stage';
//       } else if (e.toString().contains('message:')) {
//         final regex = RegExp(r'message:\s*([^,}]+)');
//         final match = regex.firstMatch(e.toString());
//         if (match != null) {
//           errorMessage = match.group(1)?.trim() ?? errorMessage;
//         }
//       }
//       ToastHelper.showError(errorMessage);
//     }
//   }

//   bool _hasAccess() {
//     if (widget.userRole == null) return false;
//     return widget.userRole == UserRole.owner ||
//         widget.userRole == UserRole.cto ||
//         widget.userRole == UserRole.staff;
//   }

//   Widget _buildStageTimings(ResponsiveHelper r) {
//     final timer = _orderDetails['timer'] as Map<String, dynamic>?;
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
//             completedAt != null ? fmt(completedAt) : 'In Progress',
//             0xFF10B981,
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           _stageRow(
//             r,
//             Icons.calendar_today,
//             'Deadline',
//             fmt(deadline),
//             0xFFA855F7,
//             onEdit: _hasAccess() ? _editDeadline : null,
//           ),
//           SizedBox(height: r.getSpacing(12)),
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

//   Future<void> _editDeadline() async {
//     if (_orderDetails['_id'] == null) {
//       ToastHelper.showError(
//         'Order stage ID not available. Please refresh the page.',
//       );
//       return;
//     }

//     final now = DateTime.now();
//     DateTime selectedDateTime = _deadline.isBefore(now) ? now : _deadline;

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Edit Deadline'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text('Current Deadline: ${_deadline.toString().substring(0, 16)}'),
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
//               try {
//                 await _orderService.updateDeadline(
//                   projectId: widget.project.id,
//                   formId: _orderDetails['_id'],
//                   deadline: selectedDateTime,
//                 );
//                 ToastHelper.showSuccess('Deadline updated successfully');
//                 await _loadOrderDetails();
//               } catch (e) {
//                 String errorMessage = 'Failed to update deadline';
//                 if (e.toString().contains('already completed')) {
//                   errorMessage =
//                       'Cannot update: Stage is already completed. Please reset the stage first.';
//                 }
//                 ToastHelper.showError(e.toString());
//               }
//             },
//             child: const Text('Update Deadline'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showDeliveryEditDialog(BuildContext context) async {
//     final deliveryDetails =
//         _orderDetails['deliveryLocationDetails'] as Map<String, dynamic>? ?? {};

//     final siteNameController = TextEditingController(
//       text: deliveryDetails['siteName'] ?? '',
//     );
//     final supervisorController = TextEditingController(
//       text: deliveryDetails['siteSupervisor'] ?? '',
//     );
//     final phoneController = TextEditingController(
//       text: deliveryDetails['phoneNumber'] ?? '',
//     );
//     final addressController = TextEditingController(
//       text: deliveryDetails['address'] ?? '',
//     );

//     final formKey = GlobalKey<FormState>();

//     await showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         title: Row(
//           children: [
//             Icon(Icons.local_shipping, color: const Color(0xFF2563EB)),
//             SizedBox(width: 8),
//             Text('Edit Delivery Location'),
//           ],
//         ),
//         content: SingleChildScrollView(
//           child: Form(
//             key: formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextFormField(
//                   controller: siteNameController,
//                   decoration: InputDecoration(
//                     labelText: 'Site Name *',
//                     prefixIcon: Icon(Icons.business),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   validator: (val) =>
//                       (val == null || val.trim().isEmpty) ? 'Required' : null,
//                 ),
//                 SizedBox(height: 12),
//                 TextFormField(
//                   controller: supervisorController,
//                   decoration: InputDecoration(
//                     labelText: 'Site Supervisor',
//                     prefixIcon: Icon(Icons.person),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 12),
//                 TextFormField(
//                   controller: phoneController,
//                   decoration: InputDecoration(
//                     labelText: 'Phone Number',
//                     prefixIcon: Icon(Icons.phone),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   keyboardType: TextInputType.phone,
//                 ),
//                 SizedBox(height: 12),
//                 TextFormField(
//                   controller: addressController,
//                   decoration: InputDecoration(
//                     labelText: 'Address',
//                     prefixIcon: Icon(Icons.location_on),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   maxLines: 2,
//                 ),
//               ],
//             ),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (formKey.currentState!.validate()) {
//                 try {
//                   await _orderService.updateDeliveryLocation(
//                     projectId: widget.project.id,
//                     siteName: siteNameController.text.trim(),
//                     address: addressController.text.trim(),
//                     siteSupervisor: supervisorController.text.trim(),
//                     phoneNumber: phoneController.text.trim(),
//                   );
//                   Navigator.pop(context);
//                   ToastHelper.showSuccess(
//                     'Delivery location updated successfully',
//                   );
//                   await _loadOrderDetails();
//                 } catch (e) {
//                   ToastHelper.showError(e.toString());
//                 }
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Color(0xFF2563EB),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: Text('Save', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _loadAssignedStaff() async {
//     try {
//       final service = StaffAssignmentService();
//       final assignment = await service.getStageAssignment(
//         projectId: widget.project.id,
//         stageName: 'OrderMaterialHistoryModel',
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

//   Future<void> _pickAndUploadImages() async {
//     try {
//       final List<XFile> images = await _imagePicker.pickMultiImage();
//       if (images.isNotEmpty) {
//         setState(() => _uploadingImages = true);

//         final imagePaths = images.map((image) => image.path).toList();
//         final response = await _orderService.uploadImages(
//           projectId: widget.project.id,
//           files: imagePaths,
//         );

//         if (response['ok'] == true) {
//           ToastHelper.showSuccess('Images uploaded successfully');
//           await _loadOrderDetails();
//         } else {
//           ToastHelper.showError('Failed to upload images');
//         }
//       }
//     } catch (e) {
//       ToastHelper.showError('Error uploading images');
//     } finally {
//       setState(() => _uploadingImages = false);
//     }
//   }

//   Future<void> _deleteImage(String imageId) async {
//     try {
//       final response = await _orderService.deleteImage(
//         projectId: widget.project.id,
//         imageId: imageId,
//       );

//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Image deleted successfully');
//         await _loadOrderDetails();
//       } else {
//         ToastHelper.showError('Failed to delete image');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error deleting image: $e');
//     }
//   }

//   Future<void> _submitOrder() async {
//     try {
//       final response = await _orderService.submitOrder(
//         projectId: widget.project.id,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Order submitted successfully');
//         await _loadOrderDetails();
//       } else {
//         ToastHelper.showError('Failed to submit order');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error submitting order: $e');
//     }
//   }

//   Widget _buildBody(ResponsiveHelper r, bool canAccess, bool isCompleted) {
//     if (loading) {
//       return Center(child: CircularProgressIndicator());
//     }

//     if (error != null && _orderDetails.isEmpty) {
//       return _buildErrorBox(r);
//     }

//     if (!canAccess) {
//       return _buildAccessDeniedBox(
//         r,
//         'Payment must be completed before accessing Order Material stage',
//       );
//     }

//     return SafeArea(
//       child: SingleChildScrollView(
//         padding: EdgeInsets.all(r.getSpacing(12)),
//         physics: AlwaysScrollableScrollPhysics(),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             /// ✅ STAGE TIMINGS DROPDOWN (FIRST)
//             Column(
//               children: [
//                 GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       _showStageTimings = !_showStageTimings;
//                     });
//                   },
//                   child: Container(
//                     padding: EdgeInsets.all(14),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(color: Colors.black12, blurRadius: 4),
//                       ],
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           "Stage Timings",
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: r.getFontSize(15),
//                           ),
//                         ),
//                         Icon(
//                           _showStageTimings
//                               ? Icons.keyboard_arrow_up
//                               : Icons.keyboard_arrow_down,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 SizedBox(height: 8),

//                 AnimatedCrossFade(
//                   firstChild: SizedBox(),
//                   secondChild: _buildStageTimings(r),
//                   crossFadeState: _showStageTimings
//                       ? CrossFadeState.showSecond
//                       : CrossFadeState.showFirst,
//                   duration: Duration(milliseconds: 300),
//                 ),
//               ],
//             ),

//             SizedBox(height: r.getSpacing(16)),

//             /// ✅ STAFF ASSIGNMENT (SECOND)
//             StaffAssignmentWidget(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//               stageName: 'OrderMaterialHistoryModel',
//               assignedStaffId: _assignedStaffId,
//               assignedStaffName: _assignedStaffName,
//               onStaffAssigned: (staffId, staffName) {
//                 setState(() {
//                   _assignedStaffId = staffId;
//                   _assignedStaffName = staffName;
//                 });
//               },
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             /// ✅ REST SAME
//             _ShopDetailsCard(
//               r: r,
//               organizationId: widget.organization.id,
//               shop: _currentShop,
//               onEdit: _hasAccess()
//                   ? () => _showShopEditDialog(context)
//                   : () => ToastHelper.showError('Access denied'),
//               onOpenLibrary: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) =>
//                         ShopLibraryPage(organizationId: widget.organization.id),
//                   ),
//                 );
//               },
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             _DeliveryLocationCard(
//               r: r,
//               deliveryDetails: _orderDetails['deliveryLocationDetails'],
//               onEdit: _hasAccess()
//                   ? () => _showDeliveryEditDialog(context)
//                   : () => ToastHelper.showError('Access denied'),
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             _ImageGallerySection(
//               r: r,
//               images: _orderDetails['images'] ?? [],
//               onPickImages: _hasAccess() ? _pickAndUploadImages : null,
//               onDeleteImage: _hasAccess() ? _deleteImage : null,
//               isUploading: _uploadingImages,
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             _CurrentOrderSection(
//               r: r,
//               currentOrder: _orderDetails['currentOrder'],
//               onViewFromSite: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => OrderMaterialsPage(
//                     projectId: widget.project.id,
//                     organizationId: widget.organization.id,
//                   ),
//                 ),
//               ),
//               onDeleteAll: _deleteAllSubItems,
//               onSubmitOrder: _submitOrder,
//               projectId: widget.project.id,
//               onRefresh: _refreshOrderDetails,
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             _OrderedItemsSection(
//               r: r,
//               orderedItems: _orderDetails['orderedItems'] ?? [],
//               projectId: widget.project.id,
//               organizationId: widget.organization.id,
//               onRefresh: _loadOrderDetails,
//               hasAccess: _hasAccess(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
//       builder: (context, state) {
//         /// 🔴 LOADING STATE
//         if (state is! ProjectStageLoaded) {
//           return Scaffold(
//             backgroundColor: const Color(0xFFF5F7FA),

//             drawer: ProjectDetailPageDrawer(
//               project: widget.project,
//               organization: widget.organization,
//               userRole: widget.userRole,
//             ),

//             appBar: AppBar(
//               elevation: 1,
//               backgroundColor: Colors.white,

//               leading: Builder(
//                 builder: (context) => IconButton(
//                   icon: Icon(Icons.menu, color: Color(0xFF374151)),
//                   onPressed: () => Scaffold.of(context).openDrawer(),
//                 ),
//               ),

//               title: Row(
//                 children: [
//                   Icon(Icons.shopping_cart, color: Color(0xFF2563EB)),
//                   SizedBox(width: 10),
//                   Text(
//                     'Order Material',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w800,
//                       color: Color(0xFF1F2937),
//                     ),
//                   ),
//                 ],
//               ),

//               actions: [
//                 Padding(
//                   padding: const EdgeInsets.only(right: 12),
//                   child: InkWell(
//                     borderRadius: BorderRadius.circular(20),
//                     onTap: _showGuidelinesDialog,
//                     child: Container(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 6,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Color(0xFFEFF6FF),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.lightbulb_outline,
//                             color: Color(0xFF2563EB),
//                             size: 18,
//                           ),
//                           SizedBox(width: 4),
//                           Text(
//                             "Guidelines",
//                             style: TextStyle(
//                               color: Color(0xFF2563EB),
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),

//             body: const Center(child: CircularProgressIndicator()),
//           );
//         }

//         /// ✅ MAIN STATE (FIX)
//         bool canAccess = state.stageState.paymentCompleted;
//         bool isCompleted = state.stageState.orderingMaterialCompleted;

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

//             leading: Builder(
//               builder: (context) => IconButton(
//                 icon: Icon(Icons.menu, color: Color(0xFF374151)),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),

//             title: Row(
//               children: [
//                 Icon(Icons.shopping_cart, color: Color(0xFF2563EB)),
//                 SizedBox(width: 10),
//                 Text(
//                   'Order Material',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w800,
//                     color: Color(0xFF1F2937),
//                   ),
//                 ),
//               ],
//             ),

//             actions: [
//               Padding(
//                 padding: const EdgeInsets.only(right: 12),
//                 child: InkWell(
//                   borderRadius: BorderRadius.circular(20),
//                   onTap: _showGuidelinesDialog,
//                   child: Container(
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                     decoration: BoxDecoration(
//                       color: Color(0xFFEFF6FF),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(
//                           Icons.lightbulb_outline,
//                           color: Color(0xFF2563EB),
//                           size: 18,
//                         ),
//                         SizedBox(width: 4),
//                         Text(
//                           "Guidelines",
//                           style: TextStyle(
//                             color: Color(0xFF2563EB),
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           body: RefreshIndicator(
//             onRefresh: _refreshOrderDetails,
//             child: _buildBody(r, canAccess, isCompleted),
//           ),

//           bottomNavigationBar: SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.all(12),
//               child: SizedBox(
//                 height: 55,
//                 child: StageCompletionHelper.buildCompletionButton(
//                   context: context,
//                   stageIndex: 8,
//                   canAccess: canAccess,
//                   isLoading: _submittingComplete,
//                   onPressed: () async {
//                     if (StageCompletionHelper.checkAndShowIfCompleted(
//                       context,
//                       8,
//                       onNavigateNext: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => MaterialCheckPage(
//                               project: widget.project,
//                               organization: widget.organization,
//                               userRole: widget.userRole,
//                               ordermaterailCompleted: true,
//                             ),
//                           ),
//                         );
//                       },
//                     ))
//                       return;

//                     try {
//                       await _orderService.completeStage(
//                         projectId: widget.project.id,
//                       );

//                       context.read<ProjectStageBloc>().add(
//                         CompleteStage(widget.project.id, 8),
//                       );

//                       ToastHelper.showSuccess('Order Material stage completed');

//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => MaterialCheckPage(
//                             project: widget.project,
//                             organization: widget.organization,
//                             userRole: widget.userRole,
//                             ordermaterailCompleted: isCompleted,
//                           ),
//                         ),
//                       );
//                     } catch (e) {
//                       ToastHelper.showError(e.toString());
//                     }
//                   },

//                   /// ✅ ADD THESE (FIX)
//                   height: 55,
//                   fontSize: 16,
//                   iconSize: 20,
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildErrorBox(ResponsiveHelper r) {
//     final errorMessage = error != null
//         ? (error!.contains('API Error') || error!.contains('Exception')
//               ? error!
//                     .replaceAll('Order Material API Error: ', '')
//                     .replaceAll('Order Material Exception: ', '')
//               : error!)
//         : 'An error occurred while loading order material data';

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
//                     onPressed: () => _refreshOrderDetails(),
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

//   void _showGuidelinesDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Stage Guidelines'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: StageGuidelineWidget(
//             organizationId: widget.organization.id,
//             stageName: 'ordermaterial',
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

//   Widget _buildAccessDeniedBox(ResponsiveHelper r, String message) {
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
//                 message,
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
//                 onPressed: () => Navigator.pop(context),
//                 icon: Icon(Icons.arrow_back_rounded, size: r.getIconSize(18)),
//                 label: Text(
//                   'Go Back',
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
// }

// // ✅ FIXED: _ShopDetailsCard uses correct vendor field names
// class _ShopDetailsCard extends StatelessWidget {
//   final ResponsiveHelper r;
//   final VoidCallback onEdit;
//   final VoidCallback onOpenLibrary;
//   final Map<String, dynamic>? shop;
//   final String organizationId;

//   const _ShopDetailsCard({
//     Key? key,
//     required this.shop,
//     required this.r,
//     required this.organizationId,
//     required this.onEdit,
//     required this.onOpenLibrary,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // ✅ FIXED: Correct vendor field mapping
//     final shopName =
//         (shop?['shopDisplayName'] != null &&
//             shop!['shopDisplayName'].toString().isNotEmpty)
//         ? shop!['shopDisplayName']
//         : shop?['firstName'] ?? '-';

//     final contactPerson = shop?['firstName'] ?? '-';
//     final phoneNumber = shop?['phone']?['mobile'] ?? '-';
//     final address = shop?['shopFullAddress'] ?? '-';

//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.store, color: const Color(0xFF2563EB)),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Vendor Details',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w800,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//               const Spacer(),
//               SizedBox(
//                 height: 32,
//                 child: ElevatedButton.icon(
//                   onPressed: onOpenLibrary,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2563EB),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   icon: const Icon(Icons.library_books, size: 16),
//                   label: const Text(
//                     'Vendor Library',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               InkWell(
//                 onTap: onEdit,
//                 child: const Icon(Icons.edit, color: Color(0xFF2563EB)),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(10)),
//           _kv('Vendor Name', shopName, r),
//           _kv('Contact Person', contactPerson, r),
//           _kv('Phone', phoneNumber, r),
//           _kv('Address', address, r),
//         ],
//       ),
//     );
//   }

//   Widget _kv(String k, String v, ResponsiveHelper r) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: r.getSpacing(6)),
//       child: RichText(
//         text: TextSpan(
//           text: '$k: ',
//           style: TextStyle(
//             color: const Color(0xFF111827),
//             fontWeight: FontWeight.w600,
//             fontSize: r.getFontSize(12),
//           ),
//           children: [
//             TextSpan(
//               text: v,
//               style: TextStyle(
//                 color: const Color(0xFF6B7280),
//                 fontStyle: FontStyle.italic,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _DeliveryLocationCard extends StatelessWidget {
//   final ResponsiveHelper r;
//   final VoidCallback onEdit;
//   final Map<String, dynamic>? deliveryDetails;
//   const _DeliveryLocationCard({
//     Key? key,
//     required this.r,
//     required this.onEdit,
//     this.deliveryDetails,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.local_shipping, color: const Color(0xFF2563EB)),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Delivery Location',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w800,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//               const Spacer(),
//               InkWell(
//                 onTap: onEdit,
//                 child: const Icon(Icons.edit, color: Color(0xFF2563EB)),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(10)),
//           _kv('Site Name', deliveryDetails?['siteName'] ?? '-'),
//           _kv('Supervisor', deliveryDetails?['siteSupervisor'] ?? '-'),
//           _kv('Phone', deliveryDetails?['phoneNumber'] ?? '-'),
//           _kv('Address', deliveryDetails?['address'] ?? '-'),
//         ],
//       ),
//     );
//   }

//   Widget _kv(String k, String v) => Padding(
//     padding: EdgeInsets.only(bottom: r.getSpacing(6)),
//     child: RichText(
//       text: TextSpan(
//         text: '$k: ',
//         style: TextStyle(
//           color: const Color(0xFF111827),
//           fontWeight: FontWeight.w600,
//           fontSize: r.getFontSize(12),
//         ),
//         children: [
//           TextSpan(
//             text: v,
//             style: TextStyle(color: const Color(0xFF6B7280)),
//           ),
//         ],
//       ),
//     ),
//   );
// }

// class _CurrentOrderSection extends StatefulWidget {
//   final ResponsiveHelper r;
//   final String projectId;
//   final VoidCallback onViewFromSite;
//   final VoidCallback onDeleteAll;
//   final VoidCallback onSubmitOrder;
//   final VoidCallback? onRefresh;
//   final Map<String, dynamic>? currentOrder;
//   const _CurrentOrderSection({
//     Key? key,
//     required this.r,
//     required this.onViewFromSite,
//     required this.onDeleteAll,
//     required this.onSubmitOrder,
//     required this.currentOrder,
//     required this.projectId,
//     this.onRefresh,
//   }) : super(key: key);

//   @override
//   State<_CurrentOrderSection> createState() => _CurrentOrderSectionState();
// }

// class _CurrentOrderSectionState extends State<_CurrentOrderSection> {
//   late OrderMaterialService _orderService;
//   Map<String, dynamic>? _currentOrder;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _orderService = OrderMaterialService(ApiService.dio);
//     _currentOrder = widget.currentOrder;
//   }

//   @override
//   void didUpdateWidget(_CurrentOrderSection oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.currentOrder != widget.currentOrder) {
//       _currentOrder = widget.currentOrder;
//     }
//   }

//   Future<void> _refreshCurrentOrder() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await ApiService.getOrderingMaterialDetails(
//         projectId: widget.projectId,
//       );
//       if (response.success && response.data != null) {
//         setState(() {
//           _currentOrder = response.data!['currentOrder'];
//         });
//       }
//     } catch (e) {
//       // Handle silently
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(widget.r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Text(
//                 'Current Order',
//                 style: TextStyle(
//                   fontSize: widget.r.getFontSize(16),
//                   fontWeight: FontWeight.w800,
//                 ),
//               ),
//               Spacer(),
//               ElevatedButton.icon(
//                 onPressed: _showAddItemDialog,
//                 icon: Icon(Icons.add, size: 16),
//                 label: Text('Add Item'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.green,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: widget.r.getSpacing(10)),
//           Row(
//             children: [
//               Expanded(
//                 child: SizedBox(
//                   height: 40,
//                   child: ElevatedButton.icon(
//                     onPressed: widget.onViewFromSite,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF2563EB),
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     icon: const Icon(Icons.view_list, color: Colors.white),
//                     label: const Text(
//                       'View Orders from Site',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(width: widget.r.getSpacing(10)),
//               Expanded(
//                 child: SizedBox(
//                   height: 40,
//                   child: ElevatedButton.icon(
//                     onPressed: widget.onSubmitOrder,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF10B981),
//                       elevation: 0,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     icon: const Icon(Icons.send, color: Colors.white),
//                     label: const Text(
//                       'Submit Order',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: widget.r.getSpacing(16)),
//           if (_isLoading)
//             Center(child: CircularProgressIndicator())
//           else if (_currentOrder == null ||
//               (_currentOrder!['subItems'] as List?)?.isEmpty == true)
//             Container(
//               alignment: Alignment.center,
//               padding: EdgeInsets.symmetric(vertical: widget.r.getSpacing(36)),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.shopping_cart_outlined,
//                     size: widget.r.getIconSize(48),
//                     color: const Color(0xFFCBD5E1),
//                   ),
//                   SizedBox(height: widget.r.getSpacing(8)),
//                   Text(
//                     'No Current Order',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: widget.r.getFontSize(14),
//                     ),
//                   ),
//                   SizedBox(height: widget.r.getSpacing(4)),
//                   Text(
//                     'Add items to create your order',
//                     style: TextStyle(
//                       color: const Color(0xFF9CA3AF),
//                       fontSize: widget.r.getFontSize(12),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           else
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Order ID: ${_currentOrder!['orderMaterialNumber'] ?? 'N/A'}',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: widget.r.getFontSize(14),
//                   ),
//                 ),
//                 SizedBox(height: widget.r.getSpacing(12)),
//                 ...((_currentOrder!['subItems'] as List?) ?? [])
//                     .map(
//                       (subItem) => Card(
//                         margin: EdgeInsets.only(bottom: widget.r.getSpacing(8)),
//                         child: Padding(
//                           padding: EdgeInsets.all(widget.r.getSpacing(12)),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       subItem['subItemName'] ?? 'Unknown Item',
//                                       style: TextStyle(
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     Text(
//                                       'Ref: ${subItem['refId'] ?? 'N/A'}',
//                                       style: TextStyle(color: Colors.grey[600]),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               Text(
//                                 '${subItem['quantity'] ?? 0} ${subItem['unit'] ?? ''}',
//                                 style: TextStyle(fontWeight: FontWeight.bold),
//                               ),
//                               PopupMenuButton(
//                                 itemBuilder: (context) => [
//                                   PopupMenuItem(
//                                     value: 'edit',
//                                     child: Row(
//                                       children: [
//                                         Icon(Icons.edit, size: 16),
//                                         SizedBox(width: 8),
//                                         Text('Edit'),
//                                       ],
//                                     ),
//                                   ),
//                                   PopupMenuItem(
//                                     value: 'delete',
//                                     child: Row(
//                                       children: [
//                                         Icon(
//                                           Icons.delete,
//                                           size: 16,
//                                           color: Colors.red,
//                                         ),
//                                         SizedBox(width: 8),
//                                         Text(
//                                           'Delete',
//                                           style: TextStyle(color: Colors.red),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                                 onSelected: (value) {
//                                   if (value == 'edit') {
//                                     _showEditItemDialog(subItem);
//                                   } else if (value == 'delete') {
//                                     _deleteItem(subItem['_id']);
//                                   }
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     )
//                     .toList(),
//               ],
//             ),
//         ],
//       ),
//     );
//   }

//   void _showAddItemDialog() {
//     final nameController = TextEditingController();
//     final quantityController = TextEditingController();
//     final unitController = TextEditingController();
//     final formKey = GlobalKey<FormState>();

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Add Item'),
//         content: Form(
//           key: formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextFormField(
//                 controller: nameController,
//                 decoration: InputDecoration(labelText: 'Item Name *'),
//                 validator: (val) => val?.isEmpty == true ? 'Required' : null,
//               ),
//               SizedBox(height: 12),
//               TextFormField(
//                 controller: quantityController,
//                 decoration: InputDecoration(labelText: 'Quantity *'),
//                 keyboardType: TextInputType.number,
//                 validator: (val) => val?.isEmpty == true ? 'Required' : null,
//               ),
//               SizedBox(height: 12),
//               TextFormField(
//                 controller: unitController,
//                 decoration: InputDecoration(labelText: 'Unit *'),
//                 validator: (val) => val?.isEmpty == true ? 'Required' : null,
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (formKey.currentState!.validate()) {
//                 Navigator.pop(context);
//                 await _addItem(
//                   nameController.text.trim(),
//                   int.parse(quantityController.text.trim()),
//                   unitController.text.trim(),
//                 );
//               }
//             },
//             child: Text('Add'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showEditItemDialog(Map<String, dynamic> subItem) {
//     final nameController = TextEditingController(text: subItem['subItemName']);
//     final quantityController = TextEditingController(
//       text: subItem['quantity'].toString(),
//     );
//     final unitController = TextEditingController(text: subItem['unit']);
//     final formKey = GlobalKey<FormState>();

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Edit Item'),
//         content: Form(
//           key: formKey,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextFormField(
//                 controller: nameController,
//                 decoration: InputDecoration(labelText: 'Item Name *'),
//                 validator: (val) => val?.isEmpty == true ? 'Required' : null,
//               ),
//               SizedBox(height: 12),
//               TextFormField(
//                 controller: quantityController,
//                 decoration: InputDecoration(labelText: 'Quantity *'),
//                 keyboardType: TextInputType.number,
//                 validator: (val) => val?.isEmpty == true ? 'Required' : null,
//               ),
//               SizedBox(height: 12),
//               TextFormField(
//                 controller: unitController,
//                 decoration: InputDecoration(labelText: 'Unit *'),
//                 validator: (val) => val?.isEmpty == true ? 'Required' : null,
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               if (formKey.currentState!.validate()) {
//                 Navigator.pop(context);
//                 await _updateItem(
//                   subItem['_id'],
//                   nameController.text.trim(),
//                   int.parse(quantityController.text.trim()),
//                   unitController.text.trim(),
//                 );
//               }
//             },
//             child: Text('Update'),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _addItem(String name, int quantity, String unit) async {
//     try {
//       final response = await _orderService.addSubItemToOrder(
//         projectId: widget.projectId,
//         subItemName: name,
//         quantity: quantity,
//         unit: unit,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Item added successfully');
//         await _refreshCurrentOrder();
//       } else {
//         ToastHelper.showError('Failed to add item');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error adding item: $e');
//     }
//   }

//   Future<void> _updateItem(
//     String subItemId,
//     String name,
//     int quantity,
//     String unit,
//   ) async {
//     try {
//       final response = await _orderService.updateSubItem(
//         projectId: widget.projectId,
//         unitId: '',
//         subItemId: subItemId,
//         subItemName: name,
//         quantity: quantity,
//         unit: unit,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Item updated successfully');
//         await _refreshCurrentOrder();
//       } else {
//         ToastHelper.showError('Failed to update item');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error updating item: $e');
//     }
//   }

//   Future<void> _deleteItem(String subItemId) async {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Delete Item'),
//         content: Text('Are you sure you want to delete this item?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               try {
//                 final success = await _orderService.deleteSubItem(
//                   projectId: widget.projectId,
//                   unitId: '',
//                   subItemId: subItemId,
//                 );
//                 if (success) {
//                   ToastHelper.showSuccess('Item deleted successfully');
//                   await _refreshCurrentOrder();
//                 } else {
//                   ToastHelper.showError('Failed to delete item');
//                 }
//               } catch (e) {
//                 ToastHelper.showError('Error deleting item: $e');
//               }
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: Text('Delete', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ImageGallerySection extends StatelessWidget {
//   final ResponsiveHelper r;
//   final List<dynamic> images;
//   final VoidCallback? onPickImages;
//   final Function(String)? onDeleteImage;
//   final bool isUploading;

//   const _ImageGallerySection({
//     Key? key,
//     required this.r,
//     required this.images,
//     this.onPickImages,
//     this.onDeleteImage,
//     required this.isUploading,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(Icons.photo_library, color: const Color(0xFF2563EB)),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Image Gallery',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w800,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//               const Spacer(),
//               if (onPickImages != null)
//                 ElevatedButton.icon(
//                   onPressed: isUploading ? null : onPickImages,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2563EB),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   icon: isUploading
//                       ? SizedBox(
//                           width: 16,
//                           height: 16,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : const Icon(
//                           Icons.add_photo_alternate,
//                           size: 16,
//                           color: Colors.white,
//                         ),
//                   label: Text(
//                     isUploading ? 'Uploading...' : 'Add Images',
//                     style: const TextStyle(color: Colors.white),
//                   ),
//                 ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(12)),
//           if (images.isEmpty)
//             Container(
//               alignment: Alignment.center,
//               padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.photo_library_outlined,
//                     size: r.getIconSize(48),
//                     color: const Color(0xFFCBD5E1),
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'No Images Added',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: r.getFontSize(14),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     'Upload images related to your order materials',
//                     style: TextStyle(
//                       color: const Color(0xFF9CA3AF),
//                       fontSize: r.getFontSize(12),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           else
//             GridView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: 3,
//                 crossAxisSpacing: r.getSpacing(8),
//                 mainAxisSpacing: r.getSpacing(8),
//                 childAspectRatio: 1,
//               ),
//               itemCount: images.length,
//               itemBuilder: (context, index) {
//                 final image = images[index];
//                 final imageUrl = image['url'] ?? '';
//                 final imageId = image['_id'] ?? '';

//                 return GestureDetector(
//                   onTap: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => ImageGalleryViewer(
//                           imageUrls: images
//                               .map((img) => img['url'] as String)
//                               .toList(),
//                           initialIndex: index,
//                         ),
//                       ),
//                     );
//                   },
//                   child: Stack(
//                     children: [
//                       Container(
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: const Color(0xFFE5E7EB)),
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.network(
//                             imageUrl,
//                             width: double.infinity,
//                             height: double.infinity,
//                             fit: BoxFit.cover,
//                             loadingBuilder: (context, child, loadingProgress) {
//                               if (loadingProgress == null) return child;
//                               return const Center(
//                                 child: CircularProgressIndicator(),
//                               );
//                             },
//                             errorBuilder: (context, error, stackTrace) {
//                               return Container(
//                                 color: Colors.grey[200],
//                                 child: const Icon(
//                                   Icons.error,
//                                   color: Colors.grey,
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                       if (onDeleteImage != null)
//                         Positioned(
//                           top: 4,
//                           right: 4,
//                           child: GestureDetector(
//                             onTap: () =>
//                                 _showDeleteConfirmation(context, imageId),
//                             child: Container(
//                               padding: const EdgeInsets.all(4),
//                               decoration: const BoxDecoration(
//                                 color: Colors.red,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: const Icon(
//                                 Icons.close,
//                                 color: Colors.white,
//                                 size: 16,
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//         ],
//       ),
//     );
//   }

//   void _showDeleteConfirmation(BuildContext context, String imageId) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Image'),
//         content: const Text('Are you sure you want to delete this image?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               onDeleteImage?.call(imageId);
//             },
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             child: const Text('Delete', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _OrderedItemsSection extends StatelessWidget {
//   final ResponsiveHelper r;
//   final List<dynamic> orderedItems;
//   final String projectId;
//   final String organizationId;
//   final VoidCallback onRefresh;
//   final bool hasAccess;

//   const _OrderedItemsSection({
//     Key? key,
//     required this.r,
//     required this.orderedItems,
//     required this.projectId,
//     required this.organizationId,
//     required this.onRefresh,
//     required this.hasAccess,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     /// 🔥 STEP 1: SAFE COPY
//     final List<Map<String, dynamic>> items = List<Map<String, dynamic>>.from(
//       orderedItems,
//     );

//     /// 🔥 STEP 2: SORT (NEWEST FIRST)
//     items.sort((a, b) {
//       final aDate =
//           DateTime.tryParse(a['createdAt'] ?? '') ??
//           DateTime.fromMillisecondsSinceEpoch(0);

//       final bDate =
//           DateTime.tryParse(b['createdAt'] ?? '') ??
//           DateTime.fromMillisecondsSinceEpoch(0);

//       return bDate.compareTo(aDate); // newest first
//     });

//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           /// TITLE
//           Text(
//             'Export Orders',
//             style: TextStyle(
//               fontSize: r.getFontSize(16),
//               fontWeight: FontWeight.w800,
//             ),
//           ),

//           SizedBox(height: r.getSpacing(16)),

//           /// EMPTY STATE
//           if (items.isEmpty)
//             Container(
//               alignment: Alignment.center,
//               padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
//               child: Column(
//                 children: [
//                   Icon(
//                     Icons.receipt_long_outlined,
//                     size: r.getIconSize(48),
//                     color: const Color(0xFFCBD5E1),
//                   ),
//                   SizedBox(height: r.getSpacing(8)),
//                   Text(
//                     'No Orders Found',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: r.getFontSize(14),
//                     ),
//                   ),
//                   SizedBox(height: r.getSpacing(4)),
//                   Text(
//                     'Submit orders to see them here',
//                     style: TextStyle(
//                       color: const Color(0xFF9CA3AF),
//                       fontSize: r.getFontSize(12),
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           else
//             /// 🔥 SORTED LIST
//             ...items
//                 .map(
//                   (order) => _OrderItemCard(
//                     r: r,
//                     order: order,
//                     projectId: projectId,
//                     organizationId: organizationId,
//                     onRefresh: onRefresh,
//                     hasAccess: hasAccess,
//                   ),
//                 )
//                 .toList(),
//         ],
//       ),
//     );
//   }
// }

// class _OrderItemCard extends StatelessWidget {
//   final ResponsiveHelper r;
//   final Map<String, dynamic> order;
//   final String projectId;
//   final String organizationId;
//   final VoidCallback onRefresh;
//   final bool hasAccess;

//   const _OrderItemCard({
//     Key? key,
//     required this.r,
//     required this.order,
//     required this.projectId,
//     required this.organizationId,
//     required this.onRefresh,
//     required this.hasAccess,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final orderNumber = order['orderMaterialNumber'] ?? 'N/A';
//     final orderId = order['_id'] ?? '';
//     final isSyncWithProcurement = order['isSyncWithProcurement'] ?? false;

//     /// ✅ CHECK PDF EXISTENCE
//     final hasPdf =
//         order['pdfLink'] is List && (order['pdfLink'] as List).isNotEmpty;

//     return Container(
//       margin: EdgeInsets.only(bottom: r.getSpacing(14)),
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         border: Border.all(color: Color(0xFFE5E7EB)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: 10,
//             offset: Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           /// 🔥 HEADER
//           Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   orderNumber,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(16),
//                     fontWeight: FontWeight.w800,
//                     color: Color(0xFF111827),
//                   ),
//                 ),
//               ),

//               /// STATUS CHIP
//               Container(
//                 padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//                 decoration: BoxDecoration(
//                   color: isSyncWithProcurement
//                       ? Color(0xFFD1FAE5)
//                       : Color(0xFFFEF3C7),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Text(
//                   isSyncWithProcurement ? "Sent to Procurement" : "Pending",
//                   style: TextStyle(
//                     fontSize: r.getFontSize(12),
//                     fontWeight: FontWeight.w600,
//                     color: isSyncWithProcurement
//                         ? Color(0xFF065F46)
//                         : Color(0xFF92400E),
//                   ),
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: r.getSpacing(10)),

//           /// SUBTEXT
//           Row(
//             children: [
//               Icon(
//                 Icons.inventory_2_outlined,
//                 size: 16,
//                 color: Colors.grey[600],
//               ),
//               SizedBox(width: 6),
//               Text(
//                 "Material Order",
//                 style: TextStyle(
//                   fontSize: r.getFontSize(13),
//                   color: Colors.grey[600],
//                 ),
//               ),
//             ],
//           ),

//           SizedBox(height: r.getSpacing(16)),

//           /// 🔥 ACTION BUTTONS
//           Row(
//             children: [
//               /// 👁 VIEW
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: () => _viewOrder(context, orderId),
//                   icon: Icon(Icons.visibility, size: 18),
//                   label: Text("View"),
//                 ),
//               ),

//               SizedBox(width: 10),

//               /// 📄 GENERATE PDF
//               Expanded(
//                 child: OutlinedButton.icon(
//                   onPressed: hasPdf
//                       ? null
//                       : () => _generatePdf(context, orderId),
//                   icon: Icon(Icons.picture_as_pdf, size: 18),
//                   label: Text(hasPdf ? "PDF Ready" : "Generate PDF"),
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: hasPdf ? Colors.grey : Colors.red,
//                   ),
//                 ),
//               ),

//               if (!isSyncWithProcurement && hasAccess) ...[
//                 SizedBox(width: 10),

//                 /// 🚀 SEND
//                 Expanded(
//                   child: ElevatedButton.icon(
//                     onPressed: () => _sendToProcurement(context, orderId),
//                     icon: Icon(Icons.send, size: 18),
//                     label: Text("Send to Procurement"),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   /// 🔥 GENERATE PDF
//   Future<void> _generatePdf(BuildContext context, String orderId) async {
//     try {
//       final service = OrderMaterialService(ApiService.dio);

//       ToastHelper.showInfo("Generating PDF...");

//       final response = await service.generateOrderPdf(
//         projectId: projectId,
//         organizationId: organizationId,
//         orderItemId: orderId,
//       );

//       if (response.isNotEmpty) {
//         ToastHelper.showSuccess("PDF generated successfully");
//         onRefresh(); // 🔥 refresh UI
//       } else {
//         ToastHelper.showError("Failed to generate PDF");
//       }
//     } catch (e) {
//       ToastHelper.showError("Error generating PDF: $e");
//     }
//   }

//   /// 🔥 SEND
//   Future<void> _sendToProcurement(BuildContext context, String orderId) async {
//     try {
//       final orderService = OrderMaterialService(ApiService.dio);
//       final response = await orderService.sendToProcurement(
//         projectId: projectId,
//         orderItemId: orderId,
//         organizationId: organizationId,
//       );

//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Order sent to procurement successfully');
//         onRefresh();
//       } else {
//         ToastHelper.showError('Failed to send to procurement');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error sending to procurement: $e');
//     }
//   }

//   /// 🔥 VIEW
//   Future<void> _viewOrder(BuildContext context, String orderId) async {
//     try {
//       final orderService = OrderMaterialService(ApiService.dio);
//       final response = await orderService.getSingleOrderedItem(
//         projectId: projectId,
//         orderItemId: orderId,
//       );

//       if (response['ok'] == true) {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => OrderDetailPage(
//               orderData: response['data'],
//               organizationId: organizationId,
//               projectId: projectId,
//             ),
//           ),
//         );
//       } else {
//         ToastHelper.showError('Failed to load order details');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error loading order: $e');
//     }
//   }
// }

// class OrderDetailPage extends StatelessWidget {
//   final Map<String, dynamic> orderData;
//   final String organizationId;
//   final String projectId;

//   const OrderDetailPage({
//     Key? key,
//     required this.orderData,
//     required this.organizationId,
//     required this.projectId,
//   }) : super(key: key);

//   Future<void> _sendToProcurement(BuildContext context, String orderId) async {
//     try {
//       final orderService = OrderMaterialService(ApiService.dio);
//       final response = await orderService.sendToProcurement(
//         projectId: projectId,
//         orderItemId: orderId,
//         organizationId: organizationId,
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Order sent to procurement successfully');
//         Navigator.pop(context);
//       } else {
//         ToastHelper.showError('Failed to send to procurement');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error sending to procurement: $e');
//     }
//   }

//   Future<void> _viewPdf(String? url) async {
//     if (url == null || url.isEmpty) {
//       ToastHelper.showError("PDF not available");
//       return;
//     }
//     await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//   }

//   Future<void> _downloadPdf(String? url) async {
//     if (url == null || url.isEmpty) {
//       ToastHelper.showError("PDF not available");
//       return;
//     }
//     await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     final Map<String, dynamic> shopDetails = orderData['shopDetails'] is Map
//         ? Map<String, dynamic>.from(orderData['shopDetails'])
//         : {};

//     final Map<String, dynamic> deliveryDetails =
//         orderData['deliveryLocationDetails'] is Map
//         ? Map<String, dynamic>.from(orderData['deliveryLocationDetails'])
//         : {};

//     final List selectedUnits = orderData['selectedUnits'] is List
//         ? orderData['selectedUnits'] as List
//         : [];

//     // final List subItems = [];

//     // for (var unit in selectedUnits) {
//     //   if (unit is Map && unit['subItems'] is List) {
//     //     subItems.addAll(unit['subItems']);
//     //   }
//     final List subItems = [];

//     for (var unit in selectedUnits) {
//       if (unit is Map && unit['subItems'] is List) {
//         subItems.addAll(unit['subItems']);
//       }
//     }

//     final List? pdfList = orderData['pdfLink'] is List
//         ? orderData['pdfLink'] as List
//         : null;
//     final pdfLink = (pdfList != null && pdfList.isNotEmpty) ? pdfList[0] : null;

//     final bool isSyncWithProcurement =
//         orderData['isSyncWithProcurement'] == true;
//     final bool isPublicOrder = orderData['isPublicOrder'] == true;
//     final String? orderId = orderData['_id']?.toString();

//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FB),
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: const Color(0xFF1A1D23),
//         centerTitle: false,
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Order Details',
//               style: GoogleFonts.dmSans(
//                 fontSize: 17,
//                 fontWeight: FontWeight.w700,
//                 color: const Color(0xFF1A1D23),
//               ),
//             ),
//             Text(
//               orderData['orderMaterialNumber']?.toString() ?? 'N/A',
//               style: GoogleFonts.dmMono(
//                 fontSize: 11,
//                 color: const Color(0xFF6B7280),
//                 fontWeight: FontWeight.w400,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           // ✅ Send to Procurement button in AppBar
//           Padding(
//             padding: const EdgeInsets.only(right: 12),
//             child: isSyncWithProcurement
//                 ? Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFECFDF5),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: const Color(0xFF6EE7B7)),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const Icon(
//                           Icons.check_circle_rounded,
//                           size: 14,
//                           color: Color(0xFF059669),
//                         ),
//                         const SizedBox(width: 4),
//                         Text(
//                           'Sent',
//                           style: GoogleFonts.dmSans(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: const Color(0xFF059669),
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : TextButton.icon(
//                     onPressed: orderId != null
//                         ? () => _sendToProcurement(context, orderId)
//                         : null,
//                     icon: const Icon(Icons.send_rounded, size: 14),
//                     label: Text(
//                       'Send',
//                       style: GoogleFonts.dmSans(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     style: TextButton.styleFrom(
//                       foregroundColor: Colors.white,
//                       backgroundColor: const Color(0xFF2563EB),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 6,
//                       ),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                   ),
//           ),
//         ],
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(color: const Color(0xFFE5E7EB), height: 1),
//         ),
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // ✅ Status banner if public order
//             if (isPublicOrder) ...[
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEFF6FF),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: const Color(0xFFBFDBFE)),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(
//                       Icons.public_rounded,
//                       size: 16,
//                       color: Color(0xFF2563EB),
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'This is a Public Order',
//                       style: GoogleFonts.dmSans(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                         color: const Color(0xFF2563EB),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: r.getSpacing(16)),
//             ],

//             /// SHOP DETAILS
//             _buildDetailsCard(r, 'Shop Details', Icons.storefront_rounded, [
//               _buildDetailRow(
//                 r,
//                 'Shop Name',
//                 shopDetails['shopName']?.toString(),
//               ),
//               _buildDetailRow(
//                 r,
//                 'Contact Person',
//                 shopDetails['contactPerson']?.toString(),
//               ),
//               _buildDetailRow(
//                 r,
//                 'Phone',
//                 shopDetails['phoneNumber']?.toString(),
//               ),
//               _buildDetailRow(r, 'Address', shopDetails['address']?.toString()),
//             ]),

//             SizedBox(height: r.getSpacing(12)),

//             /// DELIVERY DETAILS
//             _buildDetailsCard(
//               r,
//               'Delivery Location',
//               Icons.local_shipping_rounded,
//               [
//                 _buildDetailRow(
//                   r,
//                   'Site Name',
//                   deliveryDetails['siteName']?.toString(),
//                 ),
//                 _buildDetailRow(
//                   r,
//                   'Supervisor',
//                   deliveryDetails['siteSupervisor']?.toString(),
//                 ),
//                 _buildDetailRow(
//                   r,
//                   'Phone',
//                   deliveryDetails['phoneNumber']?.toString(),
//                 ),
//                 _buildDetailRow(
//                   r,
//                   'Address',
//                   deliveryDetails['address']?.toString(),
//                 ),
//               ],
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             _buildImagesSection(r, context),

//             SizedBox(height: r.getSpacing(12)),

//             /// PDF SECTION
//             _buildDetailsCard(
//               r,
//               'PDF Document',
//               Icons.picture_as_pdf_rounded,
//               pdfLink != null
//                   ? <Widget>[
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(10),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFFEF2F2),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: const Icon(
//                               Icons.picture_as_pdf_rounded,
//                               color: Color(0xFFDC2626),
//                               size: 24,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Order PDF',
//                                   style: GoogleFonts.dmSans(
//                                     fontWeight: FontWeight.w600,
//                                     fontSize: 14,
//                                     color: const Color(0xFF1A1D23),
//                                   ),
//                                 ),
//                                 Text(
//                                   'Tap to view or download',
//                                   style: GoogleFonts.dmSans(
//                                     fontSize: 12,
//                                     color: const Color(0xFF6B7280),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           IconButton(
//                             onPressed: () =>
//                                 _viewPdf(pdfLink['url']?.toString()),
//                             icon: const Icon(
//                               Icons.open_in_new_rounded,
//                               size: 18,
//                             ),
//                             color: const Color(0xFF2563EB),
//                             tooltip: 'View',
//                           ),
//                           IconButton(
//                             onPressed: () =>
//                                 _downloadPdf(pdfLink['url']?.toString()),
//                             icon: const Icon(Icons.download_rounded, size: 18),
//                             color: const Color(0xFF2563EB),
//                             tooltip: 'Download',
//                           ),
//                         ],
//                       ),
//                     ]
//                   : <Widget>[
//                       _buildEmptyState(
//                         Icons.picture_as_pdf_outlined,
//                         'No PDF Found',
//                         'No PDF generated for this order',
//                       ),
//                     ],
//             ),

//             SizedBox(height: r.getSpacing(12)),

//             /// MATERIALS
//             _buildDetailsCard(
//               r,
//               'Materials',
//               Icons.inventory_2_rounded,
//               subItems.isNotEmpty
//                   ? subItems.asMap().entries.map<Widget>((entry) {
//                       final item = entry.value;
//                       final isLast = entry.key == subItems.length - 1;
//                       return Column(
//                         children: [
//                           Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 10),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: 36,
//                                   height: 36,
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFFEFF6FF),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Center(
//                                     child: Text(
//                                       '${entry.key + 1}',
//                                       style: GoogleFonts.dmMono(
//                                         fontSize: 13,
//                                         fontWeight: FontWeight.w700,
//                                         color: const Color(0xFF2563EB),
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         item['subItemName']?.toString() ??
//                                             'Unknown',
//                                         style: GoogleFonts.dmSans(
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: 14,
//                                           color: const Color(0xFF1A1D23),
//                                         ),
//                                       ),
//                                       Text(
//                                         'Ref: ${item['refId'] ?? 'N/A'}',
//                                         style: GoogleFonts.dmMono(
//                                           color: const Color(0xFF9CA3AF),
//                                           fontSize: 11,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 10,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFFF0FDF4),
//                                     borderRadius: BorderRadius.circular(20),
//                                     border: Border.all(
//                                       color: const Color(0xFFBBF7D0),
//                                     ),
//                                   ),
//                                   child: Text(
//                                     '${item['quantity'] ?? 0} ${item['unit'] ?? ''}',
//                                     style: GoogleFonts.dmMono(
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 12,
//                                       color: const Color(0xFF16A34A),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           if (!isLast)
//                             const Divider(height: 1, color: Color(0xFFF3F4F6)),
//                         ],
//                       );
//                     }).toList()
//                   : <Widget>[
//                       _buildEmptyState(
//                         Icons.inventory_2_outlined,
//                         'No Materials Found',
//                         'No materials added to this order',
//                       ),
//                     ],
//             ),

//             SizedBox(height: r.getSpacing(24)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailsCard(
//     ResponsiveHelper r,
//     String title,
//     IconData icon,
//     List<Widget> children,
//   ) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(7),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEFF6FF),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(icon, color: const Color(0xFF2563EB), size: 16),
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 title,
//                 style: GoogleFonts.dmSans(
//                   fontSize: r.getFontSize(15),
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1A1D23),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           const Divider(height: 1, color: Color(0xFFF3F4F6)),
//           const SizedBox(height: 14),
//           ...children,
//         ],
//       ),
//     );
//   }

//   Widget _buildImagesSection(ResponsiveHelper r, BuildContext context) {
//     final List images = orderData['images'] is List
//         ? orderData['images'] as List
//         : [];

//     return _buildDetailsCard(
//       r,
//       'Images',
//       Icons.photo_library_rounded,
//       images.isNotEmpty
//           ? <Widget>[
//               Wrap(
//                 spacing: 8,
//                 runSpacing: 8,
//                 children: images.asMap().entries.map<Widget>((entry) {
//                   final index = entry.key;
//                   final image = entry.value;
//                   return GestureDetector(
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => ImageGalleryViewer(
//                             imageUrls: images
//                                 .map((img) => img['url'].toString())
//                                 .toList(),
//                             initialIndex: index,
//                           ),
//                         ),
//                       );
//                     },
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(10),
//                       child: Container(
//                         width: 80,
//                         height: 80,
//                         decoration: BoxDecoration(
//                           border: Border.all(color: const Color(0xFFE5E7EB)),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Image.network(
//                           image['url'].toString(),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ]
//           : <Widget>[
//               _buildEmptyState(
//                 Icons.photo_library_outlined,
//                 'No Images Found',
//                 'No images uploaded for this order',
//               ),
//             ],
//     );
//   }

//   Widget _buildDetailRow(ResponsiveHelper r, String label, String? value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 120,
//             child: Text(
//               label,
//               style: GoogleFonts.dmSans(
//                 fontWeight: FontWeight.w500,
//                 fontSize: 13,
//                 color: const Color(0xFF6B7280),
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value ?? 'N/A',
//               style: GoogleFonts.dmSans(
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF1A1D23),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmptyState(IconData icon, String title, String subtitle) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 20),
//       child: Center(
//         child: Column(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF9FAFB),
//                 shape: BoxShape.circle,
//                 border: Border.all(color: const Color(0xFFE5E7EB)),
//               ),
//               child: Icon(icon, size: 32, color: const Color(0xFFD1D5DB)),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               title,
//               style: GoogleFonts.dmSans(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 14,
//                 color: const Color(0xFF374151),
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               subtitle,
//               style: GoogleFonts.dmSans(
//                 fontSize: 12,
//                 color: const Color(0xFF9CA3AF),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as _dio;
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/services/accounting/accounts_service.dart';
import 'package:vertical_living/views/project/modular_units_page.dart';
import 'package:vertical_living/views/project/view_order_materials.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/material/ordering_material.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/views/shopLibrary.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import '../../services/staff/staff assignment service.dart';
import 'material_check.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/theme/app_colors.dart' hide AppColors;

class OrderMaterialPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool paymentCompleted;

  const OrderMaterialPage({
    Key? key,
    required this.paymentCompleted,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<OrderMaterialPage> createState() => _OrderMaterialPageState();
}

class _OrderMaterialPageState extends State<OrderMaterialPage> {
  late DateTime _startDate;
  late DateTime _deadline;
  String? _assignedStaffId;
  String? _assignedStaffName;
  bool _ispaymentCompleted = false;
  Map<String, dynamic>? _currentShop;
  Map<String, dynamic> _orderDetails = {};
  late OrderMaterialService _orderService;
  bool _submittingComplete = false;
  String? error;
  bool loading = true;
  final ImagePicker _imagePicker = ImagePicker();
  bool _uploadingImages = false;
  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    _ispaymentCompleted = widget.paymentCompleted;
    _orderService = OrderMaterialService(ApiService.dio);
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _startDate = widget.project.startDate ?? DateTime.now();
    _deadline =
        widget.project.dueDate ?? DateTime.now().add(const Duration(days: 15));
    _loadAssignedStaff();
    _loadCurrentShop();
    _loadOrderDetails();
  }

  Future<void> _loadCurrentShop() async {
    final response = await AccountsService.getAllVendors(
      organizationId: widget.organization.id,
    );
    if (response.success && response.data != null) {
      final vendorList = response.data?['vendors'] ?? [];
      setState(
        () => _currentShop = vendorList.isNotEmpty ? vendorList[0] : null,
      );
    }
  }

  void _showShopEditDialog(BuildContext context) async {
    final response = await AccountsService.getAllVendors(
      organizationId: widget.organization.id,
    );

    final shopList = response.success ? (response.data?['vendors'] ?? []) : [];

    Map<String, dynamic> selectedShop = _currentShop != null
        ? (shopList.firstWhere(
            (s) => s['_id'] == _currentShop!['_id'],
            orElse: () => shopList.isNotEmpty ? shopList[0] : {},
          ))
        : (shopList.isNotEmpty ? shopList[0] : {});

    final shopNameController = TextEditingController(
      text:
          (selectedShop['shopDisplayName'] != null &&
              selectedShop['shopDisplayName'].toString().isNotEmpty)
          ? selectedShop['shopDisplayName']
          : selectedShop['firstName'] ?? '',
    );
    final contactPersonController = TextEditingController(
      text: selectedShop['firstName'] ?? '',
    );
    final phoneNumberController = TextEditingController(
      text: selectedShop['phone']?['mobile'] ?? '',
    );
    final addressController = TextEditingController(
      text: selectedShop['shopFullAddress'] ?? '',
    );

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          // ✅ renamed to setDialogState
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Icon(Icons.store, color: AppColors.accentBlue),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Vendor Details',
                            style: TextStyle(fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('Assignee:', style: TextStyle(fontSize: 14)),
                              SizedBox(width: 6),
                              Flexible(
                                child: DropdownButton<Map<String, dynamic>>(
                                  isExpanded: true,
                                  value: selectedShop,
                                  items: shopList
                                      .map<
                                        DropdownMenuItem<Map<String, dynamic>>
                                      >((s) {
                                        final displayName =
                                            (s['shopDisplayName'] != null &&
                                                s['shopDisplayName']
                                                    .toString()
                                                    .isNotEmpty)
                                            ? s['shopDisplayName']
                                            : s['firstName'] ?? '';
                                        return DropdownMenuItem<
                                          Map<String, dynamic>
                                        >(
                                          value: s,
                                          child: Text(
                                            displayName,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      })
                                      .toList(),
                                  onChanged: (newShop) {
                                    // ✅ use setDialogState for dropdown changes
                                    setDialogState(() {
                                      selectedShop = newShop!;
                                      shopNameController.text =
                                          (selectedShop['shopDisplayName'] !=
                                                  null &&
                                              selectedShop['shopDisplayName']
                                                  .toString()
                                                  .isNotEmpty)
                                          ? selectedShop['shopDisplayName']
                                          : selectedShop['firstName'] ?? '';
                                      contactPersonController.text =
                                          selectedShop['firstName'] ?? '';
                                      phoneNumberController.text =
                                          selectedShop['phone']?['mobile'] ??
                                          '';
                                      addressController.text =
                                          selectedShop['shopFullAddress'] ?? '';
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: shopNameController,
                      decoration: InputDecoration(
                        labelText: 'Vendor Name *',
                        prefixIcon: Icon(Icons.store),
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Required'
                          : null,
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: contactPersonController,
                      decoration: InputDecoration(
                        labelText: 'Contact Person',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: phoneNumberController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 12),
                    TextFormField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: 'Address',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      maxLines: 2,
                    ),
                    SizedBox(height: 16),
                    Divider(),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: Icon(Icons.clear, color: Colors.grey),
                            label: Text('Cancel'),
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.save, color: Colors.white),
                            label: Text('Save'),
                            onPressed: () async {
                              if (!formKey.currentState!.validate()) return;

                              try {
                                final updateResponse =
                                    await AccountsService.updateShopData(
                                      projectId: widget.project.id,
                                      shopName: shopNameController.text.trim(),
                                      address: addressController.text.trim(),
                                      contactPerson: contactPersonController
                                          .text
                                          .trim(),
                                      phoneNumber: phoneNumberController.text
                                          .trim(),
                                    );

                                print('SUCCESS: ${updateResponse.success}');
                                print('MESSAGE: ${updateResponse.message}');

                                if (updateResponse.success) {
                                  Navigator.pop(context);

                                  // ✅ THIS updates the parent screen UI
                                  if (mounted) {
                                    setState(() {
                                      _currentShop = {
                                        ...selectedShop,
                                        'shopDisplayName': shopNameController
                                            .text
                                            .trim(),
                                        'firstName': contactPersonController
                                            .text
                                            .trim(),
                                        'phone': {
                                          'mobile': phoneNumberController.text
                                              .trim(),
                                        },
                                        'shopFullAddress': addressController
                                            .text
                                            .trim(),
                                      };
                                    });
                                  }

                                  ToastHelper.showSuccess(
                                    'Vendor updated successfully',
                                  );
                                } else {
                                  ToastHelper.showError(
                                    updateResponse.message ??
                                        'Failed to update vendor',
                                  );
                                }
                              } catch (e) {
                                print("ERROR: $e");
                                ToastHelper.showError('Something went wrong');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentBlue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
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
        },
      ),
    );
  }

  // FIX: Removed const from style references — AppColors members are not
  // compile-time constants when accessed via static getters on a class.
  Widget _styledField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? type,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          color: AppColors.textSecond,
          fontSize: 13,
        ),
        prefixIcon: Icon(icon, color: AppColors.accentBlue, size: 18),
        filled: true,
        fillColor: AppColors.bgItem,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
        ),
      ),
    );
  }

  Future<void> _loadOrderDetails() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final response = await ApiService.getOrderingMaterialDetails(
        projectId: widget.project.id,
      );
      if (response.success && response.data != null) {
        _orderDetails = response.data!;
        error = null;
        if (response.data!['timer']?['deadLine'] != null) {
          _deadline = DateTime.parse(response.data!['timer']['deadLine']);
        }
        if (response.data!['timer']?['startedAt'] != null) {
          _startDate = DateTime.parse(response.data!['timer']['startedAt']);
        }
        final timer = _orderDetails['timer'] as Map<String, dynamic>?;
        final deadline = timer?['deadLine'] != null
            ? DateTime.tryParse(timer!['deadLine'])
            : null;
        final completedAt = timer?['completedAt'] != null
            ? DateTime.tryParse(timer!['completedAt'])
            : null;
        if (deadline != null && completedAt != null) {
          completedBeforeDeadline = completedAt.isBefore(deadline);
        }
      } else if (response.data != null) {
        _orderDetails = response.data!;
        error = null;
      } else {
        _orderDetails = {};
        error = response.message.isNotEmpty
            ? response.message
            : 'Failed to load order material details.';
      }
    } catch (e) {
      _orderDetails = {};
      if (e is DioException) {
        error = ApiService.getDetailedErrorMessage(e);
      } else {
        error = e.toString().replaceFirst('Exception: ', '');
      }
    }
    setState(() => loading = false);
  }

  Future<void> _refreshOrderDetails() async => await _loadOrderDetails();

  Future<void> _deleteAllSubItems() async {
    try {
      final response = await _orderService.deleteAllSubUnits(
        projectId: widget.project.id,
      );
      if (response) {
        ToastHelper.showSuccess('All sub-items deleted successfully');
        await _loadOrderDetails();
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete sub-items');
    }
  }

  bool _hasAccess() {
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  Future<void> _editDeadline() async {
    if (_orderDetails['_id'] == null) {
      ToastHelper.showError('Order stage ID not available. Please refresh.');
      return;
    }
    final now = DateTime.now();
    DateTime sel = _deadline.isBefore(now) ? now : _deadline;

    showDialog(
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
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(_deadline)}',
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
              try {
                await _orderService.updateDeadline(
                  projectId: widget.project.id,
                  formId: _orderDetails['_id'],
                  deadline: sel,
                );
                ToastHelper.showSuccess('Deadline updated successfully');
                await _loadOrderDetails();
              } catch (e) {
                ToastHelper.showError('Failed to update deadline');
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

  void _showDeliveryEditDialog(BuildContext context) async {
    final deliveryDetails =
        _orderDetails['deliveryLocationDetails'] as Map<String, dynamic>? ?? {};
    final siteNameController = TextEditingController(
      text: deliveryDetails['siteName'] ?? '',
    );
    final supervisorController = TextEditingController(
      text: deliveryDetails['siteSupervisor'] ?? '',
    );
    final phoneController = TextEditingController(
      text: deliveryDetails['phoneNumber'] ?? '',
    );
    final addressController = TextEditingController(
      text: deliveryDetails['address'] ?? '',
    );
    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
                'Edit Delivery Location',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _styledField(
                  siteNameController,
                  'Site Name *',
                  Icons.business,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                _styledField(
                  supervisorController,
                  'Site Supervisor',
                  Icons.person,
                ),
                const SizedBox(height: 10),
                _styledField(
                  phoneController,
                  'Phone Number',
                  Icons.phone,
                  type: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                _styledField(
                  addressController,
                  'Address',
                  Icons.location_on,
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.25),
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: AppColors.textSecond,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          if (!formKey.currentState!.validate()) return;
                          try {
                            await _orderService.updateDeliveryLocation(
                              projectId: widget.project.id,
                              siteName: siteNameController.text.trim(),
                              address: addressController.text.trim(),
                              siteSupervisor: supervisorController.text.trim(),
                              phoneNumber: phoneController.text.trim(),
                            );
                            Navigator.pop(context);
                            ToastHelper.showSuccess(
                              'Delivery location updated successfully',
                            );
                            await _loadOrderDetails();
                          } catch (e) {
                            ToastHelper.showError(e.toString());
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: const BoxDecoration(
                            gradient: AppColors.gradient,
                            borderRadius: BorderRadius.all(Radius.circular(10)),
                          ),
                          child: const Center(
                            child: Text(
                              'Save',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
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
      ),
    );
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'OrderMaterialHistoryModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (e) {}
  }

  Future<void> _pickAndUploadImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() => _uploadingImages = true);
        final imagePaths = images.map((image) => image.path).toList();
        final response = await _orderService.uploadImages(
          projectId: widget.project.id,
          files: imagePaths,
        );
        if (response['ok'] == true) {
          ToastHelper.showSuccess('Images uploaded successfully');
          await _loadOrderDetails();
        } else {
          ToastHelper.showError('Failed to upload images');
        }
      }
    } catch (e) {
      ToastHelper.showError('Error uploading images');
    } finally {
      setState(() => _uploadingImages = false);
    }
  }

  Future<void> _deleteImage(String imageId) async {
    try {
      final response = await _orderService.deleteImage(
        projectId: widget.project.id,
        imageId: imageId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Image deleted successfully');
        await _loadOrderDetails();
      } else {
        ToastHelper.showError('Failed to delete image');
      }
    } catch (e) {
      ToastHelper.showError('Error deleting image: $e');
    }
  }

  Future<void> _submitOrder() async {
    try {
      final response = await _orderService.submitOrder(
        projectId: widget.project.id,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order submitted successfully');
        await _loadOrderDetails();
      } else {
        ToastHelper.showError('Failed to submit order');
      }
    } catch (e) {
      ToastHelper.showError('Error submitting order: $e');
    }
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
            stageName: 'ordermaterial',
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
    final r = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;
        bool isLoading = state is ProjectStageLoading;

        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.paymentCompleted;
          isCompleted = state.stageState.orderingMaterialCompleted;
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
                  'Order Material',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(17),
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
                  onTap: _showGuidelinesDialog,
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
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(16),
            child: GestureDetector(
              onTap: isCompleted || !canAccess || _submittingComplete
                  ? null
                  : () async {
                      if (StageCompletionHelper.checkAndShowIfCompleted(
                        context,
                        8,
                        onNavigateNext: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MaterialCheckPage(
                                project: widget.project,
                                organization: widget.organization,
                                userRole: widget.userRole,
                                ordermaterailCompleted: true,
                              ),
                            ),
                          );
                        },
                      ))
                        return;

                      setState(() => _submittingComplete = true);
                      try {
                        await _orderService.completeStage(
                          projectId: widget.project.id,
                        );
                        context.read<ProjectStageBloc>().add(
                          CompleteStage(widget.project.id, 8),
                        );
                        ToastHelper.showSuccess(
                          'Order Material stage completed',
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MaterialCheckPage(
                              project: widget.project,
                              organization: widget.organization,
                              userRole: widget.userRole,
                              ordermaterailCompleted: isCompleted,
                            ),
                          ),
                        );
                      } catch (e) {
                        ToastHelper.showError(e.toString());
                      } finally {
                        setState(() => _submittingComplete = false);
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
                      : !canAccess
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
                  child: _submittingComplete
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
                              isCompleted ? Icons.check_circle : Icons.done,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              loading
                                  ? 'Loading...'
                                  : isCompleted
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
          body: SafeArea(
            child: loading || isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  )
                : !canAccess
                ? _buildAccessDeniedBox(r)
                : error != null && _orderDetails.isEmpty
                ? _buildErrorBox(r)
                : RefreshIndicator(
                    color: AppColors.accentBlue,
                    onRefresh: _refreshOrderDetails,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.all(r.getSpacing(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStageProgressCard(r),
                          SizedBox(height: r.getSpacing(16)),
                          StaffAssignmentWidget(
                            project: widget.project,
                            organization: widget.organization,
                            userRole: widget.userRole,
                            stageName: 'OrderMaterialHistoryModel',
                            assignedStaffId: _assignedStaffId,
                            assignedStaffName: _assignedStaffName,
                            onStaffAssigned: (id, name) => setState(() {
                              _assignedStaffId = id;
                              _assignedStaffName = name;
                            }),
                          ),
                          SizedBox(height: r.getSpacing(14)),
                          _ShopDetailsCard(
                            r: r,
                            organizationId: widget.organization.id,
                            shop: _currentShop,
                            onEdit: _hasAccess()
                                ? () => _showShopEditDialog(context)
                                : () => ToastHelper.showError('Access denied'),
                            onOpenLibrary: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ShopLibraryPage(
                                  organizationId: widget.organization.id,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: r.getSpacing(14)),
                          _DeliveryLocationCard(
                            r: r,
                            deliveryDetails:
                                _orderDetails['deliveryLocationDetails'],
                            onEdit: _hasAccess()
                                ? () => _showDeliveryEditDialog(context)
                                : () => ToastHelper.showError('Access denied'),
                          ),
                          SizedBox(height: r.getSpacing(14)),
                          _ImageGallerySection(
                            r: r,
                            images: _orderDetails['images'] ?? [],
                            onPickImages: _hasAccess()
                                ? _pickAndUploadImages
                                : null,
                            onDeleteImage: _hasAccess() ? _deleteImage : null,
                            isUploading: _uploadingImages,
                          ),
                          SizedBox(height: r.getSpacing(14)),
                          _CurrentOrderSection(
                            r: r,
                            currentOrder: _orderDetails['currentOrder'],
                            onViewFromSite: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OrderMaterialsPage(
                                  projectId: widget.project.id,
                                  organizationId: widget.organization.id,
                                ),
                              ),
                            ),
                            onDeleteAll: _deleteAllSubItems,
                            onSubmitOrder: _submitOrder,
                            projectId: widget.project.id,
                            onRefresh: _refreshOrderDetails,
                          ),
                          SizedBox(height: r.getSpacing(14)),
                          _OrderedItemsSection(
                            r: r,
                            orderedItems: _orderDetails['orderedItems'] ?? [],
                            projectId: widget.project.id,
                            organizationId: widget.organization.id,
                            onRefresh: _loadOrderDetails,
                            hasAccess: _hasAccess(),
                          ),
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
    final timer = _orderDetails['timer'] as Map<String, dynamic>?;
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
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  error ?? 'An error occurred',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    color: AppColors.textSecond,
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
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.25),
                          ),
                        ),
                        child: const Center(
                          child: Text(
                            'Go Back',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              color: AppColors.textSecond,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: r.getSpacing(12)),
                  Expanded(
                    child: GestureDetector(
                      onTap: _loadOrderDetails,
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
            ],
          ),
        ),
      ),
    );
  }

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
                'Payment must be completed before accessing Order Material stage.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  color: AppColors.textSecond,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: r.getSpacing(20)),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFFCD34D)],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      'Go Back',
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
            ],
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  HELPER WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

Widget _sectionCard({
  required ResponsiveHelper r,
  required IconData icon,
  required String title,
  required List<Widget> children,
  Widget? trailing,
}) {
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
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(child: Icon(icon, color: Colors.white, size: 18)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
        SizedBox(height: r.getSpacing(14)),
        ...children,
      ],
    ),
  );
}

Widget _kvRow(String label, String value, ResponsiveHelper r) {
  return Padding(
    padding: EdgeInsets.only(bottom: r.getSpacing(8)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              fontWeight: FontWeight.w600,
              color: AppColors.textSecond,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── Shop Details ─────────────────────────────────────────────────────────────

class _ShopDetailsCard extends StatelessWidget {
  final ResponsiveHelper r;
  final VoidCallback onEdit;
  final VoidCallback onOpenLibrary;
  final Map<String, dynamic>? shop;
  final String organizationId;

  const _ShopDetailsCard({
    Key? key,
    required this.shop,
    required this.r,
    required this.organizationId,
    required this.onEdit,
    required this.onOpenLibrary,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shopName =
        (shop?['shopDisplayName'] != null &&
            shop!['shopDisplayName'].toString().isNotEmpty)
        ? shop!['shopDisplayName']
        : shop?['firstName'] ?? '-';
    final contactPerson = shop?['firstName'] ?? '-';
    final phoneNumber = shop?['phone']?['mobile'] ?? '-';
    final address = shop?['shopFullAddress'] ?? '-';

    return _sectionCard(
      r: r,
      icon: Icons.store,
      title: 'Vendor Details',
      trailing: Row(
        children: [
          GestureDetector(
            onTap: onOpenLibrary,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.library_books,
                    color: Colors.white,
                    size: 13,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Library',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onEdit,
            child: ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(Icons.edit, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
      children: [
        _kvRow('Vendor Name', shopName, r),
        _kvRow('Contact', contactPerson, r),
        _kvRow('Phone', phoneNumber, r),
        _kvRow('Address', address, r),
      ],
    );
  }
}

// ─── Delivery Location ────────────────────────────────────────────────────────

class _DeliveryLocationCard extends StatelessWidget {
  final ResponsiveHelper r;
  final VoidCallback onEdit;
  final Map<String, dynamic>? deliveryDetails;

  const _DeliveryLocationCard({
    Key? key,
    required this.r,
    required this.onEdit,
    this.deliveryDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _sectionCard(
      r: r,
      icon: Icons.local_shipping,
      title: 'Delivery Location',
      trailing: GestureDetector(
        onTap: onEdit,
        child: ShaderMask(
          shaderCallback: (b) => AppColors.gradient.createShader(b),
          child: const Icon(Icons.edit, color: Colors.white, size: 18),
        ),
      ),
      children: [
        _kvRow('Site Name', deliveryDetails?['siteName'] ?? '-', r),
        _kvRow('Supervisor', deliveryDetails?['siteSupervisor'] ?? '-', r),
        _kvRow('Phone', deliveryDetails?['phoneNumber'] ?? '-', r),
        _kvRow('Address', deliveryDetails?['address'] ?? '-', r),
      ],
    );
  }
}

// ─── Image Gallery ────────────────────────────────────────────────────────────

class _ImageGallerySection extends StatelessWidget {
  final ResponsiveHelper r;
  final List<dynamic> images;
  final VoidCallback? onPickImages;
  final Function(String)? onDeleteImage;
  final bool isUploading;

  const _ImageGallerySection({
    Key? key,
    required this.r,
    required this.images,
    this.onPickImages,
    this.onDeleteImage,
    required this.isUploading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return _sectionCard(
      r: r,
      icon: Icons.photo_library,
      title: 'Image Gallery',
      trailing: onPickImages != null
          ? GestureDetector(
              onTap: isUploading ? null : onPickImages,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: Row(
                  children: [
                    isUploading
                        ? const SizedBox(
                            width: 13,
                            height: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.add_photo_alternate,
                            color: Colors.white,
                            size: 13,
                          ),
                    const SizedBox(width: 4),
                    Text(
                      isUploading ? 'Uploading...' : 'Add',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      children: [
        if (images.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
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
                      Icons.photo_library_outlined,
                      size: r.getIconSize(40),
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'No Images Added',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Upload images related to your order',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: r.getSpacing(8),
              mainAxisSpacing: r.getSpacing(8),
              childAspectRatio: 1,
            ),
            itemCount: images.length,
            itemBuilder: (context, index) {
              final image = images[index];
              final imageUrl = image['url'] ?? '';
              final imageId = image['_id'] ?? '';

              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ImageGalleryViewer(
                      imageUrls: images
                          .map((img) => img['url'] as String)
                          .toList(),
                      initialIndex: index,
                    ),
                  ),
                ),
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          imageUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.bgItem,
                            child: const Icon(
                              Icons.error,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (onDeleteImage != null)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: AppColors.bgCard,
                              title: const Text(
                                'Delete Image',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              content: const Text(
                                'Are you sure you want to delete this image?',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.textSecond,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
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
                                    Navigator.pop(context);
                                    onDeleteImage?.call(imageId);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFEF4444),
                                  ),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEF4444),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

// ─── Current Order Section ────────────────────────────────────────────────────

class _CurrentOrderSection extends StatefulWidget {
  final ResponsiveHelper r;
  final String projectId;
  final VoidCallback onViewFromSite;
  final VoidCallback onDeleteAll;
  final VoidCallback onSubmitOrder;
  final VoidCallback? onRefresh;
  final Map<String, dynamic>? currentOrder;

  const _CurrentOrderSection({
    Key? key,
    required this.r,
    required this.onViewFromSite,
    required this.onDeleteAll,
    required this.onSubmitOrder,
    required this.currentOrder,
    required this.projectId,
    this.onRefresh,
  }) : super(key: key);

  @override
  State<_CurrentOrderSection> createState() => _CurrentOrderSectionState();
}

class _CurrentOrderSectionState extends State<_CurrentOrderSection> {
  late OrderMaterialService _orderService;
  Map<String, dynamic>? _currentOrder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _orderService = OrderMaterialService(ApiService.dio);
    _currentOrder = widget.currentOrder;
  }

  @override
  void didUpdateWidget(_CurrentOrderSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentOrder != widget.currentOrder) {
      _currentOrder = widget.currentOrder;
    }
  }

  Future<void> _refreshCurrentOrder() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getOrderingMaterialDetails(
        projectId: widget.projectId,
      );
      if (response.success && response.data != null) {
        setState(() => _currentOrder = response.data!['currentOrder']);
      }
    } catch (e) {
    } finally {
      setState(() => _isLoading = false);
    }
  }

  final List<String> _unitOptions = [
    'pcs',
    'kg',
    'g',
    'ton',
    'm',
    'cm',
    'mm',
    'ft',
    'inch',
    'sqm',
    'sqft',
    'ltr',
    'ml',
    'box',
    'roll',
    'bag',
    'set',
    'pair',
  ];

  void _showCreateOrderDialog() {
    final nameController = TextEditingController();
    int quantity = 1;
    String selectedUnit = 'pcs';
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, ss) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
                  'Create Order Item',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Item Name *',
                    labelStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textSecond,
                      fontSize: 13,
                    ),
                    prefixIcon: const Icon(
                      Icons.inventory_2,
                      color: AppColors.accentBlue,
                      size: 18,
                    ),
                    filled: true,
                    fillColor: AppColors.bgItem,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.numbers,
                        color: AppColors.accentBlue,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Quantity',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: widget.r.getFontSize(13),
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecond,
                        ),
                      ),
                      const Spacer(),
                      _QuantityStepper(
                        value: quantity,
                        onChanged: (v) => ss(() => quantity = v),
                        r: widget.r,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.straighten,
                        color: AppColors.accentBlue,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Unit',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: widget.r.getFontSize(13),
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecond,
                        ),
                      ),
                      const Spacer(),
                      DropdownButton<String>(
                        value: selectedUnit,
                        underline: const SizedBox(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textPrimary,
                        ),
                        items: _unitOptions
                            .map(
                              (u) => DropdownMenuItem(
                                value: u,
                                child: Text(
                                  u,
                                  style: const TextStyle(fontFamily: 'Poppins'),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => ss(() => selectedUnit = v ?? 'pcs'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(context);
                await _addItem(
                  nameController.text.trim(),
                  quantity,
                  selectedUnit,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: const Text(
                  'Add Item',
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
      ),
    );
  }

  void _showEditItemDialog(Map<String, dynamic> subItem) {
    final nameController = TextEditingController(text: subItem['subItemName']);
    int quantity = (subItem['quantity'] as num?)?.toInt() ?? 1;
    String selectedUnit = subItem['unit'] ?? 'pcs';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, ss) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
                  'Edit Item',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 18),
                ),
              ],
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Item Name',
                  labelStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textSecond,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.inventory_2,
                    color: AppColors.accentBlue,
                    size: 18,
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.numbers,
                      color: AppColors.accentBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Quantity',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: widget.r.getFontSize(13),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const Spacer(),
                    _QuantityStepper(
                      value: quantity,
                      onChanged: (v) => ss(() => quantity = v),
                      r: widget.r,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.straighten,
                      color: AppColors.accentBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Unit',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: widget.r.getFontSize(13),
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      value: _unitOptions.contains(selectedUnit)
                          ? selectedUnit
                          : 'pcs',
                      underline: const SizedBox(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textPrimary,
                      ),
                      items: _unitOptions
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(
                                u,
                                style: const TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => ss(() => selectedUnit = v ?? 'pcs'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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
                Navigator.pop(context);
                await _updateItem(
                  subItem['_id'],
                  nameController.text.trim(),
                  quantity,
                  selectedUnit,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: const Text(
                  'Update',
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
      ),
    );
  }

  Future<void> _addItem(String name, int quantity, String unit) async {
    try {
      final response = await _orderService.addSubItemToOrder(
        projectId: widget.projectId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Item added successfully');
        await _refreshCurrentOrder();
      } else {
        ToastHelper.showError('Failed to add item');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  Future<void> _updateItem(
    String subItemId,
    String name,
    int quantity,
    String unit,
  ) async {
    try {
      final response = await _orderService.updateSubItem(
        projectId: widget.projectId,
        unitId: '',
        subItemId: subItemId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Item updated successfully');
        await _refreshCurrentOrder();
      } else {
        ToastHelper.showError('Failed to update item');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  Future<void> _deleteItem(String subItemId) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Item',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to delete this item?',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
              Navigator.pop(context);
              try {
                final success = await _orderService.deleteSubItem(
                  projectId: widget.projectId,
                  unitId: '',
                  subItemId: subItemId,
                );
                if (success) {
                  ToastHelper.showSuccess('Item deleted');
                  await _refreshCurrentOrder();
                } else {
                  ToastHelper.showError('Failed to delete');
                }
              } catch (e) {
                ToastHelper.showError('Error: $e');
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
            ),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.white, fontFamily: 'Poppins'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.r;
    final subItems = (_currentOrder?['subItems'] as List?) ?? [];

    return _sectionCard(
      r: r,
      icon: Icons.shopping_cart,
      title: 'Current Order',
      trailing: Row(
        children: [
          GestureDetector(
            onTap: widget.onViewFromSite,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.25),
                ),
              ),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: const Icon(
                      Icons.view_list,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 4),
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: Text(
                      'View Site',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _showCreateOrderDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Create',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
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
      children: [
        if (_isLoading)
          const Center(
            child: CircularProgressIndicator(color: AppColors.accentBlue),
          )
        else if (subItems.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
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
                      Icons.shopping_cart_outlined,
                      size: r.getIconSize(40),
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'No Current Order',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Tap "Create" to add items',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          if (_currentOrder?['orderMaterialNumber'] != null)
            Container(
              margin: EdgeInsets.only(bottom: r.getSpacing(10)),
              padding: EdgeInsets.symmetric(
                horizontal: r.getSpacing(10),
                vertical: r.getSpacing(6),
              ),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Text(
                'Order ID: ${_currentOrder!['orderMaterialNumber']}',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ...subItems.map<Widget>((subItem) {
            return Container(
              margin: EdgeInsets.only(bottom: r.getSpacing(10)),
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.accentBlue,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subItem['subItemName'] ?? 'Unknown Item',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: r.getFontSize(13),
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Ref: ${subItem['refId'] ?? 'N/A'}',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(11),
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.getSpacing(8),
                      vertical: r.getSpacing(4),
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${subItem['quantity'] ?? 0} ${subItem['unit'] ?? ''}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert,
                      color: AppColors.textSecond,
                      size: 18,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.edit,
                              size: 16,
                              color: AppColors.accentBlue,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Edit',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(
                              Icons.delete,
                              size: 16,
                              color: Color(0xFFEF4444),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: r.getFontSize(13),
                                color: const Color(0xFFEF4444),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'edit') _showEditItemDialog(subItem);
                      if (value == 'delete') _deleteItem(subItem['_id']);
                    },
                  ),
                ],
              ),
            );
          }).toList(),
          SizedBox(height: r.getSpacing(12)),
          GestureDetector(
            onTap: widget.onSubmitOrder,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.send, color: Colors.white, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Submit Order',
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
        ],
      ],
    );
  }
}

// ─── Quantity Stepper ─────────────────────────────────────────────────────────

class _QuantityStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final ResponsiveHelper r;

  const _QuantityStepper({
    required this.value,
    required this.onChanged,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: value > 1 ? () => onChanged(value - 1) : null,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: value > 1
                  ? AppColors.accentBlue.withOpacity(0.1)
                  : AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: value > 1
                    ? AppColors.accentBlue.withOpacity(0.3)
                    : AppColors.borderColor.withOpacity(0.15),
              ),
            ),
            child: Icon(
              Icons.remove,
              size: 16,
              color: value > 1 ? AppColors.accentBlue : AppColors.textMuted,
            ),
          ),
        ),
        Container(
          width: 44,
          alignment: Alignment.center,
          child: Text(
            '$value',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(15),
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => onChanged(value + 1),
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: const Icon(Icons.add, size: 16, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

// ─── Ordered Items Section ────────────────────────────────────────────────────

class _OrderedItemsSection extends StatelessWidget {
  final ResponsiveHelper r;
  final List<dynamic> orderedItems;
  final String projectId;
  final String organizationId;
  final Future<void> Function() onRefresh;
  final bool hasAccess;

  const _OrderedItemsSection({
    Key? key,
    required this.r,
    required this.orderedItems,
    required this.projectId,
    required this.organizationId,
    required this.onRefresh,
    required this.hasAccess,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> items = List<Map<String, dynamic>>.from(
      orderedItems,
    );
    items.sort((a, b) {
      final aDate =
          DateTime.tryParse(a['createdAt'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bDate =
          DateTime.tryParse(b['createdAt'] ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });

    return _sectionCard(
      r: r,
      icon: Icons.receipt_long,
      title: 'Export Orders',
      children: [
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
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
                      Icons.receipt_long_outlined,
                      size: r.getIconSize(40),
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'No Orders Found',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Submit orders to see them here',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...items
              .map(
                (order) => _OrderItemCard(
                  r: r,
                  order: order,
                  projectId: projectId,
                  organizationId: organizationId,
                  onRefresh: onRefresh,
                  hasAccess: hasAccess,
                ),
              )
              .toList(),
      ],
    );
  }
}

// ─── Order Item Card ──────────────────────────────────────────────────────────

class _OrderItemCard extends StatelessWidget {
  final ResponsiveHelper r;
  final Map<String, dynamic> order;
  final String projectId;
  final String organizationId;
  final Future<void> Function() onRefresh;
  final bool hasAccess;

  const _OrderItemCard({
    Key? key,
    required this.r,
    required this.order,
    required this.projectId,
    required this.organizationId,
    required this.onRefresh,
    required this.hasAccess,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final orderNumber = order['orderMaterialNumber'] ?? 'N/A';
    final orderId = order['_id'] ?? '';
    final isSyncWithProcurement = order['isSyncWithProcurement'] ?? false;
    final hasPdf =
        order['pdfLink'] is List && (order['pdfLink'] as List).isNotEmpty;
    final pdfUrl = hasPdf ? order['pdfLink'][0]['url'] : null;

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(14)),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(r.getSpacing(14)),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.receipt_long,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        orderNumber,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Material Order',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.getSpacing(8),
                    vertical: r.getSpacing(4),
                  ),
                  decoration: BoxDecoration(
                    color: isSyncWithProcurement
                        ? const Color(0xFF10B981).withOpacity(0.1)
                        : const Color(0xFFF59E0B).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    isSyncWithProcurement ? 'Sent' : 'Pending',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w600,
                      color: isSyncWithProcurement
                          ? const Color(0xFF10B981)
                          : const Color(0xFFF59E0B),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
          Padding(
            padding: EdgeInsets.all(r.getSpacing(12)),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _actionBtn(
                        context,
                        icon: Icons.visibility_outlined,
                        label: 'View',
                        onTap: () => _viewOrder(context, orderId),
                        outlined: true,
                      ),
                    ),
                    SizedBox(width: r.getSpacing(8)),
                    Expanded(
                      child: _actionBtn(
                        context,
                        icon: Icons.picture_as_pdf_outlined,
                        label: hasPdf ? 'PDF Ready' : 'Generate PDF',
                        onTap: hasPdf
                            ? null
                            : () => _generatePdf(context, orderId),
                        outlined: true,
                        color: const Color(0xFFEF4444),
                        disabled: hasPdf,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: r.getSpacing(8)),
                Row(
                  children: [
                    Expanded(
                      child: _actionBtn(
                        context,
                        icon: Icons.download_outlined,
                        label: 'Download PDF',
                        onTap: hasPdf
                            ? () async {
                                await launchUrl(
                                  Uri.parse(pdfUrl),
                                  mode: LaunchMode.externalApplication,
                                );
                              }
                            : null,
                        outlined: true,
                        color: AppColors.accentBlue,
                        disabled: !hasPdf,
                      ),
                    ),
                    SizedBox(width: r.getSpacing(8)),
                    if (!isSyncWithProcurement && hasAccess)
                      Expanded(
                        child: _actionBtn(
                          context,
                          icon: Icons.send_outlined,
                          label: 'Send',
                          onTap: () => _sendToProcurement(context, orderId),
                          outlined: false,
                        ),
                      )
                    else
                      Expanded(
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  color: Color(0xFF10B981),
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Sent',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(12),
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF10B981),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
    required bool outlined,
    Color? color,
    bool disabled = false,
  }) {
    final effectiveColor = disabled
        ? AppColors.textMuted
        : (color ?? AppColors.accentBlue);

    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        height: 38,
        decoration: BoxDecoration(
          gradient: (!outlined && !disabled) ? AppColors.gradient : null,
          color: disabled
              ? AppColors.bgItem
              : outlined
              ? Colors.white
              : null,
          borderRadius: BorderRadius.circular(10),
          border: outlined
              ? Border.all(
                  color: disabled
                      ? AppColors.borderColor.withOpacity(0.1)
                      : effectiveColor.withOpacity(0.3),
                )
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: (!outlined && !disabled) ? Colors.white : effectiveColor,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(11),
                fontWeight: FontWeight.w600,
                color: (!outlined && !disabled) ? Colors.white : effectiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generatePdf(BuildContext context, String orderId) async {
    try {
      final service = OrderMaterialService(ApiService.dio);
      ToastHelper.showSuccess('Generating PDF...');
      final response = await service.generateOrderPdf(
        projectId: projectId,
        organizationId: organizationId,
        orderItemId: orderId,
      );
      if (response.isNotEmpty) {
        ToastHelper.showSuccess('PDF generated successfully');
        onRefresh();
      } else {
        ToastHelper.showError('Failed to generate PDF');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  // In _OrderItemCard
  Future<void> _sendToProcurement(BuildContext context, String orderId) async {
    final result = await showSendToProcurementDialog(context, organizationId);
    if (result == null) return;

    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await orderService.sendToProcurement(
        projectId: projectId,
        orderItemId: orderId,
        organizationId: organizationId,
        priority: result['priority'] as String,
        vendorId: result['vendorId'] as String?, // ← pass vendor if selected
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order sent to procurement successfully');
        await onRefresh();
      } else {
        ToastHelper.showError('Failed to send to procurement');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  Future<Map<String, dynamic>?> showSendToProcurementDialog(
    BuildContext context,
    String organizationId,
  ) async {
    final vendorResponse = await AccountsService.getAllVendors(
      organizationId: organizationId,
    );
    final List<dynamic> vendors = vendorResponse.success
        ? (vendorResponse.data?['vendors'] ?? [])
        : [];

    final priorities = [
      {'label': 'Speed', 'color': Colors.red},
      {'label': 'Cost Efficient', 'color': Colors.orange},
      {'label': 'Quality', 'color': Colors.blue},
      {'label': 'General', 'color': Colors.grey},
    ];

    String? selectedPriority;
    Map<String, dynamic>? selectedVendor;

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, ss) {
          final bool canSend =
              selectedPriority != null || selectedVendor != null;

          return Dialog(
            backgroundColor: AppColors.bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 40,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Header ──
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Send to Procurement',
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

                // ── Scrollable Content ──
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── SECTION 1: Priority Tag ──
                        Row(
                          children: const [
                            Icon(
                              Icons.label_outline,
                              size: 15,
                              color: AppColors.accentBlue,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '1. PRIORITY TAG',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...priorities.map((p) {
                          final isSelected = selectedPriority == p['label'];
                          return GestureDetector(
                            onTap: () => ss(
                              () => selectedPriority = p['label'] as String,
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.accentBlue.withOpacity(0.08)
                                    : AppColors.bgItem,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.accentBlue.withOpacity(0.4)
                                      : AppColors.borderColor.withOpacity(0.15),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: p['color'] as Color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      p['label'] as String,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: isSelected
                                            ? AppColors.accentBlue
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.chevron_right,
                                    size: 18,
                                    color: isSelected
                                        ? AppColors.accentBlue
                                        : AppColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),

                        const SizedBox(height: 16),
                        const Divider(color: AppColors.bgItem),
                        const SizedBox(height: 12),

                        // ── SECTION 2: Direct Select Vendor ──
                        Row(
                          children: const [
                            Icon(
                              Icons.storefront_outlined,
                              size: 15,
                              color: AppColors.accentBlue,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '2. DIRECT SELECT',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'All Shops',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (vendors.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: const Center(
                              child: Text(
                                'No vendors available',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        else
                          ...vendors.map((v) {
                            final vendor = v as Map<String, dynamic>;
                            final vendorId = vendor['_id']?.toString() ?? '';
                            final vendorName = (vendor['firstName'] ?? '')
                                .toString()
                                .toUpperCase();
                            final shopName =
                                vendor['shopDisplayName']?.toString() ??
                                vendor['shopName']?.toString() ??
                                'Untitled Shop';
                            final phone =
                                vendor['phone']?['mobile']?.toString() ?? '';
                            final isSelected =
                                selectedVendor?['_id'] == vendorId;

                            return GestureDetector(
                              onTap: () => ss(() => selectedVendor = vendor),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.accentBlue.withOpacity(0.06)
                                      : AppColors.bgItem,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.accentBlue.withOpacity(0.4)
                                        : AppColors.borderColor.withOpacity(
                                            0.15,
                                          ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        gradient: isSelected
                                            ? AppColors.gradient
                                            : null,
                                        color: isSelected
                                            ? null
                                            : AppColors.accentBlue.withOpacity(
                                                0.1,
                                              ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.storefront,
                                          size: 18,
                                          color: AppColors.accentBlue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            vendorName,
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: isSelected
                                                  ? AppColors.accentBlue
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            shopName,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          if (phone.isNotEmpty)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                top: 4,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.bgCard,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: AppColors.borderColor
                                                      .withOpacity(0.2),
                                                ),
                                              ),
                                              child: Text(
                                                phone,
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontSize: 11,
                                                  color: AppColors.textSecond,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.accentBlue,
                                        size: 18,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                      ],
                    ),
                  ),
                ),

                // ── Actions ──
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(16),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: AppColors.borderColor.withOpacity(0.1),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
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
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: !canSend
                            ? null
                            : () => Navigator.pop(ctx, {
                                'priority': selectedPriority,
                                'vendorId': selectedVendor?['_id']?.toString(),
                                'vendorName': selectedVendor?['firstName']
                                    ?.toString(),
                              }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: canSend ? AppColors.gradient : null,
                            color: canSend ? null : AppColors.bgItem,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Send',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: canSend
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _viewOrder(BuildContext context, String orderId) async {
    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await orderService.getSingleOrderedItem(
        projectId: projectId,
        orderItemId: orderId,
      );
      if (response['ok'] == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailPage(
              orderData: response['data'],
              organizationId: organizationId,
              projectId: projectId,
            ),
          ),
        );
      } else {
        ToastHelper.showError('Failed to load order details');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  ORDER DETAIL PAGE
// ═══════════════════════════════════════════════════════════════════════════════

// class OrderDetailPage extends StatelessWidget {
//   final Map<String, dynamic> orderData;
//   final String organizationId;
//   final String projectId;

//   const OrderDetailPage({
//     Key? key,
//     required this.orderData,
//     required this.organizationId,
//     required this.projectId,
//   }) : super(key: key);

//   // Add this method to OrderDetailPage
//   Future<String?> _showPriorityDialog(BuildContext context) async {
//     final priorities = [
//       {'label': 'Speed', 'color': Colors.red},
//       {'label': 'Cost Efficient', 'color': Colors.orange},
//       {'label': 'Quality', 'color': Colors.blue},
//       {'label': 'General', 'color': Colors.grey},
//     ];

//     return showDialog<String>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: AppColors.bgCard,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         titlePadding: EdgeInsets.zero,
//         title: Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: const BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Select Priority',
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
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: priorities.map((p) {
//             return ListTile(
//               onTap: () => Navigator.pop(ctx, p['label'] as String),
//               leading: Container(
//                 width: 12,
//                 height: 12,
//                 decoration: BoxDecoration(
//                   color: p['color'] as Color,
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               title: Text(
//                 p['label'] as String,
//                 style: const TextStyle(
//                   fontFamily: 'Poppins',
//                   fontWeight: FontWeight.w500,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               trailing: const Icon(
//                 Icons.chevron_right,
//                 color: AppColors.textMuted,
//               ),
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }

//   // Update _sendToProcurement in OrderDetailPage

//   Future<void> _sendToProcurement(BuildContext context, String orderId) async {
//     final result = await showSendToProcurementDialog(context, organizationId);
//     if (result == null) return;

//     try {
//       final orderService = OrderMaterialService(ApiService.dio);
//       final response = await orderService.sendToProcurement(
//         projectId: projectId,
//         orderItemId: orderId,
//         organizationId: organizationId,
//         priority: result['priority'] as String,
//         vendorId: result['vendorId'] as String?, // ← pass vendor if selected
//       );
//       if (response['ok'] == true) {
//         ToastHelper.showSuccess('Order sent to procurement successfully');
//         //await onRefresh();
//       } else {
//         ToastHelper.showError('Failed to send to procurement');
//       }
//     } catch (e) {
//       ToastHelper.showError('Error: $e');
//     }
//   }

//   Future<Map<String, dynamic>?> showSendToProcurementDialog(
//     BuildContext context,
//     String organizationId,
//   ) async {
//     // ── Step 1: fetch vendors ──
//     final vendorResponse = await AccountsService.getAllVendors(
//       organizationId: organizationId,
//     );
//     final List<dynamic> vendors = vendorResponse.success
//         ? (vendorResponse.data?['vendors'] ?? [])
//         : [];

//     final priorities = [
//       {'label': 'Speed', 'color': Colors.red},
//       {'label': 'Cost Efficient', 'color': Colors.orange},
//       {'label': 'Quality', 'color': Colors.blue},
//       {'label': 'General', 'color': Colors.grey},
//     ];

//     String? selectedPriority;
//     Map<String, dynamic>? selectedVendor;

//     return showDialog<Map<String, dynamic>>(
//       context: context,
//       builder: (ctx) => StatefulBuilder(
//         builder: (context, ss) => AlertDialog(
//           backgroundColor: AppColors.bgCard,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           titlePadding: EdgeInsets.zero,
//           title: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: const BoxDecoration(
//               gradient: AppColors.gradient,
//               borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Send to Procurement',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 GestureDetector(
//                   onTap: () => Navigator.pop(ctx),
//                   child: const Icon(Icons.close, color: Colors.white, size: 18),
//                 ),
//               ],
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // ── SECTION 1: Priority Tag ──
//                 Row(
//                   children: [
//                     const Icon(
//                       Icons.label_outline,
//                       size: 15,
//                       color: AppColors.accentBlue,
//                     ),
//                     const SizedBox(width: 6),
//                     const Text(
//                       '1. PRIORITY TAG',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textMuted,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),
//                 ...priorities.map((p) {
//                   final isSelected = selectedPriority == p['label'];
//                   return GestureDetector(
//                     onTap: () =>
//                         ss(() => selectedPriority = p['label'] as String),
//                     child: Container(
//                       margin: const EdgeInsets.only(bottom: 8),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 14,
//                         vertical: 12,
//                       ),
//                       decoration: BoxDecoration(
//                         color: isSelected
//                             ? AppColors.accentBlue.withOpacity(0.08)
//                             : AppColors.bgItem,
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(
//                           color: isSelected
//                               ? AppColors.accentBlue.withOpacity(0.4)
//                               : AppColors.borderColor.withOpacity(0.15),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             width: 10,
//                             height: 10,
//                             decoration: BoxDecoration(
//                               color: p['color'] as Color,
//                               shape: BoxShape.circle,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               p['label'] as String,
//                               style: TextStyle(
//                                 fontFamily: 'Poppins',
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 13,
//                                 color: isSelected
//                                     ? AppColors.accentBlue
//                                     : AppColors.textPrimary,
//                               ),
//                             ),
//                           ),
//                           Icon(
//                             isSelected
//                                 ? Icons.check_circle_rounded
//                                 : Icons.chevron_right,
//                             size: 18,
//                             color: isSelected
//                                 ? AppColors.accentBlue
//                                 : AppColors.textMuted,
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 }).toList(),

//                 const SizedBox(height: 16),
//                 const Divider(color: AppColors.bgItem),
//                 const SizedBox(height: 12),

//                 // ── SECTION 2: Direct Select Vendor ──
//                 Row(
//                   children: [
//                     const Icon(
//                       Icons.storefront_outlined,
//                       size: 15,
//                       color: AppColors.accentBlue,
//                     ),
//                     const SizedBox(width: 6),
//                     const Text(
//                       '2. DIRECT SELECT',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         fontWeight: FontWeight.w700,
//                         color: AppColors.textMuted,
//                         letterSpacing: 0.5,
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 const Text(
//                   'All Shops',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 15,
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 if (vendors.isEmpty)
//                   Container(
//                     padding: const EdgeInsets.symmetric(vertical: 20),
//                     child: const Center(
//                       child: Text(
//                         'No vendors available',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: AppColors.textMuted,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ),
//                   )
//                 else
//                   ...vendors.map((v) {
//                     final vendor = v as Map<String, dynamic>;
//                     final vendorId = vendor['_id']?.toString() ?? '';
//                     final vendorName = (vendor['firstName'] ?? '')
//                         .toString()
//                         .toUpperCase();
//                     final shopName =
//                         vendor['shopDisplayName']?.toString() ??
//                         vendor['shopName']?.toString() ??
//                         'Untitled Shop';
//                     final phone = vendor['phone']?['mobile']?.toString() ?? '';
//                     final isSelected = selectedVendor?['_id'] == vendorId;

//                     return GestureDetector(
//                       onTap: () => ss(() => selectedVendor = vendor),
//                       child: Container(
//                         margin: const EdgeInsets.only(bottom: 10),
//                         padding: const EdgeInsets.all(12),
//                         decoration: BoxDecoration(
//                           color: isSelected
//                               ? AppColors.accentBlue.withOpacity(0.06)
//                               : AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(
//                             color: isSelected
//                                 ? AppColors.accentBlue.withOpacity(0.4)
//                                 : AppColors.borderColor.withOpacity(0.15),
//                           ),
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 36,
//                               height: 36,
//                               decoration: BoxDecoration(
//                                 gradient: isSelected
//                                     ? AppColors.gradient
//                                     : null,
//                                 color: isSelected
//                                     ? null
//                                     : AppColors.accentBlue.withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               child: const Center(
//                                 child: Icon(
//                                   Icons.storefront,
//                                   size: 18,
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     vendorName,
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: 13,
//                                       color: isSelected
//                                           ? AppColors.accentBlue
//                                           : AppColors.textPrimary,
//                                     ),
//                                   ),
//                                   Text(
//                                     shopName,
//                                     style: const TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: 11,
//                                       color: AppColors.textMuted,
//                                     ),
//                                   ),
//                                   if (phone.isNotEmpty)
//                                     Container(
//                                       margin: const EdgeInsets.only(top: 4),
//                                       padding: const EdgeInsets.symmetric(
//                                         horizontal: 8,
//                                         vertical: 2,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: AppColors.bgCard
//                                         borderRadius: BorderRadius.circular(6),
//                                         border: Border.all(
//                                           color: AppColors.borderColor
//                                               .withOpacity(0.2),
//                                         ),
//                                       ),
//                                       child: Text(
//                                         phone,
//                                         style: const TextStyle(
//                                           fontFamily: 'Poppins',
//                                           fontSize: 11,
//                                           color: AppColors.textSecond,
//                                         ),
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                             ),
//                             if (isSelected)
//                               const Icon(
//                                 Icons.check_circle_rounded,
//                                 color: AppColors.accentBlue,
//                                 size: 18,
//                               ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(ctx),
//               child: const Text(
//                 'Cancel',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   color: AppColors.textSecond,
//                 ),
//               ),
//             ),
//             GestureDetector(
//               onTap: selectedPriority == null
//                   ? null
//                   : () => Navigator.pop(ctx, {
//                       'priority': selectedPriority,
//                       'vendorId': selectedVendor?['_id']?.toString(),
//                       'vendorName': selectedVendor?['firstName']?.toString(),
//                     }),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: selectedPriority != null
//                       ? AppColors.gradient
//                       : null,
//                   color: selectedPriority == null ? AppColors.bgItem : null,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Text(
//                   'Send',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontWeight: FontWeight.w600,
//                     color: selectedPriority != null
//                         ? Colors.white
//                         : AppColors.textMuted,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _openPdf(String? url) async {
//     if (url == null || url.isEmpty) {
//       ToastHelper.showError('PDF not available');
//       return;
//     }
//     await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     final Map<String, dynamic> shopDetails = orderData['shopDetails'] is Map
//         ? Map<String, dynamic>.from(orderData['shopDetails'])
//         : {};
//     final Map<String, dynamic> deliveryDetails =
//         orderData['deliveryLocationDetails'] is Map
//         ? Map<String, dynamic>.from(orderData['deliveryLocationDetails'])
//         : {};

//     // FIX: Collect subItems from ALL possible structures.
//     // The API may return them directly under 'subItems', under
//     // 'selectedUnits[].subItems', or both. We flatten all sources.
//     final List<dynamic> subItems = _extractSubItems(orderData);

//     final List? pdfList = orderData['pdfLink'] is List
//         ? orderData['pdfLink'] as List
//         : null;
//     final pdfLink = (pdfList != null && pdfList.isNotEmpty) ? pdfList[0] : null;
//     final bool isSyncWithProcurement =
//         orderData['isSyncWithProcurement'] == true;
//     final bool isPublicOrder = orderData['isPublicOrder'] == true;
//     final String? orderId = orderData['_id']?.toString();

//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: AppBar(
//         backgroundColor: AppColors.bgItem,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
//           onPressed: () => Navigator.pop(context),
//         ),
//         titleSpacing: 0,
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Order Details',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(17),
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//             Text(
//               orderData['orderMaterialNumber']?.toString() ?? 'N/A',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(11),
//                 color: AppColors.textMuted,
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 12),
//             child: isSyncWithProcurement
//                 ? Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 12,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF10B981).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: const Color(0xFF10B981).withOpacity(0.3),
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         const Icon(
//                           Icons.check_circle_rounded,
//                           size: 14,
//                           color: Color(0xFF10B981),
//                         ),
//                         const SizedBox(width: 4),
//                         Text(
//                           'Sent',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: r.getFontSize(12),
//                             fontWeight: FontWeight.w600,
//                             color: const Color(0xFF10B981),
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : GestureDetector(
//                     onTap: orderId != null
//                         ? () => _sendToProcurement(context, orderId)
//                         : null,
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 6,
//                       ),
//                       decoration: const BoxDecoration(
//                         gradient: AppColors.gradient,
//                         borderRadius: BorderRadius.all(Radius.circular(20)),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Icon(
//                             Icons.send_rounded,
//                             size: 13,
//                             color: Colors.white,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             'Send',
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: r.getFontSize(12),
//                               fontWeight: FontWeight.w600,
//                               color: Colors.white,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: EdgeInsets.all(r.getSpacing(16)),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             if (isPublicOrder) ...[
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: AppColors.accentBlue.withOpacity(0.08),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: AppColors.accentBlue.withOpacity(0.2),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(
//                       Icons.public_rounded,
//                       size: 16,
//                       color: AppColors.accentBlue,
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       'This is a Public Order',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: r.getFontSize(13),
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.accentBlue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: r.getSpacing(14)),
//             ],
//             _sectionCard(
//               r: r,
//               icon: Icons.storefront,
//               title: 'Shop Details',
//               children: [
//                 _kvRow(
//                   'Shop Name',
//                   shopDetails['shopName']?.toString() ?? 'N/A',
//                   r,
//                 ),
//                 _kvRow(
//                   'Contact',
//                   shopDetails['contactPerson']?.toString() ?? 'N/A',
//                   r,
//                 ),
//                 _kvRow(
//                   'Phone',
//                   shopDetails['phoneNumber']?.toString() ?? 'N/A',
//                   r,
//                 ),
//                 _kvRow(
//                   'Address',
//                   shopDetails['address']?.toString() ?? 'N/A',
//                   r,
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(14)),
//             _sectionCard(
//               r: r,
//               icon: Icons.local_shipping,
//               title: 'Delivery Location',
//               children: [
//                 _kvRow(
//                   'Site Name',
//                   deliveryDetails['siteName']?.toString() ?? 'N/A',
//                   r,
//                 ),
//                 _kvRow(
//                   'Supervisor',
//                   deliveryDetails['siteSupervisor']?.toString() ?? 'N/A',
//                   r,
//                 ),
//                 _kvRow(
//                   'Phone',
//                   deliveryDetails['phoneNumber']?.toString() ?? 'N/A',
//                   r,
//                 ),
//                 _kvRow(
//                   'Address',
//                   deliveryDetails['address']?.toString() ?? 'N/A',
//                   r,
//                 ),
//               ],
//             ),
//             SizedBox(height: r.getSpacing(14)),
//             _buildImagesSection(r, context),
//             SizedBox(height: r.getSpacing(14)),
//             _sectionCard(
//               r: r,
//               icon: Icons.picture_as_pdf,
//               title: 'PDF Document',
//               children: pdfLink != null
//                   ? [
//                       Container(
//                         padding: EdgeInsets.all(r.getSpacing(12)),
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(10),
//                           border: Border.all(
//                             color: AppColors.borderColor.withOpacity(0.15),
//                           ),
//                         ),
//                         child: Row(
//                           children: [
//                             Container(
//                               width: 40,
//                               height: 40,
//                               decoration: BoxDecoration(
//                                 color: const Color(0xFFEF4444).withOpacity(0.1),
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                               child: const Center(
//                                 child: Icon(
//                                   Icons.picture_as_pdf_rounded,
//                                   color: Color(0xFFEF4444),
//                                   size: 20,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'Order PDF',
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontWeight: FontWeight.w600,
//                                       fontSize: r.getFontSize(13),
//                                       color: AppColors.textPrimary,
//                                     ),
//                                   ),
//                                   Text(
//                                     'Tap icon to view or download',
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontSize: r.getFontSize(11),
//                                       color: AppColors.textMuted,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             GestureDetector(
//                               onTap: () => _openPdf(pdfLink['url']?.toString()),
//                               child: ShaderMask(
//                                 shaderCallback: (b) =>
//                                     AppColors.gradient.createShader(b),
//                                 child: const Icon(
//                                   Icons.open_in_new_rounded,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             GestureDetector(
//                               onTap: () => _openPdf(pdfLink['url']?.toString()),
//                               child: ShaderMask(
//                                 shaderCallback: (b) =>
//                                     AppColors.gradient.createShader(b),
//                                 child: const Icon(
//                                   Icons.download_rounded,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ]
//                   : [
//                       Container(
//                         width: double.infinity,
//                         padding: EdgeInsets.symmetric(
//                           vertical: r.getSpacing(24),
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Center(
//                           child: Column(
//                             children: [
//                               ShaderMask(
//                                 shaderCallback: (b) =>
//                                     AppColors.gradient.createShader(b),
//                                 child: Icon(
//                                   Icons.picture_as_pdf_outlined,
//                                   size: r.getIconSize(36),
//                                   color: Colors.white,
//                                 ),
//                               ),
//                               SizedBox(height: r.getSpacing(6)),
//                               Text(
//                                 'No PDF generated',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: r.getFontSize(12),
//                                   color: AppColors.textMuted,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//             ),
//             SizedBox(height: r.getSpacing(14)),

//             // FIX: Materials section — uses flattened subItems list
//             _sectionCard(
//               r: r,
//               icon: Icons.inventory_2,
//               title: 'Materials',
//               children: subItems.isNotEmpty
//                   ? subItems.asMap().entries.map<Widget>((entry) {
//                       final item = entry.value;
//                       final isLast = entry.key == subItems.length - 1;
//                       return Column(
//                         children: [
//                           Padding(
//                             padding: EdgeInsets.symmetric(
//                               vertical: r.getSpacing(10),
//                             ),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   width: 36,
//                                   height: 36,
//                                   decoration: BoxDecoration(
//                                     color: AppColors.accentBlue.withOpacity(
//                                       0.1,
//                                     ),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Center(
//                                     child: Text(
//                                       '${entry.key + 1}',
//                                       style: TextStyle(
//                                         fontFamily: 'Poppins',
//                                         fontSize: r.getFontSize(13),
//                                         fontWeight: FontWeight.w700,
//                                         color: AppColors.accentBlue,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         item['subItemName']?.toString() ??
//                                             'Unknown',
//                                         style: TextStyle(
//                                           fontFamily: 'Poppins',
//                                           fontWeight: FontWeight.w600,
//                                           fontSize: r.getFontSize(13),
//                                           color: AppColors.textPrimary,
//                                         ),
//                                       ),
//                                       Text(
//                                         'Ref: ${item['refId'] ?? 'N/A'}',
//                                         style: TextStyle(
//                                           fontFamily: 'Poppins',
//                                           color: AppColors.textMuted,
//                                           fontSize: r.getFontSize(11),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Container(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: r.getSpacing(10),
//                                     vertical: r.getSpacing(4),
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: const Color(
//                                       0xFF10B981,
//                                     ).withOpacity(0.1),
//                                     borderRadius: BorderRadius.circular(20),
//                                     border: Border.all(
//                                       color: const Color(
//                                         0xFF10B981,
//                                       ).withOpacity(0.25),
//                                     ),
//                                   ),
//                                   child: Text(
//                                     '${item['quantity'] ?? 0} ${item['unit'] ?? ''}',
//                                     style: TextStyle(
//                                       fontFamily: 'Poppins',
//                                       fontWeight: FontWeight.w700,
//                                       fontSize: r.getFontSize(12),
//                                       color: const Color(0xFF10B981),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           if (!isLast)
//                             Container(
//                               height: 1,
//                               color: AppColors.borderColor.withOpacity(0.1),
//                             ),
//                         ],
//                       );
//                     }).toList()
//                   : [
//                       Container(
//                         width: double.infinity,
//                         padding: EdgeInsets.symmetric(
//                           vertical: r.getSpacing(24),
//                         ),
//                         decoration: BoxDecoration(
//                           color: AppColors.bgItem,
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Center(
//                           child: Column(
//                             children: [
//                               ShaderMask(
//                                 shaderCallback: (b) =>
//                                     AppColors.gradient.createShader(b),
//                                 child: Icon(
//                                   Icons.inventory_2_outlined,
//                                   size: r.getIconSize(36),
//                                   color: Colors.white,
//                                 ),
//                               ),
//                               SizedBox(height: r.getSpacing(6)),
//                               Text(
//                                 'No materials added',
//                                 style: TextStyle(
//                                   fontFamily: 'Poppins',
//                                   fontSize: r.getFontSize(12),
//                                   color: AppColors.textMuted,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//             ),
//             const SizedBox(height: 40),
//           ],
//         ),
//       ),
//     );
//   }

//   /// Extracts sub-items from all possible API response shapes:
//   /// 1. Top-level `subItems` list
//   /// 2. Nested inside `selectedUnits[].subItems`
//   /// Both sources are merged and de-duplicated by `_id`.
//   List<dynamic> _extractSubItems(Map<String, dynamic> data) {
//     final seen = <String>{};
//     final result = <dynamic>[];

//     void addItem(dynamic item) {
//       if (item is! Map) return;
//       final id = item['_id']?.toString() ?? '';
//       if (id.isEmpty || seen.add(id)) {
//         result.add(item);
//       }
//     }

//     // Source 1: top-level subItems
//     if (data['subItems'] is List) {
//       for (final item in data['subItems'] as List) {
//         addItem(item);
//       }
//     }

//     // Source 2: selectedUnits[].subItems
//     if (data['selectedUnits'] is List) {
//       for (final unit in data['selectedUnits'] as List) {
//         if (unit is Map && unit['subItems'] is List) {
//           for (final item in unit['subItems'] as List) {
//             addItem(item);
//           }
//         }
//       }
//     }

//     return result;
//   }

//   Widget _buildImagesSection(ResponsiveHelper r, BuildContext context) {
//     final List images = orderData['images'] is List
//         ? orderData['images'] as List
//         : [];
//     return _sectionCard(
//       r: r,
//       icon: Icons.photo_library,
//       title: 'Images',
//       children: images.isNotEmpty
//           ? [
//               Wrap(
//                 spacing: r.getSpacing(8),
//                 runSpacing: r.getSpacing(8),
//                 children: images.asMap().entries.map<Widget>((entry) {
//                   final index = entry.key;
//                   final image = entry.value;
//                   return GestureDetector(
//                     onTap: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => ImageGalleryViewer(
//                           imageUrls: images
//                               .map((img) => img['url'].toString())
//                               .toList(),
//                           initialIndex: index,
//                         ),
//                       ),
//                     ),
//                     child: ClipRRect(
//                       borderRadius: BorderRadius.circular(10),
//                       child: Container(
//                         width: 80,
//                         height: 80,
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             color: AppColors.borderColor.withOpacity(0.2),
//                           ),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Image.network(
//                           image['url'].toString(),
//                           fit: BoxFit.cover,
//                         ),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//               ),
//             ]
//           : [
//               Container(
//                 width: double.infinity,
//                 padding: EdgeInsets.symmetric(vertical: r.getSpacing(24)),
//                 decoration: BoxDecoration(
//                   color: AppColors.bgItem,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Center(
//                   child: Column(
//                     children: [
//                       ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         child: Icon(
//                           Icons.photo_library_outlined,
//                           size: r.getIconSize(36),
//                           color: Colors.white,
//                         ),
//                       ),
//                       SizedBox(height: r.getSpacing(6)),
//                       Text(
//                         'No images uploaded',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textMuted,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//     );
//   }
// }
// ═══════════════════════════════════════════════════════════════════════════════
//  ORDER DETAIL PAGE
// ═══════════════════════════════════════════════════════════════════════════════

class OrderDetailPage extends StatefulWidget {
  final Map<String, dynamic> orderData;
  final String organizationId;
  final String projectId;

  const OrderDetailPage({
    Key? key,
    required this.orderData,
    required this.organizationId,
    required this.projectId,
  }) : super(key: key);

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late Map<String, dynamic> _orderData;
  late OrderMaterialService _orderService;

  // ── unit options shared across dialogs ────────────────────────────────────
  static const _unitOptions = [
    'pcs',
    'kg',
    'g',
    'ton',
    'm',
    'cm',
    'mm',
    'ft',
    'inch',
    'sqm',
    'sqft',
    'ltr',
    'ml',
    'box',
    'roll',
    'bag',
    'set',
    'pair',
  ];

  @override
  void initState() {
    super.initState();
    _orderData = widget.orderData;
    _orderService = OrderMaterialService(ApiService.dio);
  }

  // ── Find unitId for a subItem from selectedUnits ──────────────────────────
  String _getUnitId(Map<String, dynamic> subItem) {
    if (_orderData['selectedUnits'] is List) {
      for (final unit in _orderData['selectedUnits'] as List) {
        if (unit is Map && unit['subItems'] is List) {
          for (final item in unit['subItems'] as List) {
            if (item['_id'] == subItem['_id']) {
              return unit['_id']?.toString() ?? '';
            }
          }
        }
      }
    }
    return '';
  }

  // ── Update local state without re-fetching ────────────────────────────────
  void _updateSubItemInData(
    String subItemId,
    String name,
    int quantity,
    String unit,
  ) {
    Map<String, dynamic> updated(Map<String, dynamic> item) => {
      ...item,
      'subItemName': name,
      'quantity': quantity,
      'unit': unit,
    };

    if (_orderData['subItems'] is List) {
      final items = (_orderData['subItems'] as List).map((item) {
        return (item is Map && item['_id'] == subItemId)
            ? updated(Map<String, dynamic>.from(item))
            : item;
      }).toList();
      _orderData = {..._orderData, 'subItems': items};
    }

    if (_orderData['selectedUnits'] is List) {
      final units = (_orderData['selectedUnits'] as List).map((unit) {
        if (unit is Map && unit['subItems'] is List) {
          final subItems = (unit['subItems'] as List).map((item) {
            return (item is Map && item['_id'] == subItemId)
                ? updated(Map<String, dynamic>.from(item))
                : item;
          }).toList();
          return {...Map<String, dynamic>.from(unit), 'subItems': subItems};
        }
        return unit;
      }).toList();
      _orderData = {..._orderData, 'selectedUnits': units};
    }
  }

  // ── Edit sub-item dialog (uses API 122) ───────────────────────────────────
  void _showEditSubItemDialog(Map<String, dynamic> subItem) {
    final nameController = TextEditingController(
      text: subItem['subItemName']?.toString() ?? '',
    );
    int quantity = (subItem['quantity'] as num?)?.toInt() ?? 1;
    String selectedUnit = subItem['unit']?.toString() ?? 'pcs';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, ss) => AlertDialog(
          backgroundColor: AppColors.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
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
                  'Edit Material',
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
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  labelText: 'Item Name',
                  labelStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textSecond,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.inventory_2,
                    color: AppColors.accentBlue,
                    size: 18,
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // ── Quantity ──
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.numbers,
                      color: AppColors.accentBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Quantity',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: quantity > 1
                              ? () => ss(() => quantity--)
                              : null,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: quantity > 1
                                  ? AppColors.accentBlue.withOpacity(0.1)
                                  : AppColors.bgItem,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: quantity > 1
                                    ? AppColors.accentBlue.withOpacity(0.3)
                                    : AppColors.borderColor.withOpacity(0.15),
                              ),
                            ),
                            child: Icon(
                              Icons.remove,
                              size: 16,
                              color: quantity > 1
                                  ? AppColors.accentBlue
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                        Container(
                          width: 44,
                          alignment: Alignment.center,
                          child: Text(
                            '$quantity',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => ss(() => quantity++),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              gradient: AppColors.gradient,
                              borderRadius: BorderRadius.all(
                                Radius.circular(8),
                              ),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // ── Unit ──
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.straighten,
                      color: AppColors.accentBlue,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Unit',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecond,
                      ),
                    ),
                    const Spacer(),
                    DropdownButton<String>(
                      value: _unitOptions.contains(selectedUnit)
                          ? selectedUnit
                          : 'pcs',
                      underline: const SizedBox(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textPrimary,
                      ),
                      items: _unitOptions
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(
                                u,
                                style: const TextStyle(fontFamily: 'Poppins'),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => ss(() => selectedUnit = v ?? 'pcs'),
                    ),
                  ],
                ),
              ),
            ],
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
                Navigator.pop(ctx);
                await _updateSubItem(
                  subItem,
                  nameController.text.trim(),
                  quantity,
                  selectedUnit,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
                child: const Text(
                  'Update',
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
      ),
    );
  }

  // ── API 122: update sub-item in submitted order ───────────────────────────
  Future<void> _updateSubItem(
    Map<String, dynamic> subItem,
    String name,
    int quantity,
    String unit,
  ) async {
    try {
      final orderId = _orderData['_id']?.toString() ?? '';
      final subItemId = subItem['_id']?.toString() ?? '';

      final response = await _orderService.updateSubItemInOrderHistory(
        projectId: widget.projectId,
        orderItemId: orderId,
        subItemId: subItemId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Item updated');
        setState(() => _updateSubItemInData(subItemId, name, quantity, unit));
      } else {
        ToastHelper.showError('Failed to update item');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  Future<Map<String, dynamic>?> showSendToProcurementDialog(
    BuildContext context,
    String organizationId,
  ) async {
    final vendorResponse = await AccountsService.getAllVendors(
      organizationId: organizationId,
    );
    final List<dynamic> vendors = vendorResponse.success
        ? (vendorResponse.data?['vendors'] ?? [])
        : [];

    final priorities = [
      {'label': 'Speed', 'color': Colors.red},
      {'label': 'Cost Efficient', 'color': Colors.orange},
      {'label': 'Quality', 'color': Colors.blue},
      {'label': 'General', 'color': Colors.grey},
    ];

    String? selectedPriority;
    Map<String, dynamic>? selectedVendor;

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, ss) {
          final bool canSend =
              selectedPriority != null || selectedVendor != null;

          return Dialog(
            backgroundColor: AppColors.bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 40,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Header ──
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Send to Procurement',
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

                // ── Scrollable Content ──
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── SECTION 1: Priority Tag ──
                        Row(
                          children: const [
                            Icon(
                              Icons.label_outline,
                              size: 15,
                              color: AppColors.accentBlue,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '1. PRIORITY TAG',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...priorities.map((p) {
                          final isSelected = selectedPriority == p['label'];
                          return GestureDetector(
                            onTap: () => ss(
                              () => selectedPriority = p['label'] as String,
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.accentBlue.withOpacity(0.08)
                                    : AppColors.bgItem,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.accentBlue.withOpacity(0.4)
                                      : AppColors.borderColor.withOpacity(0.15),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: p['color'] as Color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      p['label'] as String,
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                        color: isSelected
                                            ? AppColors.accentBlue
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.chevron_right,
                                    size: 18,
                                    color: isSelected
                                        ? AppColors.accentBlue
                                        : AppColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),

                        const SizedBox(height: 16),
                        const Divider(color: AppColors.bgItem),
                        const SizedBox(height: 12),

                        // ── SECTION 2: Direct Select Vendor ──
                        Row(
                          children: const [
                            Icon(
                              Icons.storefront_outlined,
                              size: 15,
                              color: AppColors.accentBlue,
                            ),
                            SizedBox(width: 6),
                            Text(
                              '2. DIRECT SELECT',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'All Shops',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (vendors.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: const Center(
                              child: Text(
                                'No vendors available',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          )
                        else
                          ...vendors.map((v) {
                            final vendor = v as Map<String, dynamic>;
                            final vendorId = vendor['_id']?.toString() ?? '';
                            final vendorName = (vendor['firstName'] ?? '')
                                .toString()
                                .toUpperCase();
                            final shopName =
                                vendor['shopDisplayName']?.toString() ??
                                vendor['shopName']?.toString() ??
                                'Untitled Shop';
                            final phone =
                                vendor['phone']?['mobile']?.toString() ?? '';
                            final isSelected =
                                selectedVendor?['_id'] == vendorId;

                            return GestureDetector(
                              onTap: () => ss(() => selectedVendor = vendor),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.accentBlue.withOpacity(0.06)
                                      : AppColors.bgItem,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.accentBlue.withOpacity(0.4)
                                        : AppColors.borderColor.withOpacity(
                                            0.15,
                                          ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        gradient: isSelected
                                            ? AppColors.gradient
                                            : null,
                                        color: isSelected
                                            ? null
                                            : AppColors.accentBlue.withOpacity(
                                                0.1,
                                              ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Center(
                                        child: Icon(
                                          Icons.storefront,
                                          size: 18,
                                          color: AppColors.accentBlue,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            vendorName,
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: isSelected
                                                  ? AppColors.accentBlue
                                                  : AppColors.textPrimary,
                                            ),
                                          ),
                                          Text(
                                            shopName,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          if (phone.isNotEmpty)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                top: 4,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.bgCard,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: AppColors.borderColor
                                                      .withOpacity(0.2),
                                                ),
                                              ),
                                              child: Text(
                                                phone,
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontSize: 11,
                                                  color: AppColors.textSecond,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        color: AppColors.accentBlue,
                                        size: 18,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                      ],
                    ),
                  ),
                ),

                // ── Actions ──
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(16),
                    ),
                    border: Border(
                      top: BorderSide(
                        color: AppColors.borderColor.withOpacity(0.1),
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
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
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: !canSend
                            ? null
                            : () => Navigator.pop(ctx, {
                                'priority': selectedPriority,
                                'vendorId': selectedVendor?['_id']?.toString(),
                                'vendorName': selectedVendor?['firstName']
                                    ?.toString(),
                              }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: canSend ? AppColors.gradient : null,
                            color: canSend ? null : AppColors.bgItem,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Send',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              color: canSend
                                  ? Colors.white
                                  : AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Send to procurement (shows priority + vendor dialog) ──────────────────
  Future<void> _sendToProcurement(BuildContext context, String orderId) async {
    final result = await showSendToProcurementDialog(
      context,
      widget.organizationId,
    );
    if (result == null) return;
    try {
      final response = await _orderService.sendToProcurement(
        projectId: widget.projectId,
        orderItemId: orderId,
        organizationId: widget.organizationId,
        priority: result['priority'] as String,
        vendorId: result['vendorId'] as String?,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order sent to procurement successfully');
        // ── update local flag so appbar switches to "Sent" ──
        setState(() {
          _orderData = {..._orderData, 'isSyncWithProcurement': true};
        });
      } else {
        ToastHelper.showError('Failed to send to procurement');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  // ── Send to bills (API 126) ───────────────────────────────────────────────
  Future<void> _sendToBills(BuildContext context, String orderId) async {
    final confirm = await showDialog<bool>(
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
                'Send to Bills',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'Are you sure you want to send this order to the billing module?',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textSecond,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: const Text(
                'Confirm',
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

    if (confirm != true) return;

    try {
      final response = await _orderService.sendToBills(
        projectId: widget.projectId,
        orderItemId: orderId,
        organizationId: widget.organizationId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order sent to billing module');
        setState(() {
          _orderData = {..._orderData, 'isSyncWithBills': true};
        });
      } else {
        ToastHelper.showError('Failed to send to bills');
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  Future<void> _openPdf(String? url) async {
    if (url == null || url.isEmpty) {
      ToastHelper.showError('PDF not available');
      return;
    }
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  List<dynamic> _extractSubItems(Map<String, dynamic> data) {
    final seen = <String>{};
    final result = <dynamic>[];
    void addItem(dynamic item) {
      if (item is! Map) return;
      final id = item['_id']?.toString() ?? '';
      if (id.isEmpty || seen.add(id)) result.add(item);
    }

    if (data['subItems'] is List) {
      for (final item in data['subItems'] as List) addItem(item);
    }
    if (data['selectedUnits'] is List) {
      for (final unit in data['selectedUnits'] as List) {
        if (unit is Map && unit['subItems'] is List) {
          for (final item in unit['subItems'] as List) addItem(item);
        }
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    final shopDetails = _orderData['shopDetails'] is Map
        ? Map<String, dynamic>.from(_orderData['shopDetails'])
        : <String, dynamic>{};
    final deliveryDetails = _orderData['deliveryLocationDetails'] is Map
        ? Map<String, dynamic>.from(_orderData['deliveryLocationDetails'])
        : <String, dynamic>{};
    final subItems = _extractSubItems(_orderData);
    final pdfList = _orderData['pdfLink'] is List
        ? _orderData['pdfLink'] as List
        : null;
    final pdfLink = (pdfList != null && pdfList.isNotEmpty) ? pdfList[0] : null;
    final bool isSyncWithProcurement =
        _orderData['isSyncWithProcurement'] == true;
    final bool isSyncWithBills = _orderData['isSyncWithBills'] == true;
    final bool isPublicOrder = _orderData['isPublicOrder'] == true;
    final String? orderId = _orderData['_id']?.toString();

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Details',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(17),
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              _orderData['orderMaterialNumber']?.toString() ?? 'N/A',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(11),
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        // ── AppBar actions: Send to Procurement + Send to Bills ──
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: isSyncWithProcurement
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 13,
                          color: Color(0xFF10B981),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sent',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                  )
                : GestureDetector(
                    onTap: orderId != null
                        ? () => _sendToProcurement(context, orderId)
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.send_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Procure',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(11),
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPublicOrder) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.accentBlue.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.public_rounded,
                      size: 16,
                      color: AppColors.accentBlue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'This is a Public Order',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.getSpacing(14)),
            ],
            _sectionCard(
              r: r,
              icon: Icons.storefront,
              title: 'Shop Details',
              children: [
                _kvRow(
                  'Shop Name',
                  shopDetails['shopName']?.toString() ?? 'N/A',
                  r,
                ),
                _kvRow(
                  'Contact',
                  shopDetails['contactPerson']?.toString() ?? 'N/A',
                  r,
                ),
                _kvRow(
                  'Phone',
                  shopDetails['phoneNumber']?.toString() ?? 'N/A',
                  r,
                ),
                _kvRow(
                  'Address',
                  shopDetails['address']?.toString() ?? 'N/A',
                  r,
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(14)),
            _sectionCard(
              r: r,
              icon: Icons.local_shipping,
              title: 'Delivery Location',
              children: [
                _kvRow(
                  'Site Name',
                  deliveryDetails['siteName']?.toString() ?? 'N/A',
                  r,
                ),
                _kvRow(
                  'Supervisor',
                  deliveryDetails['siteSupervisor']?.toString() ?? 'N/A',
                  r,
                ),
                _kvRow(
                  'Phone',
                  deliveryDetails['phoneNumber']?.toString() ?? 'N/A',
                  r,
                ),
                _kvRow(
                  'Address',
                  deliveryDetails['address']?.toString() ?? 'N/A',
                  r,
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(14)),
            _buildImagesSection(r, context),
            SizedBox(height: r.getSpacing(14)),
            // ── PDF section ──
            _sectionCard(
              r: r,
              icon: Icons.picture_as_pdf,
              title: 'PDF Document',
              children: pdfLink != null
                  ? [
                      Container(
                        padding: EdgeInsets.all(r.getSpacing(12)),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF4444).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.picture_as_pdf_rounded,
                                  color: Color(0xFFEF4444),
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Order PDF',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      fontSize: r.getFontSize(13),
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Tap icon to view or download',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: r.getFontSize(11),
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _openPdf(pdfLink['url']?.toString()),
                              child: ShaderMask(
                                shaderCallback: (b) =>
                                    AppColors.gradient.createShader(b),
                                child: const Icon(
                                  Icons.open_in_new_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GestureDetector(
                              onTap: () => _openPdf(pdfLink['url']?.toString()),
                              child: ShaderMask(
                                shaderCallback: (b) =>
                                    AppColors.gradient.createShader(b),
                                child: const Icon(
                                  Icons.download_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]
                  : [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: r.getSpacing(24),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              ShaderMask(
                                shaderCallback: (b) =>
                                    AppColors.gradient.createShader(b),
                                child: Icon(
                                  Icons.picture_as_pdf_outlined,
                                  size: r.getIconSize(36),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: r.getSpacing(6)),
                              Text(
                                'No PDF generated',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(12),
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
            ),
            SizedBox(height: r.getSpacing(14)),

            // ── Materials section with edit button ──
            _sectionCard(
              r: r,
              icon: Icons.inventory_2,
              title: 'Materials',
              children: subItems.isNotEmpty
                  ? subItems.asMap().entries.map<Widget>((entry) {
                      final item = entry.value as Map<String, dynamic>;
                      final isLast = entry.key == subItems.length - 1;
                      return Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: r.getSpacing(10),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.accentBlue.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${entry.key + 1}',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: r.getFontSize(13),
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accentBlue,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['subItemName']?.toString() ??
                                            'Unknown',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          fontWeight: FontWeight.w600,
                                          fontSize: r.getFontSize(13),
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        'Ref: ${item['refId'] ?? 'N/A'}',
                                        style: TextStyle(
                                          fontFamily: 'Poppins',
                                          color: AppColors.textMuted,
                                          fontSize: r.getFontSize(11),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: r.getSpacing(10),
                                    vertical: r.getSpacing(4),
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF10B981,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: const Color(
                                        0xFF10B981,
                                      ).withOpacity(0.25),
                                    ),
                                  ),
                                  child: Text(
                                    '${item['quantity'] ?? 0} ${item['unit'] ?? ''}',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w700,
                                      fontSize: r.getFontSize(12),
                                      color: const Color(0xFF10B981),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // ── Edit button ──
                                GestureDetector(
                                  onTap: () => _showEditSubItemDialog(item),
                                  child: ShaderMask(
                                    shaderCallback: (b) =>
                                        AppColors.gradient.createShader(b),
                                    child: const Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!isLast)
                            Container(
                              height: 1,
                              color: AppColors.borderColor.withOpacity(0.1),
                            ),
                        ],
                      );
                    }).toList()
                  : [
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          vertical: r.getSpacing(24),
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              ShaderMask(
                                shaderCallback: (b) =>
                                    AppColors.gradient.createShader(b),
                                child: Icon(
                                  Icons.inventory_2_outlined,
                                  size: r.getIconSize(36),
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: r.getSpacing(6)),
                              Text(
                                'No materials added',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(12),
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildImagesSection(ResponsiveHelper r, BuildContext context) {
    final List images = _orderData['images'] is List
        ? _orderData['images'] as List
        : [];
    return _sectionCard(
      r: r,
      icon: Icons.photo_library,
      title: 'Images',
      children: images.isNotEmpty
          ? [
              Wrap(
                spacing: r.getSpacing(8),
                runSpacing: r.getSpacing(8),
                children: images.asMap().entries.map<Widget>((entry) {
                  final index = entry.key;
                  final image = entry.value;
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ImageGalleryViewer(
                          imageUrls: images
                              .map((img) => img['url'].toString())
                              .toList(),
                          initialIndex: index,
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.2),
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Image.network(
                          image['url'].toString(),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ]
          : [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: r.getSpacing(24)),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: Icon(
                          Icons.photo_library_outlined,
                          size: r.getIconSize(36),
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: r.getSpacing(6)),
                      Text(
                        'No images uploaded',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
    );
  }
}
