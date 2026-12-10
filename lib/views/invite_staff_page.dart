// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:vertical_living/bloc/organization/organization_bloc.dart';
// import 'package:vertical_living/bloc/organization/organization_event.dart';
// import 'package:vertical_living/bloc/organization/organization_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/widgets/oragnization_drawer.dart';

// class InviteStaffPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const InviteStaffPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<InviteStaffPage> createState() => _InviteStaffPageState();
// }

// class _InviteStaffPageState extends State<InviteStaffPage> {
//   String? _selectedRole;
//   String? _generatedLink;
//   bool _linkCopied = false;
//   int _staffCount = 0;
//   List<Map<String, dynamic>> _staffsList = [];

//   final List<String> _staffRoles = [
//     'Accounting',
//     'Logistics',
//     'Factory Production',
//     'HR & Administration',
//     'Legal',
//     'Procurement'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadStaffs();
//   }

//   void _loadStaffs() {
//     context.read<OrganizationBloc>().add(
//       GetStaffsOfOrganization(widget.organization.id),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return WillPopScope(
//       onWillPop: () async => false,
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F7FA),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           leading: Builder(
//             builder: (context) => Padding(
//               padding: EdgeInsets.only(left: responsive.getSpacing(12)),
//               child: IconButton(
//                 icon: Icon(
//                   Icons.menu,
//                   color: const Color(0xFF374151),
//                   size: responsive.getIconSize(24),
//                 ),
//                 onPressed: () => Scaffold.of(context).openDrawer(),
//               ),
//             ),
//           ),
//           title: Row(
//             children: [
//               Container(
//                 width: responsive.getIconContainerSize(36),
//                 height: responsive.getIconContainerSize(36),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF2563EB),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: Icon(
//                   Icons.person,
//                   color: Colors.white,
//                   size: responsive.getIconSize(20),
//                 ),
//               ),
//               SizedBox(width: responsive.getSpacing(12)),
//               Text(
//                 'Staff Management',
//                 style: TextStyle(
//                   fontSize: responsive.getFontSize(18),
//                   fontWeight: FontWeight.w700,
//                   color: const Color(0xFF1F2937),
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             Padding(
//               padding: EdgeInsets.only(right: responsive.getSpacing(12)),
//               child: Center(
//                 child: BlocBuilder<OrganizationBloc, OrganizationState>(
//                   builder: (context, state) {
//                     return Container(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: responsive.getSpacing(12),
//                         vertical: responsive.getSpacing(6),
//                       ),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFEEF2FF),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             Icons.people,
//                             color: const Color(0xFF2563EB),
//                             size: responsive.getIconSize(16),
//                           ),
//                           SizedBox(width: responsive.getSpacing(6)),
//                           Text(
//                             '$_staffCount Member',
//                             style: TextStyle(
//                               color: const Color(0xFF2563EB),
//                               fontWeight: FontWeight.w600,
//                               fontSize: responsive.getFontSize(12),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             ),
//           ],
//         ),
//         drawer: OrganizationrolesDrawer(
//           currentRole: widget.userRole,
//           organization: widget.organization,
//           onRoleSelected: (role) {},
//         ),
//         body: BlocListener<OrganizationBloc, OrganizationState>(
//           listener: (context, state) {
//             if (state is StaffInviteLinkGenerated) {
//               setState(() {
//                 _generatedLink = state.inviteLink;
//                 _linkCopied = false;
//               });
//               ToastHelper.showSuccess('Staff invitation link generated!');
//             } else if (state is StaffLoaded) {
//               setState(() {
//                 _staffsList = state.staffs;
//                 _staffCount = state.staffs.length;
//               });
//             } else if (state is StaffRemoved) {
//               ToastHelper.showSuccess('Staff member removed successfully');
//               _loadStaffs();
//             } else if (state is OrganizationError) {
//               ToastHelper.showError(state.message);
//             }
//           },
//           child: SafeArea(
//             child: LayoutBuilder(
//               builder: (context, constraints) => SingleChildScrollView(
//                 padding: EdgeInsets.all(responsive.getSpacing(16)),
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(minHeight: constraints.maxHeight),
//                   child: IntrinsicHeight(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // ===================== INVITE SECTION =====================
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius:
//                             BorderRadius.circular(responsive.getSpacing(16)),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.05),
//                                 blurRadius: 6,
//                                 offset: const Offset(0, 2),
//                               ),
//                             ],
//                           ),
//                           padding: EdgeInsets.all(responsive.getSpacing(24)),
//                           margin:
//                           EdgeInsets.only(bottom: responsive.getSpacing(24)),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Icon(
//                                     Icons.person_add,
//                                     color: const Color(0xFF2563EB),
//                                     size: responsive.getIconSize(24),
//                                   ),
//                                   SizedBox(width: responsive.getSpacing(12)),
//                                   Text(
//                                     'Invite Staffs',
//                                     style: TextStyle(
//                                       fontSize: responsive.getFontSize(18),
//                                       fontWeight: FontWeight.bold,
//                                       color: const Color(0xFF1F2937),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(height: responsive.getSpacing(12)),
//                               Text(
//                                 'Generate an invitation link for your staff.',
//                                 style: TextStyle(
//                                   fontSize: responsive.getFontSize(14),
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                               SizedBox(height: responsive.getSpacing(20)),

//                               // Role Dropdown
//                               Text(
//                                 'Staff Role',
//                                 style: TextStyle(
//                                   fontSize: responsive.getFontSize(14),
//                                   fontWeight: FontWeight.w600,
//                                   color: const Color(0xFF374151),
//                                 ),
//                               ),
//                               SizedBox(height: responsive.getSpacing(8)),
//                               Container(
//                                 decoration: BoxDecoration(
//                                   border: Border.all(
//                                       color: const Color(0xFFD1D5DB)),
//                                   borderRadius: BorderRadius.circular(8),
//                                 ),
//                                 child: DropdownButtonFormField<String>(
//                                   value: _selectedRole,
//                                   decoration: InputDecoration(
//                                     hintText: 'Select Role',
//                                     border: InputBorder.none,
//                                     contentPadding: EdgeInsets.symmetric(
//                                       horizontal: responsive.getSpacing(12),
//                                       vertical: responsive.getSpacing(12),
//                                     ),
//                                   ),
//                                   items: _staffRoles.map((role) {
//                                     return DropdownMenuItem(
//                                       value: role,
//                                       child: Text(role),
//                                     );
//                                   }).toList(),
//                                   onChanged: (value) {
//                                     setState(() => _selectedRole = value);
//                                   },
//                                 ),
//                               ),
//                               SizedBox(height: responsive.getSpacing(24)),
//                               BlocBuilder<OrganizationBloc, OrganizationState>(
//                                 builder: (context, state) {
//                                   final isLoading = state is OrganizationLoading;

//                                   return SizedBox(
//                                     width: double.infinity,
//                                     height: responsive.getButtonHeight(),
//                                     child: ElevatedButton.icon(
//                                       onPressed: (_selectedRole != null &&
//                                           !isLoading)
//                                           ? _generateInvitationLink
//                                           : null,
//                                       style: ElevatedButton.styleFrom(
//                                         backgroundColor:
//                                         const Color(0xFF2563EB),
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius:
//                                           BorderRadius.circular(12),
//                                         ),
//                                         elevation: 0,
//                                       ),
//                                       icon: isLoading
//                                           ? SizedBox(
//                                         height: responsive.getIconSize(20),
//                                         width: responsive.getIconSize(20),
//                                         child:
//                                         const CircularProgressIndicator(
//                                           strokeWidth: 2,
//                                           valueColor:
//                                           AlwaysStoppedAnimation<
//                                               Color>(Colors.white),
//                                         ),
//                                       )
//                                           : Icon(
//                                         Icons.link,
//                                         size:
//                                         responsive.getIconSize(20),
//                                       ),
//                                       label: Text(
//                                         isLoading
//                                             ? 'Generating...'
//                                             : 'Generate Invitation Link',
//                                         style: TextStyle(
//                                           fontSize:
//                                           responsive.getFontSize(15),
//                                           fontWeight: FontWeight.w600,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),

//                         // ===================== GENERATED LINK SECTION =====================
//                         if (_generatedLink != null) ...[
//                           Container(
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(
//                                   responsive.getSpacing(16)),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 6,
//                                   offset: const Offset(0, 2),
//                                 ),
//                               ],
//                             ),
//                             padding: EdgeInsets.all(responsive.getSpacing(24)),
//                             margin: EdgeInsets.only(
//                                 bottom: responsive.getSpacing(24)),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Invitation Link',
//                                   style: TextStyle(
//                                     fontSize: responsive.getFontSize(16),
//                                     fontWeight: FontWeight.bold,
//                                     color: const Color(0xFF1F2937),
//                                   ),
//                                 ),
//                                 SizedBox(height: responsive.getSpacing(12)),
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFFF3F4F6),
//                                     borderRadius: BorderRadius.circular(8),
//                                     border: Border.all(
//                                       color: const Color(0xFFE5E7EB),
//                                     ),
//                                   ),
//                                   padding: EdgeInsets.all(
//                                       responsive.getSpacing(12)),
//                                   child: Row(
//                                     children: [
//                                       Expanded(
//                                         child: Text(
//                                           _generatedLink!,
//                                           style: TextStyle(
//                                             fontSize:
//                                             responsive.getFontSize(12),
//                                             color: const Color(0xFF2563EB),
//                                             fontWeight: FontWeight.w500,
//                                           ),
//                                           overflow: TextOverflow.ellipsis,
//                                           maxLines: 2,
//                                         ),
//                                       ),
//                                       SizedBox(
//                                           width: responsive.getSpacing(8)),
//                                       GestureDetector(
//                                         onTap: _copyLinkToClipboard,
//                                         child: Container(
//                                           padding: EdgeInsets.symmetric(
//                                             horizontal:
//                                             responsive.getSpacing(12),
//                                             vertical: responsive.getSpacing(6),
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: const Color(0xFF2563EB),
//                                             borderRadius:
//                                             BorderRadius.circular(6),
//                                           ),
//                                           child: Icon(
//                                             Icons.copy,
//                                             color: Colors.white,
//                                             size: responsive.getIconSize(18),
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 SizedBox(height: responsive.getSpacing(16)),

//                                 // Share Buttons
//                                 SizedBox(
//                                   width: double.infinity,
//                                   height: responsive.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: _shareOnWhatsApp,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor:
//                                       const Color(0xFF25D366),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius:
//                                         BorderRadius.circular(12),
//                                       ),
//                                       elevation: 0,
//                                     ),
//                                     icon: Icon(
//                                       Icons.send,
//                                       size: responsive.getIconSize(18),
//                                     ),
//                                     label: Text(
//                                       'Share on WhatsApp',
//                                       style: TextStyle(
//                                         fontSize:
//                                         responsive.getFontSize(15),
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(height: responsive.getSpacing(12)),
//                                 SizedBox(
//                                   width: double.infinity,
//                                   height: responsive.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: _shareLink,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor:
//                                       const Color(0xFF2563EB),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius:
//                                         BorderRadius.circular(12),
//                                       ),
//                                       elevation: 0,
//                                     ),
//                                     icon: Icon(
//                                       Icons.share,
//                                       size: responsive.getIconSize(18),
//                                     ),
//                                     label: Text(
//                                       'Copy Link',
//                                       style: TextStyle(
//                                         fontSize:
//                                         responsive.getFontSize(15),
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(height: responsive.getSpacing(12)),
//                                 SizedBox(
//                                   width: double.infinity,
//                                   height: responsive.getButtonHeight(),
//                                   child: ElevatedButton.icon(
//                                     onPressed: _generateInvitationLink,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor:
//                                       const Color(0xFF9C27B0),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius:
//                                         BorderRadius.circular(12),
//                                       ),
//                                       elevation: 0,
//                                     ),
//                                     icon: Icon(
//                                       Icons.refresh,
//                                       size: responsive.getIconSize(18),
//                                     ),
//                                     label: Text(
//                                       'Generate New Link',
//                                       style: TextStyle(
//                                         fontSize:
//                                         responsive.getFontSize(15),
//                                         fontWeight: FontWeight.w600,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],

//                         // ===================== STAFF MEMBERS SECTION =====================
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(
//                                 responsive.getSpacing(16)),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.05),
//                                 blurRadius: 6,
//                                 offset: const Offset(0, 2),
//                               ),
//                             ],
//                           ),
//                           padding: EdgeInsets.all(responsive.getSpacing(24)),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                 MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Icon(
//                                         Icons.people,
//                                         color: const Color(0xFF2563EB),
//                                         size: responsive.getIconSize(24),
//                                       ),
//                                       SizedBox(width: responsive.getSpacing(12)),
//                                       Text(
//                                         'Staff Members ($_staffCount)',
//                                         style: TextStyle(
//                                           fontSize: responsive.getFontSize(18),
//                                           fontWeight: FontWeight.bold,
//                                           color: const Color(0xFF1F2937),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(height: responsive.getSpacing(24)),

//                               // Staff List or Empty State
//                               BlocBuilder<OrganizationBloc, OrganizationState>(
//                                 builder: (context, state) {
//                                   if (_staffsList.isEmpty) {
//                                     return Center(
//                                       child: Column(
//                                         children: [
//                                           Icon(
//                                             Icons.people_outline,
//                                             size: responsive.getIconSize(60),
//                                             color: const Color(0xFFD1D5DB),
//                                           ),
//                                           SizedBox(
//                                               height: responsive
//                                                   .getSpacing(16)),
//                                           Text(
//                                             'No staffs have been added yet.',
//                                             style: TextStyle(
//                                               fontSize:
//                                               responsive.getFontSize(16),
//                                               color:
//                                               const Color(0xFF6B7280),
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     );
//                                   }

//                                   return Column(
//                                     children: _staffsList.map((staff) {
//                                       return _buildStaffListItem(
//                                         context,
//                                         responsive,
//                                         staff,
//                                       );
//                                     }).toList(),
//                                   );
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStaffListItem(
//       BuildContext context,
//       ResponsiveHelper responsive,
//       Map<String, dynamic> staff,
//       ) {
//     return Container(
//       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
//       padding: EdgeInsets.all(responsive.getSpacing(12)),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF9FAFB),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: const Color(0xFFE5E7EB)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: responsive.getIconContainerSize(40),
//             height: responsive.getIconContainerSize(40),
//             decoration: BoxDecoration(
//               color: const Color(0xFF2563EB),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Center(
//               child: Text(
//                 (staff['name'] as String? ?? 'S')[0].toUpperCase(),
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: responsive.getFontSize(16),
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(width: responsive.getSpacing(12)),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   staff['name'] as String? ?? 'Staff',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(4)),
//                 Text(
//                   staff['email'] as String? ?? 'N/A',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(12),
//                     color: const Color(0xFF6B7280),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           PopupMenuButton<String>(
//             onSelected: (value) {
//               if (value == 'remove') {
//                 _showRemoveConfirmation(context, staff['_id'] as String);
//               }
//             },
//             itemBuilder: (BuildContext context) => [
//               PopupMenuItem<String>(
//                 value: 'remove',
//                 child: Row(
//                   children: [
//                     const Icon(Icons.delete_outline, color: Colors.red),
//                     SizedBox(width: responsive.getSpacing(8)),
//                     const Text(
//                       'Remove',
//                       style: TextStyle(color: Colors.red),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//             icon: Icon(
//               Icons.more_vert,
//               size: responsive.getIconSize(20),
//               color: const Color(0xFF9CA3AF),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _generateInvitationLink() {
//     context.read<OrganizationBloc>().add(
//       InviteStaffToOrganization(
//         organizationId: widget.organization.id,
//         specificRole: _selectedRole!,
//       ),
//     );
//   }

//   void _copyLinkToClipboard() {
//     if (_generatedLink == null) return;

//     Clipboard.setData(ClipboardData(text: _generatedLink!));
//     setState(() => _linkCopied = true);
//     ToastHelper.showSuccess('Link copied to clipboard!');

//     Future.delayed(const Duration(seconds: 2), () {
//       if (mounted) setState(() => _linkCopied = false);
//     });
//   }

//   void _shareOnWhatsApp() {
//     if (_generatedLink == null) return;

//     final message = 'Join our organization as Staff: $_generatedLink';
//     final whatsappUrl = 'https://wa.me/?text=${Uri.encodeComponent(message)}';

//     try {
//       // For Android
//       Share.shareWithResult(_generatedLink!,
//           subject: 'Join as Staff Member');
//     } catch (e) {
//       ToastHelper.showError('Could not open WhatsApp');
//     }
//   }

//   void _shareLink() {
//     if (_generatedLink == null) return;

//     Share.shareWithResult(
//       _generatedLink!,
//       subject: 'Staff Invitation Link',
//     );
//   }

//   void _showRemoveConfirmation(BuildContext context, String staffId) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Remove Staff'),
//         content: const Text('Are you sure you want to remove this staff member?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(dialogContext);
//               context.read<OrganizationBloc>().add(
//                 RemoveStaffFromOrganization(
//                   staffId: staffId,
//                   orgId: widget.organization.id,
//                 ),
//               );
//             },
//             child: const Text('Remove', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import '../bloc/organization/organization_bloc.dart';
// // import '../bloc/organization/organization_event.dart';
// // import '../bloc/organization/organization_state.dart';
// // import '../models/organization.dart';
// // import '../models/user_role.dart';
// // import '../utils/responsive_helper.dart';
// // import '../utils/toast_helper.dart';
// // import '../widgets/oragnization_drawer.dart';
// //
// // class InviteStaffPage extends StatefulWidget {
// //   final Organization organization;
// //   final UserRole userRole;
// //
// //   const InviteStaffPage({
// //     Key? key,
// //     required this.organization,
// //     required this.userRole,
// //   }) : super(key: key);
// //
// //   @override
// //   State<InviteStaffPage> createState() => _InviteStaffPageState();
// // }
// //
// // class _InviteStaffPageState extends State<InviteStaffPage> {
// //   String? _selectedRole;
// //   String? _generatedLink;
// //   bool _linkCopied = false;
// //   int _staffCount = 0;
// //   List<Map<String, dynamic>> _staffsList = [];
// //
// //   final List<String> _staffRoles = [
// //     'Accounting',
// //     'Logistics',
// //     'Factory Production',
// //     'HR & Administration',
// //     'Legal',
// //     'Procurement'
// //   ];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     // Load existing staffs
// //     _loadStaffs();
// //   }
// //
// //   void _loadStaffs() {
// //     context.read<OrganizationBloc>().add(
// //       GetStaffsOfOrganization(widget.organization.id),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     final responsive = ResponsiveHelper(context);
// //
// //     return WillPopScope(
// //       onWillPop: () async => false,
// //       child: Scaffold(
// //         backgroundColor: const Color(0xFFF5F7FA),
// //         appBar: AppBar(
// //           backgroundColor: Colors.white,
// //           elevation: 1,
// //           leading: Builder(
// //             builder: (context) => Padding(
// //               padding: EdgeInsets.only(left: responsive.getSpacing(12)),
// //               child: IconButton(
// //                 icon: Icon(
// //                   Icons.menu,
// //                   color: const Color(0xFF374151),
// //                   size: responsive.getIconSize(24),
// //                 ),
// //                 onPressed: () => Scaffold.of(context).openDrawer(),
// //               ),
// //             ),
// //           ),
// //           title: Row(
// //             children: [
// //               Container(
// //                 width: responsive.getIconContainerSize(36),
// //                 height: responsive.getIconContainerSize(36),
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFF2563EB),
// //                   borderRadius: BorderRadius.circular(6),
// //                 ),
// //                 child: Icon(
// //                   Icons.person,
// //                   color: Colors.white,
// //                   size: responsive.getIconSize(20),
// //                 ),
// //               ),
// //               SizedBox(width: responsive.getSpacing(12)),
// //               Text(
// //                 'Staff Management',
// //                 style: TextStyle(
// //                   fontSize: responsive.getFontSize(18),
// //                   fontWeight: FontWeight.w700,
// //                   color: const Color(0xFF1F2937),
// //                 ),
// //               ),
// //             ],
// //           ),
// //           actions: [
// //             Padding(
// //               padding: EdgeInsets.only(right: responsive.getSpacing(12)),
// //               child: Center(
// //                 child: BlocBuilder<OrganizationBloc, OrganizationState>(
// //                   builder: (context, state) {
// //                     return Container(
// //                       padding: EdgeInsets.symmetric(
// //                         horizontal: responsive.getSpacing(12),
// //                         vertical: responsive.getSpacing(6),
// //                       ),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFEEF2FF),
// //                         borderRadius: BorderRadius.circular(20),
// //                       ),
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           Icon(
// //                             Icons.people,
// //                             color: const Color(0xFF2563EB),
// //                             size: responsive.getIconSize(16),
// //                           ),
// //                           SizedBox(width: responsive.getSpacing(6)),
// //                           Text(
// //                             '$_staffCount Member',
// //                             style: TextStyle(
// //                               color: const Color(0xFF2563EB),
// //                               fontWeight: FontWeight.w600,
// //                               fontSize: responsive.getFontSize(12),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     );
// //                   },
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //         drawer: OrganizationrolesDrawer(
// //           currentRole: widget.userRole,
// //           organization: widget.organization,
// //           onRoleSelected: (role) {},
// //         ),
// //         body: BlocListener<OrganizationBloc, OrganizationState>(
// //           listener: (context, state) {
// //             if (state is StaffInviteLinkGenerated) {
// //               setState(() {
// //                 _generatedLink = state.inviteLink;
// //                 _linkCopied = false;
// //               });
// //               ToastHelper.showSuccess('Staff invitation link generated!');
// //             } else if (state is StaffLoaded) {
// //               setState(() {
// //                 _staffsList = state.staffs;
// //                 _staffCount = state.staffs.length;
// //               });
// //             } else if (state is StaffRemoved) {
// //               ToastHelper.showSuccess('Staff member removed successfully');
// //               _loadStaffs();
// //             } else if (state is OrganizationError) {
// //               ToastHelper.showError(state.message);
// //             }
// //           },
// //           child: SafeArea(
// //             child: LayoutBuilder(
// //               builder: (context, constraints) => SingleChildScrollView(
// //                 padding: EdgeInsets.all(responsive.getSpacing(16)),
// //                 child: ConstrainedBox(
// //                   constraints: BoxConstraints(minHeight: constraints.maxHeight),
// //                   child: IntrinsicHeight(
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         // ===================== INVITE SECTION =====================
// //                         Container(
// //                           decoration: BoxDecoration(
// //                             color: Colors.white,
// //                             borderRadius:
// //                             BorderRadius.circular(responsive.getSpacing(16)),
// //                             boxShadow: [
// //                               BoxShadow(
// //                                 color: Colors.black.withOpacity(0.05),
// //                                 blurRadius: 6,
// //                                 offset: const Offset(0, 2),
// //                               ),
// //                             ],
// //                           ),
// //                           padding: EdgeInsets.all(responsive.getSpacing(24)),
// //                           margin:
// //                           EdgeInsets.only(bottom: responsive.getSpacing(24)),
// //                           child: Column(
// //                             crossAxisAlignment: CrossAxisAlignment.start,
// //                             children: [
// //                               Row(
// //                                 children: [
// //                                   Icon(
// //                                     Icons.person_add,
// //                                     color: const Color(0xFF2563EB),
// //                                     size: responsive.getIconSize(24),
// //                                   ),
// //                                   SizedBox(width: responsive.getSpacing(12)),
// //                                   Text(
// //                                     'Invite Staffs',
// //                                     style: TextStyle(
// //                                       fontSize: responsive.getFontSize(18),
// //                                       fontWeight: FontWeight.bold,
// //                                       color: const Color(0xFF1F2937),
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                               SizedBox(height: responsive.getSpacing(12)),
// //                               Text(
// //                                 'Generate an invitation link for your staff.',
// //                                 style: TextStyle(
// //                                   fontSize: responsive.getFontSize(14),
// //                                   color: const Color(0xFF6B7280),
// //                                 ),
// //                               ),
// //                               SizedBox(height: responsive.getSpacing(20)),
// //
// //                               // Role Dropdown
// //                               Text(
// //                                 'Staff Role',
// //                                 style: TextStyle(
// //                                   fontSize: responsive.getFontSize(14),
// //                                   fontWeight: FontWeight.w600,
// //                                   color: const Color(0xFF374151),
// //                                 ),
// //                               ),
// //                               SizedBox(height: responsive.getSpacing(8)),
// //                               Container(
// //                                 decoration: BoxDecoration(
// //                                   border: Border.all(
// //                                       color: const Color(0xFFD1D5DB)),
// //                                   borderRadius: BorderRadius.circular(8),
// //                                 ),
// //                                 child: DropdownButtonFormField<String>(
// //                                   value: _selectedRole,
// //                                   decoration: InputDecoration(
// //                                     hintText: 'Select Role',
// //                                     border: InputBorder.none,
// //                                     contentPadding: EdgeInsets.symmetric(
// //                                       horizontal: responsive.getSpacing(12),
// //                                       vertical: responsive.getSpacing(12),
// //                                     ),
// //                                   ),
// //                                   items: _staffRoles.map((role) {
// //                                     return DropdownMenuItem(
// //                                       value: role,
// //                                       child: Text(role),
// //                                     );
// //                                   }).toList(),
// //                                   onChanged: (value) {
// //                                     setState(() => _selectedRole = value);
// //                                   },
// //                                 ),
// //                               ),
// //                               SizedBox(height: responsive.getSpacing(24)),
// //                               BlocBuilder<OrganizationBloc, OrganizationState>(
// //                                 builder: (context, state) {
// //                                   final isLoading = state is OrganizationLoading;
// //
// //                                   return SizedBox(
// //                                     width: double.infinity,
// //                                     height: responsive.getButtonHeight(),
// //                                     child: ElevatedButton.icon(
// //                                       onPressed: (_selectedRole != null &&
// //                                           !isLoading)
// //                                           ? _generateInvitationLink
// //                                           : null,
// //                                       style: ElevatedButton.styleFrom(
// //                                         backgroundColor:
// //                                         const Color(0xFF2563EB),
// //                                         shape: RoundedRectangleBorder(
// //                                           borderRadius:
// //                                           BorderRadius.circular(12),
// //                                         ),
// //                                         elevation: 0,
// //                                       ),
// //                                       icon: isLoading
// //                                           ? SizedBox(
// //                                         height: responsive.getIconSize(20),
// //                                         width: responsive.getIconSize(20),
// //                                         child:
// //                                         const CircularProgressIndicator(
// //                                           strokeWidth: 2,
// //                                           valueColor:
// //                                           AlwaysStoppedAnimation<
// //                                               Color>(Colors.white),
// //                                         ),
// //                                       )
// //                                           : Icon(
// //                                         Icons.link,
// //                                         size:
// //                                         responsive.getIconSize(20),
// //                                       ),
// //                                       label: Text(
// //                                         isLoading
// //                                             ? 'Generating...'
// //                                             : 'Generate Invitation Link',
// //                                         style: TextStyle(
// //                                           fontSize:
// //                                           responsive.getFontSize(15),
// //                                           fontWeight: FontWeight.w600,
// //                                           color: Colors.white,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   );
// //                                 },
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //
// //                         // ===================== GENERATED LINK =====================
// //                         if (_generatedLink != null) ...[
// //                           Container(
// //                             decoration: BoxDecoration(
// //                               color: const Color(0xFFE0F2FE),
// //                               borderRadius: BorderRadius.circular(
// //                                   responsive.getSpacing(12)),
// //                               border: Border.all(
// //                                   color: const Color(0xFF0284C7)),
// //                             ),
// //                             padding: EdgeInsets.all(responsive.getSpacing(16)),
// //                             margin: EdgeInsets.only(
// //                                 bottom: responsive.getSpacing(24)),
// //                             child: Column(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 Row(
// //                                   children: [
// //                                     Icon(
// //                                       Icons.link,
// //                                       color: const Color(0xFF0284C7),
// //                                       size: responsive.getIconSize(20),
// //                                     ),
// //                                     SizedBox(width: responsive.getSpacing(8)),
// //                                     Expanded(
// //                                       child: Text(
// //                                         _generatedLink!,
// //                                         style: TextStyle(
// //                                           fontSize:
// //                                           responsive.getFontSize(12),
// //                                           color: const Color(0xFF0284C7),
// //                                           fontWeight: FontWeight.w500,
// //                                         ),
// //                                         overflow: TextOverflow.ellipsis,
// //                                       ),
// //                                     ),
// //                                     SizedBox(width: responsive.getSpacing(8)),
// //                                     GestureDetector(
// //                                       onTap: _copyLinkToClipboard,
// //                                       child: Container(
// //                                         padding: EdgeInsets.symmetric(
// //                                           horizontal: responsive.getSpacing(12),
// //                                           vertical: responsive.getSpacing(6),
// //                                         ),
// //                                         decoration: BoxDecoration(
// //                                           color: const Color(0xFF0284C7),
// //                                           borderRadius:
// //                                           BorderRadius.circular(6),
// //                                         ),
// //                                         child: Text(
// //                                           _linkCopied ? 'Copied!' : 'Copy',
// //                                           style: TextStyle(
// //                                             fontSize:
// //                                             responsive.getFontSize(12),
// //                                             color: Colors.white,
// //                                             fontWeight: FontWeight.w600,
// //                                           ),
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                         ],
// //
// //                         // ===================== STAFF MEMBERS SECTION =====================
// //                         Container(
// //                           decoration: BoxDecoration(
// //                             color: Colors.white,
// //                             borderRadius:
// //                             BorderRadius.circular(responsive.getSpacing(16)),
// //                             boxShadow: [
// //                               BoxShadow(
// //                                 color: Colors.black.withOpacity(0.05),
// //                                 blurRadius: 6,
// //                                 offset: const Offset(0, 2),
// //                               ),
// //                             ],
// //                           ),
// //                           padding: EdgeInsets.all(responsive.getSpacing(24)),
// //                           child: Column(
// //                             crossAxisAlignment: CrossAxisAlignment.start,
// //                             children: [
// //                               Row(
// //                                 mainAxisAlignment:
// //                                 MainAxisAlignment.spaceBetween,
// //                                 children: [
// //                                   Row(
// //                                     children: [
// //                                       Icon(
// //                                         Icons.people,
// //                                         color: const Color(0xFF2563EB),
// //                                         size: responsive.getIconSize(24),
// //                                       ),
// //                                       SizedBox(width: responsive.getSpacing(12)),
// //                                       Text(
// //                                         'Staff Members ($_staffCount)',
// //                                         style: TextStyle(
// //                                           fontSize: responsive.getFontSize(18),
// //                                           fontWeight: FontWeight.bold,
// //                                           color: const Color(0xFF1F2937),
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ],
// //                               ),
// //                               SizedBox(height: responsive.getSpacing(16)),
// //
// //                               // Search Fields
// //                               _buildSearchField(responsive, 'Search by Name',
// //                                   Icons.person),
// //                               SizedBox(height: responsive.getSpacing(12)),
// //                               _buildSearchField(responsive, 'Search by Email',
// //                                   Icons.email),
// //                               SizedBox(height: responsive.getSpacing(12)),
// //                               _buildSearchField(responsive, 'Search by Phone',
// //                                   Icons.phone),
// //                               SizedBox(height: responsive.getSpacing(24)),
// //
// //                               // Staff List or Empty State
// //                               BlocBuilder<OrganizationBloc, OrganizationState>(
// //                                 builder: (context, state) {
// //                                   if (_staffsList.isEmpty) {
// //                                     return Center(
// //                                       child: Column(
// //                                         children: [
// //                                           Icon(
// //                                             Icons.people_outline,
// //                                             size: responsive.getIconSize(60),
// //                                             color: const Color(0xFFD1D5DB),
// //                                           ),
// //                                           SizedBox(
// //                                               height: responsive
// //                                                   .getSpacing(16)),
// //                                           Text(
// //                                             'No staffs have been added yet.',
// //                                             style: TextStyle(
// //                                               fontSize:
// //                                               responsive.getFontSize(16),
// //                                               color:
// //                                               const Color(0xFF6B7280),
// //                                               fontWeight: FontWeight.w500,
// //                                             ),
// //                                           ),
// //                                         ],
// //                                       ),
// //                                     );
// //                                   }
// //
// //                                   return Column(
// //                                     children: _staffsList.map((staff) {
// //                                       return _buildStaffListItem(
// //                                         context,
// //                                         responsive,
// //                                         staff,
// //                                       );
// //                                     }).toList(),
// //                                   );
// //                                 },
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildSearchField(
// //       ResponsiveHelper responsive, String hint, IconData icon) {
// //     return TextField(
// //       decoration: InputDecoration(
// //         hintText: hint,
// //         hintStyle: TextStyle(
// //           color: const Color(0xFF9CA3AF),
// //           fontSize: responsive.getFontSize(13),
// //         ),
// //         prefixIcon: Icon(
// //           icon,
// //           color: const Color(0xFF9CA3AF),
// //           size: responsive.getIconSize(20),
// //         ),
// //         filled: true,
// //         fillColor: const Color(0xFFF5F6F8),
// //         border: OutlineInputBorder(
// //           borderRadius: BorderRadius.circular(8),
// //           borderSide: BorderSide.none,
// //         ),
// //         contentPadding: EdgeInsets.symmetric(
// //           vertical: responsive.getSpacing(12),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildStaffListItem(
// //       BuildContext context,
// //       ResponsiveHelper responsive,
// //       Map<String, dynamic> staff,
// //       ) {
// //     return Container(
// //       margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
// //       padding: EdgeInsets.all(responsive.getSpacing(12)),
// //       decoration: BoxDecoration(
// //         color: const Color(0xFFF9FAFB),
// //         borderRadius: BorderRadius.circular(8),
// //         border: Border.all(color: const Color(0xFFE5E7EB)),
// //       ),
// //       child: Row(
// //         children: [
// //           Container(
// //             width: responsive.getIconContainerSize(40),
// //             height: responsive.getIconContainerSize(40),
// //             decoration: BoxDecoration(
// //               color: const Color(0xFF2563EB),
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: Center(
// //               child: Text(
// //                 (staff['name'] as String? ?? 'S')[0].toUpperCase(),
// //                 style: TextStyle(
// //                   color: Colors.white,
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: responsive.getFontSize(16),
// //                 ),
// //               ),
// //             ),
// //           ),
// //           SizedBox(width: responsive.getSpacing(12)),
// //           Expanded(
// //             child: Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(
// //                   staff['name'] as String? ?? 'Staff',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(14),
// //                     fontWeight: FontWeight.w600,
// //                     color: const Color(0xFF1F2937),
// //                   ),
// //                 ),
// //                 SizedBox(height: responsive.getSpacing(4)),
// //                 Text(
// //                   staff['email'] as String? ?? 'N/A',
// //                   style: TextStyle(
// //                     fontSize: responsive.getFontSize(12),
// //                     color: const Color(0xFF6B7280),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //           PopupMenuButton<String>(
// //             onSelected: (value) {
// //               if (value == 'remove') {
// //                 _showRemoveConfirmation(context, staff['_id'] as String);
// //               }
// //             },
// //             itemBuilder: (BuildContext context) => [
// //               PopupMenuItem<String>(
// //                 value: 'remove',
// //                 child: Row(
// //                   children: [
// //                     const Icon(Icons.delete_outline, color: Colors.red),
// //                     SizedBox(width: responsive.getSpacing(8)),
// //                     const Text(
// //                       'Remove',
// //                       style: TextStyle(color: Colors.red),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ],
// //             icon: Icon(
// //               Icons.more_vert,
// //               size: responsive.getIconSize(20),
// //               color: const Color(0xFF9CA3AF),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   void _generateInvitationLink() {
// //     context.read<OrganizationBloc>().add(
// //       InviteStaffToOrganization(
// //         organizationId: widget.organization.id,
// //         specificRole: _selectedRole!,
// //       ),
// //     );
// //   }
// //
// //   void _copyLinkToClipboard() {
// //     if (_generatedLink == null) return;
// //
// //     setState(() => _linkCopied = true);
// //     ToastHelper.showSuccess('Link copied to clipboard!');
// //
// //     Future.delayed(const Duration(seconds: 2), () {
// //       if (mounted) setState(() => _linkCopied = false);
// //     });
// //   }
// //
// //   void _showRemoveConfirmation(BuildContext context, String staffId) {
// //     showDialog(
// //       context: context,
// //       builder: (dialogContext) => AlertDialog(
// //         title: const Text('Remove Staff'),
// //         content: const Text('Are you sure you want to remove this staff member?'),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(dialogContext),
// //             child: const Text('Cancel'),
// //           ),
// //           TextButton(
// //             onPressed: () {
// //               Navigator.pop(dialogContext);
// //               context.read<OrganizationBloc>().add(
// //                 RemoveStaffFromOrganization(
// //                   staffId: staffId,
// //                   orgId: widget.organization.id,
// //                 ),
// //               );
// //             },
// //             child: const Text('Remove', style: TextStyle(color: Colors.red)),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// //
// //
// // // import 'package:flutter/material.dart';
// // // import 'package:flutter_bloc/flutter_bloc.dart';
// // // import '../bloc/organization/organization_bloc.dart';
// // // import '../models/organization.dart';
// // // import '../models/user_role.dart';
// // // import '../utils/responsive_helper.dart';
// // // import '../utils/toast_helper.dart';
// // // import '../widgets/oragnization_drawer.dart';
// // //
// // // class InviteStaffPage extends StatefulWidget {
// // //   final Organization organization;
// // //   final UserRole userRole;
// // //
// // //   const InviteStaffPage({
// // //     Key? key,
// // //     required this.organization,
// // //     required this.userRole,
// // //   }) : super(key: key);
// // //
// // //   @override
// // //   State<InviteStaffPage> createState() => _InviteStaffPageState();
// // // }
// // //
// // // class _InviteStaffPageState extends State<InviteStaffPage> {
// // //
// // //   String? _selectedRole;
// // //   String? _generatedLink;
// // //   bool _linkCopied = false;
// // //   final List<String> _staffRoles = ['Manager', 'Supervisor', 'Coordinator', 'Analyst'];
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final responsive = ResponsiveHelper(context);
// // //
// // //     return WillPopScope(
// // //       onWillPop: () async => false,
// // //       child: Scaffold(
// // //         backgroundColor: const Color(0xFFF5F7FA),
// // //         appBar: AppBar(
// // //           backgroundColor: Colors.white,
// // //           elevation: 1,
// // //           leading: Builder(
// // //             builder: (context) => Padding(
// // //               padding: EdgeInsets.only(left: responsive.getSpacing(12)),
// // //               child: IconButton(
// // //                 icon: Icon(
// // //                   Icons.menu,
// // //                   color: const Color(0xFF374151),
// // //                   size: responsive.getIconSize(24),
// // //                 ),
// // //                 onPressed: () => Scaffold.of(context).openDrawer(),
// // //               ),
// // //             ),
// // //           ),
// // //           title: Row(
// // //             children: [
// // //               Container(
// // //                 width: responsive.getIconContainerSize(36),
// // //                 height: responsive.getIconContainerSize(36),
// // //                 decoration: BoxDecoration(
// // //                   color: const Color(0xFF2563EB),
// // //                   borderRadius: BorderRadius.circular(6),
// // //                 ),
// // //                 child: Icon(
// // //                   Icons.person,
// // //                   color: Colors.white,
// // //                   size: responsive.getIconSize(20),
// // //                 ),
// // //               ),
// // //               SizedBox(width: responsive.getSpacing(12)),
// // //               Text(
// // //                 'Staff Management',
// // //                 style: TextStyle(
// // //                   fontSize: responsive.getFontSize(18),
// // //                   fontWeight: FontWeight.w700,
// // //                   color: const Color(0xFF1F2937),
// // //                 ),
// // //               ),
// // //             ],
// // //           ),
// // //           actions: [
// // //             Padding(
// // //               padding: EdgeInsets.only(right: responsive.getSpacing(12)),
// // //               child: Center(
// // //                 child: Container(
// // //                   padding: EdgeInsets.symmetric(
// // //                     horizontal: responsive.getSpacing(12),
// // //                     vertical: responsive.getSpacing(6),
// // //                   ),
// // //                   decoration: BoxDecoration(
// // //                     color: const Color(0xFFEEF2FF),
// // //                     borderRadius: BorderRadius.circular(20),
// // //                   ),
// // //                   child: Row(
// // //                     mainAxisSize: MainAxisSize.min,
// // //                     children: [
// // //                       Icon(
// // //                         Icons.people,
// // //                         color: const Color(0xFF2563EB),
// // //                         size: responsive.getIconSize(16),
// // //                       ),
// // //                       SizedBox(width: responsive.getSpacing(6)),
// // //                       Text(
// // //                         '0 Member',
// // //                         style: TextStyle(
// // //                           color: const Color(0xFF2563EB),
// // //                           fontWeight: FontWeight.w600,
// // //                           fontSize: responsive.getFontSize(12),
// // //                         ),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         drawer: OrganizationrolesDrawer(
// // //           currentRole: widget.userRole,
// // //           onRoleSelected: (role) {}, organization: widget.organization,
// // //         ),
// // //         body: SafeArea(
// // //           child: LayoutBuilder(
// // //             builder: (context, constraints) => SingleChildScrollView(
// // //               padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //               child: ConstrainedBox(
// // //                 constraints: BoxConstraints(minHeight: constraints.maxHeight),
// // //                 child: IntrinsicHeight(
// // //                   child: Column(
// // //                     crossAxisAlignment: CrossAxisAlignment.start,
// // //                     children: [
// // //                       // ===================== INVITE SECTION =====================
// // //                       Container(
// // //                         decoration: BoxDecoration(
// // //                           color: Colors.white,
// // //                           borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
// // //                           boxShadow: [
// // //                             BoxShadow(
// // //                               color: Colors.black.withOpacity(0.05),
// // //                               blurRadius: 6,
// // //                               offset: const Offset(0, 2),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                         padding: EdgeInsets.all(responsive.getSpacing(24)),
// // //                         margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
// // //                         child: Column(
// // //                           crossAxisAlignment: CrossAxisAlignment.start,
// // //                           children: [
// // //                             Row(
// // //                               children: [
// // //                                 Icon(
// // //                                   Icons.person_add,
// // //                                   color: const Color(0xFF2563EB),
// // //                                   size: responsive.getIconSize(24),
// // //                                 ),
// // //                                 SizedBox(width: responsive.getSpacing(12)),
// // //                                 Text(
// // //                                   'Invite Staffs',
// // //                                   style: TextStyle(
// // //                                     fontSize: responsive.getFontSize(18),
// // //                                     fontWeight: FontWeight.bold,
// // //                                     color: const Color(0xFF1F2937),
// // //                                   ),
// // //                                 ),
// // //                               ],
// // //                             ),
// // //                             SizedBox(height: responsive.getSpacing(12)),
// // //                             Text(
// // //                               'Generate an invitation link for your staff.',
// // //                               style: TextStyle(
// // //                                 fontSize: responsive.getFontSize(14),
// // //                                 color: const Color(0xFF6B7280),
// // //                               ),
// // //                             ),
// // //                             SizedBox(height: responsive.getSpacing(20)),
// // //
// // //                             // Role Dropdown
// // //                             Text(
// // //                               'Staff Role',
// // //                               style: TextStyle(
// // //                                 fontSize: responsive.getFontSize(14),
// // //                                 fontWeight: FontWeight.w600,
// // //                                 color: const Color(0xFF374151),
// // //                               ),
// // //                             ),
// // //                             SizedBox(height: responsive.getSpacing(8)),
// // //                             Container(
// // //                               decoration: BoxDecoration(
// // //                                 border: Border.all(color: const Color(0xFFD1D5DB)),
// // //                                 borderRadius: BorderRadius.circular(8),
// // //                               ),
// // //                               child: DropdownButtonFormField<String>(
// // //                                 value: _selectedRole,
// // //                                 decoration: InputDecoration(
// // //                                   hintText: 'Select Role',
// // //                                   border: InputBorder.none,
// // //                                   contentPadding: EdgeInsets.symmetric(
// // //                                     horizontal: responsive.getSpacing(12),
// // //                                     vertical: responsive.getSpacing(12),
// // //                                   ),
// // //                                 ),
// // //                                 items: _staffRoles.map((role) {
// // //                                   return DropdownMenuItem(
// // //                                     value: role,
// // //                                     child: Text(role),
// // //                                   );
// // //                                 }).toList(),
// // //                                 onChanged: (value) {
// // //                                   setState(() => _selectedRole = value);
// // //                                 },
// // //                               ),
// // //                             ),
// // //                             SizedBox(height: responsive.getSpacing(24)),
// // //                             SizedBox(
// // //                               width: double.infinity,
// // //                               height: responsive.getButtonHeight(),
// // //                               child: ElevatedButton.icon(
// // //                                 onPressed: _selectedRole != null ? _generateInvitationLink : null,
// // //                                 style: ElevatedButton.styleFrom(
// // //                                   backgroundColor: const Color(0xFF2563EB),
// // //                                   shape: RoundedRectangleBorder(
// // //                                     borderRadius: BorderRadius.circular(12),
// // //                                   ),
// // //                                   elevation: 0,
// // //                                 ),
// // //                                 icon: Icon(
// // //                                   Icons.link,
// // //                                   size: responsive.getIconSize(20),
// // //                                 ),
// // //                                 label: Text(
// // //                                   'Generate Invitation Link',
// // //                                   style: TextStyle(
// // //                                     fontSize: responsive.getFontSize(15),
// // //                                     fontWeight: FontWeight.w600,
// // //                                     color: Colors.white,
// // //                                   ),
// // //                                 ),
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                       ),
// // //
// // //                       // ===================== GENERATED LINK =====================
// // //                       if (_generatedLink != null) ...[
// // //                         Container(
// // //                           decoration: BoxDecoration(
// // //                             color: const Color(0xFFE0F2FE),
// // //                             borderRadius: BorderRadius.circular(responsive.getSpacing(12)),
// // //                             border: Border.all(color: const Color(0xFF0284C7)),
// // //                           ),
// // //                           padding: EdgeInsets.all(responsive.getSpacing(16)),
// // //                           margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
// // //                           child: Column(
// // //                             crossAxisAlignment: CrossAxisAlignment.start,
// // //                             children: [
// // //                               Row(
// // //                                 children: [
// // //                                   Icon(
// // //                                     Icons.link,
// // //                                     color: const Color(0xFF0284C7),
// // //                                     size: responsive.getIconSize(20),
// // //                                   ),
// // //                                   SizedBox(width: responsive.getSpacing(8)),
// // //                                   Expanded(
// // //                                     child: Text(
// // //                                       _generatedLink!,
// // //                                       style: TextStyle(
// // //                                         fontSize: responsive.getFontSize(12),
// // //                                         color: const Color(0xFF0284C7),
// // //                                         fontWeight: FontWeight.w500,
// // //                                       ),
// // //                                       overflow: TextOverflow.ellipsis,
// // //                                     ),
// // //                                   ),
// // //                                   SizedBox(width: responsive.getSpacing(8)),
// // //                                   GestureDetector(
// // //                                     onTap: _copyLinkToClipboard,
// // //                                     child: Container(
// // //                                       padding: EdgeInsets.symmetric(
// // //                                         horizontal: responsive.getSpacing(12),
// // //                                         vertical: responsive.getSpacing(6),
// // //                                       ),
// // //                                       decoration: BoxDecoration(
// // //                                         color: const Color(0xFF0284C7),
// // //                                         borderRadius: BorderRadius.circular(6),
// // //                                       ),
// // //                                       child: Text(
// // //                                         _linkCopied ? 'Copied!' : 'Copy',
// // //                                         style: TextStyle(
// // //                                           fontSize: responsive.getFontSize(12),
// // //                                           color: Colors.white,
// // //                                           fontWeight: FontWeight.w600,
// // //                                         ),
// // //                                       ),
// // //                                     ),
// // //                                   ),
// // //                                 ],
// // //                               ),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                       ],
// // //
// // //                       // ===================== STAFF MEMBERS SECTION =====================
// // //                       Container(
// // //                         decoration: BoxDecoration(
// // //                           color: Colors.white,
// // //                           borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
// // //                           boxShadow: [
// // //                             BoxShadow(
// // //                               color: Colors.black.withOpacity(0.05),
// // //                               blurRadius: 6,
// // //                               offset: const Offset(0, 2),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                         padding: EdgeInsets.all(responsive.getSpacing(24)),
// // //                         child: Column(
// // //                           crossAxisAlignment: CrossAxisAlignment.start,
// // //                           children: [
// // //                             Row(
// // //                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                               children: [
// // //                                 Row(
// // //                                   children: [
// // //                                     Icon(
// // //                                       Icons.people,
// // //                                       color: const Color(0xFF2563EB),
// // //                                       size: responsive.getIconSize(24),
// // //                                     ),
// // //                                     SizedBox(width: responsive.getSpacing(12)),
// // //                                     Text(
// // //                                       'Staff Members (0)',
// // //                                       style: TextStyle(
// // //                                         fontSize: responsive.getFontSize(18),
// // //                                         fontWeight: FontWeight.bold,
// // //                                         color: const Color(0xFF1F2937),
// // //                                       ),
// // //                                     ),
// // //                                   ],
// // //                                 ),
// // //                               ],
// // //                             ),
// // //                             SizedBox(height: responsive.getSpacing(16)),
// // //
// // //                             // Search Fields
// // //                             _buildSearchField(responsive, 'Search by Name', Icons.person),
// // //                             SizedBox(height: responsive.getSpacing(12)),
// // //                             _buildSearchField(responsive, 'Search by Email', Icons.email),
// // //                             SizedBox(height: responsive.getSpacing(12)),
// // //                             _buildSearchField(responsive, 'Search by Phone', Icons.phone),
// // //                             SizedBox(height: responsive.getSpacing(24)),
// // //
// // //                             // Empty State
// // //                             Center(
// // //                               child: Column(
// // //                                 children: [
// // //                                   Icon(
// // //                                     Icons.people_outline,
// // //                                     size: responsive.getIconSize(60),
// // //                                     color: const Color(0xFFD1D5DB),
// // //                                   ),
// // //                                   SizedBox(height: responsive.getSpacing(16)),
// // //                                   Text(
// // //                                     'No staffs have been added yet.',
// // //                                     style: TextStyle(
// // //                                       fontSize: responsive.getFontSize(16),
// // //                                       color: const Color(0xFF6B7280),
// // //                                       fontWeight: FontWeight.w500,
// // //                                     ),
// // //                                   ),
// // //                                 ],
// // //                               ),
// // //                             ),
// // //                           ],
// // //                         ),
// // //                       ),
// // //                     ],
// // //                   ),
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildSearchField(ResponsiveHelper responsive, String hint, IconData icon) {
// // //     return TextField(
// // //       decoration: InputDecoration(
// // //         hintText: hint,
// // //         hintStyle: TextStyle(
// // //           color: const Color(0xFF9CA3AF),
// // //           fontSize: responsive.getFontSize(13),
// // //         ),
// // //         prefixIcon: Icon(
// // //           icon,
// // //           color: const Color(0xFF9CA3AF),
// // //           size: responsive.getIconSize(20),
// // //         ),
// // //         filled: true,
// // //         fillColor: const Color(0xFFF5F6F8),
// // //         border: OutlineInputBorder(
// // //           borderRadius: BorderRadius.circular(8),
// // //           borderSide: BorderSide.none,
// // //         ),
// // //         contentPadding: EdgeInsets.symmetric(
// // //           vertical: responsive.getSpacing(12),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   void _generateInvitationLink() {
// // //     setState(() {
// // //       _generatedLink = 'https://houseofram.in/invite/staff/${widget.organization.id}?role=$_selectedRole&token=xyz789';
// // //       _linkCopied = false;
// // //     });
// // //     ToastHelper.showSuccess('Invitation link generated for $_selectedRole!');
// // //   }
// // //
// // //   void _copyLinkToClipboard() {
// // //     if (_generatedLink == null) return;
// // //
// // //     setState(() => _linkCopied = true);
// // //     ToastHelper.showSuccess('Link copied to clipboard!');
// // //
// // //     Future.delayed(const Duration(seconds: 2), () {
// // //       if (mounted) setState(() => _linkCopied = false);
// // //     });
// // //   }
// // // }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/oragnization_drawer.dart';

class InviteStaffPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const InviteStaffPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<InviteStaffPage> createState() => _InviteStaffPageState();
}

class _InviteStaffPageState extends State<InviteStaffPage> {
  String? _selectedRole;
  String? _generatedLink;
  bool _linkCopied = false;
  int _staffCount = 0;
  List<Map<String, dynamic>> _staffsList = [];

  final List<String> _staffRoles = [
    'Accounting',
    'Logistics',
    'Factory Production',
    'HR & Administration',
    'Legal',
    'Procurement',
  ];

  @override
  void initState() {
    super.initState();
    _loadStaffs();
  }

  void _loadStaffs() {
    context.read<OrganizationBloc>().add(
      GetStaffsOfOrganization(widget.organization.id),
    );
  }

  void _generateInvitationLink() {
    context.read<OrganizationBloc>().add(
      InviteStaffToOrganization(
        organizationId: widget.organization.id,
        specificRole: _selectedRole!,
      ),
    );
  }

  void _copyLinkToClipboard() {
    if (_generatedLink == null) return;
    Clipboard.setData(ClipboardData(text: _generatedLink!));
    setState(() => _linkCopied = true);
    ToastHelper.showSuccess('Link copied!');
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _linkCopied = false);
    });
  }

  void _shareLink() {
    if (_generatedLink == null) return;
    try {
      Share.shareWithResult(_generatedLink!, subject: 'Staff Invitation Link');
    } catch (_) {
      ToastHelper.showError('Could not share link');
    }
  }

  void _showRemoveConfirmation(BuildContext ctx, String staffId) {
    showDialog(
      context: ctx,
      builder: (dialogCtx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_remove_outlined,
                  color: AppColors.accentBlue,
                  size: 22,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Remove Staff Member?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'This action cannot be undone.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 11,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogCtx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogCtx);
                          context.read<OrganizationBloc>().add(
                            RemoveStaffFromOrganization(
                              staffId: staffId,
                              orgId: widget.organization.id,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Remove',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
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

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(),
        drawer: OrganizationrolesDrawer(
          currentRole: widget.userRole,
          organization: widget.organization,
          onRoleSelected: (role) {},
        ),
        body: BlocListener<OrganizationBloc, OrganizationState>(
          listener: (ctx, state) {
            if (state is StaffInviteLinkGenerated) {
              setState(() {
                _generatedLink = state.inviteLink;
                _linkCopied = false;
              });
              ToastHelper.showSuccess('Invitation link generated!');
            } else if (state is StaffLoaded) {
              setState(() {
                _staffsList = state.staffs;
                _staffCount = state.staffs.length;
              });
            } else if (state is StaffRemoved) {
              ToastHelper.showSuccess('Staff member removed successfully');
              _loadStaffs();
            } else if (state is OrganizationError) {
              ToastHelper.showError(state.message);
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInviteSection(),
                  const SizedBox(height: 12),
                  if (_generatedLink != null) ...[
                    _buildGeneratedLinkSection(),
                    const SizedBox(height: 12),
                  ],
                  _buildStaffMembersSection(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
    leading: Builder(
      builder: (ctx) => IconButton(
        icon: const Icon(
          Icons.menu_rounded,
          color: AppColors.textPrimary,
          size: 20,
        ),
        onPressed: () => Scaffold.of(ctx).openDrawer(),
      ),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Staff Management',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                gradient: AppColors.gradient,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Text(
                'Invite and manage your team',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 9,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    actions: [
      Container(
        margin: const EdgeInsets.only(right: 12, top: 10, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.accentBlue.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.people_outline,
              color: AppColors.accentBlue,
              size: 12,
            ),
            const SizedBox(width: 4),
            Text(
              '$_staffCount Member${_staffCount == 1 ? '' : 's'}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    ],
  );

  // ── Invite Section ─────────────────────────────────────────────────────────

  Widget _buildInviteSection() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.person_add_outlined,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Invite Staff',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Generate an invitation link for your staff',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Role label
        const Text(
          'Staff Role',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecond,
          ),
        ),
        const SizedBox(height: 6),

        // Dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<String>(
              value: _selectedRole,
              decoration: const InputDecoration(
                hintText: 'Select Role',
                hintStyle: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 2),
                isDense: true,
              ),
              dropdownColor: AppColors.bgSurface,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.accentBlue,
                size: 18,
              ),
              isExpanded: true,
              items: _staffRoles
                  .map(
                    (role) => DropdownMenuItem(
                      value: role,
                      child: Text(
                        role,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedRole = v),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Generate button
        BlocBuilder<OrganizationBloc, OrganizationState>(
          builder: (ctx, state) {
            final isLoading = state is OrganizationLoading;
            return GestureDetector(
              onTap: (_selectedRole != null && !isLoading)
                  ? _generateInvitationLink
                  : null,
              child: Opacity(
                opacity: _selectedRole != null ? 1.0 : 0.5,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.link_rounded,
                                color: Colors.white,
                                size: 15,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Generate Invitation Link',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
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
          },
        ),
      ],
    ),
  );

  // ── Generated Link Section ─────────────────────────────────────────────────

  Widget _buildGeneratedLinkSection() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.link_rounded,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Invitation Link',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Link box
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Icon(
                  Icons.link_outlined,
                  color: Colors.white,
                  size: 14,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _generatedLink!,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: AppColors.accentBlue,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _copyLinkToClipboard,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _linkCopied ? Icons.check_rounded : Icons.copy_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        _linkCopied ? 'Copied!' : 'Copy',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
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
        const SizedBox(height: 10),

        // Action buttons
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: _shareLink,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentBlue.withOpacity(0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.send_rounded, color: Colors.white, size: 13),
                      SizedBox(width: 5),
                      Text(
                        'Share',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: _generateInvitationLink,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.accentBlue.withOpacity(0.3),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        color: AppColors.accentBlue,
                        size: 13,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'New Link',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentBlue,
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
  );

  // ── Staff Members Section ──────────────────────────────────────────────────

  Widget _buildStaffMembersSection() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.people_outline,
                color: Colors.white,
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Staff Members ($_staffCount)',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Text(
                    'All team members',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),
        const SizedBox(height: 10),

        if (_staffsList.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Column(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: const Icon(
                      Icons.people_outline,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'No staff added yet',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Generate a link above to invite team members',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: _staffsList.map((staff) => _staffItem(staff)).toList(),
          ),
      ],
    ),
  );

  Widget _staffItem(Map<String, dynamic> staff) {
    final name =
        staff['name'] as String? ?? staff['staffName'] as String? ?? 'Staff';
    final email = staff['email'] as String? ?? 'N/A';
    final role = staff['role'] as String? ?? '';
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  email,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (role.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.2),
                      ),
                    ),
                    child: Text(
                      role,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentBlue,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // More options
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'remove') {
                _showRemoveConfirmation(context, staff['_id'] as String);
              }
            },
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            itemBuilder: (_) => [
              PopupMenuItem<String>(
                value: 'remove',
                height: 36,
                child: Row(
                  children: const [
                    Icon(
                      Icons.person_remove_outlined,
                      color: AppColors.accentBlue,
                      size: 14,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Remove',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            icon: const Icon(
              Icons.more_vert,
              size: 18,
              color: AppColors.textMuted,
            ),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  // ── Card shell ─────────────────────────────────────────────────────────────

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}
