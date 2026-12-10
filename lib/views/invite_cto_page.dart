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

// class InviteCTOPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const InviteCTOPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<InviteCTOPage> createState() => _InviteCTOPageState();
// }

// class _InviteCTOPageState extends State<InviteCTOPage> {
//   String? _generatedLink;
//   bool _linkCopied = false;
//   int _ctoCount = 0;
//   List<Map<String, dynamic>> _ctosList = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadCTOs();
//   }

//   void _loadCTOs() {
//     context.read<OrganizationBloc>().add(
//       GetCTOsOfOrganization(widget.organization.id),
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
//                 'CTO Management',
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
//                             '$_ctoCount Member',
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
//             if (state is CTOInviteLinkGenerated) {
//               setState(() {
//                 _generatedLink = state.inviteLink;
//                 _linkCopied = false;
//               });
//               ToastHelper.showSuccess('CTO invitation link generated!');
//             } else if (state is CTOLoaded) {
//               setState(() {
//                 _ctosList = state.ctos;
//                 _ctoCount = state.ctos.length;
//               });
//             } else if (state is CTORemoved) {
//               ToastHelper.showSuccess('CTO member removed successfully');
//               _loadCTOs();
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
//                             borderRadius: BorderRadius.circular(
//                               responsive.getSpacing(16),
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.05),
//                                 blurRadius: 6,
//                                 offset: const Offset(0, 2),
//                               ),
//                             ],
//                           ),
//                           padding: EdgeInsets.all(responsive.getSpacing(24)),
//                           margin: EdgeInsets.only(
//                             bottom: responsive.getSpacing(24),
//                           ),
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
//                                     'Invite CTOs',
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
//                                 'Invite CTOs to your organization by generating a link.',
//                                 style: TextStyle(
//                                   fontSize: responsive.getFontSize(14),
//                                   color: const Color(0xFF6B7280),
//                                 ),
//                               ),
//                               SizedBox(height: responsive.getSpacing(24)),
//                               BlocBuilder<OrganizationBloc, OrganizationState>(
//                                 builder: (context, state) {
//                                   final isLoading =
//                                       state is OrganizationLoading;

//                                   return SizedBox(
//                                     width: double.infinity,
//                                     height: responsive.getButtonHeight(),
//                                     child: ElevatedButton.icon(
//                                       onPressed: isLoading
//                                           ? null
//                                           : _generateInvitationLink,
//                                       style: ElevatedButton.styleFrom(
//                                         backgroundColor: const Color(
//                                           0xFF2563EB,
//                                         ),
//                                         shape: RoundedRectangleBorder(
//                                           borderRadius: BorderRadius.circular(
//                                             12,
//                                           ),
//                                         ),
//                                         elevation: 0,
//                                       ),
//                                       icon: isLoading
//                                           ? SizedBox(
//                                               height: responsive.getIconSize(
//                                                 20,
//                                               ),
//                                               width: responsive.getIconSize(20),
//                                               child:
//                                                   const CircularProgressIndicator(
//                                                     strokeWidth: 2,
//                                                     valueColor:
//                                                         AlwaysStoppedAnimation<
//                                                           Color
//                                                         >(Colors.white),
//                                                   ),
//                                             )
//                                           : Icon(
//                                               Icons.link,
//                                               size: responsive.getIconSize(20),
//                                             ),
//                                       label: Text(
//                                         isLoading
//                                             ? 'Generating...'
//                                             : 'Generate Invitation Link',
//                                         style: TextStyle(
//                                           fontSize: responsive.getFontSize(15),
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
//                                 responsive.getSpacing(16),
//                               ),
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
//                               bottom: responsive.getSpacing(24),
//                             ),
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
//                                     responsive.getSpacing(12),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Expanded(
//                                         child: Text(
//                                           _generatedLink!,
//                                           style: TextStyle(
//                                             fontSize: responsive.getFontSize(
//                                               12,
//                                             ),
//                                             color: const Color(0xFF2563EB),
//                                             fontWeight: FontWeight.w500,
//                                           ),
//                                           overflow: TextOverflow.ellipsis,
//                                           maxLines: 2,
//                                         ),
//                                       ),
//                                       SizedBox(width: responsive.getSpacing(8)),
//                                       GestureDetector(
//                                         onTap: _copyLinkToClipboard,
//                                         child: Container(
//                                           padding: EdgeInsets.symmetric(
//                                             horizontal: responsive.getSpacing(
//                                               12,
//                                             ),
//                                             vertical: responsive.getSpacing(6),
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: const Color(0xFF2563EB),
//                                             borderRadius: BorderRadius.circular(
//                                               6,
//                                             ),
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
//                                       backgroundColor: const Color(0xFF25D366),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(12),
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
//                                         fontSize: responsive.getFontSize(15),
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
//                                       backgroundColor: const Color(0xFF2563EB),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(12),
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
//                                         fontSize: responsive.getFontSize(15),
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
//                                       backgroundColor: const Color(0xFF9C27B0),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(12),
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
//                                         fontSize: responsive.getFontSize(15),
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

