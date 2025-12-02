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
  bool _linkCopied = false;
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
                'CTO Management',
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
                            '$_ctoCount Member',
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
            if (state is CTOInviteLinkGenerated) {
              setState(() {
                _generatedLink = state.inviteLink;
                _linkCopied = false;
              });
              ToastHelper.showSuccess('CTO invitation link generated!');
            } else if (state is CTOLoaded) {
              setState(() {
                _ctosList = state.ctos;
                _ctoCount = state.ctos.length;
              });
            } else if (state is CTORemoved) {
              ToastHelper.showSuccess('CTO member removed successfully');
              _loadCTOs();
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
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_add,
                                    color: const Color(0xFF2563EB),
                                    size: responsive.getIconSize(24),
                                  ),
                                  SizedBox(width: responsive.getSpacing(12)),
                                  Text(
                                    'Invite CTOs',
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
                                'Invite CTOs to your organization by generating a link.',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  color: const Color(0xFF6B7280),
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
                                      onPressed: isLoading ? null : _generateInvitationLink,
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

                        // ===================== CTO MEMBERS SECTION =====================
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
                                        'CTO Members ($_ctoCount)',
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

                              // CTO List or Empty State
                              BlocBuilder<OrganizationBloc, OrganizationState>(
                                builder: (context, state) {
                                  if (_ctosList.isEmpty) {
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
                                            'No CTOs have been added yet.',
                                            style: TextStyle(
                                              fontSize:
                                              responsive.getFontSize(16),
                                              color:
                                              const Color(0xFF6B7280),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          SizedBox(
                                              height: responsive
                                                  .getSpacing(8)),
                                          Text(
                                            'Generate a link to invite.',
                                            style: TextStyle(
                                              fontSize:
                                              responsive.getFontSize(14),
                                              color:
                                              const Color(0xFF9CA3AF),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  return Column(
                                    children: _ctosList.map((cto) {
                                      return _buildCTOListItem(
                                        context,
                                        responsive,
                                        cto,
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

  Widget _buildCTOListItem(
      BuildContext context,
      ResponsiveHelper responsive,
      Map<String, dynamic> cto,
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
                (cto['name'] as String? ?? 'C')[0].toUpperCase(),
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
                  cto['name'] as String? ?? 'CTO',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  cto['email'] as String? ?? 'N/A',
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
                _showRemoveConfirmation(context, cto['_id'] as String);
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
      InviteCTOToOrganization(widget.organization.id),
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

    final message = 'Join our organization as CTO: $_generatedLink';

    try {
      Share.shareWithResult(
        _generatedLink!,
        subject: 'CTO Invitation Link',
      );
    } catch (e) {
      ToastHelper.showError('Could not share link');
    }
  }

  void _shareLink() {
    if (_generatedLink == null) return;

    Share.shareWithResult(
      _generatedLink!,
      subject: 'CTO Invitation Link',
    );
  }

  void _showRemoveConfirmation(BuildContext context, String ctoId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove CTO'),
        content: const Text('Are you sure you want to remove this CTO?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<OrganizationBloc>().add(
                RemoveCTOFromOrganization(
                  ctoId: ctoId,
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
