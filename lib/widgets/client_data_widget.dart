// // import 'package:flutter/material.dart';
// // import 'package:vertical_living/models/room_item.dart';
// // import 'package:vertical_living/services/project/requirement_form_service.dart';
// // import 'package:vertical_living/services/core/api_service_auth.dart';
// // import 'package:vertical_living/utils/responsive_helper.dart';
// // import 'package:vertical_living/utils/toast_helper.dart';
// // import 'package:vertical_living/utils/error_helper.dart';

// // class ClientDataWidget extends StatefulWidget {
// //   final String projectId;
// //   final String organizationId;
// //   final String? token;
// //   final ClientData? initialData;
// //   final Function(ClientData) onDataUpdated;

// //   const ClientDataWidget({
// //     Key? key,
// //     required this.projectId,
// //     required this.organizationId,
// //     this.token,
// //     this.initialData,
// //     required this.onDataUpdated,
// //   }) : super(key: key);

// //   @override
// //   State<ClientDataWidget> createState() => _ClientDataWidgetState();
// // }

// // class _ClientDataWidgetState extends State<ClientDataWidget> {
// //   late TextEditingController _nameController;
// //   late TextEditingController _emailController;
// //   late TextEditingController _whatsappController;
// //   late TextEditingController _locationController;
// //   bool _isLoading = false;
// //   List<Map<String, dynamic>> _projectClients = [];

// //   bool get _isEditableNow => widget.initialData == null;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _nameController =
// //         TextEditingController(text: widget.initialData?.clientName ?? '');
// //     _emailController =
// //         TextEditingController(text: widget.initialData?.email ?? '');
// //     _whatsappController =
// //         TextEditingController(text: widget.initialData?.whatsapp ?? '');
// //     _locationController =
// //         TextEditingController(text: widget.initialData?.location ?? '');
// //     _loadProjectClients();
// //   }

// //   @override
// //   void didUpdateWidget(ClientDataWidget oldWidget) {
// //     super.didUpdateWidget(oldWidget);
// //     if (oldWidget.initialData != widget.initialData) {
// //       _nameController.text = widget.initialData?.clientName ?? '';
// //       _emailController.text = widget.initialData?.email ?? '';
// //       _whatsappController.text = widget.initialData?.whatsapp ?? '';
// //       _locationController.text = widget.initialData?.location ?? '';
// //     }
// //   }

// //   Future<void> _loadProjectClients() async {
// //     try {
// //       final response = await ApiService().getClientsByProject(
// //         orgId: widget.organizationId,
// //         projectId: widget.projectId,
// //       );
// //       if (response.success && response.data != null && mounted) {
// //         setState(() => _projectClients = List<Map<String, dynamic>>.from(response.data!));

// //         // Auto-populate fields if client data exists and fields are empty
// //         if (_projectClients.isNotEmpty && _nameController.text.isEmpty) {
// //           final client = _projectClients.first;
// //           _nameController.text = client['clientName'] ?? client['name'] ?? '';
// //           _emailController.text = client['email'] ?? '';
// //           _whatsappController.text = client['phoneNo'] ?? client['whatsapp'] ?? '';
// //           _locationController.text = client['address'] ?? client['location'] ?? '';
// //         }
// //       }
// //     } catch (e) {
// //       // Silent fail for client loading - not critical
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _nameController.dispose();
// //     _emailController.dispose();
// //     _whatsappController.dispose();
// //     _locationController.dispose();
// //     super.dispose();
// //   }

// //   Future<void> _saveClientData() async {
// //     if (!_validateInputs()) return;

// //     if (widget.token == null) {
// //       ToastHelper.showError('Unable to save data. Please refresh the page and try again.');
// //       return;
// //     }

// //     setState(() => _isLoading = true);

// //     try {
// //       final clientData = ClientData(
// //         clientName: _nameController.text.trim(),
// //         email: _emailController.text.trim(),
// //         whatsapp: _whatsappController.text.trim(),
// //         location: _locationController.text.trim(),
// //       );

// //       final response = await RequirementFormService.updateClientData(
// //         projectId: widget.projectId,
// //         token: widget.token!,
// //         clientData: clientData.toMap(),
// //       );

// //       if (response.success) {
// //         // Force refresh of parent data
// //         widget.onDataUpdated(clientData);
// //         ToastHelper.showSuccess('Client information saved successfully');

// //         // Refresh the project clients list to show updated data
// //         await _loadProjectClients();
// //       } else {
// //         final errorMessage = ErrorHelper.getClientRequirementsError(response.message, response.statusCode);
// //         ToastHelper.showError(errorMessage);
// //       }
// //     } catch (e) {
// //       final errorMessage = ErrorHelper.getClientRequirementsError(e.toString(), null);
// //       ToastHelper.showError(errorMessage);
// //     } finally {
// //       if (mounted) setState(() => _isLoading = false);
// //     }
// //   }