//                         // ===================== CTO MEMBERS SECTION =====================
//                         Container(
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(
//                               responsive.getSpacing(16),
//                             ),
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
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Icon(
//                                         Icons.people,
//                                         color: const Color(0xFF2563EB),
//                                         size: responsive.getIconSize(24),
//                                       ),
//                                       SizedBox(
//                                         width: responsive.getSpacing(12),
//                                       ),
//                                       Text(
//                                         'CTO Members ($_ctoCount)',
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

//                               // CTO List or Empty State
//                               BlocBuilder<OrganizationBloc, OrganizationState>(
//                                 builder: (context, state) {
//                                   if (_ctosList.isEmpty) {
//                                     return Center(
//                                       child: Column(
//                                         children: [
//                                           Icon(
//                                             Icons.people_outline,
//                                             size: responsive.getIconSize(60),
//                                             color: const Color(0xFFD1D5DB),
//                                           ),
//                                           SizedBox(
//                                             height: responsive.getSpacing(16),
//                                           ),
//                                           Text(
//                                             'No CTOs have been added yet.',
//                                             style: TextStyle(
//                                               fontSize: responsive.getFontSize(
//                                                 16,
//                                               ),
//                                               color: const Color(0xFF6B7280),
//                                               fontWeight: FontWeight.w500,
//                                             ),
//                                           ),
//                                           SizedBox(
//                                             height: responsive.getSpacing(8),
//                                           ),
//                                           Text(
//                                             'Generate a link to invite.',
//                                             style: TextStyle(
//                                               fontSize: responsive.getFontSize(
//                                                 14,
//                                               ),
//                                               color: const Color(0xFF9CA3AF),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     );
//                                   }

//                                   return Column(
//                                     children: _ctosList.map((cto) {
//                                       return _buildCTOListItem(
//                                         context,
//                                         responsive,
//                                         cto,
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

//   Widget _buildCTOListItem(
//     BuildContext context,
//     ResponsiveHelper responsive,
//     Map<String, dynamic> cto,
//   ) {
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
//                 (cto['name'] as String? ?? 'C')[0].toUpperCase(),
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
//                   cto['name'] as String? ?? 'CTO',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(4)),
//                 Text(
//                   cto['email'] as String? ?? 'N/A',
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
//                 _showRemoveConfirmation(context, cto['_id'] as String);
//               }
//             },
//             itemBuilder: (BuildContext context) => [
//               PopupMenuItem<String>(
//                 value: 'remove',
//                 child: Row(
//                   children: [
//                     const Icon(Icons.delete_outline, color: Colors.red),
//                     SizedBox(width: responsive.getSpacing(8)),
//                     const Text('Remove', style: TextStyle(color: Colors.red)),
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
//       InviteCTOToOrganization(widget.organization.id),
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

//     final message = 'Join our organization as CTO: $_generatedLink';

//     try {
//       Share.shareWithResult(_generatedLink!, subject: 'CTO Invitation Link');
//     } catch (e) {
//       ToastHelper.showError('Could not share link');
//     }
//   }

//   void _shareLink() {
//     if (_generatedLink == null) return;

//     Share.shareWithResult(_generatedLink!, subject: 'CTO Invitation Link');
//   }

//   void _showRemoveConfirmation(BuildContext context, String ctoId) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Remove CTO'),
//         content: const Text('Are you sure you want to remove this CTO?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(dialogContext);
//               context.read<OrganizationBloc>().add(
//                 RemoveCTOFromOrganization(
//                   ctoId: ctoId,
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

class InviteCTOPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const InviteCTOPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<InviteCTOPage> createState() => _InviteCTOPageState();
}

class _InviteCTOPageState extends State<InviteCTOPage> {
  String? _generatedLink;
  int _ctoCount = 0;
  List<Map<String, dynamic>> _ctosList = [];

  @override
  void initState() {
    super.initState();
    _loadCTOs();
  }

  void _loadCTOs() {
    context.read<OrganizationBloc>().add(
      GetCTOsOfOrganization(widget.organization.id),
    );
  }

  void _generateInvitationLink() {
    context.read<OrganizationBloc>().add(
      InviteCTOToOrganization(widget.organization.id),
    );
  }

  void _copyLink() {
    if (_generatedLink == null) return;
    Clipboard.setData(ClipboardData(text: _generatedLink!));
    ToastHelper.showSuccess('Link copied to clipboard!');
  }

  void _shareLink() {
    if (_generatedLink == null) return;
    Share.shareWithResult(_generatedLink!, subject: 'CTO Invitation Link');
  }

  void _showRemoveConfirmation(BuildContext context, String ctoId) {
    showDialog(
      context: context,
      builder: (dc) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Remove CTO',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        content: const Text(
          'Are you sure you want to remove this CTO?',
          style: TextStyle(fontFamily: 'Poppins', color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dc),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(dc);
              context.read<OrganizationBloc>().add(
                RemoveCTOFromOrganization(
                  ctoId: ctoId,
                  orgId: widget.organization.id,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Remove',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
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

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: _buildAppBar(r),
        drawer: OrganizationrolesDrawer(
          currentRole: widget.userRole,
          organization: widget.organization,
          onRoleSelected: (role) {},
        ),
        body: BlocListener<OrganizationBloc, OrganizationState>(
          listener: (context, state) {
            if (state is CTOInviteLinkGenerated) {
              setState(() {
                _generatedLink = state.inviteLink;
              });
              ToastHelper.showSuccess('CTO invitation link generated!');
            } else if (state is CTOLoaded) {
              setState(() {
                _ctosList = state.ctos;
                _ctoCount = state.ctos.length;
              });
            } else if (state is CTORemoved) {
              ToastHelper.showSuccess('CTO removed successfully');
              _loadCTOs();
            } else if (state is OrganizationError) {
              ToastHelper.showError(state.message);
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Invite Card ─────────────────────────────────────
                  _card(
                    r,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _cardHeader(
                          r,
                          Icons.person_add_outlined,
                          'Invite CTOs',
                        ),
                        SizedBox(height: r.getSpacing(6)),
                        Text(
                          'Invite CTOs to your organization by generating a link.',
                          style: TextStyle(
                            fontSize: r.getFontSize(13),
                            color: AppColors.textSecond,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        SizedBox(height: r.getSpacing(20)),
                        BlocBuilder<OrganizationBloc, OrganizationState>(
                          builder: (context, state) {
                            final loading = state is OrganizationLoading;
                            return _gradientButton(
                              r: r,
                              label: loading
                                  ? 'Generating...'
                                  : 'Generate Invitation Link',
                              icon: Icons.link_rounded,
                              loading: loading,
                              onTap: loading ? null : _generateInvitationLink,
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // ── Generated Link Card ──────────────────────────────
                  if (_generatedLink != null) ...[
                    SizedBox(height: r.getSpacing(16)),
                    _card(
                      r,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _cardHeader(r, Icons.link_rounded, 'Invitation Link'),
                          SizedBox(height: r.getSpacing(12)),
                          // link box
                          Container(
                            padding: EdgeInsets.all(r.getSpacing(12)),
                            decoration: BoxDecoration(
                              color: AppColors.bgItem,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.accentBlue.withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _generatedLink!,
                                    style: TextStyle(
                                      fontSize: r.getFontSize(12),
                                      color: AppColors.accentBlue,
                                      fontFamily: 'Poppins',
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                SizedBox(width: r.getSpacing(8)),
                                GestureDetector(
                                  onTap: _copyLink,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: AppColors.gradient,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.copy_rounded,
                                      color: Colors.white,
                                      size: r.getIconSize(16),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: r.getSpacing(12)),
                          // WhatsApp
                          _outlineButton(
                            r: r,
                            label: 'Share on WhatsApp',
                            icon: Icons.send_rounded,
                            color: const Color(0xFF25D366),
                            onTap: _shareLink,
                          ),
                          SizedBox(height: r.getSpacing(10)),
                          // Share
                          _gradientButton(
                            r: r,
                            label: 'Share Link',
                            icon: Icons.share_rounded,
                            onTap: _shareLink,
                          ),
                          SizedBox(height: r.getSpacing(10)),
                          // Regenerate
                          _outlineButton(
                            r: r,
                            label: 'Generate New Link',
                            icon: Icons.refresh_rounded,
                            color: AppColors.accentBlue,
                            onTap: _generateInvitationLink,
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ── CTO Members Card ─────────────────────────────────
                  SizedBox(height: r.getSpacing(16)),
                  _card(
                    r,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _cardHeader(r, Icons.people_outline, 'CTO Members'),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.gradient,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$_ctoCount',
                                style: TextStyle(
                                  fontSize: r.getFontSize(12),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: r.getSpacing(16)),
                        if (_ctosList.isEmpty)
                          _emptyState(
                            r,
                            'No CTOs added yet.\nGenerate a link to invite.',
                          )
                        else
                          ...(_ctosList.map(
                            (cto) => _memberTile(
                              context,
                              r,
                              cto,
                              nameKey: 'name',
                              onRemove: () => _showRemoveConfirmation(
                                context,
                                cto['_id'] as String,
                              ),
                            ),
                          )),
                      ],
                    ),
                  ),
                  SizedBox(height: r.getSpacing(32)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── APP BAR ────────────────────────────────────────────────────────────────
  PreferredSizeWidget _buildAppBar(ResponsiveHelper r) => PreferredSize(
    preferredSize: const Size.fromHeight(kToolbarHeight),
    child: Container(
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: Icon(
              Icons.menu,
              color: Colors.white,
              size: r.getIconSize(24),
            ),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: Text(
          'CTO Management',
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontFamily: 'Poppins',
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: r.getSpacing(12)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.people_outline,
                    color: Colors.white,
                    size: r.getIconSize(15),
                  ),
                  SizedBox(width: r.getSpacing(5)),
                  Text(
                    '$_ctoCount',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: r.getFontSize(13),
                      fontFamily: 'Poppins',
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

  // ── SHARED WIDGETS ─────────────────────────────────────────────────────────
  Widget _card(ResponsiveHelper r, {required Widget child}) => Container(
    width: double.infinity,
    margin: EdgeInsets.zero,
    padding: EdgeInsets.all(r.getSpacing(20)),
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: AppColors.accentBlue.withOpacity(0.07),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );

  Widget _cardHeader(ResponsiveHelper r, IconData icon, String title) => Row(
    children: [
      Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, color: Colors.white, size: r.getIconSize(16)),
      ),
      SizedBox(width: r.getSpacing(10)),
      Text(
        title,
        style: TextStyle(
          fontSize: r.getFontSize(15),
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          fontFamily: 'Poppins',
        ),
      ),
    ],
  );

  Widget _gradientButton({
    required ResponsiveHelper r,
    required String label,
    required IconData icon,
    VoidCallback? onTap,
    bool loading = false,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: r.getButtonHeight(),
      decoration: BoxDecoration(
        gradient: onTap != null ? AppColors.gradient : null,
        color: onTap == null ? AppColors.bgItem : null,
        borderRadius: BorderRadius.circular(12),
        boxShadow: onTap != null
            ? [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, color: Colors.white, size: r.getIconSize(18)),
                  SizedBox(width: r.getSpacing(8)),
                  Flexible(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: r.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    ),
  );

  Widget _outlineButton({
    required ResponsiveHelper r,
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: r.getButtonHeight(),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: r.getIconSize(18)),
            SizedBox(width: r.getSpacing(8)),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontFamily: 'Poppins',
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _memberTile(
    BuildContext context,
    ResponsiveHelper r,
    Map<String, dynamic> member, {
    required String nameKey,
    required VoidCallback onRemove,
  }) {
    final name = (member[nameKey] ?? member['name'] ?? 'Unknown').toString();
    final email = (member['email'] ?? 'No email').toString();
    final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(10)),
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              gradient: AppColors.gradient,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontFamily: 'Poppins',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  email,
                  style: TextStyle(
                    fontSize: r.getFontSize(11),
                    color: AppColors.textSecond,
                    fontFamily: 'Poppins',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'remove') onRemove();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'remove',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Colors.red.shade400,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text('Remove', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
            icon: Icon(
              Icons.more_vert,
              size: r.getIconSize(20),
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(ResponsiveHelper r, String message) => Center(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(24)),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: r.getIconSize(48),
            color: AppColors.textMuted,
          ),
          SizedBox(height: r.getSpacing(12)),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textSecond,
              fontFamily: 'Poppins',
              height: 1.5,
            ),
          ),
        ],
      ),
    ),
  );
}
