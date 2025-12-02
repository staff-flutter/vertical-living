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
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';


class InviteWorkersPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const InviteWorkersPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<InviteWorkersPage> createState() => _InviteWorkersPageState();
}

class _InviteWorkersPageState extends State<InviteWorkersPage> {
  String? _generatedLink;
  int _workersCount = 0;
  List<Map<String, dynamic>> _workersList = [];

  @override
  void initState() {
    super.initState();
    _loadProjectStage();
    _loadWorkers();
  }

  void _loadProjectStage() {
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
  }

  void _loadWorkers() {
    context.read<ProjectBloc>().add(
      GetWorkersByProject(widget.project.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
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
                Icons.people,
                color: Colors.white,
                size: responsive.getIconSize(20),
              ),
            ),
            SizedBox(width: responsive.getSpacing(12)),
            Text(
              'Workers Management',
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
              child: Container(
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
                      '$_workersCount Workers',
                      style: TextStyle(
                        color: const Color(0xFF2563EB),
                        fontWeight: FontWeight.w600,
                        fontSize: responsive.getFontSize(12),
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
      body: MultiBlocListener(
        listeners: [
          BlocListener<ProjectBloc, ProjectState>(
            listener: (context, state) {
              if (state is WorkerInviteLinkGenerated) {
                setState(() {
                  _generatedLink = state.inviteLink;
                });
                context.read<ProjectStageBloc>().add(UpdateProjectWorkers(widget.project.id, _workersList));
                ToastHelper.showSuccess('Worker invitation link generated!');
              } else if (state is WorkersLoaded) {
                setState(() {
                  _workersList = state.workers;
                  _workersCount = state.workers.length;
                });
                context.read<ProjectStageBloc>().add(UpdateProjectWorkers(widget.project.id, state.workers));
              } else if (state is WorkerRemoved) {
                ToastHelper.showSuccess('Worker removed successfully');
                _loadWorkers();
              } else if (state is ProjectError) {
                ToastHelper.showError(state.message);
              }
            },
          ),
          BlocListener<ProjectStageBloc, ProjectStageBlocState>(
            listener: (context, state) {
              if (state is ProjectStageLoaded) {
                setState(() {
                  _workersList = state.stageState.projectWorkers;
                  _workersCount = state.stageState.projectWorkers.length;
                });
              }
            },
          ),
        ],

        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Invite Section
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
                            'Invite Workers',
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
                        'Generate an invitation link for workers to join this project.',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(24)),

                      BlocBuilder<ProjectBloc, ProjectState>(
                        builder: (context, state) {
                          final isLoading = state is ProjectLoading;

                          return SizedBox(
                            width: double.infinity,
                            height: responsive.getButtonHeight(),
                            child: ElevatedButton.icon(
                              onPressed: isLoading ? null : _generateInvitationLink,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              icon: isLoading
                                  ? SizedBox(
                                height: responsive.getIconSize(20),
                                width: responsive.getIconSize(20),
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                                  : Icon(
                                Icons.link,
                                size: responsive.getIconSize(20),
                              ),
                              label: Text(
                                isLoading
                                    ? 'Generating...'
                                    : 'Generate Invitation Link',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(15),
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

                // Generated Link Section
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
                          padding: EdgeInsets.all(responsive.getSpacing(12)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _generatedLink!,
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(12),
                                    color: const Color(0xFF2563EB),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 2,
                                ),
                              ),
                              SizedBox(width: responsive.getSpacing(8)),
                              GestureDetector(
                                onTap: _copyLinkToClipboard,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: responsive.getSpacing(12),
                                    vertical: responsive.getSpacing(6),
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2563EB),
                                    borderRadius: BorderRadius.circular(6),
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
                              backgroundColor: const Color(0xFF25D366),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
                                fontSize: responsive.getFontSize(15),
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
                              backgroundColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
                                fontSize: responsive.getFontSize(15),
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
                              backgroundColor: const Color(0xFF9C27B0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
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
                                fontSize: responsive.getFontSize(15),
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

                // Workers List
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
                        children: [
                          Icon(
                            Icons.people,
                            color: const Color(0xFF2563EB),
                            size: responsive.getIconSize(24),
                          ),
                          SizedBox(width: responsive.getSpacing(12)),
                          Text(
                            'Workers ($_workersCount)',
                            style: TextStyle(
                              fontSize: responsive.getFontSize(18),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: responsive.getSpacing(24)),

                      BlocBuilder<ProjectBloc, ProjectState>(
                        builder: (context, state) {
                          if (_workersList.isEmpty) {
                            return Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: responsive.getIconSize(60),
                                    color: const Color(0xFFD1D5DB),
                                  ),
                                  SizedBox(height: responsive.getSpacing(16)),
                                  Text(
                                    'No workers added yet',
                                    style: TextStyle(
                                      fontSize: responsive.getFontSize(16),
                                      color: const Color(0xFF6B7280),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Column(
                            children: _workersList.map((worker) {
                              return _buildWorkerListItem(
                                context,
                                responsive,
                                worker,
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
      );
  }

  Widget _buildWorkerListItem(
      BuildContext context,
      ResponsiveHelper responsive,
      Map<String, dynamic> worker,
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
                (worker['name'] as String? ?? 'W')[0].toUpperCase(),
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
                  worker['name'] as String? ?? 'Worker',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  worker['email'] as String? ?? 'N/A',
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
                _showRemoveConfirmation(context, worker['_id'] as String);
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
    context.read<ProjectBloc>().add(
      InviteWorkerToProject(
        widget.organization.id,
        widget.project.id,
      ),
    );
  }

  void _copyLinkToClipboard() {
    if (_generatedLink == null) return;

    Clipboard.setData(ClipboardData(text: _generatedLink!));
    ToastHelper.showSuccess('Link copied to clipboard!');
  }

  void _shareOnWhatsApp() {
    if (_generatedLink == null) return;

    Share.shareWithResult(
      _generatedLink!,
      subject: 'Worker Invitation Link',
    );
  }

  void _shareLink() {
    if (_generatedLink == null) return;

    Share.shareWithResult(
      _generatedLink!,
      subject: 'Worker Invitation Link',
    );
  }

  void _showRemoveConfirmation(BuildContext context, String workerId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Worker'),
        content: const Text('Are you sure you want to remove this worker?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<ProjectBloc>().add(
                RemoveWorkerFromProject(
                  widget.organization.id,
                  workerId,
                  widget.project.id,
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