// //   bool _validateInputs() {
// //     if (_nameController.text.trim().isEmpty) {
// //       ToastHelper.showError('Please enter client name');
// //       return false;
// //     }
// //     if (_emailController.text.trim().isEmpty) {
// //       ToastHelper.showError('Please enter email address');
// //       return false;
// //     }
// //     if (!_isValidEmail(_emailController.text.trim())) {
// //       ToastHelper.showError('Please enter a valid email address');
// //       return false;
// //     }
// //     if (_whatsappController.text.trim().isEmpty) {
// //       ToastHelper.showError('Please enter WhatsApp number');
// //       return false;
// //     }
// //     if (_locationController.text.trim().isEmpty) {
// //       ToastHelper.showError('Please enter location');
// //       return false;
// //     }
// //     return true;
// //   }

// //   bool _isValidEmail(String email) {
// //     return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);
// //     final hasClientData = _nameController.text.trim().isNotEmpty;

// //     return Container(
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(12),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(0.05),
// //             blurRadius: 4,
// //             offset: const Offset(0, 2),
// //           ),
// //         ],
// //       ),
// //       padding: EdgeInsets.all(responsive.getSpacing(16)),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(
// //                 Icons.person,
// //                 color: const Color(0xFF2563EB),
// //                 size: responsive.getIconSize(24),
// //               ),
// //               SizedBox(width: responsive.getSpacing(12)),
// //               Expanded(
// //                 child: Text(
// //                   'Client Information',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(16),
// //                     fontWeight: FontWeight.w700,
// //                     color: const Color(0xFF1F2937),
// //                   ),
// //                 ),
// //               ),
// //               if (_isEditableNow)
// //                 ElevatedButton.icon(
// //                   onPressed: _isLoading ? null : _saveClientData,
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF10B981),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                   ),
// //                   icon: _isLoading
// //                       ? SizedBox(
// //                     width: responsive.getIconSize(16),
// //                     height: responsive.getIconSize(16),
// //                     child: const CircularProgressIndicator(
// //                       strokeWidth: 2,
// //                       color: Colors.white,
// //                     ),
// //                   )
// //                       : Icon(Icons.save, size: responsive.getIconSize(18)),
// //                   label: Text(
// //                     _isLoading ? 'Saving...' : 'Save',
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(14),
// //                       fontWeight: FontWeight.w600,
// //                       color: Colors.white,
// //                     ),
// //                   ),
// //                 ),
// //             ],
// //           ),
// //           SizedBox(height: responsive.getSpacing(20)),

// //           // status banner
// //           Container(
// //             padding: EdgeInsets.all(responsive.getSpacing(12)),
// //             decoration: BoxDecoration(
// //               color: hasClientData ? const Color(0xFFECFDF5) : const Color(0xFFFEF3C7),
// //               borderRadius: BorderRadius.circular(8),
// //               border: Border.all(
// //                 color: hasClientData ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A),
// //               ),
// //             ),
// //             child: Row(
// //               children: [
// //                 Icon(
// //                   hasClientData ? Icons.check_circle : Icons.info,
// //                   color: hasClientData ? const Color(0xFF059669) : const Color(0xFFD97706),
// //                   size: responsive.getIconSize(20),
// //                 ),
// //                 SizedBox(width: responsive.getSpacing(8)),
// //                 Expanded(
// //                   child: Text(
// //                     _isEditableNow
// //                         ? 'Client details can be edited'
// //                         : 'Client details are read-only in this view',
// //                     style: TextStyle(
// //                       fontSize: responsive.getFontSize(14),
// //                       fontWeight: FontWeight.w500,
// //                       color: hasClientData ? const Color(0xFF059669) : const Color(0xFFD97706),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           SizedBox(height: responsive.getSpacing(20)),

// //           if (_projectClients.isNotEmpty) ...[
// //             _buildProjectClientsSection(responsive),
// //             SizedBox(height: responsive.getSpacing(20)),
// //           ],

// //           _buildInputField(
// //             controller: _nameController,
// //             label: 'Client Name *',
// //             icon: Icons.person_outline,
// //             responsive: responsive,
// //             hintText: _projectClients.isNotEmpty
// //                 ? (_projectClients.first['clientName'] ??
// //                 _projectClients.first['name'] ??
// //                 'Enter client full name')
// //                 : 'Enter client full name',
// //           ),
// //           SizedBox(height: responsive.getSpacing(16)),

// //           _buildInputField(
// //             controller: _emailController,
// //             label: 'Email Address *',
// //             icon: Icons.email_outlined,
// //             keyboardType: TextInputType.emailAddress,
// //             responsive: responsive,
// //             hintText: _projectClients.isNotEmpty
// //                 ? (_projectClients.first['email'] ??
// //                 'Enter client email address')
// //                 : 'Enter client email address',
// //           ),
// //           SizedBox(height: responsive.getSpacing(16)),

// //           _buildInputField(
// //             controller: _whatsappController,
// //             label: 'WhatsApp Number *',
// //             icon: Icons.phone_outlined,
// //             keyboardType: TextInputType.phone,
// //             responsive: responsive,
// //             hintText: _projectClients.isNotEmpty
// //                 ? (_projectClients.first['phoneNo'] ??
// //                 _projectClients.first['whatsapp'] ??
// //                 'Enter WhatsApp number with country code')
// //                 : 'Enter WhatsApp number with country code',
// //           ),
// //           SizedBox(height: responsive.getSpacing(16)),

