// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:share_plus/share_plus.dart';
// import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
// import 'package:vertical_living/bloc/project/project_bloc.dart';
// import 'package:vertical_living/bloc/project/project_event.dart';
// import 'package:vertical_living/bloc/project/project_state.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
// import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/project.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:vertical_living/utiils/responsive_helper.dart';
// import 'package:vertical_living/utiils/toast_helper.dart';

// class InviteClientsPage extends StatefulWidget {
//   final Project project;
//   final Organization organization;
//   final UserRole userRole;

//   const InviteClientsPage({
//     Key? key,
//     required this.project,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<InviteClientsPage> createState() => _InviteClientsPageState();
// }

// class _InviteClientsPageState extends State<InviteClientsPage> {
//   String? _generatedLink;
//   int _clientsCount = 0;
//   List<Map<String, dynamic>> _clientsList = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadProjectStage();
//     _loadClients();
//   }

//   void _loadProjectStage() {
//     context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
//   }

//   void _loadClients() {
//     context.read<ProjectBloc>().add(
//       GetClientsByProject(widget.organization.id, widget.project.id),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         leading: Builder(
//           builder: (context) => Padding(
//             padding: EdgeInsets.only(left: responsive.getSpacing(12)),
//             child: IconButton(
//               icon: Icon(
//                 Icons.menu,
//                 color: const Color(0xFF374151),
//                 size: responsive.getIconSize(24),
//               ),
//               onPressed: () => Scaffold.of(context).openDrawer(),
//             ),
//           ),
//         ),
//         title: Row(
//           children: [
//             Container(
//               width: responsive.getIconContainerSize(36),
//               height: responsive.getIconContainerSize(36),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF10B981),
//                 borderRadius: BorderRadius.circular(6),
//               ),
//               child: Icon(
//                 Icons.person_add,
//                 color: Colors.white,
//                 size: responsive.getIconSize(20),
//               ),
//             ),
//             SizedBox(width: responsive.getSpacing(12)),
//             Text(
//               'Clients Management',
//               style: TextStyle(
//                 fontSize: responsive.getFontSize(18),
//                 fontWeight: FontWeight.w700,
//                 color: const Color(0xFF1F2937),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: EdgeInsets.only(right: responsive.getSpacing(12)),
//             child: Center(
//               child: Container(
//                 padding: EdgeInsets.symmetric(
//                   horizontal: responsive.getSpacing(12),
//                   vertical: responsive.getSpacing(6),
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFECFDF5),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       Icons.people,
//                       color: const Color(0xFF10B981),
//                       size: responsive.getIconSize(16),
//                     ),
//                     SizedBox(width: responsive.getSpacing(6)),
//                     Text(
//                       '$_clientsCount Clients',
//                       style: TextStyle(
//                         color: const Color(0xFF10B981),
//                         fontWeight: FontWeight.w600,
//                         fontSize: responsive.getFontSize(12),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       drawer: ProjectDetailPageDrawer(
//         project: widget.project,
//         organization: widget.organization,
//         userRole: widget.userRole,
//       ),
//       body: MultiBlocListener(
//         listeners: [
//           BlocListener<ProjectBloc, ProjectState>(
//             listener: (context, state) {
//               if (state is ClientInviteLinkGenerated) {
//                 setState(() {
//                   _generatedLink = state.inviteLink;
//                 });
//                 context.read<ProjectStageBloc>().add(UpdateProjectClients(widget.project.id, _clientsList));
//                 ToastHelper.showSuccess('Client invitation link generated!');
//               } else if (state is ClientsLoaded) {
//                 setState(() {
//                   _clientsList = state.clients;
//                   _clientsCount = state.clients.length;
//                 });
//                 context.read<ProjectStageBloc>().add(UpdateProjectClients(widget.project.id, state.clients));
//               } else if (state is ProjectError) {
//                 ToastHelper.showError(state.message);
//               }
//             },
//           ),
//           BlocListener<ProjectStageBloc, ProjectStageBlocState>(
//             listener: (context, state) {
//               if (state is ProjectStageLoaded) {
//                 setState(() {
//                   _clientsList = state.stageState.projectClients;
//                   _clientsCount = state.stageState.projectClients.length;
//                 });
//               }
//             },
//           ),
//         ],
//         child: SafeArea(
//           child: SingleChildScrollView(
//             padding: EdgeInsets.all(responsive.getSpacing(16)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Invite Section
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 6,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   padding: EdgeInsets.all(responsive.getSpacing(24)),
//                   margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.person_add,
//                             color: const Color(0xFF10B981),
//                             size: responsive.getIconSize(24),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Text(
//                             'Invite Clients',
//                             style: TextStyle(
//                               fontSize: responsive.getFontSize(18),
//                               fontWeight: FontWeight.bold,
//                               color: const Color(0xFF1F2937),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: responsive.getSpacing(12)),
//                       Text(
//                         'Generate an invitation link for clients to join this project.',
//                         style: TextStyle(
//                           fontSize: responsive.getFontSize(14),
//                           color: const Color(0xFF6B7280),
//                         ),
//                       ),
//                       SizedBox(height: responsive.getSpacing(24)),

