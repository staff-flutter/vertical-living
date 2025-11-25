import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/views/payment_page.dart';
import 'package:vertical_living/views/tickets/tickets_operation.dart';
import 'package:vertical_living/views/work_schedule_overview_page.dart';

import '../bloc/project_stage/project_stage_bloc.dart';
import '../bloc/project_stage/project_stage_event.dart';
import '../bloc/project_stage/project_stage_state.dart';
import '../services/api_service_auth.dart';
import '../services/requirement_form_service.dart';
import '../services/techincal_consultation_apis.dart';
import '../utiils/responsive_helper.dart';
import '../utiils/toast_helper.dart';
import '../utils/stage_completion_helper.dart';
import '../utils/safe_area_wrapper.dart';
import '../widgets/back_button_widget.dart';
import '../widgets/project_detail_page_drawer.dart';
import '../widgets/staff_assignment_widget.dart';
import '../services/staff assignment service.dart';
import '../services/user_service.dart';

enum ChatType { text, attachment }

class ChatItem {
  final String sender;
  final DateTime time;
  final ChatType type;
  final String? message;           // for text
  final String? filePath;          // for local file
  final String? fileName;          // for display
  final String? mime;              // image/jpeg, application/pdf, etc.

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
  final bool workScheduleCompleted;

  const TechnicalConsultationPage({
    Key? key,

    required this.workScheduleCompleted,
    required this.project, required this.userRole, required this.organization,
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

  bool _isWorkScheduleCompleted = false;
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
    _isWorkScheduleCompleted = widget.workScheduleCompleted;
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

    print('💬 Fetching messages for project: ${widget.project.id}');
    final res = await TechnicalConsultationApi.getMessages(widget.project.id);
    print('💬 API Response success: ${res.success}');
    print('💬 API Response data: ${res.data}');
    
    if (res.success && res.data != null) {
      final timerJson = res.data!['timer'] as Map<String, dynamic>?;
      final messagesJson = res.data!['messages'] as List<dynamic>? ?? [];
      
      print('💬 Timer data: $timerJson');
      print('💬 Messages data: $messagesJson');
      print('💬 Messages count: ${messagesJson.length}');

      setState(() {
        _timer = timerJson;
        _messages.value = messagesJson.cast<Map<String, dynamic>>();
      });
      print('💬 Messages set to ValueNotifier: ${_messages.value.length}');
    } else {
      print('💬 Error: ${res.message}');
      ToastHelper.showError(res.message);
    }
    setState(() => _loadingMessages = false);
  }

  Future<void> _editMessage() async {
    if (_editingMessageId == null) return;
    final userId = await UserService.getCurrentUserId();
    print('✏️ Editing message with userId: $userId');
    print('✏️ Message ID: $_editingMessageId');
    print('✏️ Sender role: ${widget.userRole.name}');
    
    if (userId == null) {
      print('❌ Edit: User ID is null - not authenticated');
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
    
    print('✏️ Edit message response success: ${res.success}');
    print('✏️ Edit message response: ${res.data}');
    print('✏️ Edit message error: ${res.message}');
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
      print('🔄 Loading timer for technical consultation...');
      
      // Try to get technical consultation stage data first
      final techConsultationResponse = await TechnicalConsultationApi.getMessages(widget.project.id);
      print('🔄 Tech consultation response: ${techConsultationResponse.success}');
      print('🔄 Tech consultation data: ${techConsultationResponse.data}');
      
      if (techConsultationResponse.success && techConsultationResponse.data != null) {
        final stageId = techConsultationResponse.data!['_id'] as String?;
        final timerData = techConsultationResponse.data!['timer'] as Map<String, dynamic>?;
        
        print('🔄 Found tech consultation stage ID: $stageId');
        print('🔄 Timer data: $timerData');
        
        if (mounted && stageId != null) {
          setState(() {
            _timer = timerData;
            _stageId = stageId;
          });
          print('🔄 Using technical consultation stage ID: $stageId');
          return;
        }
      }
      
      // Fallback to requirement form
      print('🔄 Falling back to requirement form...');
      final response = await RequirementFormService.getRequirementForm(
        projectId: widget.project.id,
      );
      if (mounted && response.success && response.data != null) {
        final fallbackStageId = response.data!['_id'] as String?;
        print('🔄 Using fallback stage ID: $fallbackStageId');
        setState(() {
          _timer = response.data!['timer'] as Map<String, dynamic>?;
          _stageId = fallbackStageId;
        });
      }
    } catch (e) {
      print('❌ Timer loading failed: $e');
      debugPrint('Timer loading failed: $e');
    }
  }

  Future<void> _editTechnicalConsultationDeadline() async {
    if (_stageId == null) {
      ToastHelper.showError('Technical consultation stage ID not available. Please refresh the page.');
      return;
    }

    final currentDeadline = _timer != null && _timer!['deadLine'] != null 
        ? DateTime.parse(_timer!['deadLine']) 
        : DateTime.now().add(const Duration(days: 30));

    final now = DateTime.now();
    DateTime selectedDateTime = currentDeadline.isBefore(now) ? now : currentDeadline;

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
                        initialDate: selectedDateTime.isBefore(now) ? now : selectedDateTime,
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
                print('📅 Updating deadline with stage ID: $_stageId');
                print('📅 Selected datetime: $selectedDateTime');
                
                final response = await TechnicalConsultationApi.setDeadline(
                  projectId: widget.project.id,
                  formId: _stageId!,
                  deadline: selectedDateTime,
                );

                print('📅 Update response success: ${response.success}');
                print('📅 Update response message: ${response.message}');

                if (response.success) {
                  ToastHelper.showSuccess('Deadline updated successfully');
                  await Future.delayed(Duration(milliseconds: 500));
                  await _loadTimer();
                  setState(() {});
                } else {
                  ToastHelper.showError(response.message);
                }
              } catch (e) {
                print('❌ Deadline update exception: $e');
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

        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.workScheduleCompleted;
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
                  Navigator.pushReplacement(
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
                  icon: Icon(Icons.menu, color: const Color(0xFF374151), size: responsive.getIconSize(24)),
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
          body: _isWorkScheduleCompleted
              ? _buildMainContent(responsive, canAccess, isCompleted)
              : _buildErrorContent(responsive),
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
      child: SingleChildScrollView(
        child: Padding(
          padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                        final senderObj = msg['sender'] as Map<String, dynamic>?;
                        final sender = senderObj?['username'] ?? 'Unknown';
                        final avatarText = sender.isNotEmpty ? sender.substring(0, 1).toUpperCase() : 'U';
                        final editedRole = msg['isEdited'] == true ? msg['senderRole'] : null;
                        final attachments = (msg['attachments'] as List<dynamic>?) ?? [];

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
                          child: ListTile(
                            leading: CircleAvatar(child: Text(avatarText)),
                            title: isEditing
                                ? Row(
                                    children: [
                                      Expanded(
                                        child: TextFormField(
                                          initialValue: _editingMessageText ?? msg['message'],
                                          autofocus: true,
                                          onChanged: (val) => _editingMessageText = val,
                                        ),
                                      ),
                                      IconButton(icon: Icon(Icons.save), onPressed: _editMessage),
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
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
                                          if (a['type'] == 'image')
                                            return Padding(
                                              padding: const EdgeInsets.only(top: 5),
                                              child: Image.network(
                                                a['url'],
                                                height: 90,
                                                width: 90,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Icon(Icons.broken_image),
                                              ),
                                            );
                                          return Padding(
                                            padding: const EdgeInsets.only(top: 5),
                                            child: Row(
                                              children: [
                                                Icon(Icons.attach_file),
                                                SizedBox(width: 6),
                                                Text(a['originalName'] ?? ''),
                                              ],
                                            ),
                                          );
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
      print('📤 Sending message with userId: $userId');
      print('📤 Project ID: ${widget.project.id}');
      print('📤 Message text: $text');
      print('📤 Attachments count: ${attachments?.length ?? 0}');
      
      if (userId == null) {
        print('❌ User ID is null - not authenticated');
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
      
      print('📤 Create message response success: ${response.success}');
      print('📤 Create message response: ${response.data}');
      print('📤 Create message error: ${response.message}');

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
            value: completedAt != null ? fmt(completedAt) : 'Not Available',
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

      Navigator.pushReplacement(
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
        _loadingStageInfo
            ? SizedBox(
                width: double.infinity,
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
            : () {
                final completedAt = _stageInfo?['completedAt'];
                final isStageCompleted = completedAt != null;

                return SizedBox(
                  width: double.infinity,
                  height: responsive.getButtonHeight(),
                  child: ElevatedButton.icon(
                    onPressed: canAccess
                        ? (isStageCompleted || _submittingComplete ? null : _onMarkComplete)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isStageCompleted
                          ? const Color(0xFF059669)
                          : canAccess
                          ? const Color(0xFF10B981)
                          : const Color(0xFFD1D5DB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: _submittingComplete
                        ? SizedBox(
                            width: responsive.getIconSize(18),
                            height: responsive.getIconSize(18),
                            child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Icon(
                            isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                            size: responsive.getIconSize(20),
                          ),
                    label: Text(
                      _submittingComplete
                          ? 'Marking…'
                          : isStageCompleted
                          ? 'Completed ✓'
                          : 'Mark as Complete',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              }(),
        SizedBox(height: responsive.getSpacing(12)),
        SizedBox(
          width: double.infinity,
          height: responsive.getButtonHeight(),
          child: ElevatedButton.icon(
            onPressed: canAccess ? _onResetStage : null,
            style: ElevatedButton.styleFrom(
              backgroundColor:
              canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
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
        SizedBox(height: responsive.getSpacing(12)),
        SizedBox(
          width: double.infinity,
          height: responsive.getButtonHeight(),
          child: ElevatedButton.icon(
            onPressed: canAccess
                ? () => ToastHelper.showSuccess('Document shared')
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
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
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
