import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/installation_page.dart';
import 'package:vertical_living/views/project/order_material.dart';

import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';

import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';

import '../../services/material/material_arrival_apis.dart';
import '../../services/staff/staff assignment service.dart';
import '../../widgets/image_gallery_viewer.dart';
import '../../services/material/material_arrival_service.dart';
import 'package:image_picker/image_picker.dart';

class MaterialCheckPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool ordermaterailCompleted;

  const MaterialCheckPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
    required this.ordermaterailCompleted
  }) : super(key: key);

  @override
  State<MaterialCheckPage> createState() => _MaterialCheckPageState();
}

class _MaterialCheckPageState extends State<MaterialCheckPage> {
  String? _assignedStaffId;
  String? _assignedStaffName;
  String? _arrivalid;
  Map<String, dynamic>? _arrivalData;
  Map<String, dynamic>? _orders; // ✅ Added missing variable
  String? _shareableLink;
  bool _isLoading = true;
  bool _loadingOrderServiceDetailsStatus = false; // ✅ Added missing variable
  // bool _loadingMaterialStatus = false; // reserved for future material loading state
  MaterialcheckService? _materialArrivalService;
  MaterialArrivalService? _detailService;
  final ImagePicker _picker = ImagePicker();
  Map<String, TextEditingController> _quantityControllers = {};
  Map<String, bool> _expandedCards = {};
  String? error;

  @override
  void initState() {
    super.initState();
    _materialArrivalService = MaterialcheckService();
    _detailService = MaterialArrivalService(ApiService.dio);
    _checkUserRole();
    _loadData();
    _initializeControllers();
  }