//                       BlocBuilder<ProjectBloc, ProjectState>(
//                         builder: (context, state) {
//                           final isLoading = state is ProjectLoading;

//                           return SizedBox(
//                             width: double.infinity,
//                             height: responsive.getButtonHeight(),
//                             child: ElevatedButton.icon(
//                               onPressed: isLoading ? null : _generateInvitationLink,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFF10B981),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 elevation: 0,
//                               ),
//                               icon: isLoading
//                                   ? SizedBox(
//                                 height: responsive.getIconSize(20),
//                                 width: responsive.getIconSize(20),
//                                 child: const CircularProgressIndicator(
//                                   strokeWidth: 2,
//                                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                                 ),
//                               )
//                                   : Icon(
//                                 Icons.link,
//                                 size: responsive.getIconSize(20),
//                               ),
//                               label: Text(
//                                 isLoading ? 'Generating...' : 'Generate Invitation Link',
//                                 style: TextStyle(
//                                   fontSize: responsive.getFontSize(15),
//                                   fontWeight: FontWeight.w600,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),

//                 // Generated Link Section
//                 if (_generatedLink != null) ...[
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.05),
//                           blurRadius: 6,
//                           offset: const Offset(0, 2),
//                         ),
//                       ],
//                     ),
//                     padding: EdgeInsets.all(responsive.getSpacing(24)),
//                     margin: EdgeInsets.only(bottom: responsive.getSpacing(24)),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Invitation Link',
//                           style: TextStyle(
//                             fontSize: responsive.getFontSize(16),
//                             fontWeight: FontWeight.bold,
//                             color: const Color(0xFF1F2937),
//                           ),
//                         ),
//                         SizedBox(height: responsive.getSpacing(12)),
//                         Container(
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFF3F4F6),
//                             borderRadius: BorderRadius.circular(8),
//                             border: Border.all(color: const Color(0xFFE5E7EB)),
//                           ),
//                           padding: EdgeInsets.all(responsive.getSpacing(12)),
//                           child: Row(
//                             children: [
//                               Expanded(
//                                 child: Text(
//                                   _generatedLink!,
//                                   style: TextStyle(
//                                     fontSize: responsive.getFontSize(12),
//                                     color: const Color(0xFF10B981),
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                   overflow: TextOverflow.ellipsis,
//                                   maxLines: 2,
//                                 ),
//                               ),
//                               SizedBox(width: responsive.getSpacing(8)),
//                               GestureDetector(
//                                 onTap: _copyLinkToClipboard,
//                                 child: Container(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: responsive.getSpacing(12),
//                                     vertical: responsive.getSpacing(6),
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: const Color(0xFF10B981),
//                                     borderRadius: BorderRadius.circular(6),
//                                   ),
//                                   child: Icon(
//                                     Icons.copy,
//                                     color: Colors.white,
//                                     size: responsive.getIconSize(18),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: responsive.getSpacing(16)),

