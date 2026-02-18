import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/project/modular_units_page.dart';
import 'package:vertical_living/views/project/order_material.dart';
import 'package:vertical_living/views/schedule/schedule_page.dart';
import 'package:vertical_living/views/project/technical_consultation_page.dart';
import 'package:vertical_living/views/project/transaction_page.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/stage_timings_card.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/services/staff/staff assignment service.dart';
import 'package:vertical_living/widgets/stage_completion_status.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';

import '../client/client_quotes_page.dart';
import '../client/consent_form.dart';

class PaymentPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final DateTime? initialStartedOn;
  final DateTime? initialDeadline;
  final VoidCallback? onShare;
  final VoidCallback? onMarkComplete;
  final VoidCallback? onResetStage;
  final VoidCallback? onGoToConsent;

  const PaymentPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    this.initialStartedOn,
    this.initialDeadline,
    this.onShare,
    this.onMarkComplete,
    this.onResetStage,
    this.onGoToConsent,
  }) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late DateTime _startedOn;
  late DateTime _deadline;
  String _remaining = '';
  Timer? _ticker;
  Map<String, dynamic>? paymentData;
  bool loading = true;
  String? error;
  String? _stageId;

  String? _assignedStaffId;
  String? _assignedStaffName;
  Map<String, dynamic>? _stageInfo;
  bool _loadingStageInfo = true;
  bool _submittingComplete = false;

  @override
  void initState() {
    super.initState();
    _startedOn = widget.initialStartedOn ?? DateTime.now();
    _deadline = widget.initialDeadline ?? DateTime.now().add(const Duration(days: 15));
    _computeRemaining();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _computeRemaining());
    _loadStageInfo();
    _loadAssignedStaff();
    _fetchPaymentDetails();
  }

  Future<void> _loadStageInfo() async {
    setState(() => _loadingStageInfo = true);
    try {
      final data = await PaymentConfirmationService.getPaymentConfirmation(widget.project.id);
      if (mounted) {
        setState(() {
          _stageInfo = data;
          _loadingStageInfo = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loadingStageInfo = false);
      }
    }
  }

  Future<void> _fetchPaymentDetails() async {
    setState(() {
      loading = true;
      error = null;
    });
    
    try {
      final data = await PaymentConfirmationService.getPaymentConfirmation(widget.project.id);
      final timer = data['timer'] as Map<String, dynamic>?;
      
      setState(() {
        paymentData = data;
        _stageId = data['_id'];
        if (timer != null) {
          if (timer['startedAt'] != null) {
            _startedOn = DateTime.parse(timer['startedAt']);
          }
          if (timer['deadLine'] != null) {
            _deadline = DateTime.parse(timer['deadLine']);
          }
        }
        loading = false;
      });
    } catch (e) {
      
      String errorMessage = 'Failed to load payment data';
      
      if (e.toString().contains('previous stage is not completed')) {
        errorMessage = 'Technical Consultation stage is not completed yet. Please complete it first.';
      } else if (e.toString().contains('Cannot proceed')) {
        errorMessage = 'Cannot access payment stage. Complete Technical Consultation stage first.';
      }
      
      setState(() {
        error = errorMessage;
        loading = false;
      });
    }
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'PaymentConfirmationModel',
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

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _computeRemaining() {
    final diff = _deadline.difference(DateTime.now());
    if (!mounted) return;
    if (diff.isNegative) {
      setState(() => _remaining = 'Overdue');
      return;
    }
    final d = diff.inDays;
    final h = diff.inHours % 24;
    final m = diff.inMinutes % 60;
    final s = diff.inSeconds % 60;
    setState(() => _remaining = '${d}d ${h}h ${m}m ${s}s');
  }

  Future<void> _pickDateTime({
    required DateTime initial,
    required void Function(DateTime) onPicked,
  }) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return;

    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    onPicked(dt);
    _computeRemaining();
  }

  Future<void> _editDeadline() async {

    if (_stageId == null) {
      
      ToastHelper.showError('Payment stage ID not available. Please refresh the page.');
      return;
    }

    final now = DateTime.now();
    DateTime selectedDateTime = _deadline.isBefore(now) ? now : _deadline;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Deadline'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Deadline: ${_deadline.toString().substring(0, 16)}'),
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
                final response = await PaymentConfirmationService.updateDeadline(
                  widget.project.id,
                  _stageId!,
                  selectedDateTime.toIso8601String(),
                );
                
                ToastHelper.showSuccess('Deadline updated successfully');
                await _fetchPaymentDetails();
              } catch (e) {
                
                String errorMessage = 'Failed to update deadline';
                
                if (e.toString().contains('already completed')) {
                  errorMessage = 'Cannot update: Stage is already completed. Please reset the stage first.';
                } else if (e.toString().contains('bad syntax')) {
                  errorMessage = 'Invalid date format. Please try again.';
                } else if (e.toString().contains('Cannot update')) {
                  errorMessage = e.toString().replaceAll(RegExp(r'^.*message: '), '').replaceAll(RegExp(r'[{}]'), '');
                }
                
                ToastHelper.showError(errorMessage);
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }

  Future<void> _markComplete() async {
    if (_submittingComplete) return;

    setState(() => _submittingComplete = true);

    try {
      final response = await PaymentConfirmationService.markCompleted(projectId:widget.project.id);
      if (response.success) {
        ToastHelper.showSuccess('Payment stage marked as complete');
        context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 6));
        await _loadStageInfo();
        await _fetchPaymentDetails();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderMaterialPage(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole, paymentCompleted: true,
            ),
          ),
        );
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      String errorMessage = 'Failed to mark as complete';

      if (e.toString().contains('already completed')) {
        errorMessage = 'Stage is already completed';
      } else if (e.toString().contains('Cannot update')) {
        errorMessage = e.toString().replaceAll(RegExp(r'^.*message: '), '').replaceAll(RegExp(r'[{}]'), '');
      }

      ToastHelper.showError(errorMessage);
    } finally {
      setState(() => _submittingComplete = false);
    }
  }

  Widget _buildStageTimings(ResponsiveHelper responsive) {
    final timer = paymentData?['timer'] as Map<String, dynamic>?;
    final startedAtStr = timer?['startedAt'] as String?;
    final deadLineStr = timer?['deadLine'] as String?;
    final completedAtStr = timer?['completedAt'] as String?;

    final now = DateTime.now();
    final startedAt = startedAtStr != null ? DateTime.parse(startedAtStr) : null;
    final completedAt = completedAtStr != null ? DateTime.parse(completedAtStr) : null;
    final deadline = deadLineStr != null ? DateTime.parse(deadLineStr) : now.add(const Duration(days: 15));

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
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: const Color(0xFF2563EB), size: responsive.getIconSize(24)),
              SizedBox(width: responsive.getSpacing(12)),
              Text('Stage Timings', style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              )),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          _stageRow(responsive, Icons.play_circle, 'Started On', startedAt != null ? fmt(startedAt) : 'Not Started', 0xFF3B82F6),
          SizedBox(height: responsive.getSpacing(12)),
          _stageRow(responsive, Icons.check_circle, 'Completed On', completedAt != null ? fmt(completedAt) : 'In Progress', 0xFF10B981),
          SizedBox(height: responsive.getSpacing(12)),
          _stageRow(responsive, Icons.calendar_today, 'Deadline', fmt(deadline), 0xFFA855F7, onEdit: _editDeadline),
          SizedBox(height: responsive.getSpacing(12)),
          _stageRow(responsive, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
        ],
      ),
    );
  }

  Widget _stageRow(ResponsiveHelper responsive, IconData icon, String label, String value, int color, {VoidCallback? onEdit}) {
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: Color(color)),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(
                fontSize: responsive.getFontSize(12),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              )),
              SizedBox(height: responsive.getSpacing(2)),
              Text(value, style: TextStyle(
                fontSize: responsive.getFontSize(13),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              )),
            ],
          ),
        ),
        if (onEdit != null)
          IconButton(
            tooltip: 'Edit',
            icon: Icon(Icons.edit, size: responsive.getIconSize(18), color: const Color(0xFF2563EB)),
            onPressed: onEdit,
          ),
      ],
    );
  }

  void _goToConsent(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ClientConsentPage(
      project: widget.project,
      userRole: widget.userRole,
    )));
  }

  void _goToSchedule(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ScheduleApprovalPage(
      project: widget.project,
      userRole: widget.userRole,
    )));
  }

  void _goToPaymentTxn(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentTransactionPage(
      project: widget.project,
      userRole: widget.userRole,
    )));
  }
  void _gotoClientQuotesPage(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ClientQuotesPage(
      project: widget.project,
      userRole: widget.userRole,
    )));
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
        builder: (context, state) {
          bool canAccess = false;
          bool isCompleted = false;

          if (state is ProjectStageLoaded) {
            canAccess = state.stageState.orderingMaterialCompleted;
            isCompleted = state.stageState.materialArrivalCompleted;
          }
          return Scaffold(
            backgroundColor: const Color(0xFFF5F7FA),
            drawer: ProjectDetailPageDrawer(
              project: widget.project,
              organization: widget.organization,
              userRole: widget.userRole,
            ),
            appBar: AppBar(
              backgroundColor: Colors.white,
              elevation: 1,
              leading: Padding(
                padding: EdgeInsets.only(left: responsive.getSpacing(12)),
                child: BackButtonWidget(
                  color: const Color(0xFF374151),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            TechnicalConsultationPage(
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
                  builder: (context) =>
                      IconButton(
                        icon: Icon(Icons.menu, color: const Color(0xFF374151),
                            size: responsive.getIconSize(24)),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                ),
              ],
              titleSpacing: 0,
              title: Row(
                children: [
                  SizedBox(width: responsive.getSpacing(4)),
                  Icon(Icons.savings, color: const Color(0xFF2563EB),
                      size: responsive.getIconSize(22)),
                  SizedBox(width: responsive.getSpacing(10)),
                  Text(
                    'Payment Confirmation',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(18),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            ),
            body: SafeArea(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                  ? RefreshIndicator(
                      onRefresh: _fetchPaymentDetails,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Container(
                          height: MediaQuery.of(context).size.height - 200,
                          child: _buildErrorBox(responsive),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchPaymentDetails,
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(responsive.getSpacing(12)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                    // Complete and Reset buttons side by side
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
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              icon: SizedBox(
                                width: responsive.getIconSize(18),
                                height: responsive.getIconSize(18),
                                child: const CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              ),
                              label: Text(
                                'Loading...',
                                style: TextStyle(fontSize: responsive.getFontSize(16),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white),
                              ),
                            ),
                          )
                              : () {
                            final completedAt = _stageInfo?['completedAt'];
                            final isStageCompleted = completedAt != null;

                            return SizedBox(
                              height: responsive.getButtonHeight(),
                              child: ElevatedButton.icon(
                                onPressed: _submittingComplete ? null : (isStageCompleted
                                    ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ModularUnitsPage(
                                            project: widget.project,
                                            organization: widget.organization,
                                            userRole: widget.userRole,
                                          ),
                                    ),
                                  );
                                }
                                    : _markComplete),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: isStageCompleted
                                      ? const Color(0xFF059669)
                                      : _submittingComplete
                                          ? const Color(0xFFD1D5DB)
                                          : const Color(0xFF10B981),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  elevation: 0,
                                ),
                                icon: _submittingComplete
                                    ? SizedBox(
                                        width: responsive.getIconSize(18),
                                        height: responsive.getIconSize(18),
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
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
                                          : 'Mark Complete',
                                  style: TextStyle(
                                      fontSize: responsive.getFontSize(16),
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                ),
                              ),
                            );
                          }(),
                        ),
                        SizedBox(width: responsive.getSpacing(12)),
                        Expanded(
                          child: SizedBox(
                            height: responsive.getButtonHeight(),
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context.read<ProjectStageBloc>().add(
                                    ResetStage(widget.project.id, 6));
                                ToastHelper.showSuccess('Payment stage reset');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFDC2626),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              icon: Icon(Icons.restart_alt, size: responsive
                                  .getIconSize(18), color: Colors.white),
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
                    SizedBox(height: responsive.getSpacing(10)),

                    // Share Doc and Guidelines
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: responsive.getButtonHeight(),
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  ToastHelper.showSuccess('Will Update Soon...'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF10B981),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                elevation: 0,
                              ),
                              icon: Icon(Icons.share, size: responsive.getIconSize(
                                  18), color: Colors.white),
                              label: Text(
                                'Share Doc',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  fontWeight: FontWeight.w700,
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
                              onPressed: () => _showGuidelinesDialog(),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF7C3AED),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                elevation: 0,
                              ),
                              icon: Icon(Icons.help_outline, size: responsive.getIconSize(
                                  18), color: Colors.white),
                              label: Text(
                                'Guidelines',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.getSpacing(12)),

                    // Staff Member
                    StaffAssignmentWidget(
                      project: widget.project,
                      organization: widget.organization,
                      userRole: widget.userRole,
                      stageName: 'PaymentConfirmationModel',
                      assignedStaffId: _assignedStaffId,
                      assignedStaffName: _assignedStaffName,
                      onStaffAssigned: (staffId, staffName) {
                        setState(() {
                          _assignedStaffId = staffId;
                          _assignedStaffName = staffName;
                        });
                      },
                    ),
                    SizedBox(height: responsive.getSpacing(12)),

                    // Total Payment Amount
                    _AmountCard(paymentData: paymentData),
                    SizedBox(height: responsive.getSpacing(12)),

                    // Stage Timings
                    _buildStageTimings(responsive),
                    SizedBox(height: responsive.getSpacing(12)),

                    // Consent Form card
                    // _ConsentFormCard(onGo: widget.onGoToConsent ?? () {}),
                    _PaymentFeatureCards(
                      onConsent: () => _goToConsent(context),
                      onScheduleApproval: () => _goToSchedule(context),
                      onPaymentTransaction: () => _goToPaymentTxn(context),
                      onClientQuotes: () => _gotoClientQuotesPage(context),
                    ),
                    SizedBox(height: responsive.getSpacing(12)),

                    // Schedule Approval header section (empty body, as per screenshot)
                    // _SectionHeader(title: 'Schedule Approval'),
                    SizedBox(height: responsive.getSpacing(28)),
                        ],
                      ),
                    ),
                  ),
            ),
          );
        } );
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

  Widget _buildErrorBox(ResponsiveHelper r) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(16)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFCA5A5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.warning,
                color: const Color(0xFFDC2626), size: r.getIconSize(24)),
            SizedBox(width: r.getSpacing(12)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Error',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: r.getSpacing(4)),
                  Text(
                    error ?? 'An error occurred',
                    style: TextStyle(
                      fontSize: r.getFontSize(12),
                      color: const Color(0xFFA5161D),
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

class _AmountCard extends StatelessWidget {
  final Map<String, dynamic>? paymentData;
  
  const _AmountCard({this.paymentData});
  
  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final amount = paymentData?['totalAmount'] ?? 0;
    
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet, color: const Color(0xFF2563EB), size: r.getIconSize(24)),
              SizedBox(width: r.getSpacing(12)),
              Text(
                'Total Payment Amount',
                style: TextStyle(
                  fontSize: r.getFontSize(16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          Text(
            '₹ ${amount.toString()}',
            style: TextStyle(
              fontSize: r.getFontSize(32),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF059669),
            ),
          ),
        ],
      ),
    );
  }

}

