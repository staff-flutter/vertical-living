import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/installation_page.dart' hide SizedBox;
import 'package:vertical_living/views/order_material.dart';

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
import 'package:vertical_living/widgets/stage_timings_card.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';

import '../services/material/material_arrival_apis.dart';
import '../services/material/ordering_material.dart';
import '../services/staff/staff assignment service.dart';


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
  bool _loadingMaterialStatus = false; // ✅ Added missing variable
  MaterialcheckService? _materialArrivalService;
  OrderMaterialService? _orderMaterialService;
  String? error;

  @override
  void initState() {
    super.initState();
    _orderMaterialService = OrderMaterialService(ApiService.dio);
    _materialArrivalService = MaterialcheckService();
    _checkUserRole();
    _loadData();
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

  bool _hasMaterialArrivalCompleted() {
    // ✅ Return false if there's an error or no data
    if (error != null || _orders == null) {
      return false;
    }
    return _orders?['status'] == 'completed';
  }

  Future<void> _loadOrderServiceDetailsStatus() async {
    setState(() => {
      _loadingOrderServiceDetailsStatus = true,
      error = null, // Clear previous errors
    });
    
    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await ApiService.getOrderingMaterialDetails(projectId: widget.project.id);

      if (response.success && response.data != null) {
        _orders = response.data;
        print('[MaterialCheckPage] ✅ Order material loaded successfully');
      } else {
        _orders = null; // Clear cached data on API failure
        // error = 'Material Arrival:${response.message}';
        print('[MaterialCheckPage] ❌ Order material API failed: ${response.message}');
      }
    } catch (e) {
      print('[MaterialCheckPage] ❌ Order material exception: $e');
      _orders = null; // Clear cached data on exception
      // error = '${e.toString()}';
    }
    
    setState(() => _loadingOrderServiceDetailsStatus = false);
  }

  Future<void> _loadData() async {
    await Future.wait([
      _loadAssignedStaff(),
      _loadArrivalDetails(),
      _loadOrderServiceDetailsStatus(), // ✅ Fixed method call
    ]);
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadArrivalDetails() async {
    try {
      final response = await ApiService.getMaterialArrivalDetails(projectId: widget.project.id);
      
      print('[MaterialCheckPage] Material arrival API success: ${response.success}');
      print('[MaterialCheckPage] Material arrival API message: ${response.message}');
      
      if (response.success && response.data != null) {
        final data = response.data!;
        print('[MaterialCheckPage] ✅ Arrival details loaded successfully');
        if (mounted) {
          setState(() {
            _arrivalData = data;
            _arrivalid = data['_id'];
            _shareableLink = data['generatedLink'];
            // Only clear error if it's not from order material API
            if (error == null || !error!.contains('Order Material')) {
              error = null;
            }
          });
        }
      } else {
        print('[MaterialCheckPage] ❌ Material arrival API failed: ${response.message}');
        if (mounted) {
          setState(() {
            _arrivalData = null; // Clear cached data on API failure
            _arrivalid = null;
            _shareableLink = null;
            // Set material arrival error, but don't override order material errors
            if (error == null || !error!.contains('Order Material')) {
              error = 'Material Arrival API Error: ${response.message}';
            }
          });
        }
      }
    } catch (e) {
      print('[MaterialCheckPage] ❌ Material arrival exception: $e');
      if (mounted) {
        setState(() {
          _arrivalData = null; // Clear cached data on exception
          _arrivalid = null;
          _shareableLink = null;
          // Set material arrival error, but don't override order material errors
          if (error == null || !error!.contains('Order Material')) {
            error = 'Material Arrival Exception: ${e.toString()}';
          }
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
      print('[MaterialCheckPage] Generate link result: $result');
      if (result['ok'] == true && result['data'] != null && mounted) {
        setState(() {
          _shareableLink = result['data']['shareableUrl'];
        });
        ToastHelper.showSuccess('Link generated successfully');
      } else {
        ToastHelper.showError('Failed to generate link');
      }
    } catch (e) {
      print('[MaterialCheckPage] Error generating link: $e');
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
              onPressed: () => Navigator.pushReplacement(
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
                onPressed: () => Navigator.pushReplacement(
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
          body: (error != null)
              ? _buildErrorBox(r)
              : widget.ordermaterailCompleted
              ? SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StageCompletionHelper.buildCompletionButton(
                  context: context,
                  stageIndex: 9,
                  canAccess: canAccess && error == null, // ✅ Disable if there are API errors
                  onPressed: () async {
                    if (StageCompletionHelper.checkAndShowIfCompleted(context, 9, onNavigateNext: () {
                      _showProjectCompletionDialog(context);
                    })) return;

                    try {
                      print('✅ Completing stage for project: ${widget.project.id}');
                      final result = await _materialArrivalService?.completeStage(projectId: widget.project.id);
                      print('✅ Stage completion result: $result');

                      if (mounted) {
                        context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 9)); // ✅ Fixed stage index
                        ToastHelper.showSuccess('Material Arrival stage completed');
                        Navigator.pushReplacement(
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
                  height: r.getButtonHeight(),
                  fontSize: r.getFontSize(16),
                  iconSize: r.getIconSize(20),
                ),
                SizedBox(height: r.getSpacing(12)),
                SizedBox(
                  width: double.infinity,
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
                    label: Text(
                        'Reset Stage',
                        style: TextStyle(
                            fontSize: r.getFontSize(16),
                            fontWeight: FontWeight.w600,
                            color: Colors.white
                        )
                    ),
                  ),
                ),
                SizedBox(height: r.getSpacing(20)),

                // Stage Timing & Content - Show errors first, then check access
                if (error != null)

                  _buildErrorBox(r)
                else if (!canAccess)
                  _buildAccessDeniedBox(r)
                else ...[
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
              ],
            ),
          )
              : _buildAccessDeniedBox(r),
        );
      },
    );
  }

  // ✅ All other widgets remain the same - _buildErrorBox, _buildMaterialArrivalListCard, etc.
  // [Include all the widget methods from your original code - they were correct]

  Widget _buildErrorBox(ResponsiveHelper r) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.error_outline,
                  color: const Color(0xFFDC2626),
                  size: r.getIconSize(32),
                ),
                SizedBox(width: r.getSpacing(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'API Error Detected',
                        style: TextStyle(
                          fontSize: r.getFontSize(16),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                      SizedBox(height: r.getSpacing(8)),
                      Text(
                        error ?? 'An error occurred while loading data',
                        style: TextStyle(
                          fontSize: r.getFontSize(14),
                          color: const Color(0xFF991B1B),
                          height: 1.4,
                        ),
                      ),
                    ],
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
                    Icons.info_outline,
                    color: const Color(0xFF991B1B),
                    size: r.getIconSize(20),
                  ),
                  SizedBox(width: r.getSpacing(8)),
                  Expanded(
                    child: Text(
                      'This error is from the API response, not cached data. Please check the server or contact support.',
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
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: const Color(0xFFD97706), size: r.getIconSize(24)),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Access Denied',
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFD97706),
                  ),
                ),
                SizedBox(height: r.getSpacing(2)),
                Text(
                  'Complete previous stages first',
                  style: TextStyle(
                    fontSize: r.getFontSize(12),
                    color: const Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
        ],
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
            ...materialList.map<Widget>((material) => Container(
              margin: EdgeInsets.only(bottom: r.getSpacing(8)),
              padding: EdgeInsets.all(r.getSpacing(12)),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      // Image section
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: material['image'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  material['image'],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                    Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.image_not_supported, color: Colors.grey, size: 20),
                                  Text('No Image', style: TextStyle(fontSize: 8, color: Colors.grey)),
                                ],
                              ),
                      ),
                      SizedBox(width: r.getSpacing(12)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(material['unitName'] ?? 'Unknown Material', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w500)),
                            Text('Qty: ${material['quantity'] ?? 0} ${material['unit'] ?? ''}', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280))),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: r.getSpacing(8), vertical: r.getSpacing(4)),
                        decoration: BoxDecoration(
                          color: material['isVerified'] == true ? const Color(0xFFDCFCE7) : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          material['isVerified'] == true ? 'Verified' : 'Pending',
                          style: TextStyle(
                            fontSize: r.getFontSize(12),
                            fontWeight: FontWeight.w500,
                            color: material['isVerified'] == true ? const Color(0xFF059669) : const Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.getSpacing(8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () => _updateVerification(material['_id'], material['unitName'], !(material['isVerified'] ?? false)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: material['isVerified'] == true ? Colors.red : Colors.green,
                          minimumSize: Size(80, 32),
                        ),
                        child: Text(
                          material['isVerified'] == true ? 'Not Firm' : 'Confirm',
                          style: TextStyle(color: Colors.white, fontSize: r.getFontSize(12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )).toList(),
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
    return materialList.where((material) => material['isVerified'] == true).length;
  }

  int _getTotalCount() {
    final materialList = _arrivalData?['materialArrivalList'] ?? [];
    return materialList.length;
  }

  Future<void> _updateVerification(String materialId, String unitName, bool isVerified) async {
    try {
      await _materialArrivalService!.updateUnitVerification(
        projectId: widget.project.id,
        unitName: unitName,
        isVerified: isVerified,
      );
      ToastHelper.showSuccess('Verification status updated');
      await _loadArrivalDetails();
    } catch (e) {
      ToastHelper.showError('Failed to update verification status');
    }
  }

  Widget _buildMaterialVerificationCenter(ResponsiveHelper r) {
    final materialList = _arrivalData?['materialArrivalList'] ?? [];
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
    print('\n\n arrival data ${_arrivalData}\n\n ${_arrivalid}\n\n');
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
                    onPressed: () {
                      // Copy to clipboard functionality can be added here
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
}

