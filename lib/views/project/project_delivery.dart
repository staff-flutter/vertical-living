import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/services/project/project_delivery_apis.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/services/cleaning_apis.dart';
import 'package:vertical_living/services/quality/quality_check_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';

class ProjectDeliveryPage extends StatefulWidget {
  final Project project;
  final UserRole userRole;
  final Organization organizationId;

  const ProjectDeliveryPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.organizationId,
  }) : super(key: key);

  @override
  State<ProjectDeliveryPage> createState() => _ProjectDeliveryPageState();
}

class _ProjectDeliveryPageState extends State<ProjectDeliveryPage> {
  Map<String, dynamic>? _details;
  Map<String, dynamic>? _cleaningDetails;
  Map<String, dynamic>? _qualityCheckDetails;
  bool _loading = true;
  bool _loadingStatuses = true;
  bool _updating = false;
  bool _uploading = false;
  String? _assignedStaffId;
  String? _assignedStaffName;
  ScaffoldMessengerState? _scaffoldMessenger;

  bool get _isOwner => widget.userRole == UserRole.owner;
  bool get _isCTO => widget.userRole == UserRole.cto;
  bool get _isStaff => widget.userRole == UserRole.staff;
  bool get _isClient => widget.userRole == UserRole.client;

  bool get _canManage => _isOwner || _isCTO || _isStaff;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _loadStatuses();
    _loadDetails();
    _loadAssignedStaff();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scaffoldMessenger = ScaffoldMessenger.of(context);
  }

  Future<void> _loadStatuses() async {
    setState(() => _loadingStatuses = true);
    try {
      final results = await Future.wait([
        CleaningApi.getProjectCleaning(widget.project.id),
        QualityCheckApi.fetchDetails(widget.project.id),
      ]);
      
      _cleaningDetails = results[0];
      _qualityCheckDetails = results[1];

    } catch (e) {
      
      _cleaningDetails = {};
      _qualityCheckDetails = {};
    }
    setState(() => _loadingStatuses = false);
  }

  bool _hasCleaningCompleted() {
    return _cleaningDetails?['status'] == 'completed';
  }

  bool _isQualityCheckCompleted() {
    return _qualityCheckDetails?['timer']?['completedAt'] != null;
  }

  Future<void> _loadDetails() async {
    setState(() => _loading = true);
    try {
      final data =
      await ProjectDeliveryApiService.getDetails(widget.project.id);
      if (mounted) setState(() => _details = data);
    } catch (e) {
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _loading = false);
  }
  
  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'ProjectDeliveryModel',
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

  // ---------------- Stage Timings ----------------

  Widget _buildStageTimings(ResponsiveHelper r) {
    final timer = _details?['timer'] ?? {};
    final startedAtStr = timer['startedAt'] as String?;
    final deadLineStr = timer['deadLine'] as String?;
    final completedAtStr = timer['completedAt'] as String?;
    final now = DateTime.now();

    final startedAt =
    startedAtStr != null ? DateTime.parse(startedAtStr) : null;
    final completedAt =
    completedAtStr != null ? DateTime.parse(completedAtStr) : null;
    final deadline = deadLineStr != null
        ? DateTime.parse(deadLineStr)
        : now.add(const Duration(days: 15));

    final remaining = deadline.difference(now);
    final remainingText = remaining.isNegative
        ? 'Overdue'
        : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

    String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

    return Container(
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
      padding: EdgeInsets.all(r.getSpacing(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule,
                  color: const Color(0xFF2563EB), size: r.getIconSize(24)),
              SizedBox(width: r.getSpacing(12)),
              Text(
                'Stage Timings',
                style: TextStyle(
                  fontSize: r.getFontSize(16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(8)),
          _stageRow(
            r,
            Icons.play_circle,
            'Started On',
            startedAt != null ? fmt(startedAt) : 'In Progress',
            0xFF3B82F6,
          ),
          _stageRow(
            r,
            Icons.check_circle,
            'Completed On',
            completedAt != null ? fmt(completedAt) : 'In Progress',
            0xFF10B981,
          ),
          _stageRow(
            r,
            Icons.calendar_today,
            'Deadline',
            fmt(deadline),
            0xFFA855F7,
            onEdit: _canManage ? _editDeadline : null,
          ),
          _stageRow(
            r,
            Icons.access_time,
            'Remaining',
            remainingText,
            0xFFF59E0B,
          ),
        ],
      ),
    );
  }

  Widget _stageRow(
      ResponsiveHelper r,
      IconData icon,
      String label,
      String value,
      int color, {
        VoidCallback? onEdit,
      }) {
    return Padding(
      padding: EdgeInsets.only(top: r.getSpacing(8)),
      child: Row(
        children: [
          Icon(icon, size: r.getIconSize(19), color: Color(color)),
          SizedBox(width: r.getSpacing(10)),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: r.getFontSize(12),
                ),
                children: [
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit',
              icon: Icon(Icons.edit,
                  size: r.getIconSize(16), color: Colors.blue[700]),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }

  Future<void> _editDeadline() async {
    if (!_canManage || _details == null) return;
    final now = DateTime.now();
    final timer = _details!['timer'] ?? {};
    final currentDeadline = timer['deadLine'] != null
        ? DateTime.parse(timer['deadLine'])
        : now.add(const Duration(days: 15));

    DateTime selected = currentDeadline;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Deadline'),
        content: StatefulBuilder(
          builder: (context, setDialog) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(selected)}',
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: selected,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365)),
                  );
                  if (d != null) {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(selected),
                    );
                    if (t != null) {
                      setDialog(() {
                        selected = DateTime(
                          d.year,
                          d.month,
                          d.day,
                          t.hour,
                          t.minute,
                        );
                      });
                    }
                  }
                },
                child: const Text('Set Time'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _updating = true);
              try {
                await ProjectDeliveryApiService.updateDeadline(
                  projectId: widget.project.id,
                  formId: _details!['_id'],
                  deadLine: selected,
                );
                await _loadDetails();
                if (mounted) {
                  _scaffoldMessenger?.showSnackBar(
                    const SnackBar(
                        content: Text('Deadline updated successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  _scaffoldMessenger?.showSnackBar(
                    SnackBar(content: Text(e.toString())),
                  );
                }
              }
              if (mounted) setState(() => _updating = false);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // ---------------- Files ----------------

  Future<void> _pickAndUploadFiles() async {
    if (!_canManage || _details == null) return;
    final result = await FilePicker.platform
        .pickFiles(allowMultiple: true, type: FileType.any);
    if (result == null || result.files.isEmpty) return;

    try {
      setState(() => _uploading = true);
      final files = <MultipartFile>[];
      for (final f in result.files) {
        if (f.path == null) continue;
        files.add(
          await MultipartFile.fromFile(
            f.path!,
            filename: f.name,
          ),
        );
      }
      await ProjectDeliveryApiService.uploadFiles(
        projectId: widget.project.id,
        files: files,
      );
      await _loadDetails();
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(
          const SnackBar(content: Text('Files uploaded successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _deleteFile(String fileId) async {
    if (!_canManage) return;
    try {
      setState(() => _updating = true);
      await ProjectDeliveryApiService.deleteFile(
        projectId: widget.project.id,
        fileId: fileId,
      );
      await _loadDetails();
    } catch (e) {
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _updating = false);
  }

  // ---------------- Confirmations ----------------

  Future<void> _toggleOwnerConfirm() async {
    if (!_isOwner || _details == null) return;
    final current = _details?['ownerConfirmation'] == true;
    try {
      setState(() => _updating = true);
      await ProjectDeliveryApiService.updateOwnerConfirmation(
        projectId: widget.project.id,
        confirmed: !current,
      );
      await _loadDetails();
    } catch (e) {
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _updating = false);
  }

  Future<void> _toggleClientConfirm() async {
    if (!_isClient || _details == null) return;
    final current = _details?['clientConfirmation'] == true;
    try {
      setState(() => _updating = true);
      final updated =
      await ProjectDeliveryApiService.updateClientConfirmation(
        projectId: widget.project.id,
        confirmed: !current,
      );
      setState(() => _details = updated);
    } catch (e) {
      if (mounted) {
        _scaffoldMessenger?.showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _updating = false);
  }

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stage Guidelines'),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organizationId.id,
            stageName: 'projectdelivery',
            onGuidelinesUpdated: () {},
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

  // ---------------- Stage Actions (Bloc) ----------------

  Widget _buildActions(ResponsiveHelper responsive) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool isCompleted = false;
        if (state is ProjectStageLoaded) {
          isCompleted = state.stageState.productDeliveryCompleted;
        }

        final completedAt = _details?['timer']?['completedAt'] != null
            ? DateTime.parse(_details!['timer']['completedAt'])
            : null;
        final isStageCompleted = completedAt != null;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: !_canManage
                          ? null
                          : _updating || _loading
                          ? null
                          : () async {
                        if (isStageCompleted) {
                          return;
                        }
                        setState(() => _updating = true);
                        try {
                          await ProjectDeliveryApiService.markCompleted(
                            organizationId: widget.organizationId.id,
                            projectId: widget.project.id,
                          );
                          context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 12));
                          await _loadDetails();
                          if (mounted) {
                            _scaffoldMessenger?.showSnackBar(
                              const SnackBar(content: Text('Project Delivery marked as complete')),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            _scaffoldMessenger?.showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => _updating = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isStageCompleted
                            ? const Color(0xFF059669)
                            : !_canManage
                            ? const Color(0xFFD1D5DB)
                            : const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: _updating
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
                        _updating
                            ? 'Processing...'
                            : _loading
                            ? 'Loading...'
                            : isStageCompleted
                            ? 'Completed'
                            : 'Mark Complete',
                        style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: _canManage ? () {
                        context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 12));
                        ToastHelper.showSuccess('Project Delivery stage reset');
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canManage ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.restart_alt, size: responsive.getIconSize(20)),
                      label: Text('Reset Stage', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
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
                      onPressed: _canManage ? () => ToastHelper.showSuccess('Will Update Soon...') : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canManage ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.share, size: responsive.getIconSize(20)),
                      label: Text('Share Doc', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
                SizedBox(width: responsive.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: responsive.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: _canManage ? () => _showGuidelinesDialog() : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canManage ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.help_outline, size: responsive.getIconSize(20)),
                      label: Text('Guidelines', style: TextStyle(fontSize: responsive.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _filesCard(
      String title,
      List files,
      bool isImage,
      ResponsiveHelper r,
      ) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: r.getFontSize(16),
              ),
            ),
            SizedBox(height: r.getSpacing(8)),
            if (files.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
                child: Center(
                  child: Text(
                    'No ${title.toLowerCase()} uploaded.',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              )
            else
              isImage
                  ? _buildImageGrid(files, r)
                  : _buildPdfList(files, r),
          ],
        ),
      ),
    );
  }
  
  Widget _buildImageGrid(List files, ResponsiveHelper r) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 
            ? 3 
            : constraints.maxWidth > 400 
                ? 2 
                : 1;
        
        return GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: r.getSpacing(8),
            mainAxisSpacing: r.getSpacing(8),
            childAspectRatio: 1,
          ),
          itemCount: files.length,
          itemBuilder: (context, index) {
            final file = files[index];
            final url = file['url'] ?? '';
            final name = file['fileName'] ?? file['originalName'] ?? 'Image';
            
            return GestureDetector(
              onTap: () => _showImageGallery(files, index),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: url.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              url,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Center(
                                  child: Icon(
                                    Icons.image,
                                    size: r.getIconSize(40),
                                    color: Colors.grey[400],
                                  ),
                                );
                              },
                            ),
                          )
                        : Center(
                            child: Icon(
                              Icons.image,
                              size: r.getIconSize(40),
                              color: Colors.grey[400],
                            ),
                          ),
                  ),
                  if (_canManage)
                    Positioned(
                      top: 4,
                      right: 4,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: r.getIconSize(16),
                          ),
                          onPressed: () => _deleteFile(file['_id']),
                          padding: EdgeInsets.all(4),
                          constraints: BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildPdfList(List files, ResponsiveHelper r) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: files.length,
      separatorBuilder: (_, __) => SizedBox(height: r.getSpacing(8)),
      itemBuilder: (context, index) {
        final file = files[index];
        final id = file['_id'] as String;
        final name = (file['fileName'] ?? file['originalName'] ?? 'PDF').toString();
        final url = file['url'] ?? '';

        return Container(
          padding: EdgeInsets.all(r.getSpacing(12)),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: Row(
            children: [
              Icon(
                Icons.picture_as_pdf,
                color: Colors.red,
                size: r.getIconSize(24),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: r.getSpacing(8)),
              IconButton(
                onPressed: url.isEmpty ? null : () => _downloadPdf(url, name),
                icon: Icon(
                  Icons.download,
                  color: Colors.green,
                  size: r.getIconSize(20),
                ),
                tooltip: 'Download',
              ),
              if (_canManage)
                IconButton(
                  onPressed: () => _deleteFile(id),
                  icon: Icon(
                    Icons.delete,
                    color: Colors.red,
                    size: r.getIconSize(20),
                  ),
                  tooltip: 'Delete',
                ),
            ],
          ),
        );
      },
    );
  }
  
  void _showImageGallery(List files, int initialIndex) {
    final imageUrls = files
        .map((file) => file['url'] as String?)
        .where((url) => url != null && url.isNotEmpty)
        .cast<String>()
        .toList();
    
    final imageTitles = files
        .map((file) => file['fileName'] ?? file['originalName'] ?? 'Image')
        .cast<String>()
        .toList();
    
    if (imageUrls.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ImageGalleryViewer(
            imageUrls: imageUrls,
            initialIndex: initialIndex.clamp(0, imageUrls.length - 1),
            imageTitles: imageTitles,
          ),
        ),
      );
    }
  }
  
  Future<void> _downloadPdf(String pdfUrl, String fileName) async {
    if (pdfUrl.isEmpty) {
      ToastHelper.showError('PDF URL not available');
      return;
    }
    
    try {
      final uri = Uri.parse(pdfUrl);
      final key = uri.path.startsWith('/') ? uri.path.substring(1) : uri.path;
      
      final response = await WorkScheduleService.getDownloadUrl(key);
      
      if (response.success && response.data?['url'] != null) {
        await launchUrl(Uri.parse(response.data!['url']));
        ToastHelper.showSuccess('Download started');
      } else {
        await launchUrl(Uri.parse(pdfUrl));
        ToastHelper.showSuccess('Download started');
      }
    } catch (e) {
      ToastHelper.showError('Failed to download PDF: $e');
    }
  }

  // ---------------- Build ----------------

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final uploads = (_details?['uploads'] as List?) ?? [];

    bool _isPdf(dynamic f) {
      final mime = (f['mimeType'] ?? f['type'] ?? '').toString().toLowerCase();
      final name =
      (f['fileName'] ?? f['originalName'] ?? '').toString().toLowerCase();
      return mime.contains('pdf') || name.endsWith('.pdf');
    }

    final pdfs = uploads.where(_isPdf).toList();
    final images = uploads.where((f) => !_isPdf(f)).toList();

    final ownerConfirmed = _details?['ownerConfirmation'] == true;
    final clientConfirmed = _details?['clientConfirmation'] == true;
    final clientConfirmedAt = _details?['clientAcceptedAt'] as String?;

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: responsive.getAppBarHeight(),
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: const Color(0xFF374151),
                size: responsive.getIconSize(22)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CleaningOverviewPage(
                  project: widget.project,
                  userRole: widget.userRole,
                  organization: widget.organizationId,
                  qualityCheckCompleted: _isQualityCheckCompleted(),
                ),
              ),
            ),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              Icon(Icons.delivery_dining,
                  color: const Color(0xFF2563EB),
                  size: responsive.getIconSize(22)),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Project Delivery',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: responsive.getFontSize(18),
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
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
        ),
        drawer: ProjectDetailPageDrawer(
          project: widget.project,
          organization: widget.organizationId,
          userRole: widget.userRole,
        ),
        body: _loadingStatuses
            ? const Center(child: CircularProgressIndicator())
            : !_hasCleaningCompleted()
            ? _buildCleaningErrorBox(responsive)
            : _loading
            ? const Center(child: CircularProgressIndicator())
            : SafeArea(
                child: RefreshIndicator(
                  onRefresh: _loadDetails,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: responsive.getPagePadding(),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildActions(responsive),
                      SizedBox(height: responsive.getSpacing(14)),
                      StaffAssignmentWidget(
                        project: widget.project,
                        organization: widget.organizationId,
                        userRole: widget.userRole,
                        stageName: 'ProjectDeliveryModel',
                        assignedStaffId: _assignedStaffId,
                        assignedStaffName: _assignedStaffName,
                        onStaffAssigned: (staffId, staffName) {
                          setState(() {
                            _assignedStaffId = staffId;
                            _assignedStaffName = staffName;
                          });
                        },
                      ),
                      SizedBox(height: responsive.getSpacing(14)),
                      _buildStageTimings(responsive),
              SizedBox(height: responsive.getSpacing(14)),
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: EdgeInsets.all(responsive.getSpacing(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.upload_file,
                              color: Colors.blue,
                              size: responsive.getIconSize(20)),
                          SizedBox(
                              width: responsive.getSpacing(6)),
                          Text(
                            'Upload Files',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize:
                                responsive.getFontSize(15)),
                          ),
                        ],
                      ),
                      SizedBox(
                          height: responsive.getSpacing(8)),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: Colors.grey.shade300),
                                borderRadius:
                                BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Choose files (images or PDFs)',
                                style: TextStyle(
                                    fontSize: responsive
                                        .getFontSize(13),
                                    color: Colors.grey),
                              ),
                            ),
                          ),
                          SizedBox(
                              width: responsive.getSpacing(8)),
                          ElevatedButton(
                            onPressed: _canManage && !_uploading
                                ? _pickAndUploadFiles
                                : null,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: _uploading ? Colors.grey : Colors.blue),
                            child: _uploading
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Uploading...',
                                        style: TextStyle(
                                            fontSize: responsive
                                                .getFontSize(13)),
                                      ),
                                    ],
                                  )
                                : Text(
                                    'Upload Files',
                                    style: TextStyle(
                                        fontSize: responsive
                                            .getFontSize(13)),
                                  ),
                          ),
                        ],
                      ),
                      SizedBox(
                          height: responsive.getSpacing(14)),
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          _filesCard('Image Files',
                              images, true, responsive),
                          SizedBox(
                              height:
                              responsive.getSpacing(16)),
                          _filesCard('PDF Files',
                              pdfs, false, responsive),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: responsive.getSpacing(16)),
              Wrap(
                runSpacing: responsive.getSpacing(8),
                spacing: responsive.getSpacing(8),
                children: [
                  ElevatedButton.icon(
                    onPressed:
                    _isClient ? _toggleClientConfirm : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: clientConfirmed
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFDC2626),
                      minimumSize: Size(
                          140, responsive.getButtonHeight()),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: Icon(Icons.person,
                        size: responsive.getIconSize(18)),
                    label: Text(
                      clientConfirmed
                          ? 'Client confirmed'
                          : 'Client not confirmed',
                      style: TextStyle(
                          fontSize:
                          responsive.getFontSize(13)),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed:
                    _isOwner ? _toggleOwnerConfirm : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ownerConfirmed
                          ? const Color(0xFF16A34A)
                          : const Color(0xFFDC2626),
                      minimumSize: Size(
                          140, responsive.getButtonHeight()),
                      shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    icon: Icon(Icons.verified_user,
                        size: responsive.getIconSize(18)),
                    label: Text(
                      ownerConfirmed
                          ? 'Owner confirmed'
                          : 'Owner not confirmed',
                      style: TextStyle(
                          fontSize:
                          responsive.getFontSize(13)),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: responsive.getSpacing(10),
                        vertical: responsive.getSpacing(8)),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline,
                            color: Colors.blue,
                            size: responsive.getIconSize(18)),
                        SizedBox(
                            width: responsive.getSpacing(6)),
                        Text(
                          clientConfirmedAt != null
                              ? 'Client Confirmed At: ${clientConfirmedAt.substring(0, 16)}'
                              : 'Client Confirmed At: Not Confirmed Yet',
                          style: TextStyle(
                            fontSize: responsive
                                .getFontSize(12),
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          ),
      ),
    );
  }

  Widget _buildCleaningErrorBox(ResponsiveHelper r) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cleaning_services_outlined,
              color: const Color(0xFFDC2626),
              size: r.getIconSize(32),
            ),
            SizedBox(width: r.getSpacing(16)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cleaning Not Completed',
                    style: TextStyle(
                      fontSize: r.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Text(
                    'Cleaning page must be completed before accessing project delivery.',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      color: const Color(0xFF991B1B),
                      height: 1.4,
                    ),
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  SizedBox(
                    width: double.infinity,
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CleaningOverviewPage(
                              project: widget.project,
                              organization: widget.organizationId,
                              userRole: widget.userRole,
                              qualityCheckCompleted: _isQualityCheckCompleted(),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3B82F6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: Icon(Icons.arrow_back, size: r.getIconSize(18)),
                      label: Text(
                        'Back to Cleaning',
                        style: TextStyle(
                          fontSize: r.getFontSize(14),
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
        ),
      ),
    );
  }
}