  void _checkUserRole() {
    final allowedRoles = ['staff', 'owner', 'cto'];
    if (!allowedRoles.contains(widget.userRole.toString().split('.').last.toLowerCase())) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ToastHelper.showError('Access denied. Only staff, owner, or CTO can access this page.');
        Navigator.pop(context);
      });
    }
  }

  bool loading = true;

  Future<void> _loadOrderServiceDetailsStatus() async {
    setState(() => _loadingOrderServiceDetailsStatus = true);

    try {
      final response = await ApiService.getOrderingMaterialDetails(projectId: widget.project.id);
      if (response.success && response.data != null) {
        _orders = response.data;
      } else {
        _orders = null;
      }
    } catch (e) {
      _orders = null;
    }

    setState(() => _loadingOrderServiceDetailsStatus = false);
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadAssignedStaff(),
      _loadArrivalDetails(),
      _loadOrderServiceDetailsStatus(),
    ]);
    if (mounted) {
      setState(() {
        _isLoading = false;
        // loading = false;
      });
    }
  }

  Future<void> _loadArrivalDetails() async {
    try {
      final response = await ApiService.getMaterialArrivalDetails(projectId: widget.project.id);

      if (response.success && response.data != null) {
        final data = response.data!;
        if (mounted) {
          setState(() {
            _arrivalData = data;
            _arrivalid = data['_id'];
            _shareableLink = data['generatedLink'];
            error = null;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _arrivalData = null;
            _arrivalid = null;
            _shareableLink = null;
            error = 'Material Arrival API Error: ${response.message}';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _arrivalData = null;
          _arrivalid = null;
          _shareableLink = null;
          error = 'Material Arrival Exception: ${e.toString()}';
        });
      }
    }
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'MaterialArrivalModel',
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

  Future<void> _generateShareableLink() async {
    try {
      final result = await _materialArrivalService!.generateShareableLink(widget.project.id);

      if (result['ok'] == true && result['data'] != null && mounted) {
        setState(() {
          _shareableLink = result['data']['shareableUrl'];
        });
        ToastHelper.showSuccess('Link generated successfully');
      } else {
        ToastHelper.showError('Failed to generate link');
      }
    } catch (e) {

      ToastHelper.showError('Failed to generate link');
    }
  }

  Future<void> _updateDeadline(DateTime deadline) async {
    if (_arrivalid == null) return;

    try {
      await _materialArrivalService!.updateDeadline(
        projectId: widget.project.id,
        formId: _arrivalid.toString(),
        deadline: deadline,
      );
      ToastHelper.showSuccess('Deadline updated successfully');
      await _loadArrivalDetails();
    } catch (e) {
      ToastHelper.showError('Failed to update deadline');
    }
  }

  void _showProjectCompletionDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.green, size: 24),
            SizedBox(width: 12),
            Text('Project Completed!'),
          ],
        ),
        content: Text('Congratulations! All project stages have been completed successfully.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Stay Here'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('Back to Projects', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    if (_isLoading || _loadingOrderServiceDetailsStatus) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          elevation: 1,
          backgroundColor: Colors.white,
          leading: Padding(
            padding: EdgeInsets.only(left: r.getSpacing(12)),
            child: IconButton(
              icon: Icon(Icons.arrow_back, color: const Color(0xFF374151), size: r.getIconSize(24)),
              onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => OrderMaterialPage(
                        project: widget.project,
                        organization: widget.organization,
                        userRole: widget.userRole,
                        paymentCompleted: true,
                      )
                  )
              ),
            ),
          ),
          titleSpacing: 0,
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(24)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],
          title: Text(
              'Material Check',
              style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1F2937)
              )
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;

        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.orderingMaterialCompleted;
          isCompleted = state.stageState.paymentCompleted;
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          drawer: ProjectDetailPageDrawer(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
          ),
          appBar: AppBar(
            elevation: 1,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: EdgeInsets.only(left: r.getSpacing(12)),
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: const Color(0xFF374151), size: r.getIconSize(24)),
                onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => OrderMaterialPage(
                          project: widget.project,
                          organization: widget.organization,
                          userRole: widget.userRole,
                          paymentCompleted: isCompleted,
                        )
                    )
                ),
              ),
            ),
            titleSpacing: 0,
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(24)),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ],
            title: Row(
              children: [
                Icon(Icons.assignment_turned_in, color: const Color(0xFF2563EB), size: r.getIconSize(22)),
                SizedBox(width: r.getSpacing(10)),
                Text(
                    'Material Check',
                    style: TextStyle(
                        fontSize: r.getFontSize(18),
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1F2937)
                    )
                ),
              ],
            ),
          ),
          body: _buildBody(r, canAccess, context),
        );
      },
    );
  }

  // ✅ All other widgets remain the same - _buildErrorBox, _buildMaterialArrivalListCard, etc.
  // [Include all the widget methods from your original code - they were correct]

  Widget _buildBody(ResponsiveHelper r, bool canAccess, BuildContext context) {
    if (_isLoading || _loadingOrderServiceDetailsStatus) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (error != null && _arrivalData == null) {
      return _buildErrorBox(r);
    }
    
    // Check if order material is actually completed from our loaded data
    final orderMaterialCompleted = widget.ordermaterailCompleted || (_orders?['status'] == 'completed');
    
    if (!orderMaterialCompleted) {
      return _buildAccessDeniedBox(r);
    }
    
    return RefreshIndicator(
      onRefresh: _loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildActionButtons(r, orderMaterialCompleted, context),
          SizedBox(height: r.getSpacing(20)),
          StaffAssignmentWidget(
            project: widget.project,
            organization: widget.organization,
            userRole: widget.userRole,
            stageName: 'MaterialArrivalModel',
            assignedStaffId: _assignedStaffId,
            assignedStaffName: _assignedStaffName,
            onStaffAssigned: (staffId, staffName) {
              setState(() {
                _assignedStaffId = staffId;
                _assignedStaffName = staffName;
              });
            },
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildStageTimings(r),
          SizedBox(height: r.getSpacing(12)),
          _buildMaterialVerificationCenter(r),
          SizedBox(height: r.getSpacing(12)),
          _buildMaterialArrivalListCard(r),
          SizedBox(height: r.getSpacing(12)),
          _buildGenerateShareableLinkCard(r),
        ],
      ),
    ),
  );
  }

  Widget _buildErrorBox(ResponsiveHelper r) {
    final errorMessage = error != null
        ? (error!.contains('API Error') || error!.contains('Exception')
            ? error!.replaceAll('Material Arrival API Error: ', '')
                     .replaceAll('Material Arrival Exception: ', '')
            : error!)
        : 'An error occurred while loading material arrival data';

    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(24)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFEE2E2),
              const Color(0xFFFEE2E2).withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFCA5A5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(r.getSpacing(16)),
              decoration: BoxDecoration(
                color: const Color(0xFFDC2626).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: const Color(0xFFDC2626),
                size: r.getIconSize(48),
              ),
            ),
            SizedBox(height: r.getSpacing(20)),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: r.getFontSize(20),
                fontWeight: FontWeight.w800,
                color: const Color(0xFFDC2626),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: r.getSpacing(12)),
            Container(
              padding: EdgeInsets.all(r.getSpacing(16)),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCA5A5).withOpacity(0.3)),
              ),
              child: Text(
                errorMessage,
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  color: const Color(0xFF991B1B),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: r.getSpacing(24)),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _loadData(),
                    icon: Icon(Icons.refresh_rounded, size: r.getIconSize(18)),
                    label: Text('Retry', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFDC2626),
                      side: BorderSide(color: const Color(0xFFDC2626), width: 1.5),
                      padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_rounded, size: r.getIconSize(18)),
                    label: Text('Go Back', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(16)),
            Container(
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFFCA5A5).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: const Color(0xFF991B1B),
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  Expanded(
                    child: Text(
                      'If this issue persists, please contact support for assistance.',
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        color: const Color(0xFF991B1B),
                        fontStyle: FontStyle.italic,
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

  Widget _buildAccessDeniedBox(ResponsiveHelper r) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(24)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFFEF3C7),
              const Color(0xFFFEF3C7).withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(r.getSpacing(16)),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.lock_outline_rounded,
                color: const Color(0xFFD97706),
                size: r.getIconSize(48),
              ),
            ),
            SizedBox(height: r.getSpacing(20)),
            Text(
              'Access Restricted',
              style: TextStyle(
                fontSize: r.getFontSize(20),
                fontWeight: FontWeight.w800,
                color: const Color(0xFFD97706),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: r.getSpacing(12)),
            Container(
              padding: EdgeInsets.all(r.getSpacing(16)),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCD34D).withOpacity(0.3)),
              ),
              child: Text(
                'You need to complete the Order Material stage before accessing Material Check.',
                style: TextStyle(
                  fontSize: r.getFontSize(14),
                  color: const Color(0xFF92400E),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: r.getSpacing(24)),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderMaterialPage(
                      project: widget.project,
                      organization: widget.organization,
                      userRole: widget.userRole,
                      paymentCompleted: true,
                    ),
                  ),
                ),
                icon: Icon(Icons.arrow_back_rounded, size: r.getIconSize(18)),
                label: Text('Go to Order Material', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD97706),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: r.getSpacing(12)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ),
            SizedBox(height: r.getSpacing(16)),
            Container(
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFFCD34D).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    color: const Color(0xFF92400E),
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  Expanded(
                    child: Text(
                      'Complete all previous stages to unlock this feature.',
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        color: const Color(0xFF92400E),
                        fontStyle: FontStyle.italic,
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

// [Include all other widget methods: _buildMaterialArrivalListCard, _buildStageTimings, etc.]
// They were all correct in your original code

  Widget _buildMaterialArrivalListCard(ResponsiveHelper r) {
    final materialList = _arrivalData?['materialArrivalList'] ?? [];

    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2, color: const Color(0xFF2563EB), size: r.getIconSize(20)),
              SizedBox(width: r.getSpacing(8)),
              Text('Material Arrival List', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
              Spacer(),
              IconButton(
                onPressed: () async {
                  await _loadArrivalDetails();
                  ToastHelper.showSuccess('Material list refreshed');
                },
                icon: Icon(Icons.refresh, color: const Color(0xFF2563EB), size: r.getIconSize(20)),
                tooltip: 'Refresh Material List',
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          if (materialList.isEmpty)
            Container(
              padding: EdgeInsets.all(r.getSpacing(20)),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.inbox, color: const Color(0xFF9CA3AF), size: r.getIconSize(32)),
                    SizedBox(height: r.getSpacing(8)),
                    Text('No materials ordered yet', style: TextStyle(fontSize: r.getFontSize(14), color: const Color(0xFF6B7280))),
                  ],
                ),
              ),
            )
          else
            ...materialList.where((material) => material is Map<String, dynamic>).map<Widget>((material) {
              final materialMap = material as Map<String, dynamic>;
              return _buildMaterialCard(r, materialMap);
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildStageTimings(ResponsiveHelper r) {
    final timer = _arrivalData?['timer'] as Map<String, dynamic>?;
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
      padding: EdgeInsets.all(r.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.schedule, color: const Color(0xFF2563EB), size: r.getIconSize(24)),
              SizedBox(width: r.getSpacing(12)),
              Text('Stage Timings', style: TextStyle(
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              )),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          _stageRow(r, Icons.play_circle, 'Started On', startedAt != null ? fmt(startedAt) : 'Not Started', 0xFF3B82F6),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.check_circle, 'Completed On', completedAt != null ? fmt(completedAt) : 'Not Available', 0xFF10B981),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.calendar_today, 'Deadline', fmt(deadline), 0xFFA855F7, onEdit: _editDeadline),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.verified, 'Verified Items', '${_getVerifiedCount()}/${_getTotalCount()}', 0xFF10B981),
        ],
      ),
    );
  }

  Widget _stageRow(ResponsiveHelper r, IconData icon, String label, String value, int color, {VoidCallback? onEdit}) {
    return Row(
      children: [
        Icon(icon, size: r.getIconSize(20), color: Color(color)),
        SizedBox(width: r.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(
                fontSize: r.getFontSize(12),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              )),
              SizedBox(height: r.getSpacing(2)),
              Text(value, style: TextStyle(
                fontSize: r.getFontSize(13),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              )),
            ],
          ),
        ),
        if (onEdit != null)
          IconButton(
            tooltip: 'Edit',
            icon: Icon(Icons.edit, size: r.getIconSize(18), color: const Color(0xFF2563EB)),
            onPressed: onEdit,
          ),
      ],
    );
  }

  int _getVerifiedCount() {
    final materialList = _arrivalData?['materialArrivalList'] ?? [];
    int verifiedCount = 0;
    for (var material in materialList) {
      final subItems = material['subItems'] as List? ?? [];
      verifiedCount += subItems.where((subItem) => subItem['isVerified'] == true).length;
    }
    return verifiedCount;
  }

  int _getTotalCount() {
    final materialList = _arrivalData?['materialArrivalList'] ?? [];
    int totalCount = 0;
    for (var material in materialList) {
      final subItems = material['subItems'] as List? ?? [];
      totalCount += subItems.length;
    }
    return totalCount;
  }

  Widget _buildMaterialVerificationCenter(ResponsiveHelper r) {
    final verifiedCount = _getVerifiedCount();
    final totalCount = _getTotalCount();
    final progress = totalCount > 0 ? verifiedCount / totalCount : 0.0;

    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_user, color: const Color(0xFF2563EB), size: r.getIconSize(20)),
              SizedBox(width: r.getSpacing(8)),
              Text('Material Verification Center', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Verified: $verifiedCount', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.green)),
                    Text('Pending: ${totalCount - verifiedCount}', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500, color: Colors.orange)),
                    Text('Total: $totalCount', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              SizedBox(width: r.getSpacing(16)),
              Container(
                width: 80,
                height: 80,
                child: Stack(
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                    Center(
                      child: Text(
                        '${(progress * 100).toInt()}%',
                        style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Future<void> _editDeadline() async {

    if (_arrivalid == null) {
      ToastHelper.showError('Arrival stage ID not available. Please refresh the page.');
      return;
    }

    final now = DateTime.now();
    final currentDeadline = _arrivalData?['timer']?['deadLine'] != null
        ? DateTime.parse(_arrivalData!['timer']['deadLine'])
        : now.add(const Duration(days: 15));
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
              await _updateDeadline(selectedDateTime);
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialCard(ResponsiveHelper r, Map<String, dynamic> materialMap) {
    final subItems = materialMap['subItems'] as List? ?? [];
    final materialId = materialMap['_id'] ?? materialMap['materialArrivalDeptNumber'] ?? '';
    final isExpanded = _expandedCards[materialId] ?? false;
    
    return Card(
      margin: EdgeInsets.only(bottom: r.getSpacing(16)),
      elevation: 2,
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() {
                _expandedCards[materialId] = !isExpanded;
              });
            },
            child: Container(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          materialMap['materialArrivalDeptNumber'] ?? 'Material Order',
                          style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Order Material (${materialMap['orderMaterialDeptNumber'] ?? 'Unknown'})',
                          style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(12)),
                        ),
                        SizedBox(height: r.getSpacing(4)),
                        Text(
                          'Verified: ${_getSubItemVerifiedCount(subItems)}/${subItems.length}',
                          style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(14)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: r.getSpacing(8), vertical: r.getSpacing(4)),
                    decoration: BoxDecoration(
                      color: _isSubItemsFullyVerified(subItems) ? Colors.green[50] : (subItems.isEmpty ? Colors.grey[100] : Colors.blue[50]),
                      borderRadius: BorderRadius.circular(r.getSpacing(12)),
                    ),
                    child: Text(
                      _isSubItemsFullyVerified(subItems) ? 'Verified' : (subItems.isEmpty ? 'No Items' : '${_getSubItemVerifiedCount(subItems)}/${subItems.length}'),
                      style: TextStyle(
                        color: _isSubItemsFullyVerified(subItems) ? Colors.green[700] : (subItems.isEmpty ? Colors.grey[600] : Colors.blue[700]),
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  Icon(
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.grey[600],
                    size: r.getIconSize(24),
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            Divider(height: 1),
            if (subItems.isEmpty)
              Container(
                padding: EdgeInsets.all(r.getSpacing(32)),
                child: Column(
                  children: [
                    Icon(Icons.inventory_2_outlined, size: r.getIconSize(48), color: Colors.grey[400]),
                    SizedBox(height: r.getSpacing(8)),
                    Text('No sub-items available', style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(14))),
                  ],
                ),
              )
            else
              Padding(
                padding: EdgeInsets.all(r.getSpacing(16)),
                child: Column(
                  children: subItems.map((subItem) => _buildSubItemCard(r, materialMap, subItem)).toList(),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildGenerateShareableLinkCard(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.link, color: const Color(0xFF2563EB), size: r.getIconSize(20)),
              SizedBox(width: r.getSpacing(8)),
              Text('Shareable Link', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: const Color(0xFF1F2937))),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          if (_shareableLink != null) ...[
            Container(
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _shareableLink!,
                      style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF0369A1)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: _shareableLink!));
                      ToastHelper.showSuccess('Link copied to clipboard');
                    },
                    icon: Icon(Icons.copy, size: r.getIconSize(16), color: const Color(0xFF0369A1)),
                  ),
                ],
              ),
            ),
            SizedBox(height: r.getSpacing(12)),
          ],
          SizedBox(
            width: double.infinity,
            height: r.getButtonHeight(),
            child: ElevatedButton.icon(
              onPressed: _generateShareableLink,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              icon: Icon(Icons.link, size: r.getIconSize(18)),
              label: Text(
                _shareableLink != null ? 'Regenerate Link' : 'Generate Link',
                style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _initializeControllers() {
    final materialList = _arrivalData?['materialArrivalList'] as List? ?? [];
    for (var material in materialList) {
      final subItems = material['subItems'] as List? ?? [];
      for (var subItem in subItems) {
        _quantityControllers[subItem['_id']] = TextEditingController(
          text: subItem['arrivedQuantity']?.toString() ?? '0'
        );
      }
    }
  }

  int _getSubItemVerifiedCount(List subItems) {
    return subItems.where((item) => item['isVerified'] == true).length;
  }

  bool _isSubItemsFullyVerified(List subItems) {
    if (subItems.isEmpty) return false;
    return subItems.every((item) => item['isVerified'] == true);
  }

  Widget _buildSubItemCard(ResponsiveHelper r, Map<String, dynamic> material, Map<String, dynamic> subItem) {
    final controller = _quantityControllers[subItem['_id']];
    final images = subItem['images'] as List? ?? [];
    
    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subItem['subItemName'] ?? 'Unnamed Item', style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.getFontSize(14))),
                    Text('Ref: ${subItem['refId'] ?? 'No Reference'}', style: TextStyle(color: Colors.grey[600], fontSize: r.getFontSize(12))),
                    Text('Ordered: ${subItem['orderedQuantity']} ${subItem['unit']}', style: TextStyle(fontSize: r.getFontSize(12))),
                  ],
                ),
              ),
              _buildSubItemVerificationButton(material, subItem),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: TextStyle(fontSize: r.getFontSize(14)),
                  decoration: InputDecoration(
                    labelText: 'Arrived Quantity',
                    labelStyle: TextStyle(fontSize: r.getFontSize(12)),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: r.getSpacing(12), vertical: r.getSpacing(8)),
                  ),
                  onFieldSubmitted: (value) => _updateSubItemQuantity(material, subItem, value),
                ),
              ),
              SizedBox(width: r.getSpacing(8)),
              ElevatedButton(
                onPressed: () => _updateSubItemQuantity(material, subItem, controller?.text ?? '0'),
                style: ElevatedButton.styleFrom(minimumSize: Size(80, r.getButtonHeight())),
                child: Text('Update', style: TextStyle(fontSize: r.getFontSize(12))),
              ),
            ],
          ),
          
          SizedBox(height: r.getSpacing(12)),
          
          if (images.isNotEmpty) ...[
            Text('Images:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: r.getFontSize(14))),
            SizedBox(height: r.getSpacing(8)),
            Wrap(
              children: images
                  .where((image) => image != null && image is Map<String, dynamic>)
                  .map((image) => _buildSubItemImageThumbnail(r, image as Map<String, dynamic>))
                  .toList(),
            ),
            SizedBox(height: r.getSpacing(8)),
          ],
          
          OutlinedButton.icon(
            onPressed: _uploadingImage ? null : () => _uploadSubItemImage(material, subItem),
            icon: _uploadingImage 
                ? SizedBox(
                    width: r.getIconSize(16),
                    height: r.getIconSize(16),
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(images.isNotEmpty ? Icons.refresh : Icons.camera_alt, size: r.getIconSize(16)),
            label: Text(
              _uploadingImage ? 'Uploading...' : (images.isNotEmpty ? 'Replace Image' : 'Upload Image'), 
              style: TextStyle(fontSize: r.getFontSize(12))
            ),
            style: OutlinedButton.styleFrom(minimumSize: Size(120, r.getButtonHeight())),
          ),
        ],
      ),
    );
  }

  Widget _buildSubItemVerificationButton(Map<String, dynamic> material, Map<String, dynamic> subItem) {
    final isVerified = subItem['isVerified'] ?? false;
    
    return ElevatedButton.icon(
      onPressed: () => _toggleSubItemVerification(material, subItem),
      icon: Icon(isVerified ? Icons.verified : Icons.check_circle_outline, size: ResponsiveHelper(context).getIconSize(16)),
      label: Text(isVerified ? 'Verified' : 'Verify', style: TextStyle(fontSize: ResponsiveHelper(context).getFontSize(12))),
      style: ElevatedButton.styleFrom(
        backgroundColor: isVerified ? Colors.green : Colors.grey,
        foregroundColor: Colors.white,
        minimumSize: Size(90, ResponsiveHelper(context).getButtonHeight()),
      ),
    );
  }

  Widget _buildSubItemImageThumbnail(ResponsiveHelper r, Map<String, dynamic> image) {
    final thumbnailSize = r.getSpacing(60);
    final imageUrl = image['url'] as String?;
    
    return GestureDetector(
      onTap: () {
        if (imageUrl != null && imageUrl.isNotEmpty) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ImageGalleryViewer(
                imageUrls: [imageUrl],
                initialIndex: 0,
              ),
            ),
          );
        }
      },
      child: Container(
        width: thumbnailSize,
        height: thumbnailSize,
        margin: EdgeInsets.only(right: r.getSpacing(8), bottom: r.getSpacing(8)),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r.getSpacing(8)),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(r.getSpacing(8)),
          child: imageUrl != null && imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Icon(Icons.error, size: r.getIconSize(24)),
                )
              : Icon(Icons.image_not_supported, size: r.getIconSize(24), color: Colors.grey),
        ),
      ),
    );
  }

  Future<void> _updateSubItemQuantity(Map<String, dynamic> material, Map<String, dynamic> subItem, String quantity) async {
    try {
      await _detailService!.updateQuantity(
        widget.project.id,
        material['orderMaterialDeptNumber'] ?? '',
        subItem['_id'],
        {'arrivedQuantity': int.tryParse(quantity) ?? 0},
      );

      setState(() {
        subItem['arrivedQuantity'] = int.tryParse(quantity) ?? 0;
      });

      ToastHelper.showSuccess('Quantity updated successfully');
    } catch (e) {
      ToastHelper.showError('Failed to update quantity');
    }
  }

  Future<void> _toggleSubItemVerification(Map<String, dynamic> material, Map<String, dynamic> subItem) async {
    try {
      final newStatus = !(subItem['isVerified'] ?? false);

      await _detailService!.updateVerification(
        widget.project.id,
        material['orderMaterialDeptNumber'] ?? '',
        subItem['_id'],
        {'isVerified': newStatus},
      );

      setState(() {
        subItem['isVerified'] = newStatus;
        if (_isSubItemsFullyVerified(material['subItems'] as List? ?? [])) {
          material['isVerified'] = true;
        }
      });

      ToastHelper.showSuccess('Verification status updated');
    } catch (e) {
      ToastHelper.showError('Failed to update verification');
    }
  }

  bool _uploadingImage = false;

  Future<void> _uploadSubItemImage(Map<String, dynamic> material, Map<String, dynamic> subItem) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return;

      setState(() => _uploadingImage = true);
      
      final multipartFile = await MultipartFile.fromFile(image.path, filename: image.name);
      
      await _detailService!.uploadImage(
        widget.project.id,
        material['orderMaterialDeptNumber'] ?? '',
        subItem['_id'],
        multipartFile,
      );

      ToastHelper.showSuccess('Image uploaded successfully');
      await _loadArrivalDetails();
    } catch (e) {
      ToastHelper.showError('Failed to upload image');
    } finally {
      setState(() => _uploadingImage = false);
    }
  }

  Widget _buildActionButtons(ResponsiveHelper r, bool canAccess, BuildContext context) {
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        final completedAt = _arrivalData?['timer']?['completedAt'] != null
            ? DateTime.parse(_arrivalData!['timer']['completedAt'])
            : null;
        final isStageCompleted = completedAt != null;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: !canAccess || error != null
                          ? null
                          : _isLoading
                          ? null
                          : () async {
                        if (StageCompletionHelper.checkAndShowIfCompleted(context, 9, onNavigateNext: () {
                          _showProjectCompletionDialog(context);
                        })) return;

                        try {
                          await _materialArrivalService?.completeStage(projectId: widget.project.id);
                          if (mounted) {
                            context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 9));
                            ToastHelper.showSuccess('Material Arrival stage completed');
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => InstallationPage(
                                  project: widget.project,
                                  userRole: widget.userRole,
                                  organization: widget.organization,
                                ),
                              ),
                            );
                          }
                        } catch (e) {
                          ToastHelper.showError('Failed to complete stage');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isStageCompleted
                            ? const Color(0xFF059669)
                            : !canAccess || error != null
                            ? const Color(0xFFD1D5DB)
                            : const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(
                        isStageCompleted ? Icons.check_circle : Icons.check_circle_outline,
                        size: r.getIconSize(20),
                      ),
                      label: Text(
                        _isLoading
                            ? 'Loading...'
                            : isStageCompleted
                            ? 'Completed'
                            : 'Mark Complete',
                        style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () {
                        context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 9));
                        ToastHelper.showSuccess('Material Arrival stage reset');
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
                      label: Text('Reset Stage', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(12)),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () => ToastHelper.showSuccess('Will Update Soon...') : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.share, size: r.getIconSize(20)),
                      label: Text('Share Doc', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: SizedBox(
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () => _showGuidelinesDialog() : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFF7C3AED) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.help_outline, size: r.getIconSize(20)),
                      label: Text('Guidelines', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: Colors.white)),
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

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stage Guidelines'),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'materialcheck',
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
}