// //           _buildInputField(
// //             controller: _locationController,
// //             label: 'Location/Address *',
// //             icon: Icons.location_on_outlined,
// //             maxLines: 3,
// //             responsive: responsive,
// //             hintText: _projectClients.isNotEmpty
// //                 ? (_projectClients.first['address'] ??
// //                 _projectClients.first['location'] ??
// //                 'Enter complete address with city and state')
// //                 : 'Enter complete address with city and state',
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildInputField({
// //     required TextEditingController controller,
// //     required String label,
// //     required IconData icon,
// //     required ResponsiveHelper responsive,
// //     TextInputType? keyboardType,
// //     int maxLines = 1,
// //     String? hintText,
// //   }) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Text(
// //           label,
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(14),
// //             fontWeight: FontWeight.w600,
// //             color: const Color(0xFF374151),
// //           ),
// //         ),
// //         SizedBox(height: responsive.getSpacing(8)),
// //         TextField(
// //           controller: controller,
// //           keyboardType: keyboardType,
// //           maxLines: maxLines,
// //           enabled: _isEditableNow,
// //           decoration: InputDecoration(
// //             prefixIcon: Icon(
// //               icon,
// //               color: _isEditableNow
// //                   ? const Color(0xFF6B7280)
// //                   : const Color(0xFF9CA3AF),
// //               size: responsive.getIconSize(20),
// //             ),
// //             hintText: hintText ?? 'Enter $label',
// //             border: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
// //             ),
// //             enabledBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
// //             ),
// //             focusedBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide:
// //               const BorderSide(color: Color(0xFF2563EB), width: 2),
// //             ),
// //             disabledBorder: OutlineInputBorder(
// //               borderRadius: BorderRadius.circular(8),
// //               borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
// //             ),
// //             filled: true,
// //             fillColor:
// //             _isEditableNow ? Colors.white : const Color(0xFFF9FAFB),
// //             contentPadding: EdgeInsets.symmetric(
// //               horizontal: responsive.getSpacing(12),
// //               vertical: responsive.getSpacing(12),
// //             ),
// //           ),
// //           style: TextStyle(
// //             fontSize: responsive.getFontSize(14),
// //             color: _isEditableNow
// //                 ? const Color(0xFF1F2937)
// //                 : const Color(0xFF6B7280),
// //           ),
// //         ),
// //       ],
// //     );
// //   }

// //   Widget _buildProjectClientsSection(ResponsiveHelper responsive) {
// //     return Container(
// //       padding: EdgeInsets.all(responsive.getSpacing(12)),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF0F9FF),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFBAE6FD)),
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(Icons.people,
// //                   color: const Color(0xFF0284C7),
// //                   size: responsive.getIconSize(20)),
// //               SizedBox(width: responsive.getSpacing(8)),
// //               Text(
// //                 'Assigned Clients (${_projectClients.length})',
// //                 style: TextStyle(
// //                   fontSize: responsive.getFontSize(14),
// //                   fontWeight: FontWeight.w600,
// //                   color: const Color(0xFF0284C7),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           SizedBox(height: responsive.getSpacing(12)),
// //           ..._projectClients.take(3).map((client) {
// //             final name =
// //                 client['clientName'] ?? client['name'] ?? 'Unknown Client';
// //             return Padding(
// //               padding: EdgeInsets.only(bottom: responsive.getSpacing(8)),
// //               child: Row(
// //                 children: [
// //                   Container(
// //                     width: responsive.getIconContainerSize(32),
// //                     height: responsive.getIconContainerSize(32),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFF0284C7),
// //                       borderRadius: BorderRadius.circular(16),
// //                     ),
// //                     child: Center(
// //                       child: Text(
// //                         name[0].toUpperCase(),
// //                         style: TextStyle(
// //                           fontSize: responsive.getFontSize(12),
// //                           fontWeight: FontWeight.w600,
// //                           color: Colors.white,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                   SizedBox(width: responsive.getSpacing(8)),
// //                   Expanded(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(
// //                           name,
// //                           style: TextStyle(
// //                             fontSize: responsive.getFontSize(12),
// //                             fontWeight: FontWeight.w500,
// //                             color: const Color(0xFF0284C7),
// //                           ),
// //                         ),
// //                         if (client['email'] != null)
// //                           Text(
// //                             client['email'],
// //                             style: TextStyle(
// //                               fontSize: responsive.getFontSize(10),
// //                               color: const Color(0xFF0369A1),
// //                             ),
// //                           ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             );
// //           }).toList(),
// //           if (_projectClients.length > 3)
// //             Text(
// //               '+${_projectClients.length - 3} more clients',
// //               style: TextStyle(
// //                 fontSize: responsive.getFontSize(12),
// //                 color: const Color(0xFF0369A1),
// //                 fontStyle: FontStyle.italic,
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:vertical_living/models/room_item.dart';
// import 'package:vertical_living/services/project/requirement_form_service.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/utils/error_helper.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// class ClientDataWidget extends StatefulWidget {
//   final String projectId;
//   final String organizationId;
//   final String? token;
//   final ClientData? initialData;
//   final Function(ClientData) onDataUpdated;

//   const ClientDataWidget({
//     Key? key,
//     required this.projectId,
//     required this.organizationId,
//     this.token,
//     this.initialData,
//     required this.onDataUpdated,
//   }) : super(key: key);

//   @override
//   State<ClientDataWidget> createState() => _ClientDataWidgetState();
// }

// class _ClientDataWidgetState extends State<ClientDataWidget> {
//   late TextEditingController _nameController;
//   late TextEditingController _emailController;
//   late TextEditingController _whatsappController;
//   late TextEditingController _locationController;

//   bool _isLoading = false;

//   // Edit mode: true when no data exists (new entry) OR user tapped Edit
//   bool _isEditMode = false;

//   List<Map<String, dynamic>> _projectClients = [];

//   bool get _hasExistingData =>
//       widget.initialData != null &&
//       (widget.initialData!.clientName?.isNotEmpty ?? false);

//   @override
//   void initState() {
//     super.initState();
//     _nameController = TextEditingController(
//       text: widget.initialData?.clientName ?? '',
//     );
//     _emailController = TextEditingController(
//       text: widget.initialData?.email ?? '',
//     );
//     _whatsappController = TextEditingController(
//       text: widget.initialData?.whatsapp ?? '',
//     );
//     _locationController = TextEditingController(
//       text: widget.initialData?.location ?? '',
//     );

//     // Auto-enter edit mode if no data yet
//     _isEditMode = !_hasExistingData;

//     _loadProjectClients();
//   }

//   @override
//   void didUpdateWidget(ClientDataWidget oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     if (oldWidget.initialData != widget.initialData) {
//       _nameController.text = widget.initialData?.clientName ?? '';
//       _emailController.text = widget.initialData?.email ?? '';
//       _whatsappController.text = widget.initialData?.whatsapp ?? '';
//       _locationController.text = widget.initialData?.location ?? '';
//       // After save, exit edit mode
//       if (mounted) setState(() => _isEditMode = false);
//     }
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _whatsappController.dispose();
//     _locationController.dispose();
//     super.dispose();
//   }

//   // ── Load project clients ──────────────────────────────────────────────────

//   Future<void> _loadProjectClients() async {
//     try {
//       final response = await ApiService().getClientsByProject(
//         orgId: widget.organizationId,
//         projectId: widget.projectId,
//       );
//       print('🔍 getClientsByProject data type: ${response.data.runtimeType}');
//       print('🔍 getClientsByProject data: ${response.data}');
//       if (!mounted) return; // ← already have this
//       if (response.success && response.data != null) {
//         final clients = List<Map<String, dynamic>>.from(response.data!);

//         // ── KEY FIX: only setState if data actually changed ──
//         // Calling setState unconditionally after async causes a rebuild
//         // that steals focus from any active text field
//         if (clients.toString() != _projectClients.toString()) {
//           setState(() => _projectClients = clients);
//         }

//         // Only auto-populate if ALL fields are empty (first load only)
//         if (clients.isNotEmpty &&
//             _nameController.text.isEmpty &&
//             _emailController.text.isEmpty) {
//           final client = clients.first;
//           // Use controller.value to avoid triggering listeners
//           _nameController.value = _nameController.value.copyWith(
//             text: client['clientName'] ?? client['name'] ?? '',
//           );
//           _emailController.value = _emailController.value.copyWith(
//             text: client['email'] ?? '',
//           );
//           _whatsappController.value = _whatsappController.value.copyWith(
//             text: client['phoneNo'] ?? client['whatsapp'] ?? '',
//           );
//           _locationController.value = _locationController.value.copyWith(
//             text: client['address'] ?? client['location'] ?? '',
//           );
//         }
//       }
//     } catch (_) {}
//   }
//   // ── Cancel edit ───────────────────────────────────────────────────────────

//   void _cancelEdit() {
//     // Restore original values
//     _nameController.text = widget.initialData?.clientName ?? '';
//     _emailController.text = widget.initialData?.email ?? '';
//     _whatsappController.text = widget.initialData?.whatsapp ?? '';
//     _locationController.text = widget.initialData?.location ?? '';
//     setState(() => _isEditMode = false);
//   }

//   // ── Save ──────────────────────────────────────────────────────────────────

//   Future<void> _saveClientData() async {
//     if (!_validateInputs()) return;
//     setState(() => _isLoading = true);

//     try {
//       final clientData = ClientData(
//         clientName: _nameController.text.trim(),
//         email: _emailController.text.trim(),
//         whatsapp: _whatsappController.text.trim(),
//         location: _locationController.text.trim(),
//       );

//       ApiResponse<Map<String, dynamic>> response;

//       if (_hasExistingData) {
//         // ── Use new direct update endpoint (no token required) ──
//         response = await RequirementFormService.updateClientInfo(
//           projectId: widget.projectId,
//           clientData: clientData.toMap(),
//         );
//       } else {
//         // ── First-time save via share token ──
//         if (widget.token == null) {
//           ToastHelper.showError(
//             'Unable to save. Please refresh the page and try again.',
//           );
//           setState(() => _isLoading = false);
//           return;
//         }
//         response = await RequirementFormService.updateClientData(
//           projectId: widget.projectId,
//           token: widget.token!,
//           clientData: clientData.toMap(),
//         );
//       }

//       if (response.success) {
//         widget.onDataUpdated(clientData);
//         ToastHelper.showSuccess('Client information saved successfully');
//         if (mounted) setState(() => _isEditMode = false);
//         await _loadProjectClients();
//       } else {
//         final msg = ErrorHelper.getClientRequirementsError(
//           response.message,
//           response.statusCode,
//         );
//         ToastHelper.showError(msg);
//       }
//     } catch (e) {
//       ToastHelper.showError(
//         ErrorHelper.getClientRequirementsError(e.toString(), null),
//       );
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   // ── Validation ────────────────────────────────────────────────────────────

//   bool _validateInputs() {
//     if (_nameController.text.trim().isEmpty) {
//       ToastHelper.showError('Please enter client name');
//       return false;
//     }
//     if (_emailController.text.trim().isEmpty) {
//       ToastHelper.showError('Please enter email address');
//       return false;
//     }
//     if (!RegExp(
//       r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
//     ).hasMatch(_emailController.text.trim())) {
//       ToastHelper.showError('Please enter a valid email address');
//       return false;
//     }
//     if (_whatsappController.text.trim().isEmpty) {
//       ToastHelper.showError('Please enter WhatsApp number');
//       return false;
//     }
//     if (_locationController.text.trim().isEmpty) {
//       ToastHelper.showError('Please enter location');
//       return false;
//     }
//     return true;
//   }

//   // ── Build ─────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       padding: EdgeInsets.all(r.getSpacing(16)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildHeader(r),
//           SizedBox(height: r.getSpacing(16)),
//           _buildStatusBanner(r),
//           SizedBox(height: r.getSpacing(16)),
//           if (_projectClients.isNotEmpty) ...[
//             _buildProjectClientsSection(r),
//             SizedBox(height: r.getSpacing(16)),
//           ],
//           _buildField(
//             controller: _nameController,
//             label: 'Client Name *',
//             icon: Icons.person_outline,
//             r: r,
//           ),
//           SizedBox(height: r.getSpacing(14)),
//           _buildField(
//             controller: _emailController,
//             label: 'Email Address *',
//             icon: Icons.email_outlined,
//             keyboardType: TextInputType.emailAddress,
//             r: r,
//           ),
//           SizedBox(height: r.getSpacing(14)),
//           _buildField(
//             controller: _whatsappController,
//             label: 'WhatsApp Number *',
//             icon: Icons.phone_outlined,
//             keyboardType: TextInputType.phone,
//             r: r,
//           ),
//           SizedBox(height: r.getSpacing(14)),
//           _buildField(
//             controller: _locationController,
//             label: 'Location / Address *',
//             icon: Icons.location_on_outlined,
//             maxLines: 3,
//             r: r,
//           ),
//           if (_isEditMode) ...[
//             SizedBox(height: r.getSpacing(20)),
//             _buildActionButtons(r),
//           ],
//         ],
//       ),
//     );
//   }

//   // ── Header row ────────────────────────────────────────────────────────────

//   Widget _buildHeader(ResponsiveHelper r) {
//     return Row(
//       children: [
//         Container(
//           width: 38,
//           height: 38,
//           decoration: BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: const Icon(Icons.person, color: Colors.white, size: 20),
//         ),
//         SizedBox(width: r.getSpacing(12)),
//         Expanded(
//           child: Text(
//             'Client Information',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: r.getFontSize(15),
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),

//         // ── Edit / Cancel button ──────────────────────────────────────────
//         if (!_isEditMode)
//           GestureDetector(
//             onTap: () => setState(() => _isEditMode = true),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.edit_outlined,
//                     color: Colors.white,
//                     size: 14,
//                   ),
//                   const SizedBox(width: 5),
//                   Text(
//                     'Edit',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(12),
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           )
//         else if (_hasExistingData)
//           // Show cancel only when editing existing data (not first-time entry)
//           GestureDetector(
//             onTap: _cancelEdit,
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//               decoration: BoxDecoration(
//                 color: AppColors.bgItem,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(
//                   color: AppColors.borderColor.withOpacity(0.3),
//                 ),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.close,
//                     color: AppColors.textSecond,
//                     size: 14,
//                   ),
//                   const SizedBox(width: 5),
//                   Text(
//                     'Cancel',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: r.getFontSize(12),
//                       fontWeight: FontWeight.w500,
//                       color: AppColors.textSecond,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//       ],
//     );
//   }

//   // ── Status banner ─────────────────────────────────────────────────────────

//   Widget _buildStatusBanner(ResponsiveHelper r) {
//     final hasData = _nameController.text.trim().isNotEmpty;
//     final Color bg = _isEditMode
//         ? AppColors.accentBlue.withOpacity(0.07)
//         : hasData
//         ? const Color(0xFFECFDF5)
//         : const Color(0xFFFEF3C7);
//     final Color border = _isEditMode
//         ? AppColors.accentBlue.withOpacity(0.2)
//         : hasData
//         ? const Color(0xFFBBF7D0)
//         : const Color(0xFFFDE68A);
//     final Color iconColor = _isEditMode
//         ? AppColors.accentBlue
//         : hasData
//         ? const Color(0xFF059669)
//         : const Color(0xFFD97706);
//     final IconData iconData = _isEditMode
//         ? Icons.edit_outlined
//         : hasData
//         ? Icons.check_circle
//         : Icons.info;
//     final String message = _isEditMode
//         ? 'Editing client details — save when done'
//         : hasData
//         ? 'Client details saved'
//         : 'No client details yet — tap Edit to add';

//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: border),
//       ),
//       child: Row(
//         children: [
//           Icon(iconData, color: iconColor, size: r.getIconSize(18)),
//           SizedBox(width: r.getSpacing(8)),
//           Expanded(
//             child: Text(
//               message,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(12),
//                 fontWeight: FontWeight.w500,
//                 color: iconColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Action buttons (Save) ─────────────────────────────────────────────────

//   Widget _buildActionButtons(ResponsiveHelper r) {
//     return SizedBox(
//       width: double.infinity,
//       height: 48,
//       child: GestureDetector(
//         onTap: _isLoading ? null : _saveClientData,
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: AppColors.gradient,
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Center(
//             child: _isLoading
//                 ? const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2,
//                     ),
//                   )
//                 : Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Icon(
//                         Icons.save_outlined,
//                         color: Colors.white,
//                         size: 18,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         'Save Client Information',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(13),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── Text field ────────────────────────────────────────────────────────────

//   Widget _buildField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     required ResponsiveHelper r,
//     TextInputType? keyboardType,
//     int maxLines = 1,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         SizedBox(height: r.getSpacing(6)),
//         TextField(
//           controller: controller,
//           keyboardType: keyboardType,
//           maxLines: maxLines,
//           enabled: _isEditMode,
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: r.getFontSize(13),
//             color: _isEditMode ? AppColors.textPrimary : AppColors.textSecond,
//           ),
//           decoration: InputDecoration(
//             prefixIcon: Icon(
//               icon,
//               size: r.getIconSize(18),
//               color: _isEditMode ? AppColors.accentBlue : AppColors.textMuted,
//             ),
//             filled: true,
//             fillColor: _isEditMode ? Colors.white : AppColors.bgItem,
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: r.getSpacing(12),
//               vertical: r.getSpacing(12),
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: BorderSide(
//                 color: AppColors.accentBlue.withOpacity(0.6),
//                 width: 1.5,
//               ),
//             ),
//             disabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(10),
//               borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ── Project clients section ───────────────────────────────────────────────

//   Widget _buildProjectClientsSection(ResponsiveHelper r) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF0F9FF),
//         borderRadius: BorderRadius.circular(10),
//         border: Border.all(color: const Color(0xFFBAE6FD)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.people,
//                 color: const Color(0xFF0284C7),
//                 size: r.getIconSize(18),
//               ),
//               SizedBox(width: r.getSpacing(8)),
//               Text(
//                 'Assigned Clients (${_projectClients.length})',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: r.getFontSize(13),
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF0284C7),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(height: r.getSpacing(10)),
//           ..._projectClients.take(3).map((client) {
//             final name = client['clientName'] ?? client['name'] ?? 'Unknown';
//             return Padding(
//               padding: EdgeInsets.only(bottom: r.getSpacing(8)),
//               child: Row(
//                 children: [
//                   Container(
//                     width: r.getIconContainerSize(30),
//                     height: r.getIconContainerSize(30),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF0284C7),
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     child: Center(
//                       child: Text(
//                         name[0].toUpperCase(),
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: r.getFontSize(12),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: r.getSpacing(8)),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           name,
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: r.getFontSize(12),
//                             fontWeight: FontWeight.w500,
//                             color: const Color(0xFF0284C7),
//                           ),
//                         ),
//                         if (client['email'] != null)
//                           Text(
//                             client['email'],
//                             style: TextStyle(
//                               fontFamily: 'Poppins',
//                               fontSize: r.getFontSize(10),
//                               color: const Color(0xFF0369A1),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }),
//           if (_projectClients.length > 3)
//             Text(
//               '+${_projectClients.length - 3} more clients',
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: r.getFontSize(11),
//                 color: const Color(0xFF0369A1),
//                 fontStyle: FontStyle.italic,
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/models/room_item.dart';
import 'package:vertical_living/services/project/requirement_form_service.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/error_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

class ClientDataWidget extends StatefulWidget {
  final String projectId;
  final String organizationId;
  final String? token;
  final ClientData? initialData;
  final Function(ClientData) onDataUpdated;

  const ClientDataWidget({
    Key? key,
    required this.projectId,
    required this.organizationId,
    this.token,
    this.initialData,
    required this.onDataUpdated,
  }) : super(key: key);

  @override
  State<ClientDataWidget> createState() => _ClientDataWidgetState();
}

class _ClientDataWidgetState extends State<ClientDataWidget> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _whatsappController;
  late TextEditingController _locationController;

  bool _isLoading = false;
  bool _isEditMode = false;
  List<Map<String, dynamic>> _projectClients = [];

  bool get _hasExistingData =>
      widget.initialData != null &&
      (widget.initialData!.clientName?.isNotEmpty ?? false);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialData?.clientName ?? '',
    );
    _emailController = TextEditingController(
      text: widget.initialData?.email ?? '',
    );
    _whatsappController = TextEditingController(
      text: widget.initialData?.whatsapp ?? '',
    );
    _locationController = TextEditingController(
      text: widget.initialData?.location ?? '',
    );
    _isEditMode = !_hasExistingData;
    _loadProjectClients();
  }

  @override
  void didUpdateWidget(ClientDataWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialData != widget.initialData) {
      _nameController.text = widget.initialData?.clientName ?? '';
      _emailController.text = widget.initialData?.email ?? '';
      _whatsappController.text = widget.initialData?.whatsapp ?? '';
      _locationController.text = widget.initialData?.location ?? '';
      if (mounted) setState(() => _isEditMode = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _whatsappController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  // ── Load project clients ──────────────────────────────────────────────────
  Future<void> _loadProjectClients() async {
    try {
      final response = await ApiService().getClientsByProject(
        orgId: widget.organizationId,
        projectId: widget.projectId,
      );
      if (!mounted) return;
      if (response.success && response.data != null) {
        final raw = response.data;
        List<dynamic> clientList;

        if (raw is List) {
          clientList = raw!;
        } else if (raw is Map<String, dynamic>) {
          final inner = raw?['clients'] ?? raw?['data'] ?? raw?['items'] ?? [];
          clientList = inner is List ? inner : [];
        } else {
          clientList = [];
        }

        final clients = clientList.whereType<Map>().map((e) {
          final m = Map<String, dynamic>.from(e);
          if (m['organizationId'] is List) {
            final list = m['organizationId'] as List;
            m['organizationId'] = list.isNotEmpty ? list.first : null;
          }
          return m;
        }).toList();

        if (clients.toString() != _projectClients.toString()) {
          setState(() => _projectClients = clients);
        }

        if (clients.isNotEmpty &&
            _nameController.text.isEmpty &&
            _emailController.text.isEmpty) {
          final client = clients.first;
          _nameController.value = _nameController.value.copyWith(
            text: client['clientName'] ?? client['name'] ?? '',
          );
          _emailController.value = _emailController.value.copyWith(
            text: client['email'] ?? '',
          );
          _whatsappController.value = _whatsappController.value.copyWith(
            text: client['phoneNo'] ?? client['whatsapp'] ?? '',
          );
          _locationController.value = _locationController.value.copyWith(
            text: client['address'] ?? client['location'] ?? '',
          );
        }
      }
    } catch (e, stack) {
      debugPrint('_loadProjectClients ERROR: $e');
      debugPrint('STACK: $stack');
    }
  }
  // ── Cancel edit ───────────────────────────────────────────────────────────

  void _cancelEdit() {
    _nameController.text = widget.initialData?.clientName ?? '';
    _emailController.text = widget.initialData?.email ?? '';
    _whatsappController.text = widget.initialData?.whatsapp ?? '';
    _locationController.text = widget.initialData?.location ?? '';
    setState(() => _isEditMode = false);
  }

  // ── Save ──────────────────────────────────────────────────────────────────

  Future<void> _saveClientData() async {
    if (!_validateInputs()) return;
    setState(() => _isLoading = true);

    try {
      final clientData = ClientData(
        clientName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        whatsapp: _whatsappController.text.trim(),
        location: _locationController.text.trim(),
      );

      ApiResponse<Map<String, dynamic>> response;

      if (_hasExistingData) {
        // Direct update — no token required
        response = await RequirementFormService.updateClientInfo(
          projectId: widget.projectId,
          clientData: clientData.toMap(),
        );
      } else {
        // First-time save via share token
        if (widget.token == null) {
          ToastHelper.showError(
            'Unable to save. Please refresh and try again.',
          );
          setState(() => _isLoading = false);
          return;
        }
        response = await RequirementFormService.updateClientData(
          projectId: widget.projectId,
          token: widget.token!,
          clientData: clientData.toMap(),
        );
      }

      if (!mounted) return;
      if (response.success) {
        widget.onDataUpdated(clientData);
        ToastHelper.showSuccess('Client information saved successfully');
        setState(() => _isEditMode = false);
        await _loadProjectClients();
      } else {
        ToastHelper.showError(
          ErrorHelper.getClientRequirementsError(
            response.message,
            response.statusCode,
          ),
        );
      }
    } catch (e) {
      ToastHelper.showError(
        ErrorHelper.getClientRequirementsError(e.toString(), null),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Validation ────────────────────────────────────────────────────────────

  bool _validateInputs() {
    if (_nameController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter client name');
      return false;
    }
    if (_emailController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter email address');
      return false;
    }
    if (!RegExp(
      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(_emailController.text.trim())) {
      ToastHelper.showError('Please enter a valid email address');
      return false;
    }
    if (_whatsappController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter WhatsApp number');
      return false;
    }
    if (_locationController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter location');
      return false;
    }
    return true;
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(r),
          SizedBox(height: r.getSpacing(16)),
          _buildStatusBanner(r),
          SizedBox(height: r.getSpacing(16)),
          if (_projectClients.isNotEmpty) ...[
            _buildProjectClientsSection(r),
            SizedBox(height: r.getSpacing(16)),
          ],
          _buildField(
            controller: _nameController,
            label: 'Client Name *',
            icon: Icons.person_outline,
            r: r,
          ),
          SizedBox(height: r.getSpacing(14)),
          _buildField(
            controller: _emailController,
            label: 'Email Address *',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            r: r,
          ),
          SizedBox(height: r.getSpacing(14)),
          _buildField(
            controller: _whatsappController,
            label: 'WhatsApp Number *',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            r: r,
          ),
          SizedBox(height: r.getSpacing(14)),
          _buildField(
            controller: _locationController,
            label: 'Location / Address *',
            icon: Icons.location_on_outlined,
            maxLines: 3,
            r: r,
          ),
          if (_isEditMode) ...[
            SizedBox(height: r.getSpacing(20)),
            _buildSaveButton(r),
          ],
        ],
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────

  Widget _buildHeader(ResponsiveHelper r) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 20),
        ),
        SizedBox(width: r.getSpacing(12)),
        Expanded(
          child: Text(
            'Client Information',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(15),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (!_isEditMode)
          GestureDetector(
            onTap: () => setState(() => _isEditMode = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Edit',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (_hasExistingData)
          GestureDetector(
            onTap: _cancelEdit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.close,
                    color: AppColors.textSecond,
                    size: 14,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Cancel',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecond,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ── Status banner ─────────────────────────────────────────────────────────

  Widget _buildStatusBanner(ResponsiveHelper r) {
    final hasData = _nameController.text.trim().isNotEmpty;
    final Color bg = _isEditMode
        ? AppColors.accentBlue.withOpacity(0.07)
        : hasData
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFEF3C7);
    final Color border = _isEditMode
        ? AppColors.accentBlue.withOpacity(0.2)
        : hasData
        ? const Color(0xFFBBF7D0)
        : const Color(0xFFFDE68A);
    final Color iconColor = _isEditMode
        ? AppColors.accentBlue
        : hasData
        ? const Color(0xFF059669)
        : const Color(0xFFD97706);
    final IconData iconData = _isEditMode
        ? Icons.edit_outlined
        : hasData
        ? Icons.check_circle
        : Icons.info;
    final String message = _isEditMode
        ? 'Editing client details — save when done'
        : hasData
        ? 'Client details saved'
        : 'No client details yet — tap Edit to add';

    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Icon(iconData, color: iconColor, size: r.getIconSize(18)),
          SizedBox(width: r.getSpacing(8)),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                fontWeight: FontWeight.w500,
                color: iconColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Save button ───────────────────────────────────────────────────────────

  Widget _buildSaveButton(ResponsiveHelper r) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: GestureDetector(
        onTap: _isLoading ? null : _saveClientData,
        child: Container(
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.save_outlined,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Save Client Information',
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
    );
  }

  // ── Text field ────────────────────────────────────────────────────────────

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ResponsiveHelper r,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: r.getSpacing(6)),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: _isEditMode,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            color: _isEditMode ? AppColors.textPrimary : AppColors.textSecond,
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              size: r.getIconSize(18),
              color: _isEditMode ? AppColors.accentBlue : AppColors.textMuted,
            ),
            filled: true,
            fillColor: _isEditMode ? Colors.white : AppColors.bgItem,
            contentPadding: EdgeInsets.symmetric(
              horizontal: r.getSpacing(12),
              vertical: r.getSpacing(12),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.accentBlue.withOpacity(0.6),
                width: 1.5,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
          ),
        ),
      ],
    );
  }

  // ── Project clients section ───────────────────────────────────────────────

  Widget _buildProjectClientsSection(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFBAE6FD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.people,
                color: const Color(0xFF0284C7),
                size: r.getIconSize(18),
              ),
              SizedBox(width: r.getSpacing(8)),
              Text(
                'Assigned Clients (${_projectClients.length})',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0284C7),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(10)),
          ..._projectClients.take(3).map((client) {
            final name = client['clientName'] ?? client['name'] ?? 'Unknown';
            // FIX: guard against empty string before indexing with [0]
            final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
            return Padding(
              padding: EdgeInsets.only(bottom: r.getSpacing(8)),
              child: Row(
                children: [
                  Container(
                    width: r.getIconContainerSize(30),
                    height: r.getIconContainerSize(30),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(12),
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF0284C7),
                          ),
                        ),
                        if (client['email'] != null)
                          Text(
                            client['email'],
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(10),
                              color: const Color(0xFF0369A1),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          if (_projectClients.length > 3)
            Text(
              '+${_projectClients.length - 3} more clients',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(11),
                color: const Color(0xFF0369A1),
                fontStyle: FontStyle.italic,
              ),
            ),
        ],
      ),
    );
  }
}
