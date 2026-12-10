import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/views/project/cleaning_sanitation.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'dart:io';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/quality/quality_check_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';

import '../../bloc/project_stage/project_stage_state.dart';

const _gradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF5B89FF), Color(0xFFA4B9FF)],
);
const _accentBlue = Color(0xFF5B89FF);
const _textPrimary = Color(0xFF343D49);
const _textSecond = Color(0xFF64748B);
const _textMuted = Color(0xFF94A3B8);
const _bgCard = Color(0xFFF8FAFF);
const _bgItem = Color(0xFFF1F5FF);
const _borderColor = Color(0xFF5B89FF);

class QualityCheckOverviewPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;

  const QualityCheckOverviewPage({
    Key? key,
    required this.project,
    required this.userRole,
    required this.organization,
  }) : super(key: key);

  @override
  State<QualityCheckOverviewPage> createState() =>
      _QualityCheckOverviewPageState();
}

class _QualityCheckOverviewPageState extends State<QualityCheckOverviewPage> {
  Map<String, dynamic>? _qcDetails;
  bool loading = true;
  bool _submittingComplete = false;
  String? error;
  String? _assignedStaffId;
  String? _assignedStaffName;
  bool completedBeforeDeadline = false;

  @override
  void initState() {
    super.initState();
    _loadDetails();
    _loadAssignedStaff();
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'QualityCheckModel',
      );
      if (assignment != null && mounted) {
        setState(() {
          _assignedStaffId = assignment['staffId'];
          _assignedStaffName = assignment['staffName'];
        });
      }
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadDetails();
    });
  }

  bool _hasAccess() {
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  Future<void> _loadDetails() async {
    setState(() {
      error = null;
      loading = true;
    });
    try {
      final response = await QualityCheckApi.fetchDetails(widget.project.id);
      if (response != null) {
        final timer = response['timer'] as Map<String, dynamic>?;
        final deadline = timer?['deadLine'] != null
            ? DateTime.tryParse(timer!['deadLine'])
            : null;
        final completedAt = timer?['completedAt'] != null
            ? DateTime.tryParse(timer!['completedAt'])
            : null;
        if (deadline != null && completedAt != null) {
          completedBeforeDeadline = completedAt.isBefore(deadline);
        }
      }
      setState(() {
        _qcDetails = response;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    }
    setState(() {
      loading = false;
    });
  }

  // ── Edit deadline ─────────────────────────────────────────────────────────

  Future<void> _editDeadline() async {
    if (!_hasAccess()) return;
    final now = DateTime.now();
    final timer = _qcDetails?['timer'] ?? {};
    final deadline = timer['deadLine'] != null
        ? DateTime.parse(timer['deadLine'])
        : now.add(const Duration(days: 15));
    DateTime sel = deadline.isBefore(now) ? now : deadline;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: _gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Deadline',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: StatefulBuilder(
          builder: (context, ss) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _bgItem,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Current: ${DateFormat('dd MMM yyyy, hh:mm a').format(deadline)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: _textSecond,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Selected: ${DateFormat('dd MMM yyyy, hh:mm a').format(sel)}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: _textPrimary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: sel.isBefore(now) ? now : sel,
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 360)),
                  );
                  if (d != null) {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(sel),
                    );
                    if (t != null) {
                      ss(
                        () => sel = DateTime(
                          d.year,
                          d.month,
                          d.day,
                          t.hour,
                          t.minute,
                        ),
                      );
                    }
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_calendar_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Select Date & Time',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await QualityCheckApi.updateDeadline(
                  projectId: widget.project.id,
                  formId: _qcDetails!['_id'],
                  deadLine: sel,
                );
                await _loadDetails();
                ToastHelper.showSuccess('Deadline updated successfully');
              } catch (e) {
                ToastHelper.showError(e.toString());
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: _accentBlue),
            child: const Text(
              'Update',
              style: TextStyle(fontFamily: 'Poppins', color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // ── Guidelines ────────────────────────────────────────────────────────────

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Stage Guidelines',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: 16,
            color: _textPrimary,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'qualitycheck',
            onGuidelinesUpdated: () {},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  DateTime _parseSafe(String s) {
    final p = DateTime.parse(s);
    if (!s.endsWith('Z') && !s.contains('+')) return p;
    return p.toLocal();
  }

  String _calcDays(DateTime? start, DateTime? end) {
    if (start == null) return '0 days';
    return '${(end ?? DateTime.now()).difference(start).inDays} days';
  }

  String _fmt(DateTime? d) =>
      d == null ? 'Not set' : DateFormat('dd MMM yyyy').format(d);

  // ═══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ═══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 640;

    return SafeArea(
      child: Scaffold(
        backgroundColor: _bgItem,

        // ── AppBar ──────────────────────────────────────────────────────────
        appBar: AppBar(
          backgroundColor: _bgItem,
          elevation: 0,
          leading: Builder(
            builder: (ctx) => IconButton(
              icon: const Icon(Icons.menu, color: _textSecond),
              onPressed: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quality Check',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(17),
                  fontWeight: FontWeight.w500,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      gradient: _gradient,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  ShaderMask(
                    shaderCallback: (b) => _gradient.createShader(b),
                    child: Text(
                      'Stage Active',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(11),
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: _hasAccess() ? _showGuidelinesDialog : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _bgItem,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _borderColor.withOpacity(0.25),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      ShaderMask(
                        shaderCallback: (b) => _gradient.createShader(b),
                        child: const Icon(
                          Icons.lightbulb_outline,
                          size: 15,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 5),
                      ShaderMask(
                        shaderCallback: (b) => _gradient.createShader(b),
                        child: Text(
                          'Guidelines',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(12),
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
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

        // ── Bottom bar — Mark as Complete ───────────────────────────────────
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
            builder: (context, state) {
              bool isCompleted = false;
              if (state is ProjectStageLoaded) {
                isCompleted = state.stageState.QualityCheckCompleted;
              }

              final completedAt = _qcDetails?['timer']?['completedAt'];
              final isStageCompleted = completedAt != null;
              final displayCompleted = isCompleted || isStageCompleted;

              return GestureDetector(
                onTap: displayCompleted || !_hasAccess() || _submittingComplete
                    ? null
                    : () async {
                        if (StageCompletionHelper.checkAndShowIfCompleted(
                          context,
                          12,
                          onNavigateNext: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => CleaningOverviewPage(
                                  project: widget.project,
                                  organization: widget.organization,
                                  userRole: widget.userRole,
                                ),
                              ),
                            );
                          },
                        ))
                          return;

                        setState(() => _submittingComplete = true);
                        try {
                          await QualityCheckApi.markCompleted(
                            widget.project.id,
                          );
                          context.read<ProjectStageBloc>().add(
                            CompleteStage(widget.project.id, 12),
                          );
                          ToastHelper.showSuccess(
                            'Quality Check stage completed',
                          );
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CleaningOverviewPage(
                                project: widget.project,
                                organization: widget.organization,
                                userRole: widget.userRole,
                              ),
                            ),
                          );
                        } catch (_) {
                          ToastHelper.showError('Failed to complete stage');
                        } finally {
                          setState(() => _submittingComplete = false);
                        }
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: displayCompleted
                        ? const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF3D6ADB),
                              Color(0xFF7A96E8),
                              Color(0xFF8FA8F0),
                            ],
                            stops: [0.0, 0.5, 1.0],
                          )
                        : const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Color(0xFF5887FF),
                              Color(0xFFA0B6FF),
                              Color(0xFFA4B9FF),
                            ],
                            stops: [0.0, 0.5, 1.0],
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF5887FF).withOpacity(0.30),
                        blurRadius: 18,
                        spreadRadius: 1,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _submittingComplete
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                displayCompleted
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                displayCompleted
                                    ? 'Completed'
                                    : 'Mark as Complete',
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),

        // ── Body ────────────────────────────────────────────────────────────
        body: loading
            ? const Center(child: CircularProgressIndicator(color: _accentBlue))
            : error != null
            ? Center(
                child: Text(
                  error!,
                  style: const TextStyle(fontFamily: 'Poppins'),
                ),
              )
            : RefreshIndicator(
                color: _accentBlue,
                onRefresh: _loadDetails,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: isWide ? 24 : 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Stage Progress Card
                      _buildStageProgressCard(r),
                      const SizedBox(height: 16),

                      // Staff Assignment
                      StaffAssignmentWidget(
                        project: widget.project,
                        organization: widget.organization,
                        userRole: widget.userRole,
                        stageName: 'QualityCheckModel',
                        assignedStaffId: _assignedStaffId,
                        assignedStaffName: _assignedStaffName,
                        onStaffAssigned: (staffId, staffName) {
                          setState(() {
                            _assignedStaffId = staffId;
                            _assignedStaffName = staffName;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Rooms Section
                      _buildRoomsSection(r, isWide),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  //  STAGE PROGRESS CARD
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildStageProgressCard(ResponsiveHelper r) {
    final timer = _qcDetails?['timer'] as Map<String, dynamic>?;

    final startedAt = timer?['startedAt'] != null
        ? _parseSafe(timer!['startedAt'])
        : null;
    final deadline = timer?['deadLine'] != null
        ? _parseSafe(timer!['deadLine'])
        : null;
    final completedAt = timer?['completedAt'] != null
        ? _parseSafe(timer!['completedAt'])
        : null;

    int step = 0;
    if (startedAt != null) step = 1;
    if (deadline != null) step = 2;
    if (completedAt != null) step = 3;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF5B89FF), Color(0xFFA2B8FF), Color(0xFFA4B9FF)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.white, size: 17),
                  const SizedBox(width: 6),
                  Text(
                    'Stage Progress',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                    ),
                  ),
                ],
              ),
              if (_hasAccess())
                GestureDetector(
                  onTap: _editDeadline,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.28)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.edit_calendar_outlined,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Edit',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Poppins',
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 14),

          // Progress line
          Row(
            children: [
              _circle(step >= 1, r),
              _line(step >= 2),
              _circle(step >= 2, r),
              _line(step >= 3),
              _circle(step >= 3, r),
            ],
          ),

          const SizedBox(height: 10),

          // Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _stageLabel('Started', _fmt(startedAt), r),
              _stageLabel('Completed', _fmt(completedAt), r),
              _stageLabel('Deadline', _fmt(deadline), r),
            ],
          ),

          const SizedBox(height: 14),

          // Info boxes
          Row(
            children: [
              Expanded(
                child: _infoBox(
                  'Days taken',
                  _calcDays(startedAt, completedAt),
                  r,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _infoBox(
                  'Status',
                  completedAt != null
                      ? (completedBeforeDeadline ? 'Early' : 'Delayed')
                      : 'In Progress',
                  r,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _circle(bool active, ResponsiveHelper r) => Container(
    width: r.getSpacing(26),
    height: r.getSpacing(26),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(active ? 1.0 : 0.28),
    ),
    child: active
        ? Icon(
            Icons.check,
            size: r.getIconSize(14),
            color: const Color(0xFF5E84D8),
          )
        : null,
  );

  Widget _line(bool active) => Expanded(
    child: Container(
      height: 2,
      color: Colors.white.withOpacity(active ? 0.80 : 0.30),
    ),
  );

  Widget _stageLabel(String title, String date, ResponsiveHelper r) => Column(
    children: [
      Text(
        title,
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(11),
          fontWeight: FontWeight.w400,
        ),
      ),
      SizedBox(height: r.getSpacing(4)),
      Text(
        date,
        style: TextStyle(
          color: Colors.white.withOpacity(0.75),
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(10),
        ),
      ),
    ],
  );

  Widget _infoBox(String title, String value, ResponsiveHelper r) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.16),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.white.withOpacity(0.20)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white.withOpacity(0.80),
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(11),
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w500,
            fontSize: r.getFontSize(14),
          ),
        ),
      ],
    ),
  );

  // ═══════════════════════════════════════════════════════════════════════════
  //  ROOMS SECTION  (Option B — 2-col cards with progress bar)
  // ═══════════════════════════════════════════════════════════════════════════

  Widget _buildRoomsSection(ResponsiveHelper r, bool isWide) {
    final rooms = _qcDetails?['rooms'] as List? ?? [];

    return Container(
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
          // Section header
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: _gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    Icons.meeting_room,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Rooms',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                  ),
                ),
              ),
              // Total rooms badge
              if (rooms.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _bgItem,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _borderColor.withOpacity(0.2)),
                  ),
                  child: Text(
                    '${rooms.length} rooms',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w500,
                      color: _accentBlue,
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: r.getSpacing(14)),

          if (rooms.isEmpty)
            _buildEmptyRooms(r)
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent:
                    130, // fixed height — never overflows regardless of screen width
              ),
              itemCount: rooms.length,
              itemBuilder: (_, i) => _buildRoomCard(rooms[i], r),
            ),
        ],
      ),
    );
  }

  Widget _buildRoomCard(dynamic room, ResponsiveHelper r) {
    final tasks = room['tasks'] as List? ?? [];
    final total = tasks.length;
    final done = tasks.where((t) => t['status'] == 'completed').length;
    final pct = total == 0 ? 0.0 : done / total;

    // Pick accent color based on completion
    Color accentColor;
    Color accentBg;
    Color accentText;
    if (total == 0) {
      accentColor = _textMuted;
      accentBg = const Color(0xFFF1F5FF);
      accentText = _textSecond;
    } else if (pct == 1.0) {
      accentColor = const Color(0xFF1D9E75);
      accentBg = const Color(0xFFE1F5EE);
      accentText = const Color(0xFF085041);
    } else if (pct > 0) {
      accentColor = const Color(0xFF378ADD);
      accentBg = const Color(0xFFE6F1FB);
      accentText = const Color(0xFF185FA5);
    } else {
      accentColor = const Color(0xFFEF9F27);
      accentBg = const Color(0xFFFAEEDA);
      accentText = const Color(0xFF633806);
    }

    final pctLabel = total == 0 ? '—' : '${(pct * 100).round()}%';

    return GestureDetector(
      onTap: () async {
        final roomName = room['roomName'] ?? 'Unknown Room';
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RoomQualityCheckPage(
              projectId: widget.project.id,
              roomName: roomName,
              userRole: widget.userRole.toString().split('.').last,
            ),
          ),
        );
        await _loadDetails();
      },
      child: Container(
        decoration: BoxDecoration(
          color: _bgItem,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor.withOpacity(0.15)),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Icon + pct badge row
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.meeting_room_rounded,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: accentBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    pctLabel,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(10),
                      fontWeight: FontWeight.w600,
                      color: accentText,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Room name
            Text(
              room['roomName'] ?? 'Room',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: r.getFontSize(12),
                color: _textPrimary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              total == 0 ? 'No tasks' : '$done / $total tasks done',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(10),
                color: _textSecond,
              ),
            ),
            const Spacer(),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 4,
                backgroundColor: Colors.white,
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRooms(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(36)),
      decoration: BoxDecoration(
        color: _bgItem,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => _gradient.createShader(b),
              child: Icon(
                Icons.meeting_room,
                size: r.getIconSize(48),
                color: Colors.white,
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
            Text(
              'No Rooms Created Yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            SizedBox(height: r.getSpacing(6)),
            Text(
              'Add rooms in client requirement stage',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: _textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  ROOM QUALITY CHECK PAGE
// ════════════════════════════════════════════════════════════════════════════

class RoomQualityCheckPage extends StatefulWidget {
  final String projectId;
  final String roomName;
  final String userRole;

  const RoomQualityCheckPage({
    Key? key,
    required this.projectId,
    required this.roomName,
    required this.userRole,
  }) : super(key: key);

  @override
  State<RoomQualityCheckPage> createState() => _RoomQualityCheckPageState();
}

class _RoomQualityCheckPageState extends State<RoomQualityCheckPage> {
  Map<String, dynamic>? room;
  bool loading = true;
  String? error;
  int? editIndex;
  Map<int, String?> editImagePaths = {};

  @override
  void initState() {
    super.initState();
    fetch();
  }

  bool canEdit() {
    return widget.userRole == 'owner' ||
        widget.userRole == 'CTO' ||
        widget.userRole == 'staff';
  }

  Future<void> fetch() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final response = await QualityCheckApi.fetchDetails(widget.projectId);
      if (response != null && response['rooms'] != null) {
        final rooms = response['rooms'] as List;
        room = rooms.firstWhere(
          (r) => r['roomName'] == widget.roomName,
          orElse: () => {'tasks': []},
        );
      } else {
        room = response;
      }
    } catch (e) {
      error = e.toString();
    }
    setState(() {
      loading = false;
    });
  }

  Future<void> _deleteItem(String id) async {
    try {
      await QualityCheckApi.deleteItem(
        projectId: widget.projectId,
        roomName: widget.roomName,
        itemId: id,
      );
      await fetch();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _editItem(int i, Map<String, dynamic> payload) async {
    try {
      final item = items[i];
      final result = await QualityCheckApi.editItem(
        projectId: widget.projectId,
        roomName: widget.roomName,
        itemId: item['_id'],
        payload: payload,
      );
      setState(() {
        editIndex = null;
        editImagePaths.remove(i);
      });
      if (result != null && result['rooms'] != null) {
        final rooms = result['rooms'] as List;
        final updatedRoom = rooms.firstWhere(
          (r) => r['roomName'] == widget.roomName,
          orElse: () => null,
        );
        if (updatedRoom != null) {
          setState(() => room = updatedRoom);
        } else {
          await fetch();
        }
      } else {
        await fetch();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task updated successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _showAddDialog() async {
    final workNameCtrl = TextEditingController();
    final remarksCtrl = TextEditingController();
    String status = 'pending';
    List<String> selectedImagePaths = [];
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          return AlertDialog(
            backgroundColor: _bgCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            titlePadding: EdgeInsets.zero,
            title: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                gradient: _gradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add Task',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _styledTextField(workNameCtrl, 'Work Name'),
                  const SizedBox(height: 12),
                  _styledTextField(remarksCtrl, 'Remarks'),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: status,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: _textPrimary,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Status',
                      labelStyle: const TextStyle(
                        fontFamily: 'Poppins',
                        color: _textSecond,
                      ),
                      filled: true,
                      fillColor: _bgItem,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: ['pending', 'completed']
                        .map(
                          (v) => DropdownMenuItem(
                            value: v,
                            child: Text(
                              v,
                              style: const TextStyle(fontFamily: 'Poppins'),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      status = v!;
                      setDialogState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedImagePaths.isNotEmpty
                              ? '${selectedImagePaths.length} file selected'
                              : 'No file selected',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: _textSecond,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () async {
                          try {
                            final picker = ImagePicker();
                            final XFile? image = await picker.pickImage(
                              source: ImageSource.gallery,
                              maxWidth: 1024,
                              maxHeight: 1024,
                              imageQuality: 80,
                            );
                            if (image != null) {
                              setDialogState(() {
                                selectedImagePaths = [image.path];
                              });
                            }
                          } catch (e) {
                            scaffoldMessenger.showSnackBar(
                              SnackBar(
                                content: Text('Error selecting image: $e'),
                              ),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: const BoxDecoration(
                            gradient: _gradient,
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.upload, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Upload',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontFamily: 'Poppins', color: _textSecond),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    Map<String, dynamic> apiPayload = {
                      'workName': workNameCtrl.text,
                      'remarks': remarksCtrl.text,
                      'status': status,
                    };
                    if (selectedImagePaths.isNotEmpty) {
                      final file = File(selectedImagePaths.first);
                      if (await file.exists()) {
                        apiPayload['file'] = await MultipartFile.fromFile(
                          selectedImagePaths.first,
                          filename: selectedImagePaths.first.split('/').last,
                        );
                      }
                    }
                    final result = await QualityCheckApi.addItem(
                      projectId: widget.projectId,
                      roomName: widget.roomName,
                      payload: apiPayload,
                    );
                    if (result != null &&
                        result['roomName'] == widget.roomName) {
                      setState(() => room = result);
                    } else {
                      await fetch();
                    }
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(content: Text('Task added successfully')),
                    );
                  } catch (e) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _styledTextField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(fontFamily: 'Poppins', color: _textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontFamily: 'Poppins', color: _textSecond),
        filled: true,
        fillColor: _bgItem,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  List get items => (room?['tasks'] ?? []);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 540;

    return Scaffold(
      backgroundColor: _bgItem,
      appBar: AppBar(
        backgroundColor: _bgItem,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _textSecond,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.roomName,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                fontSize: r.getFontSize(17),
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    gradient: _gradient,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                ShaderMask(
                  shaderCallback: (b) => _gradient.createShader(b),
                  child: Text(
                    'Quality Check Tasks',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(11),
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: _accentBlue))
          : RefreshIndicator(
              color: _accentBlue,
              onRefresh: fetch,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 20 : 12,
                  vertical: 13,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Summary bar ──────────────────────────────────
                    _buildSummaryBar(r),
                    const SizedBox(height: 14),

                    // ── Task cards ───────────────────────────────────
                    if (items.isEmpty)
                      _buildEmptyTasks(r)
                    else
                      ...List.generate(
                        items.length,
                        (i) => editIndex == i
                            ? _buildEditCard(items[i], i, r)
                            : _buildTaskCard(items[i], i, r),
                      ),

                    const SizedBox(height: 24),

                    // ── Add Task button ──────────────────────────────
                    if (canEdit())
                      Center(
                        child: GestureDetector(
                          onTap: _showAddDialog,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 13,
                            ),
                            decoration: const BoxDecoration(
                              gradient: _gradient,
                              borderRadius: BorderRadius.all(
                                Radius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.add,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Add Task',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(14),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Summary bar (done / total pill counts) ─────────────────────────────────
  Widget _buildSummaryBar(ResponsiveHelper r) {
    final total = items.length;
    final done = items.where((t) => t['status'] == 'completed').length;
    final pending = total - done;
    if (total == 0) return const SizedBox.shrink();

    return Row(
      children: [
        _summaryPill('$total total', _bgItem, _accentBlue, r),
        const SizedBox(width: 8),
        _summaryPill(
          '$done done',
          const Color(0xFFE1F5EE),
          const Color(0xFF085041),
          r,
        ),
        const SizedBox(width: 8),
        _summaryPill(
          '$pending pending',
          const Color(0xFFFAEEDA),
          const Color(0xFF633806),
          r,
        ),
      ],
    );
  }

  Widget _summaryPill(
    String label,
    Color bg,
    Color textColor,
    ResponsiveHelper r,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(11),
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
    );
  }

  // ── Task card (Option B: left accent + photo thumbnail + footer) ───────────
  Widget _buildTaskCard(dynamic item, int i, ResponsiveHelper r) {
    final isDone = item['status'] == 'completed';
    final accentColor = isDone
        ? const Color(0xFF1D9E75)
        : const Color(0xFF378ADD);
    final badgeBg = isDone ? const Color(0xFFE1F5EE) : const Color(0xFFFAEEDA);
    final badgeText = isDone
        ? const Color(0xFF085041)
        : const Color(0xFF633806);
    final hasUpload = item['upload'] is Map && item['upload']['url'] != null;
    final uploadUrl = hasUpload ? item['upload']['url'] as String : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left accent stripe
            Container(width: 4, color: accentColor),

            // Main body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title row
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['workName'] ?? '—',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(13),
                              fontWeight: FontWeight.w600,
                              color: _textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isDone ? 'completed' : 'pending',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(10),
                              fontWeight: FontWeight.w600,
                              color: badgeText,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Remarks
                    if ((item['remarks'] ?? '').toString().isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item['remarks'],
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          color: _textSecond,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],

                    const SizedBox(height: 10),

                    // Footer: actions left, upload right
                    Row(
                      children: [
                        if (canEdit()) ...[
                          _footerAction('Edit', _accentBlue, () {
                            setState(() => editIndex = i);
                          }, r),
                          const SizedBox(width: 4),
                          Text(
                            '·',
                            style: TextStyle(
                              color: _textMuted,
                              fontSize: r.getFontSize(12),
                            ),
                          ),
                          const SizedBox(width: 4),
                          _footerAction(
                            'Delete',
                            const Color(0xFFA32D2D),
                            () async {
                              await _deleteItem(item['_id']);
                            },
                            r,
                          ),
                        ],
                        const Spacer(),
                        // Upload indicator / thumbnail
                        GestureDetector(
                          onTap: uploadUrl != null
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ImageGalleryViewer(
                                      imageUrls: [uploadUrl],
                                      initialIndex: 0,
                                    ),
                                  ),
                                )
                              : null,
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: _bgItem,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: _borderColor.withOpacity(0.15),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: uploadUrl != null
                                ? Image.network(
                                    uploadUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.broken_image_outlined,
                                      size: 18,
                                      color: _textMuted,
                                    ),
                                  )
                                : const Icon(
                                    Icons.image_outlined,
                                    size: 18,
                                    color: _textMuted,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _footerAction(
    String label,
    Color color,
    VoidCallback onTap,
    ResponsiveHelper r,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(12),
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  // ── Edit card (inline, replaces the card for that index) ──────────────────
  Widget _buildEditCard(dynamic item, int i, ResponsiveHelper r) {
    final workNameCtrl = TextEditingController(text: item['workName']);
    final remarksCtrl = TextEditingController(text: item['remarks']);
    String status = item['status'] ?? 'pending';
    String? selectedImagePath =
        editImagePaths[i] ??
        (item['upload'] is Map ? item['upload']['url'] : null);

    return StatefulBuilder(
      builder: (ctx, ss) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _borderColor.withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
              color: _accentBlue.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent stripe — blue while editing
              Container(width: 4, color: _accentBlue),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Work name field
                      _editField(workNameCtrl, 'Work name', r),
                      const SizedBox(height: 8),

                      // Remarks field
                      _editField(remarksCtrl, 'Remarks', r),
                      const SizedBox(height: 8),

                      // Status dropdown
                      DropdownButtonFormField<String>(
                        value: status,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: _textPrimary,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Status',
                          labelStyle: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            color: _textSecond,
                          ),
                          isDense: true,
                          filled: true,
                          fillColor: _bgItem,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: ['pending', 'completed']
                            .map(
                              (v) => DropdownMenuItem(
                                value: v,
                                child: Text(
                                  v,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => ss(() => status = v!),
                      ),

                      const SizedBox(height: 10),

                      // Upload row
                      Row(
                        children: [
                          // Thumbnail preview
                          GestureDetector(
                            onTap:
                                selectedImagePath != null &&
                                    selectedImagePath!.startsWith('http')
                                ? () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ImageGalleryViewer(
                                        imageUrls: [selectedImagePath!],
                                        initialIndex: 0,
                                      ),
                                    ),
                                  )
                                : null,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: _bgItem,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _borderColor.withOpacity(0.2),
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: selectedImagePath != null
                                  ? (selectedImagePath!.startsWith('http')
                                        ? Image.network(
                                            selectedImagePath!,
                                            fit: BoxFit.cover,
                                          )
                                        : const Icon(
                                            Icons.image,
                                            color: _accentBlue,
                                            size: 22,
                                          ))
                                  : const Icon(
                                      Icons.image_outlined,
                                      color: _textMuted,
                                      size: 20,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () async {
                              try {
                                final picker = ImagePicker();
                                final XFile? image = await picker.pickImage(
                                  source: ImageSource.gallery,
                                  maxWidth: 1024,
                                  maxHeight: 1024,
                                  imageQuality: 80,
                                );
                                if (image != null) {
                                  setState(
                                    () => editImagePaths[i] = image.path,
                                  );
                                  ss(() => selectedImagePath = image.path);
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: const BoxDecoration(
                                gradient: _gradient,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.upload_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    selectedImagePath != null
                                        ? 'Change photo'
                                        : 'Upload photo',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: r.getFontSize(11),
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Save / Cancel
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                Map<String, dynamic> payload = {
                                  'workName': workNameCtrl.text,
                                  'remarks': remarksCtrl.text,
                                  'status': status,
                                };
                                final cur = editImagePaths[i];
                                if (cur != null && !cur.startsWith('http')) {
                                  final f = File(cur);
                                  if (await f.exists()) {
                                    payload['file'] =
                                        await MultipartFile.fromFile(
                                          cur,
                                          filename: cur.split('/').last,
                                        );
                                  }
                                }
                                await _editItem(i, payload);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: const BoxDecoration(
                                  gradient: _gradient,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'Save changes',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: r.getFontSize(12),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => setState(() => editIndex = null),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _bgItem,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _borderColor.withOpacity(0.2),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(12),
                                  color: _textSecond,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _editField(
    TextEditingController ctrl,
    String label,
    ResponsiveHelper r,
  ) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 12,
        color: _textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: _textSecond,
        ),
        isDense: true,
        filled: true,
        fillColor: _bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyTasks(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => _gradient.createShader(b),
              child: Icon(
                Icons.checklist_rtl_rounded,
                size: r.getIconSize(44),
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'No tasks yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w600,
                color: _textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap "Add Task" to get started',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: _textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
