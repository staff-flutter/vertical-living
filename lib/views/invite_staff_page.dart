import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vertical_living/bloc/organization/organization_bloc.dart';
import 'package:vertical_living/bloc/organization/organization_event.dart';
import 'package:vertical_living/bloc/organization/organization_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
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
    'Procurement'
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

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: Builder(
            builder: (context) => Padding(
              padding: EdgeInsets.only(left: responsive.getSpacing(12)),
              child: IconButton(
                icon: Icon(
                  Icons.menu,
                  color: const Color(0xFF374151),
                  size: responsive.getIconSize(24),
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ),
          title: Row(
            children: [
              Container(
                width: responsive.getIconContainerSize(36),
                height: responsive.getIconContainerSize(36),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: responsive.getIconSize(20),
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Text(
                'Staff Management',
                style: TextStyle(
                  fontSize: responsive.getFontSize(18),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: responsive.getSpacing(12)),
              child: Center(
                child: BlocBuilder<OrganizationBloc, OrganizationState>(
                  builder: (context, state) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.getSpacing(12),
                        vertical: responsive.getSpacing(6),
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.people,
                            color: const Color(0xFF2563EB),
                            size: responsive.getIconSize(16),
                          ),
                          SizedBox(width: responsive.getSpacing(6)),
                          Text(
                            '$_staffCount Member',
                            style: TextStyle(
                              color: const Color(0xFF2563EB),
                              fontWeight: FontWeight.w600,
                              fontSize: responsive.getFontSize(12),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        drawer: OrganizationrolesDrawer(
          currentRole: widget.userRole,
          organization: widget.organization,
          onRoleSelected: (role) {},
        ),
        body: BlocListener<OrganizationBloc, OrganizationState>(
          listener: (context, state) {
            if (state is StaffInviteLinkGenerated) {
              setState(() {
                _generatedLink = state.inviteLink;
                _linkCopied = false;
              });
              ToastHelper.showSuccess('Staff invitation link generated!');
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
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.all(responsive.getSpacing(16)),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ===================== INVITE SECTION =====================
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                            BorderRadius.circular(responsive.getSpacing(16)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(responsive.getSpacing(24)),
                          margin:
                          EdgeInsets.only(bottom: responsive.getSpacing(24)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_add,
                                    color: const Color(0xFF2563EB),
                                    size: responsive.getIconSize(24),
                                  ),
                                  SizedBox(width: responsive.getSpacing(12)),
                                  Text(
                                    'Invite Staffs',
                                    style: TextStyle(
                                      fontSize: responsive.getFontSize(18),
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF1F2937),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: responsive.getSpacing(12)),
                              Text(
                                'Generate an invitation link for your staff.',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                              SizedBox(height: responsive.getSpacing(20)),

                              // Role Dropdown
                              Text(
                                'Staff Role',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF374151),
                                ),
                              ),
                              SizedBox(height: responsive.getSpacing(8)),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                      color: const Color(0xFFD1D5DB)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: DropdownButtonFormField<String>(
                                  value: _selectedRole,
                                  decoration: InputDecoration(
                                    hintText: 'Select Role',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: responsive.getSpacing(12),
                                      vertical: responsive.getSpacing(12),
                                    ),
                                  ),
                                  items: _staffRoles.map((role) {
                                    return DropdownMenuItem(
                                      value: role,
                                      child: Text(role),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedRole = value);
                                  },
                                ),
                              ),
                              SizedBox(height: responsive.getSpacing(24)),
                              BlocBuilder<OrganizationBloc, OrganizationState>(
                                builder: (context, state) {
                                  final isLoading = state is OrganizationLoading;

                                  return SizedBox(
                                    width: double.infinity,
                                    height: responsive.getButtonHeight(),
                                    child: ElevatedButton.icon(
                                      onPressed: (_selectedRole != null &&
                                          !isLoading)
                                          ? _generateInvitationLink
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                        const Color(0xFF2563EB),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(12),
                                        ),
                                        elevation: 0,
                                      ),
                                      icon: isLoading
                                          ? SizedBox(
                                        height: responsive.getIconSize(20),
                                        width: responsive.getIconSize(20),
                                        child:
                                        const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                          AlwaysStoppedAnimation<
                                              Color>(Colors.white),
                                        ),
                                      )
                                          : Icon(
                                        Icons.link,
                                        size:
                                        responsive.getIconSize(20),
                                      ),
                                      label: Text(
                                        isLoading
                                            ? 'Generating...'
                                            : 'Generate Invitation Link',
                                        style: TextStyle(
                                          fontSize:
                                          responsive.getFontSize(15),
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        // ===================== GENERATED LINK SECTION =====================
                        if (_generatedLink != null) ...[
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(
                                  responsive.getSpacing(16)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            padding: EdgeInsets.all(responsive.getSpacing(24)),
                            margin: EdgeInsets.only(
                                bottom: responsive.getSpacing(24)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Invitation Link',
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(16),
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1F2937),
                                  ),
                                ),
                                SizedBox(height: responsive.getSpacing(12)),
                                Container(
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F4F6),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                    ),
                                  ),
                                  padding: EdgeInsets.all(
                                      responsive.getSpacing(12)),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _generatedLink!,
                                          style: TextStyle(
                                            fontSize:
                                            responsive.getFontSize(12),
                                            color: const Color(0xFF2563EB),
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 2,
                                        ),
                                      ),
                                      SizedBox(
                                          width: responsive.getSpacing(8)),
                                      GestureDetector(
                                        onTap: _copyLinkToClipboard,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal:
                                            responsive.getSpacing(12),
                                            vertical: responsive.getSpacing(6),
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF2563EB),
                                            borderRadius:
                                            BorderRadius.circular(6),
                                          ),
                                          child: Icon(
                                            Icons.copy,
                                            color: Colors.white,
                                            size: responsive.getIconSize(18),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: responsive.getSpacing(16)),

                                // Share Buttons
                                SizedBox(
                                  width: double.infinity,
                                  height: responsive.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: _shareOnWhatsApp,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                      const Color(0xFF25D366),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    icon: Icon(
                                      Icons.send,
                                      size: responsive.getIconSize(18),
                                    ),
                                    label: Text(
                                      'Share on WhatsApp',
                                      style: TextStyle(
                                        fontSize:
                                        responsive.getFontSize(15),
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: responsive.getSpacing(12)),
                                SizedBox(
                                  width: double.infinity,
                                  height: responsive.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: _shareLink,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                      const Color(0xFF2563EB),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    icon: Icon(
                                      Icons.share,
                                      size: responsive.getIconSize(18),
                                    ),
                                    label: Text(
                                      'Copy Link',
                                      style: TextStyle(
                                        fontSize:
                                        responsive.getFontSize(15),
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: responsive.getSpacing(12)),
                                SizedBox(
                                  width: double.infinity,
                                  height: responsive.getButtonHeight(),
                                  child: ElevatedButton.icon(
                                    onPressed: _generateInvitationLink,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                      const Color(0xFF9C27B0),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    icon: Icon(
                                      Icons.refresh,
                                      size: responsive.getIconSize(18),
                                    ),
                                    label: Text(
                                      'Generate New Link',
                                      style: TextStyle(
                                        fontSize:
                                        responsive.getFontSize(15),
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // ===================== STAFF MEMBERS SECTION =====================
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                                responsive.getSpacing(16)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: EdgeInsets.all(responsive.getSpacing(24)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.people,
                                        color: const Color(0xFF2563EB),
                                        size: responsive.getIconSize(24),
                                      ),
                                      SizedBox(width: responsive.getSpacing(12)),
                                      Text(
                                        'Staff Members ($_staffCount)',
                                        style: TextStyle(
                                          fontSize: responsive.getFontSize(18),
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF1F2937),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: responsive.getSpacing(24)),

                              // Staff List or Empty State
                              BlocBuilder<OrganizationBloc, OrganizationState>(
                                builder: (context, state) {
                                  if (_staffsList.isEmpty) {
                                    return Center(
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.people_outline,
                                            size: responsive.getIconSize(60),
                                            color: const Color(0xFFD1D5DB),
                                          ),
                                          SizedBox(
                                              height: responsive
                                                  .getSpacing(16)),
                                          Text(
                                            'No staffs have been added yet.',
                                            style: TextStyle(
                                              fontSize:
                                              responsive.getFontSize(16),
                                              color:
                                              const Color(0xFF6B7280),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  return Column(
                                    children: _staffsList.map((staff) {
                                      return _buildStaffListItem(
                                        context,
                                        responsive,
                                        staff,
                                      );
                                    }).toList(),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStaffListItem(
      BuildContext context,
      ResponsiveHelper responsive,
      Map<String, dynamic> staff,
      ) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: responsive.getIconContainerSize(40),
            height: responsive.getIconContainerSize(40),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                (staff['name'] as String? ?? 'S')[0].toUpperCase(),
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: responsive.getFontSize(16),
                ),
              ),
            ),
          ),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff['name'] as String? ?? 'Staff',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  staff['email'] as String? ?? 'N/A',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'remove') {
                _showRemoveConfirmation(context, staff['_id'] as String);
              }
            },
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'remove',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline, color: Colors.red),
                    SizedBox(width: responsive.getSpacing(8)),
                    const Text(
                      'Remove',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
            icon: Icon(
              Icons.more_vert,
              size: responsive.getIconSize(20),
              color: const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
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
    ToastHelper.showSuccess('Link copied to clipboard!');

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _linkCopied = false);
    });
  }

  void _shareOnWhatsApp() {
    if (_generatedLink == null) return;

    final message = 'Join our organization as Staff: $_generatedLink';
    final whatsappUrl = 'https://wa.me/?text=${Uri.encodeComponent(message)}';

    try {
      // For Android
      Share.shareWithResult(_generatedLink!,
          subject: 'Join as Staff Member');
    } catch (e) {
      ToastHelper.showError('Could not open WhatsApp');
    }
  }

  void _shareLink() {
    if (_generatedLink == null) return;

    Share.shareWithResult(
      _generatedLink!,
      subject: 'Staff Invitation Link',
    );
  }

  void _showRemoveConfirmation(BuildContext context, String staffId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Staff'),
        content: const Text('Are you sure you want to remove this staff member?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<OrganizationBloc>().add(
                RemoveStaffFromOrganization(
                  staffId: staffId,
                  orgId: widget.organization.id,
                ),
              );
            },
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../bloc/organization/organization_bloc.dart';
// import '../bloc/organization/organization_event.dart';
// import '../bloc/organization/organization_state.dart';
// import '../models/organization.dart';
// import '../models/user_role.dart';
// import '../utils/responsive_helper.dart';
// import '../utils/toast_helper.dart';
// import '../widgets/oragnization_drawer.dart';
//
// class InviteStaffPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;
//
//   const InviteStaffPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);
//
//   @override
//   State<InviteStaffPage> createState() => _InviteStaffPageState();
// }
//
// class _InviteStaffPageState extends State<InviteStaffPage> {
//   String? _selectedRole;
//   String? _generatedLink;
//   bool _linkCopied = false;
//   int _staffCount = 0;
//   List<Map<String, dynamic>> _staffsList = [];
//
//   final List<String> _staffRoles = [
//     'Accounting',
//     'Logistics',
//     'Factory Production',
//     'HR & Administration',
//     'Legal',
//     'Procurement'
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     // Load existing staffs
//     _loadStaffs();
//   }
//
//   void _loadStaffs() {
//     context.read<OrganizationBloc>().add(
//       GetStaffsOfOrganization(widget.organization.id),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//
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
//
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
//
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
//
//                         // ===================== GENERATED LINK =====================
//                         if (_generatedLink != null) ...[
//                           Container(
//                             decoration: BoxDecoration(
//                               color: const Color(0xFFE0F2FE),
//                               borderRadius: BorderRadius.circular(
//                                   responsive.getSpacing(12)),
//                               border: Border.all(
//                                   color: const Color(0xFF0284C7)),
//                             ),
//                             padding: EdgeInsets.all(responsive.getSpacing(16)),
//                             margin: EdgeInsets.only(
//                                 bottom: responsive.getSpacing(24)),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Icon(
//                                       Icons.link,
//                                       color: const Color(0xFF0284C7),
//                                       size: responsive.getIconSize(20),
//                                     ),
//                                     SizedBox(width: responsive.getSpacing(8)),
//                                     Expanded(
//                                       child: Text(
//                                         _generatedLink!,
//                                         style: TextStyle(
//                                           fontSize:
//                                           responsive.getFontSize(12),
//                                           color: const Color(0xFF0284C7),
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                     ),
//                                     SizedBox(width: responsive.getSpacing(8)),
//                                     GestureDetector(
//                                       onTap: _copyLinkToClipboard,
//                                       child: Container(
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: responsive.getSpacing(12),
//                                           vertical: responsive.getSpacing(6),
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: const Color(0xFF0284C7),
//                                           borderRadius:
//                                           BorderRadius.circular(6),
//                                         ),
//                                         child: Text(
//                                           _linkCopied ? 'Copied!' : 'Copy',
//                                           style: TextStyle(
//                                             fontSize:
//                                             responsive.getFontSize(12),
//                                             color: Colors.white,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//
//                         // ===================== STAFF MEMBERS SECTION =====================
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
//                               SizedBox(height: responsive.getSpacing(16)),
//
//                               // Search Fields
//                               _buildSearchField(responsive, 'Search by Name',
//                                   Icons.person),
//                               SizedBox(height: responsive.getSpacing(12)),
//                               _buildSearchField(responsive, 'Search by Email',
//                                   Icons.email),
//                               SizedBox(height: responsive.getSpacing(12)),
//                               _buildSearchField(responsive, 'Search by Phone',
//                                   Icons.phone),
//                               SizedBox(height: responsive.getSpacing(24)),
//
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
//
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
//
//   Widget _buildSearchField(
//       ResponsiveHelper responsive, String hint, IconData icon) {
//     return TextField(
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: TextStyle(
//           color: const Color(0xFF9CA3AF),
//           fontSize: responsive.getFontSize(13),
//         ),
//         prefixIcon: Icon(
//           icon,
//           color: const Color(0xFF9CA3AF),
//           size: responsive.getIconSize(20),
//         ),
//         filled: true,
//         fillColor: const Color(0xFFF5F6F8),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide.none,
//         ),
//         contentPadding: EdgeInsets.symmetric(
//           vertical: responsive.getSpacing(12),
//         ),
//       ),
//     );
//   }
//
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
//
//   void _generateInvitationLink() {
//     context.read<OrganizationBloc>().add(
//       InviteStaffToOrganization(
//         organizationId: widget.organization.id,
//         specificRole: _selectedRole!,
//       ),
//     );
//   }
//
//   void _copyLinkToClipboard() {
//     if (_generatedLink == null) return;
//
//     setState(() => _linkCopied = true);
//     ToastHelper.showSuccess('Link copied to clipboard!');
//
//     Future.delayed(const Duration(seconds: 2), () {
//       if (mounted) setState(() => _linkCopied = false);
//     });
//   }
//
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
//
//
// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import '../bloc/organization/organization_bloc.dart';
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
// //
// //   String? _selectedRole;
// //   String? _generatedLink;
// //   bool _linkCopied = false;
// //   final List<String> _staffRoles = ['Manager', 'Supervisor', 'Coordinator', 'Analyst'];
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
// //                 child: Container(
// //                   padding: EdgeInsets.symmetric(
// //                     horizontal: responsive.getSpacing(12),
// //                     vertical: responsive.getSpacing(6),
// //                   ),
// //                   decoration: BoxDecoration(
// //                     color: const Color(0xFFEEF2FF),
// //                     borderRadius: BorderRadius.circular(20),
// //                   ),
// //                   child: Row(
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       Icon(
// //                         Icons.people,
// //                         color: const Color(0xFF2563EB),
// //                         size: responsive.getIconSize(16),
// //                       ),
// //                       SizedBox(width: responsive.getSpacing(6)),
// //                       Text(
// //                         '0 Member',
// //                         style: TextStyle(
// //                           color: const Color(0xFF2563EB),
// //                           fontWeight: FontWeight.w600,
// //                           fontSize: responsive.getFontSize(12),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //               ),
// //             ),
// //           ],
// //         ),
// //         drawer: OrganizationrolesDrawer(
// //           currentRole: widget.userRole,
// //           onRoleSelected: (role) {}, organization: widget.organization,
// //         ),
// //         body: SafeArea(
// //           child: LayoutBuilder(
// //             builder: (context, constraints) => SingleChildScrollView(
// //               padding: EdgeInsets.all(responsive.getSpacing(16)),
// //               child: ConstrainedBox(
// //                 constraints: BoxConstraints(minHeight: constraints.maxHeight),
// //                 child: IntrinsicHeight(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       // ===================== INVITE SECTION =====================
// //                       Container(
// //                         decoration: BoxDecoration(
// //                           color: Colors.white,
// //                           borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
// //                           boxShadow: [
// //                             BoxShadow(
// //                               color: Colors.black.withOpacity(0.05),
// //                               blurRadius: 6,
// //                               offset: const Offset(0, 2),
// //                             ),
// //                           ],
// //                         ),
// //                         padding: EdgeInsets.all(responsive.getSpacing(24)),
// //                         margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             Row(
// //                               children: [
// //                                 Icon(
// //                                   Icons.person_add,
// //                                   color: const Color(0xFF2563EB),
// //                                   size: responsive.getIconSize(24),
// //                                 ),
// //                                 SizedBox(width: responsive.getSpacing(12)),
// //                                 Text(
// //                                   'Invite Staffs',
// //                                   style: TextStyle(
// //                                     fontSize: responsive.getFontSize(18),
// //                                     fontWeight: FontWeight.bold,
// //                                     color: const Color(0xFF1F2937),
// //                                   ),
// //                                 ),
// //                               ],
// //                             ),
// //                             SizedBox(height: responsive.getSpacing(12)),
// //                             Text(
// //                               'Generate an invitation link for your staff.',
// //                               style: TextStyle(
// //                                 fontSize: responsive.getFontSize(14),
// //                                 color: const Color(0xFF6B7280),
// //                               ),
// //                             ),
// //                             SizedBox(height: responsive.getSpacing(20)),
// //
// //                             // Role Dropdown
// //                             Text(
// //                               'Staff Role',
// //                               style: TextStyle(
// //                                 fontSize: responsive.getFontSize(14),
// //                                 fontWeight: FontWeight.w600,
// //                                 color: const Color(0xFF374151),
// //                               ),
// //                             ),
// //                             SizedBox(height: responsive.getSpacing(8)),
// //                             Container(
// //                               decoration: BoxDecoration(
// //                                 border: Border.all(color: const Color(0xFFD1D5DB)),
// //                                 borderRadius: BorderRadius.circular(8),
// //                               ),
// //                               child: DropdownButtonFormField<String>(
// //                                 value: _selectedRole,
// //                                 decoration: InputDecoration(
// //                                   hintText: 'Select Role',
// //                                   border: InputBorder.none,
// //                                   contentPadding: EdgeInsets.symmetric(
// //                                     horizontal: responsive.getSpacing(12),
// //                                     vertical: responsive.getSpacing(12),
// //                                   ),
// //                                 ),
// //                                 items: _staffRoles.map((role) {
// //                                   return DropdownMenuItem(
// //                                     value: role,
// //                                     child: Text(role),
// //                                   );
// //                                 }).toList(),
// //                                 onChanged: (value) {
// //                                   setState(() => _selectedRole = value);
// //                                 },
// //                               ),
// //                             ),
// //                             SizedBox(height: responsive.getSpacing(24)),
// //                             SizedBox(
// //                               width: double.infinity,
// //                               height: responsive.getButtonHeight(),
// //                               child: ElevatedButton.icon(
// //                                 onPressed: _selectedRole != null ? _generateInvitationLink : null,
// //                                 style: ElevatedButton.styleFrom(
// //                                   backgroundColor: const Color(0xFF2563EB),
// //                                   shape: RoundedRectangleBorder(
// //                                     borderRadius: BorderRadius.circular(12),
// //                                   ),
// //                                   elevation: 0,
// //                                 ),
// //                                 icon: Icon(
// //                                   Icons.link,
// //                                   size: responsive.getIconSize(20),
// //                                 ),
// //                                 label: Text(
// //                                   'Generate Invitation Link',
// //                                   style: TextStyle(
// //                                     fontSize: responsive.getFontSize(15),
// //                                     fontWeight: FontWeight.w600,
// //                                     color: Colors.white,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //
// //                       // ===================== GENERATED LINK =====================
// //                       if (_generatedLink != null) ...[
// //                         Container(
// //                           decoration: BoxDecoration(
// //                             color: const Color(0xFFE0F2FE),
// //                             borderRadius: BorderRadius.circular(responsive.getSpacing(12)),
// //                             border: Border.all(color: const Color(0xFF0284C7)),
// //                           ),
// //                           padding: EdgeInsets.all(responsive.getSpacing(16)),
// //                           margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
// //                           child: Column(
// //                             crossAxisAlignment: CrossAxisAlignment.start,
// //                             children: [
// //                               Row(
// //                                 children: [
// //                                   Icon(
// //                                     Icons.link,
// //                                     color: const Color(0xFF0284C7),
// //                                     size: responsive.getIconSize(20),
// //                                   ),
// //                                   SizedBox(width: responsive.getSpacing(8)),
// //                                   Expanded(
// //                                     child: Text(
// //                                       _generatedLink!,
// //                                       style: TextStyle(
// //                                         fontSize: responsive.getFontSize(12),
// //                                         color: const Color(0xFF0284C7),
// //                                         fontWeight: FontWeight.w500,
// //                                       ),
// //                                       overflow: TextOverflow.ellipsis,
// //                                     ),
// //                                   ),
// //                                   SizedBox(width: responsive.getSpacing(8)),
// //                                   GestureDetector(
// //                                     onTap: _copyLinkToClipboard,
// //                                     child: Container(
// //                                       padding: EdgeInsets.symmetric(
// //                                         horizontal: responsive.getSpacing(12),
// //                                         vertical: responsive.getSpacing(6),
// //                                       ),
// //                                       decoration: BoxDecoration(
// //                                         color: const Color(0xFF0284C7),
// //                                         borderRadius: BorderRadius.circular(6),
// //                                       ),
// //                                       child: Text(
// //                                         _linkCopied ? 'Copied!' : 'Copy',
// //                                         style: TextStyle(
// //                                           fontSize: responsive.getFontSize(12),
// //                                           color: Colors.white,
// //                                           fontWeight: FontWeight.w600,
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ],
// //                           ),
// //                         ),
// //                       ],
// //
// //                       // ===================== STAFF MEMBERS SECTION =====================
// //                       Container(
// //                         decoration: BoxDecoration(
// //                           color: Colors.white,
// //                           borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
// //                           boxShadow: [
// //                             BoxShadow(
// //                               color: Colors.black.withOpacity(0.05),
// //                               blurRadius: 6,
// //                               offset: const Offset(0, 2),
// //                             ),
// //                           ],
// //                         ),
// //                         padding: EdgeInsets.all(responsive.getSpacing(24)),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             Row(
// //                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                               children: [
// //                                 Row(
// //                                   children: [
// //                                     Icon(
// //                                       Icons.people,
// //                                       color: const Color(0xFF2563EB),
// //                                       size: responsive.getIconSize(24),
// //                                     ),
// //                                     SizedBox(width: responsive.getSpacing(12)),
// //                                     Text(
// //                                       'Staff Members (0)',
// //                                       style: TextStyle(
// //                                         fontSize: responsive.getFontSize(18),
// //                                         fontWeight: FontWeight.bold,
// //                                         color: const Color(0xFF1F2937),
// //                                       ),
// //                                     ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
// //                             SizedBox(height: responsive.getSpacing(16)),
// //
// //                             // Search Fields
// //                             _buildSearchField(responsive, 'Search by Name', Icons.person),
// //                             SizedBox(height: responsive.getSpacing(12)),
// //                             _buildSearchField(responsive, 'Search by Email', Icons.email),
// //                             SizedBox(height: responsive.getSpacing(12)),
// //                             _buildSearchField(responsive, 'Search by Phone', Icons.phone),
// //                             SizedBox(height: responsive.getSpacing(24)),
// //
// //                             // Empty State
// //                             Center(
// //                               child: Column(
// //                                 children: [
// //                                   Icon(
// //                                     Icons.people_outline,
// //                                     size: responsive.getIconSize(60),
// //                                     color: const Color(0xFFD1D5DB),
// //                                   ),
// //                                   SizedBox(height: responsive.getSpacing(16)),
// //                                   Text(
// //                                     'No staffs have been added yet.',
// //                                     style: TextStyle(
// //                                       fontSize: responsive.getFontSize(16),
// //                                       color: const Color(0xFF6B7280),
// //                                       fontWeight: FontWeight.w500,
// //                                     ),
// //                                   ),
// //                                 ],
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ],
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
// //   Widget _buildSearchField(ResponsiveHelper responsive, String hint, IconData icon) {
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
// //   void _generateInvitationLink() {
// //     setState(() {
// //       _generatedLink = 'https://houseofram.in/invite/staff/${widget.organization.id}?role=$_selectedRole&token=xyz789';
// //       _linkCopied = false;
// //     });
// //     ToastHelper.showSuccess('Invitation link generated for $_selectedRole!');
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
// // }