//                         // Share Buttons
//                         SizedBox(
//                           width: double.infinity,
//                           height: responsive.getButtonHeight(),
//                           child: ElevatedButton.icon(
//                             onPressed: _shareOnWhatsApp,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF25D366),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               elevation: 0,
//                             ),
//                             icon: Icon(
//                               Icons.send,
//                               size: responsive.getIconSize(18),
//                             ),
//                             label: Text(
//                               'Share on WhatsApp',
//                               style: TextStyle(
//                                 fontSize: responsive.getFontSize(15),
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: responsive.getSpacing(12)),
//                         SizedBox(
//                           width: double.infinity,
//                           height: responsive.getButtonHeight(),
//                           child: ElevatedButton.icon(
//                             onPressed: _shareLink,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF10B981),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               elevation: 0,
//                             ),
//                             icon: Icon(
//                               Icons.share,
//                               size: responsive.getIconSize(18),
//                             ),
//                             label: Text(
//                               'Copy Link',
//                               style: TextStyle(
//                                 fontSize: responsive.getFontSize(15),
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                         SizedBox(height: responsive.getSpacing(12)),
//                         SizedBox(
//                           width: double.infinity,
//                           height: responsive.getButtonHeight(),
//                           child: ElevatedButton.icon(
//                             onPressed: _generateInvitationLink,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF9C27B0),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               elevation: 0,
//                             ),
//                             icon: Icon(
//                               Icons.refresh,
//                               size: responsive.getIconSize(18),
//                             ),
//                             label: Text(
//                               'Generate New Link',
//                               style: TextStyle(
//                                 fontSize: responsive.getFontSize(15),
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],

//                 // Clients List
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(responsive.getSpacing(16)),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 6,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   padding: EdgeInsets.all(responsive.getSpacing(24)),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.people,
//                             color: const Color(0xFF10B981),
//                             size: responsive.getIconSize(24),
//                           ),
//                           SizedBox(width: responsive.getSpacing(12)),
//                           Text(
//                             'Clients ($_clientsCount)',
//                             style: TextStyle(
//                               fontSize: responsive.getFontSize(18),
//                               fontWeight: FontWeight.bold,
//                               color: const Color(0xFF1F2937),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: responsive.getSpacing(24)),

//                       BlocBuilder<ProjectBloc, ProjectState>(
//                         builder: (context, state) {
//                           if (_clientsList.isEmpty) {
//                             return Center(
//                               child: Column(
//                                 children: [
//                                   Icon(
//                                     Icons.people_outline,
//                                     size: responsive.getIconSize(60),
//                                     color: const Color(0xFFD1D5DB),
//                                   ),
//                                   SizedBox(height: responsive.getSpacing(16)),
//                                   Text(
//                                     'No clients added yet',
//                                     style: TextStyle(
//                                       fontSize: responsive.getFontSize(16),
//                                       color: const Color(0xFF6B7280),
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }

//                           return Column(
//                             children: _clientsList.map((client) {
//                               return _buildClientListItem(context, responsive, client);
//                             }).toList(),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildClientListItem(
//       BuildContext context,
//       ResponsiveHelper responsive,
//       Map<String, dynamic> client,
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
//               color: const Color(0xFF10B981),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Center(
//               child: Text(
//                 (client['name'] as String? ?? 'C')[0].toUpperCase(),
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
//                   client['name'] as String? ?? 'Client',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//                 SizedBox(height: responsive.getSpacing(4)),
//                 Text(
//                   client['email'] as String? ?? 'N/A',
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(12),
//                     color: const Color(0xFF6B7280),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Icon(
//             Icons.verified_user,
//             size: responsive.getIconSize(20),
//             color: const Color(0xFF10B981),
//           ),
//         ],
//       ),
//     );
//   }