class _PaymentFeatureCards extends StatelessWidget {
  final VoidCallback onConsent;
  final VoidCallback onScheduleApproval;
  final VoidCallback onPaymentTransaction;
  final VoidCallback onClientQuotes;

  const _PaymentFeatureCards({
    Key? key,
    required this.onConsent,
    required this.onScheduleApproval,
    required this.onPaymentTransaction,
    required this.onClientQuotes,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Column(
      children: [
        _FeatureCard(
          icon: Icons.description,
          iconBg: const Color(0xFFF3F4F6),
          title: 'Consent Form',
          subtitle: 'Review and accept client consent agreements.',
          cta: 'Go to Consent Form',
          onTap: onConsent,
        ),
        SizedBox(height: r.getSpacing(10)),
        _FeatureCard(
          icon: Icons.date_range_rounded,
          iconBg: const Color(0xFFEFF6FF),
          title: 'Schedule Approval',
          subtitle: 'Manage milestone approvals from client & MD.',
          cta: 'Go to Schedule Approval',
          onTap: onScheduleApproval,
        ),
        SizedBox(height: r.getSpacing(10)),
        _FeatureCard(
          icon: Icons.credit_card,
          iconBg: const Color(0xFFF0FDFA),
          title: 'Payment Transaction',
          subtitle: 'Track actual payment gateway transactions.',
          cta: 'Go to Payment Transaction',
          onTap: onPaymentTransaction,
        ),
        SizedBox(height: r.getSpacing(10)),
        _FeatureCard(
          icon: Icons.article_outlined,
          iconBg: const Color(0xFFF3F4F6),
          title: 'Client Quotes',
          subtitle: 'Get the Quotation that is approved by client',
          cta: 'Go to Client Quotes',
          onTap: onClientQuotes,
        ),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final String cta;
  final VoidCallback onTap;

  const _FeatureCard({
    Key? key,
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Container(
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE5E7EB)), borderRadius: BorderRadius.circular(12)),
      padding: EdgeInsets.all(r.getSpacing(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(r.getSpacing(10)),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF2563EB), size: r.getIconSize(22)),
          ),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
                SizedBox(height: r.getSpacing(6)),
                Text(subtitle, style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280), height: 1.3)),
              ],
            ),
          ),
          SizedBox(width: r.getSpacing(12)),
          SizedBox(
            height: 34,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                padding: EdgeInsets.symmetric(horizontal: r.getSpacing(12)),
              ),
              child: Text(cta, style: TextStyle(fontSize: r.getFontSize(11.5), fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}
class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.grid_view_rounded, color: const Color(0xFF2563EB), size: r.getIconSize(22)),
        ),
        SizedBox(width: r.getSpacing(12)),
        Text(
          title,
          style: TextStyle(
            fontSize: r.getFontSize(16),
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }
}