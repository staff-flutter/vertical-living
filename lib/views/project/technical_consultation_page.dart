import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/utils/safe_area_wrapper.dart';
import 'package:vertical_living/views/project/payment_page.dart';
import 'package:vertical_living/views/schedule/work_schedule_overview_page.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';

import '../../services/core/user_service.dart';
import '../../services/staff/staff assignment service.dart';
import '../../services/technical_consultation_apis.dart';

enum ChatType { text, attachment }

class ChatItem {
  final String sender;
  final DateTime time;
  final ChatType type;
  final String? message; // for text
  final String? filePath; // for local file
  final String? fileName; // for display
  final String? mime; // image/jpeg, application/pdf, etc.

  ChatItem.text({
    required this.sender,
    required this.time,
    required String message,
  })  : type = ChatType.text,
        message = message,
        filePath = null,
        fileName = null,
        mime = null;

  ChatItem.attachment({
    required this.sender,
    required this.time,
    required String filePath,
    required String fileName,
    required String mime,
  })  : type = ChatType.attachment,
        message = null,
        filePath = filePath,
        fileName = fileName,
        mime = mime;
}

class TechnicalConsultationPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const TechnicalConsultationPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.organization,
  }) : super(key: key);

  @override
  State<TechnicalConsultationPage> createState() =>
      _TechnicalConsultationPageState();
}

class _TechnicalConsultationPageState extends State<TechnicalConsultationPage> {
  final TextEditingController _messageController = TextEditingController();

  // In-memory chat feed
  final List<ChatItem> _feed = [];

  // Pending files to be sent
  final List<ChatItem> _pendingFiles = [];

  Map<String, dynamic>? _timer;
  bool _submittingComplete = false;
  String? _assignedStaffId;
  final ValueNotifier<List<Map<String, dynamic>>> _messages = ValueNotifier([]);
  bool _loadingMessages = true;
  String? _editingMessageId;
  String? _editingMessageText;
  String? _assignedStaffName;
  String? _stageId;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;

  Organization get organization => widget.organization;