//   void _generateInvitationLink() {
//     context.read<ProjectBloc>().add(
//       InviteClientToProject(
//         widget.project.id,
//         widget.organization.id,
//       ),
//     );
//   }

//   void _copyLinkToClipboard() {
//     if (_generatedLink == null) return;

//     Clipboard.setData(ClipboardData(text: _generatedLink!));
//     ToastHelper.showSuccess('Link copied to clipboard!');
//   }

//   void _shareOnWhatsApp() {
//     if (_generatedLink == null) return;

//     Share.shareWithResult(
//       _generatedLink!,
//       subject: 'Client Invitation Link',
//     );
//   }

//   void _shareLink() {
//     if (_generatedLink == null) return;

//     Share.shareWithResult(
//       _generatedLink!,
//       subject: 'Client Invitation Link',
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project/project_event.dart';
import 'package:vertical_living/bloc/project/project_state.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utiils/responsive_helper.dart';
import 'package:vertical_living/utiils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

class InviteClientsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const InviteClientsPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<InviteClientsPage> createState() => _InviteClientsPageState();
}

class _InviteClientsPageState extends State<InviteClientsPage> {
  String? _generatedLink;
  int _clientsCount = 0;
  List<Map<String, dynamic>> _clientsList = [];

  @override
  void initState() {
    super.initState();
    _loadProjectStage();
    _loadClients();
  }

  void _loadProjectStage() {
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
  }

  void _loadClients() {
    context.read<ProjectBloc>().add(
      GetClientsByProject(widget.organization.id, widget.project.id),
    );
  }

  void _generateInvitationLink() {
    context.read<ProjectBloc>().add(
      InviteClientToProject(widget.project.id, widget.organization.id),
    );
  }

  void _copyLinkToClipboard() {
    if (_generatedLink == null) return;
    Clipboard.setData(ClipboardData(text: _generatedLink!));
    ToastHelper.showSuccess('Link copied to clipboard!');
  }

  void _shareOnWhatsApp() {
    if (_generatedLink == null) return;
    Share.shareWithResult(_generatedLink!, subject: 'Client Invitation Link');
  }

