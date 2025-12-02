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

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/services/project/project_delivery_apis.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/services/cleaning_apis.dart';

import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';

import '../services/quality/quality_check_apis.dart';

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
      
      print('[ProjectDelivery] Cleaning status: ${_cleaningDetails?['status']}');
      print('[ProjectDelivery] Quality check status: ${_qualityCheckDetails?['status']}');
    } catch (e) {
      print('[ProjectDelivery] Failed to load statuses: $e');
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _loading = false);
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
            startedAt != null ? fmt(startedAt) : 'Not Started',
            0xFF3B82F6,
          ),
          _stageRow(
            r,
            Icons.check_circle,
            'Completed On',
            completedAt != null ? fmt(completedAt) : 'Not Available',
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Deadline updated successfully')),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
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
      setState(() => _updating = true);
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Files uploaded successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _updating = false);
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (mounted) setState(() => _updating = false);
  }

  // ---------------- Stage Actions (Bloc) ----------------

  Widget _buildActions(ResponsiveHelper responsive) {
    final canAccess = _canManage;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
          builder: (context, stageState) {
            bool isCompletedFlag = false;
            if (stageState is ProjectStageLoaded) {
              isCompletedFlag =
                  stageState.stageState.productDeliveryCompleted;
            }

            if (_updating && _loading) {
              return SizedBox(
                width: double.infinity,
                height: responsive.getButtonHeight(),
                child: ElevatedButton.icon(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD1D5DB),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: SizedBox(
                    width: responsive.getIconSize(18),
                    height: responsive.getIconSize(18),
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                  label: Text(
                    'Loading...',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            }

            final completedAt = _details?['timer']?['completedAt'];
            final isStageCompleted = completedAt != null || isCompletedFlag;

            return SizedBox(
              width: double.infinity,
              height: responsive.getButtonHeight(),
              child: ElevatedButton.icon(
                onPressed: !canAccess
                    ? null
                    : () async {
                  if (isStageCompleted) {
                    return;
                  }
                  try {
                    setState(() => _updating = true);
                    await ProjectDeliveryApiService.markCompleted(
                      organizationId: widget.organizationId.id,
                      projectId: widget.project.id,
                    );
                    context.read<ProjectStageBloc>().add(
                        CompleteStage(widget.project.id, 12));
                    await _loadDetails();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Project Delivery marked as complete')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString())),
                      );
                    }
                  }
                  if (mounted) setState(() => _updating = false);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isStageCompleted
                      ? const Color(0xFF059669)
                      : !canAccess
                      ? const Color(0xFFD1D5DB)
                      : const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                icon: Icon(
                  isStageCompleted
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  size: responsive.getIconSize(20),
                ),
                label: Text(
                  isStageCompleted ? 'Completed ✓' : 'Mark Complete',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
        SizedBox(height: responsive.getSpacing(12)),
        SizedBox(
          width: double.infinity,
          height: responsive.getButtonHeight(),
          child: ElevatedButton.icon(
            onPressed: !_canManage
                ? null
                : () {
              // TODO: reset stage API / dialog
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: !_canManage
                  ? const Color(0xFFD1D5DB)
                  : const Color(0xFFDC2626),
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
            onPressed: !_canManage
                ? null
                : () {
              // TODO: share doc logic
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: !_canManage
                  ? const Color(0xFFD1D5DB)
                  : const Color(0xFF10B981),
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



  Widget _filesCard(
      String title,
      List files,
      bool isImage,
      ResponsiveHelper r,
      ) {
    final maxContentHeight = r.safeHeight * 0.35;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: r.getFontSize(14),
              ),
            ),
            SizedBox(height: r.getSpacing(6)),
            if (files.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: r.getSpacing(16)),
                child: Center(
                  child: Text(
                    'No ${title.toLowerCase()} uploaded.',
                    style: TextStyle(
                      fontSize: r.getFontSize(12),
                      color: Colors.grey,
                    ),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: maxContentHeight.clamp(160.0, 360.0),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const ClampingScrollPhysics(),
                  itemCount: files.length,
                  separatorBuilder: (_, __) =>
                      SizedBox(height: r.getSpacing(6)),
                  itemBuilder: (context, index) {
                    final f = files[index];
                    final id = f['_id'] as String;
                    final name =
                    (f['fileName'] ?? f['originalName'] ?? 'file')
                        .toString();
                    final url = (f['url'] ?? '');

                    return Container(
                      padding: EdgeInsets.all(r.getSpacing(8)),
                      decoration: BoxDecoration(
                        color: isImage
                            ? Colors.grey.shade100
                            : Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            isImage ? Icons.image : Icons.picture_as_pdf,
                            color: isImage ? Colors.grey : Colors.red,
                            size: r.getIconSize(20),
                          ),
                          SizedBox(width: r.getSpacing(8)),
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: r.getFontSize(12),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(width: r.getSpacing(6)),
                          TextButton(
                            onPressed: url.isEmpty
                                ? null
                                : () async {
                          final pdfUrl = url;
                          if (pdfUrl.isNotEmpty) {
                          try {
                          final response = await WorkScheduleService.getDownloadUrl(pdfUrl);
                          if (response.success && response.data?['downloadUrl'] != null) {
                          await launchUrl(Uri.parse(response.data!['downloadUrl']));
                          } else {
                          await launchUrl(Uri.parse(pdfUrl));
                          }
                          } catch (e) {
                          ToastHelper.showError('Failed to download PDF');
                          }
                          }
                          },
                            child: Text(
                              'Download',
                              style: TextStyle(
                                fontSize: r.getFontSize(11),
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          if (_canManage)
                            TextButton(
                              onPressed: () => _deleteFile(id),
                              child: Text(
                                'Delete',
                                style: TextStyle(
                                  fontSize: r.getFontSize(11),
                                  color: Colors.red,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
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
            onPressed: () => Navigator.pushReplacement(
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
            : SingleChildScrollView(
          padding: responsive.getPagePadding(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildActions(responsive),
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
                            onPressed: _canManage
                                ? _pickAndUploadFiles
                                : null,
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue),
                            child: Text(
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
                          SizedBox(
                            width: responsive.getWidth(450),
                            child: SingleChildScrollView(
                              child: _filesCard('PDF Files',
                                  pdfs, false, responsive),
                            ),
                          ),
                          SizedBox(
                              height:
                              responsive.getSpacing(8)),
                          SizedBox(
                            width: responsive.getWidth(450),
                            child: SingleChildScrollView(
                              child: _filesCard('Image Files',
                                  images, true, responsive),
                            ),
                          ),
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
                        Navigator.pushReplacement(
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