  @override
  void initState() {
    super.initState();
    _loadStageInfo();
    _loadTimer();
    _loadAssignedStaff();
    _fetchMessages();
  }

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final res = await TechnicalConsultationApi.getMessages(widget.project.id);
      if (mounted && res.success && res.data != null) {
        setState(() {
          _stageInfo = res.data;
          _loadingStageInfo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingStageInfo = false);
      }
    }
  }

  Future<void> _fetchMessages() async {
    setState(() => _loadingMessages = true);

    final res = await TechnicalConsultationApi.getMessages(widget.project.id);

    if (res.success && res.data != null) {
      final timerJson = res.data!['timer'] as Map<String, dynamic>?;
      final messagesJson = res.data!['messages'] as List<dynamic>? ?? [];

      setState(() {
        _timer = timerJson;
        _messages.value = messagesJson.cast<Map<String, dynamic>>();
      });
    } else {
      ToastHelper.showError(res.message);
    }
    setState(() => _loadingMessages = false);
  }

  Future<void> _editMessage() async {
    if (_editingMessageId == null) return;
    final userId = await UserService.getCurrentUserId();

    if (userId == null) {
      ToastHelper.showError('User not authenticated');
      return;
    }
    final res = await TechnicalConsultationApi.editMessage(
      projectId: widget.project.id,
      messageId: _editingMessageId!,
      senderId: userId,
      message: _editingMessageText ?? "",
      senderRole: widget.userRole.name,
    );

    if (res.success) {
      setState(() {
        _editingMessageId = null;
        _editingMessageText = null;
      });
      await _fetchMessages();
    } else {
      ToastHelper.showError(res.message);
    }
  }

  Future<void> _deleteMessage(String messageId) async {
    final res = await TechnicalConsultationApi.deleteMessage(
      projectId: widget.project.id,
      messageId: messageId,
    );
    if (res.success) {
      await _fetchMessages();
    } else {
      ToastHelper.showError(res.message);
    }
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'TechnicalConsultationModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (e) {
      // Handle error silently
    }
  }

  Future<DateTime?> _pickDateTime(BuildContext context, DateTime initial) async {
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d == null) return null;
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  Future<void> _updateTimerField(String field, DateTime value) async {
    // TODO: call your backend to persist. After success, update local state:
    setState(() {
      _timer = {...?_timer, field: value.toIso8601String()};
    });
    ToastHelper.showSuccess('$field updated');
  }

  Future<void> _loadTimer() async {
    try {
      final techConsultationResponse =
      await TechnicalConsultationApi.getMessages(widget.project.id);

      if (techConsultationResponse.success &&
          techConsultationResponse.data != null) {
        final stageId = techConsultationResponse.data!['_id'] as String?;
        final timerData =
        techConsultationResponse.data!['timer'] as Map<String, dynamic>?;

        if (mounted && stageId != null) {
          setState(() {
            _stageId = stageId;
            _timer = timerData;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _stageId = 'temp-${widget.project.id}';
            _timer = {
              'startedAt': DateTime.now().toIso8601String(),
              'deadLine':
              DateTime.now().add(const Duration(days: 15)).toIso8601String(),
            };
          });
        }
      }
    } catch (e) {
      debugPrint('Timer loading failed: $e');
    }
  }

  Future<void> _editTechnicalConsultationDeadline() async {
    if (_stageId == null) {
      ToastHelper.showError(
          'Technical consultation stage ID not available. Please refresh the page.');
      return;
    }

    final currentDeadline = _timer != null && _timer!['deadLine'] != null
        ? DateTime.parse(_timer!['deadLine'])
        : DateTime.now().add(const Duration(days: 30));

    final now = DateTime.now();
    DateTime selectedDateTime =
    currentDeadline.isBefore(now) ? now : currentDeadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Deadline'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Deadline: ${currentDeadline.toString().substring(0, 16)}'),
            const SizedBox(height: 16),
            StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  Text('Selected: ${selectedDateTime.toString().substring(0, 16)}'),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: selectedDateTime.isBefore(now)
                            ? now
                            : selectedDateTime,
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                        );
                        if (time != null) {
                          setState(() {
                            selectedDateTime = DateTime(
                              date.year,
                              date.month,
                              date.day,
                              time.hour,
                              time.minute,
                            );
                          });
                        }
                      }
                    },
                    child: const Text('Select Date & Time'),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final response = await TechnicalConsultationApi.setDeadline(
                  projectId: widget.project.id,
                  formId: _stageId!,
                  deadline: selectedDateTime,
                );

                if (response.success) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                  await Future.delayed(Duration(milliseconds: 500));
                  await _loadTimer();
                  setState(() {});
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                ToastHelper.showError('Failed to update deadline');
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;

        canAccess = true; // Technical consultation is always accessible
        if (state is ProjectStageLoaded) {
          isCompleted = state.stageState.techConsultationCompleted;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: Padding(
              padding: EdgeInsets.only(left: responsive.getSpacing(12)),
              child: BackButtonWidget(
                color: const Color(0xFF374151),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WorkScheduleOverviewPage(
                        project: widget.project,
                        organization: widget.organization,
                        userRole: widget.userRole,
                      ),
                    ),
                  );
                },
              ),
            ),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: Icon(Icons.menu,
                      color: const Color(0xFF374151),
                      size: responsive.getIconSize(24)),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ],
            title: Text(
              'Technical Consultation',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
            centerTitle: true,
          ),
          drawer: ProjectDetailPageDrawer(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),
          body: _buildMainContent(responsive, canAccess, isCompleted),
          resizeToAvoidBottomInset: true,
        );
      },
    );
  }

  Widget _buildErrorContent(ResponsiveHelper responsive) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          children: [
            _buildErrorBox(responsive),
            SizedBox(height: responsive.getSpacing(24)),
            _buildMainContentWithoutExpanded(responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(
      ResponsiveHelper responsive,
      bool canAccess,
      bool isCompleted,
      ) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _fetchMessages,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Column(
              children: [
                SizedBox(height: responsive.getSpacing(16)),
                _buildActionButtons(responsive, canAccess, isCompleted),
                SizedBox(height: responsive.getSpacing(16)),
                _buildStageTimings(responsive),
                SizedBox(height: responsive.getSpacing(16)),
                Container(
                  margin: EdgeInsets.symmetric(horizontal: responsive.getSpacing(16)),
                  child: StaffAssignmentWidget(
                    project: widget.project,
                    organization: widget.organization,
                    userRole: widget.userRole,
                    stageName: 'TechnicalConsultationModel',
                    assignedStaffId: _assignedStaffId,
                    assignedStaffName: _assignedStaffName,
                    onStaffAssigned: (staffId, staffName) {
                      setState(() {
                        _assignedStaffId = staffId;
                        _assignedStaffName = staffName;
                      });
                    },
                  ),
                ),
                SizedBox(height: responsive.getSpacing(16)),
                _buildChatSection(responsive),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainContentWithoutExpanded(ResponsiveHelper responsive) {
    return Column(
      children: [
        _buildStageTimings(responsive),
        SizedBox(height: responsive.getSpacing(16)),
        Container(
          margin: EdgeInsets.symmetric(horizontal: responsive.getSpacing(16)),
          child: StaffAssignmentWidget(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
            stageName: 'TechnicalConsultationModel',
            assignedStaffId: _assignedStaffId,
            assignedStaffName: _assignedStaffName,
            onStaffAssigned: (staffId, staffName) {
              setState(() {
                _assignedStaffId = staffId;
                _assignedStaffName = staffName;
              });
            },
          ),
        ),
        SizedBox(height: responsive.getSpacing(16)),
        _buildChatSection(responsive),
      ],
    );
  }

  // Chat UI
  Widget _buildChatSection(ResponsiveHelper responsive) {
    const double listHeight = 260; // comfortable space

    return Container(
      margin: EdgeInsets.symmetric(horizontal: responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Icon(Icons.chat_bubble_outline,
                    size: responsive.getIconSize(20),
                    color: const Color(0xFF2563EB)),
                SizedBox(width: responsive.getSpacing(8)),
                Text('Discussion',
                    style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1F2937))),
              ],
            ),
          ),
          SizedBox(
            height: listHeight,
            child: ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: _messages,
              builder: (context, feed, _) => feed.isEmpty
                  ? _buildChatHeader(responsive)
                  : ListView.builder(
                padding: EdgeInsets.all(responsive.getSpacing(12)),
                itemCount: feed.length,
                itemBuilder: (ctx, i) {
                  final msg = feed[i];
                  final isEditing = _editingMessageId == msg['_id'];

                  String sender = 'Unknown';
                  if (msg['sender'] is Map) {
                    final senderMap = msg['sender'] as Map<String, dynamic>;
                    sender = senderMap?['username'] ?? senderMap?['staffName'] ?? 'Unknown';
                  } else if (msg['sender'] is String) {
                    sender = msg['sender'];
                  }

                  final avatarText = sender.isNotEmpty
                      ? sender.substring(0, 1).toUpperCase()
                      : 'U';
                  final editedRole =
                  msg['isEdited'] == true ? msg['senderRole'] : null;
                  final attachments =
                      (msg['attachments'] as List<dynamic>?) ?? [];

                  return Container(
                    margin:
                    EdgeInsets.only(bottom: responsive.getSpacing(12)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        )
                      ],
                    ),
                    child: ListTile(
                      leading: CircleAvatar(child: Text(avatarText)),
                      title: isEditing
                          ? Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: _editingMessageText ??
                                  msg['message'],
                              autofocus: true,
                              onChanged: (val) =>
                              _editingMessageText = val,
                            ),
                          ),
                          IconButton(
                              icon: Icon(Icons.save),
                              onPressed: _editMessage),
                          IconButton(
                            icon: Icon(Icons.cancel),
                            onPressed: () {
                              setState(() {
                                _editingMessageId = null;
                                _editingMessageText = null;
                              });
                            },
                          ),
                        ],
                      )
                          : Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(msg['message'] ?? ''),
                          if (editedRole != null)
                            Text(
                              '(edited by $editedRole)',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blueGrey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          if (attachments.isNotEmpty)
                            ...attachments.map((a) {
                              final url = a['url'];
                              final isImage =
                                  a['type'] == 'image';
                              final isPdf = a['originalName']
                                  ?.toLowerCase()
                                  .endsWith('.pdf') ??
                                  false;

                              if (isImage) {
                                return GestureDetector(
                                  onTap: () =>
                                      _showFullScreenImage(
                                          context, url),
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.only(
                                        top: 5),
                                    child: Image.network(
                                      url,
                                      height: 90,
                                      width: 90,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __,
                                          ___) =>
                                          Icon(Icons
                                              .broken_image),
                                    ),
                                  ),
                                );
                              } else if (isPdf) {
                                return GestureDetector(
                                  onTap: () async {
                                    if (await canLaunchUrl(
                                        Uri.parse(url))) {
                                      await launchUrl(
                                          Uri.parse(url));
                                    } else {
                                      ToastHelper.showError(
                                          'Could not open PDF');
                                    }
                                  },
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.only(
                                        top: 5),
                                    child: Row(
                                      children: [
                                        Icon(
                                            Icons.picture_as_pdf,
                                            color:
                                            Colors.red),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            a['originalName'] ??
                                                '',
                                            overflow: TextOverflow
                                                .ellipsis,
                                            style: TextStyle(
                                              decoration: TextDecoration
                                                  .underline,
                                              color: Colors
                                                  .blue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              } else {
                                return GestureDetector(
                                  onTap: () async {
                                    if (await canLaunchUrl(
                                        Uri.parse(url))) {
                                      await launchUrl(
                                          Uri.parse(url));
                                    } else {
                                      ToastHelper.showError(
                                          'Could not open file');
                                    }
                                  },
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.only(
                                        top: 5),
                                    child: Row(
                                      children: [
                                        Icon(Icons
                                            .attach_file),
                                        SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            a['originalName'] ??
                                                '',
                                            overflow: TextOverflow
                                                .ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }
                            }),
                        ],
                      ),
                      subtitle: Text(
                        '$sender • ${DateFormat('dd/MM/yy, HH:mm').format(DateTime.parse(msg['createdAt']))}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isEditing) ...[
                            IconButton(
                              icon: Icon(Icons.edit, size: 16),
                              tooltip: 'Edit',
                              onPressed: () {
                                setState(() {
                                  _editingMessageId = msg['_id'];
                                  _editingMessageText = msg['message'];
                                });
                              },
                            ),
                            // IconButton(
                            //   icon: Icon(Icons.delete, size: 16, color: Colors.red),
                            //   tooltip: 'Delete',
                            //   onPressed: () => _deleteMessage(msg['_id']),
                            // ),
                          ]
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          _buildChatComposer(responsive),
        ],
      ),
    );
  }

  void _showFullScreenImage(BuildContext context, String url) {
    final galleryData = {
      'images': [url],
      'initial_index': 0,
    };
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => Scaffold(
            appBar: AppBar(),
            body: ImageGalleryViewer(imageUrls: [url])
        ),
      ),
    );
  }

  // Bubble that looks like your screenshot
  Widget _buildChatBubble(ResponsiveHelper responsive, ChatItem item) {
    final ts =
    DateFormat('dd/MM/yyyy, h:mm:ss a').format(item.time); // like screenshot
    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          )
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.getSpacing(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${item.sender} • $ts',
                style: TextStyle(
                    fontSize: responsive.getFontSize(11),
                    color: const Color(0xFF6B7280))),
            SizedBox(height: responsive.getSpacing(8)),
            if (item.type == ChatType.text)
              Text(item.message ?? '',
                  style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      color: const Color(0xFF111827))),
            if (item.type == ChatType.attachment) _buildAttachmentTile(item),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentTile(ChatItem item) {
    final isImage = (item.mime ?? '').startsWith('image/');
    final name = item.fileName ?? item.filePath?.split(Platform.pathSeparator).last ?? 'file';
    final preview = isImage && item.filePath != null
        ? ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.file(
        File(item.filePath!),
        height: 36,
        width: 36,
        fit: BoxFit.cover,
      ),
    )
        : Container(
      height: 36,
      width: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFE0E7FF),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(Icons.picture_as_pdf, color: Color(0xFF1D4ED8)),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          preview,
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF111827)),
            ),
          ),
          const SizedBox(width: 6),
          IconButton(
            tooltip: 'View',
            icon: const Icon(Icons.visibility, color: Color(0xFF2563EB)),
            onPressed: () => _openAttachment(item),
          ),
          IconButton(
            tooltip: 'Download',
            icon: const Icon(Icons.download, color: Color(0xFF1D4ED8)),
            onPressed: () => _downloadAttachment(item),
          ),
        ],
      ),
    );
  }

  Future<void> _openAttachment(ChatItem item) async {
    if (item.filePath == null) return;
    await OpenFilex.open(item.filePath!);
  }

  Future<void> _downloadAttachment(ChatItem item) async {
    try {
      if (item.filePath == null) return;
      final src = File(item.filePath!);
      if (!(await src.exists())) {
        ToastHelper.showError('File missing');
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final ext = item.filePath!.split('.').last;
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final dest = File('${dir.path}/download_$stamp.$ext');
      await src.copy(dest.path);
      ToastHelper.showSuccess('Saved to ${dest.path}');
    } catch (e) {
      ToastHelper.showError('Download failed: $e');
    }
  }

  Widget _buildChatHeader(ResponsiveHelper responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mail_outline,
              size: responsive.getIconSize(80), color: const Color(0xFFB3E5FC)),
          SizedBox(height: responsive.getSpacing(16)),
          Text('No messages have been posted yet.',
              style: TextStyle(
                  fontSize: responsive.getFontSize(16),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937))),
          SizedBox(height: responsive.getSpacing(8)),
          Text('Start the conversation using the box below.',
              style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  color: const Color(0xFF6B7280))),
        ],
      ),
    );
  }

  Widget _buildChatComposer(ResponsiveHelper responsive) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Message',
              style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937))),
          SizedBox(height: responsive.getSpacing(8)),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write something...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                          color: Color(0xFF2563EB), width: 2),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(12),
                      vertical: responsive.getSpacing(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _sendTextMessage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                icon: Icon(Icons.send, size: responsive.getIconSize(18)),
                label: Text('Send',
                    style: TextStyle(
                        fontSize: responsive.getFontSize(15),
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),

          // Show pending files if any
          if (_pendingFiles.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(8)),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF0EA5E9)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.attach_file, size: responsive.getIconSize(16), color: const Color(0xFF0EA5E9)),
                      SizedBox(width: responsive.getSpacing(4)),
                      Text('${_pendingFiles.length} file(s) ready to send',
                          style: TextStyle(
                              fontSize: responsive.getFontSize(12),
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0EA5E9))),
                      Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _pendingFiles.clear()),
                        child: Icon(Icons.clear, size: responsive.getIconSize(16), color: const Color(0xFF0EA5E9)),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.getSpacing(4)),
                  Wrap(
                    spacing: 4,
                    children: _pendingFiles.map((file) => Chip(
                      label: Text(file.fileName ?? 'File', style: TextStyle(fontSize: 10)),
                      backgroundColor: const Color(0xFFE0F2FE),
                      deleteIcon: Icon(Icons.close, size: 14),
                      onDeleted: () => setState(() => _pendingFiles.remove(file)),
                    )).toList(),
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
          ],

          Text('Attach Files (PDF or Image)',
              style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937))),
          SizedBox(height: responsive.getSpacing(8)),
          Row(
            children: [
              _attachButton(
                responsive,
                icon: Icons.image,
                label: 'Images',
                onTap: _pickImages,
              ),
              const SizedBox(width: 10),
              _attachButton(
                responsive,
                icon: Icons.picture_as_pdf,
                label: 'PDF',
                onTap: _pickPdf,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _attachButton(ResponsiveHelper responsive,
      {required IconData icon,
        required String label,
        required VoidCallback onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: responsive.getSpacing(14),
              vertical: responsive.getSpacing(12)),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD1D5DB), width: 2),
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFF9FAFB),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF6B7280)),
              const SizedBox(width: 8),
              Text(label,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF374151))),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sendTextMessage() async {
    final text = _messageController.text.trim();
    final hasText = text.isNotEmpty;
    final hasFiles = _pendingFiles.isNotEmpty;

    if (!hasText && !hasFiles) {
      ToastHelper.showError('Please enter a message or select files to send');
      return;
    }

    try {
      // Convert pending files to File objects for API
      List<File>? attachments;
      if (hasFiles) {
        attachments = _pendingFiles
            .where((item) => item.filePath != null)
            .map((item) => File(item.filePath!))
            .toList();
      }

      final userId = await UserService.getCurrentUserId();

      if (userId == null) {
        ToastHelper.showError('User not authenticated');
        return;
      }

      final response = await TechnicalConsultationApi.createMessage(
        projectId: widget.project.id,
        message: text,
        senderId: userId,
        senderRole: widget.userRole.name,
        attachments: attachments,
      );

      if (response.success) {
        _messageController.clear();
        setState(() => _pendingFiles.clear());

        if (hasText && hasFiles) {
          ToastHelper.showSuccess('Message and ${attachments?.length ?? 0} file(s) sent');
        } else if (hasText) {
          ToastHelper.showSuccess('Message sent');
        } else {
          ToastHelper.showSuccess('${attachments?.length ?? 0} file(s) sent');
        }

        // Refresh messages to show the new message
        await _fetchMessages();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to send message: $e');
    }
  }

  Future<void> _pickImages() async {
    try {
      final picker = ImagePicker();
      final images = await picker.pickMultiImage();
      if (images.isEmpty) return;

      setState(() {
        for (final img in images) {
          _pendingFiles.add(ChatItem.attachment(
            sender: 'kavya',
            time: DateTime.now(),
            filePath: img.path,
            fileName: img.name,
            mime: 'image/${img.path.split('.').last}',
          ));
        }
      });
      ToastHelper.showSuccess('${images.length} image(s) selected. Click Send to share.');
    } catch (e) {
      ToastHelper.showError('Failed to select images: $e');
    }
  }

  Future<void> _pickPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) return;

      setState(() {
        for (final file in result.files) {
          if (file.path != null) {
            _pendingFiles.add(ChatItem.attachment(
              sender: 'kavya',
              time: DateTime.now(),
              filePath: file.path!,
              fileName: file.name,
              mime: 'application/pdf',
            ));
          }
        }
      });
      ToastHelper.showSuccess('${result.files.length} PDF(s) selected. Click Send to share.');
    } catch (e) {
      ToastHelper.showError('PDF selection failed: $e');
    }
  }

  // Stage Timings
  Widget _buildStageTimings(ResponsiveHelper responsive) {
    final String? startedAtStr = _timer?['startedAt'] as String?;
    final String? deadLineStr = _timer?['deadLine'] as String?;
    final String? completedAtStr = _timer?['completedAt'] as String?;

    final DateTime now = DateTime.now();
    final DateTime? startedAt =
    startedAtStr != null ? DateTime.tryParse(startedAtStr) : null;
    final DateTime? completedAt =
    completedAtStr != null ? DateTime.tryParse(completedAtStr) : null;
    final DateTime effectiveDeadline =
        (deadLineStr != null ? DateTime.tryParse(deadLineStr) : null) ??
            now.add(const Duration(days: 15));

    final Duration remaining = effectiveDeadline.difference(now);
    final String remainingText = remaining.isNegative
        ? 'Overdue'
        : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

    String fmt(DateTime dt) =>
        DateFormat('dd MMM yyyy, hh:mm a').format(dt);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2563EB), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule,
                  color: const Color(0xFF2563EB),
                  size: responsive.getIconSize(24)),
              SizedBox(width: responsive.getSpacing(12)),
              Text('Stage Timings',
                  style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937))),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          _stageRow(
            responsive,
            icon: Icons.play_circle,
            label: 'Started On',
            value: startedAt != null ? fmt(startedAt) : 'Not Started',
            color: 0xFF3B82F6,
            onEdit: () async {
              final base = startedAt ?? DateTime.now();
              final picked = await _pickDateTime(context, base);
              if (picked != null) await _updateTimerField('startedAt', picked);
            },
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _stageRow(
            responsive,
            icon: Icons.check_circle,
            label: 'Completed On',
            value: completedAt != null ? fmt(completedAt) : 'In Progress',
            color: 0xFF10B981,
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _stageRow(
            responsive,
            icon: Icons.calendar_today,
            label: 'Deadline',
            value: fmt(effectiveDeadline),
            color: 0xFFA855F7,
            onEdit: () => _editTechnicalConsultationDeadline(),
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _stageRow(
            responsive,
            icon: Icons.access_time,
            label: 'Remaining',
            value: remainingText,
            color: 0xFFF59E0B,
          ),
        ],
      ),
    );
  }

  Widget _stageRow(
      ResponsiveHelper responsive, {
        required IconData icon,
        required String label,
        required String value,
        required int color,
        VoidCallback? onEdit,
      }) {
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: Color(color)),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: responsive.getFontSize(12),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937))),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value,
                  style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF6B7280))),
            ],
          ),
        ),
        if (onEdit != null)
          IconButton(
            tooltip: 'Edit',
            icon: Icon(Icons.edit,
                size: responsive.getIconSize(18),
                color: const Color(0xFF2563EB)),
            onPressed: onEdit,
          ),
      ],
    );
  }

  Future<void> _onMarkComplete() async {
    if (_submittingComplete) return;

    setState(() => _submittingComplete = true);

    try {
      final response = await TechnicalConsultationApi.markCompleted(widget.project.id);
      if (response.success) {
        context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 5));
        await _loadStageInfo();
        ToastHelper.showSuccess('Technical Consultation stage marked as completed');
      } else {
        ToastHelper.showError(response.message);
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentPage(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),
        ),
      );
    } catch (e) {
      ToastHelper.showError('Failed to mark as complete: ${e.toString()}');
    } finally {
      setState(() => _submittingComplete = false);
    }
  }

  Future<void> _onResetStage() async {
    try {
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      ToastHelper.showSuccess('Stage reset');
      // context.read<ProjectStageBloc>().add(ProjectStageRefetch(widget.project.id));
    } catch (e) {
      ToastHelper.showError('Failed to reset stage: ${e.toString()}');
    }
  }

  Widget _buildActionButtons(
      ResponsiveHelper responsive, bool canAccess, bool isCompleted) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _loadingStageInfo
                  ? SizedBox(
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD1D5DB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: SizedBox(
                    width: responsive.getIconSize(18),
                    height: responsive.getIconSize(18),
                    child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                  label: Text(
                    'Loading...',
                    style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              )
                  : SizedBox(
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: canAccess ? _onMarkComplete : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: _submittingComplete
                      ? SizedBox(
                          width: responsive.getIconSize(18),
                          height: responsive.getIconSize(18),
                          child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(Icons.check_circle, size: responsive.getIconSize(20)),
                  label: Text(
                    _submittingComplete
                        ? 'Marking…'
                        : isCompleted
                        ? 'Completed ✓'
                        : 'Mark as Complete',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: responsive.getSpacing(12)),
            Expanded(
              child: SizedBox(
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: canAccess ? _onResetStage : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.restart_alt, size: responsive.getIconSize(20)),
                  label: Text(
                    'Reset Stage',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: responsive.getSpacing(12)),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: canAccess
                      ? () => ToastHelper.showSuccess('Will Update Soon...')
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    canAccess ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.share, size: responsive.getIconSize(20)),
                  label: Text(
                    'Share Doc',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: responsive.getSpacing(12)),
            Expanded(
              child: SizedBox(
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: canAccess ? () => _showGuidelinesDialog() : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAccess ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: Icon(Icons.help_outline, size: responsive.getIconSize(20)),
                  label: Text(
                    'Guidelines',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stage Guidelines'),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'technicalconsultantpaymentconfirmation',
            onGuidelinesUpdated: () {
              // No need to reload requirement form for guidelines
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBox(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning,
              color: const Color(0xFFDC2626),
              size: responsive.getIconSize(24)),
          SizedBox(width: responsive.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Previous Stage Required',
                    style: TextStyle(
                        fontSize: responsive.getFontSize(14),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDC2626))),
                SizedBox(height: responsive.getSpacing(4)),
                Text('Please complete Work Schedule first',
                    style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: const Color(0xFFA5161D))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