  void _shareLink() {
    if (_generatedLink == null) return;
    Share.shareWithResult(_generatedLink!, subject: 'Client Invitation Link');
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      drawer: ProjectDetailPageDrawer(
        project: widget.project,
        organization: widget.organization,
        userRole: widget.userRole,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ProjectBloc, ProjectState>(
            listener: (context, state) {
              if (state is ClientInviteLinkGenerated) {
                setState(() => _generatedLink = state.inviteLink);
                context.read<ProjectStageBloc>().add(
                  UpdateProjectClients(widget.project.id, _clientsList),
                );
                ToastHelper.showSuccess('Client invitation link generated!');
              } else if (state is ClientsLoaded) {
                setState(() {
                  _clientsList = state.clients;
                  _clientsCount = state.clients.length;
                });
                context.read<ProjectStageBloc>().add(
                  UpdateProjectClients(widget.project.id, state.clients),
                );
              } else if (state is ProjectError) {
                ToastHelper.showError(state.message);
              }
            },
          ),
        ],
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInviteCard(r),
                SizedBox(height: r.getSpacing(16)),
                if (_generatedLink != null) ...[
                  _buildLinkCard(r),
                  SizedBox(height: r.getSpacing(16)),
                ],
                _buildClientsCard(r),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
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
          'Clients Management',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(17),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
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
            const SizedBox(width: 5),
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: Text(
                'Manage project clients',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(10),
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    actions: [
      Padding(
        padding: EdgeInsets.only(right: r.getSpacing(12)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accentBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: Icon(
                  Icons.people,
                  color: Colors.white,
                  size: r.getIconSize(15),
                ),
              ),
              const SizedBox(width: 5),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: Text(
                  '$_clientsCount Clients',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildInviteCard(ResponsiveHelper r) => Container(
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
      children: [
        Container(
          padding: EdgeInsets.all(r.getSpacing(16)),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person_add_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invite Clients',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(15),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Generate an invitation link to add clients',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: Colors.white.withOpacity(0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: BlocBuilder<ProjectBloc, ProjectState>(
            builder: (context, state) {
              final isLoading = state is ProjectLoading;
              return GestureDetector(
                onTap: isLoading ? null : _generateInvitationLink,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: isLoading ? null : AppColors.gradient,
                    color: isLoading ? AppColors.bgItem : null,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: isLoading
                        ? []
                        : [
                            BoxShadow(
                              color: AppColors.accentBlue.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      isLoading
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.accentBlue,
                              ),
                            )
                          : const Icon(
                              Icons.link_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                      const SizedBox(width: 8),
                      Text(
                        isLoading
                            ? 'Generating...'
                            : 'Generate Invitation Link',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: isLoading
                              ? AppColors.textSecond
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _buildLinkCard(ResponsiveHelper r) => Container(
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
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.link_rounded,
                color: Colors.white,
                size: 17,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Invitation Link',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: r.getSpacing(14)),
        Container(
          padding: EdgeInsets.all(r.getSpacing(12)),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _generatedLink!,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: AppColors.accentBlue,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _copyLinkToClipboard,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.copy_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: r.getSpacing(14)),
        Row(
          children: [
            Expanded(
              child: _actionBtn(
                'WhatsApp',
                Icons.send_rounded,
                const Color(0xFF25D366),
                _shareOnWhatsApp,
                r,
              ),
            ),
            SizedBox(width: r.getSpacing(10)),
            Expanded(
              child: _actionBtn(
                'Share Link',
                Icons.share_rounded,
                AppColors.accentBlue,
                _shareLink,
                r,
              ),
            ),
          ],
        ),
        SizedBox(height: r.getSpacing(10)),
        _actionBtn(
          'Generate New Link',
          Icons.refresh_rounded,
          const Color(0xFF8B5CF6),
          _generateInvitationLink,
          r,
          fullWidth: true,
        ),
      ],
    ),
  );

  Widget _actionBtn(
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
    ResponsiveHelper r, {
    bool fullWidth = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: fullWidth ? double.infinity : null,
        padding: EdgeInsets.symmetric(
          vertical: r.getSpacing(12),
          horizontal: r.getSpacing(14),
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: r.getIconSize(16)),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(13),
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientsCard(ResponsiveHelper r) => Container(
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
      children: [
        // Header
        Padding(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.people_outline,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Clients ($_clientsCount)',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (_clientsCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$_clientsCount active',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),

        // ── List directly from _clientsList state (no BlocBuilder) ──
        _clientsList.isEmpty
            ? Padding(
                padding: EdgeInsets.symmetric(vertical: r.getSpacing(40)),
                child: Center(
                  child: Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        child: Icon(
                          Icons.people_outline,
                          size: r.getIconSize(48),
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: r.getSpacing(12)),
                      Text(
                        'No clients added yet',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: r.getSpacing(6)),
                      Text(
                        'Generate a link above to invite clients',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(12),
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _clientsList.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: 1, color: Color(0xFFEEEEEE)),
                itemBuilder: (_, i) => _clientTile(_clientsList[i], r),
              ),
      ],
    ),
  );

  Widget _clientTile(Map<String, dynamic> client, ResponsiveHelper r) {
    final name = client['name'] as String? ?? 'Client';
    final email = client['email'] as String? ?? 'N/A';
    final initial = name[0].toUpperCase();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: r.getSpacing(16),
        vertical: r.getSpacing(12),
      ),
      child: Row(
        children: [
          Container(
            width: r.getIconContainerSize(42),
            height: r.getIconContainerSize(42),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                initial,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: r.getFontSize(16),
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
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(11),
                    color: AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 13,
                  color: Color(0xFF10B981),
                ),
                const SizedBox(width: 4),
                Text(
                  'Verified',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(10),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
