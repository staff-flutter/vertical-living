import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/views/project/modular_units_page.dart';
import 'package:vertical_living/views/common/shopLibrary.dart';
import 'package:vertical_living/views/project/view_order_materials.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_bloc.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_event.dart';
import 'package:vertical_living/bloc/project_stage/project_stage_state.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/shop_library_service.dart';
import 'package:vertical_living/services/material/ordering_material.dart';
import 'package:vertical_living/services/work/work_schedule_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/utils/stage_completion_helper.dart';
import 'package:vertical_living/widgets/back_button_widget.dart';
import 'package:vertical_living/widgets/stage_timings_card.dart';
import 'package:vertical_living/widgets/staff_assignment_widget.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/your_order_card.dart';
import '../../services/staff/staff assignment service.dart';
import 'material_check.dart';

class OrderMaterialPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  final bool paymentCompleted;
  const OrderMaterialPage({Key? key,
    required this.paymentCompleted,
    required this.project, required this.organization, required this.userRole}) : super(key: key);

  @override
  State<OrderMaterialPage> createState() => _OrderMaterialPageState();
}

class _OrderMaterialPageState extends State<OrderMaterialPage> {
  late DateTime _startDate;
  late DateTime _deadline;
  String? _assignedStaffId;
  String? _assignedStaffName;
  bool _ispaymentCompleted = false;
  Map<String, dynamic>? _currentShop;
  Map<String, dynamic> _orderDetails = {};
  late OrderMaterialService _orderService;
  bool _submittingComplete = false;
  String? error;


  @override
  void initState() {
    super.initState();
    _ispaymentCompleted = widget.paymentCompleted;
    _orderService = OrderMaterialService(ApiService.dio);
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _startDate = widget.project.startDate ?? DateTime.now();
    _deadline = widget.project.dueDate ?? DateTime.now().add(const Duration(days: 15));
    _loadAssignedStaff();
    _loadCurrentShop();
    _loadOrderDetails();
  }


  Future<void> _loadCurrentShop() async {
    // You can fetch the initial shop for your project or organization
    final response = await ShopLibraryService.getShops(organizationId: widget.organization.id);
    if (response.success) {
      final shopList = response.data?['data'] as List<dynamic>? ?? [];
      setState(() {
        if (shopList.isNotEmpty) {
          _currentShop = shopList[0];
        }
      });
    }
  }


  void _showShopEditDialog(BuildContext context) async {
    final response = await ShopLibraryService.getShops(organizationId: widget.organization.id);
    final shopList = response.success
        ? (response.data?['data'] as List<dynamic>? ?? [])
        : [];

    // Find the current shop in the list by _id
    Map<String, dynamic> selectedShop = _currentShop != null
        ? (shopList.firstWhere(
            (s) => s['_id'] == _currentShop!['_id'],
        orElse: () => shopList.isNotEmpty ? shopList[0] : {}))
        : (shopList.isNotEmpty ? shopList[0] : {});

    final shopNameController = TextEditingController(text: selectedShop['shopName'] ?? '');
    final contactPersonController = TextEditingController(text: selectedShop['contactPerson'] ?? '');
    final phoneNumberController = TextEditingController(text: selectedShop['phoneNumber'] ?? '');
    final addressController = TextEditingController(text: selectedShop['address'] ?? '');

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.store, color: Color(0xFF2563EB)),
                      const SizedBox(width: 8),
                      Text('Shop Details', style: TextStyle(fontWeight: FontWeight.bold)),
                      Spacer(),
                      Text('Assignee:', style: TextStyle(fontSize: 14)),
                      SizedBox(width: 8),
                      DropdownButton<Map<String, dynamic>>(
                        value: selectedShop,
                        items: shopList.map<DropdownMenuItem<Map<String, dynamic>>>((s) {
                          return DropdownMenuItem<Map<String, dynamic>>(
                            value: s,
                            child: Text(s['shopName'] ?? ''),
                          );
                        }).toList(),
                        onChanged: (newShop) {
                          setState(() {
                            selectedShop = newShop!;
                            shopNameController.text = selectedShop['shopName'] ?? '';
                            contactPersonController.text = selectedShop['contactPerson'] ?? '';
                            phoneNumberController.text = selectedShop['phoneNumber'] ?? '';
                            addressController.text = selectedShop['address'] ?? '';
                          });
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: shopNameController,
                    decoration: InputDecoration(labelText: 'Shop Name *', prefixIcon: Icon(Icons.store)),
                    validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: contactPersonController,
                    decoration: InputDecoration(labelText: 'Contact Person', prefixIcon: Icon(Icons.person)),
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: phoneNumberController,
                    decoration: InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on)),
                    maxLines: 2,
                  ),
                  SizedBox(height: 16),
                  Divider(),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: Icon(Icons.clear, color: Colors.grey),
                          label: Text('Cancel'),
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.save, color: Colors.white),
                          label: Text('Save'),
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final updateResponse = await ShopLibraryService.updateShop(
                                shopId: selectedShop['_id'],
                                shopName: shopNameController.text.trim(),
                                address: addressController.text.trim(),
                                contactPerson: contactPersonController.text.trim(),
                                phoneNumber: phoneNumberController.text.trim(),
                              );
                              if (updateResponse.success) {
                                Navigator.pop(context);
                                setState(() {
                                  _currentShop = {
                                    ...selectedShop,
                                    'shopName': shopNameController.text.trim(),
                                    'contactPerson': contactPersonController.text.trim(),
                                    'phoneNumber': phoneNumberController.text.trim(),
                                    'address': addressController.text.trim(),
                                  };
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Shop updated successfully')),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(updateResponse.message ?? 'Failed to update shop')),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Future<void> _loadOrderDetails() async {
    try {
      print('🔍 Loading order details for project: ${widget.project.id}');

      // Use the new API method to get ordering material details
      final response = await ApiService.getOrderingMaterialDetails(projectId: widget.project.id);
      print('📊 API Response success: ${response.success}');
      print('📊 API Response message: ${response.message}');
      print('📊 API Response data: ${response.data}');

      if (mounted) {
        setState(() {
          if (response.success && response.data != null) {
            _orderDetails = response.data!;
            error = null;
            // Update deadline from API response
            if (response.data!['timer']?['deadLine'] != null) {
              _deadline = DateTime.parse(response.data!['timer']['deadLine']);
            }
            // Update start date from API response
            if (response.data!['timer']?['startedAt'] != null) {
              _startDate = DateTime.parse(response.data!['timer']['startedAt']);
            }
          } else {
            // Store the API error message - use user-friendly message
            _orderDetails = {};
            error = response.message.isNotEmpty 
                ? response.message 
                : 'Failed to load order material details. Please try again.';
            print('[OrderMaterialPage] ❌ Order details API failed: ${response.message}');
          }
        });
      }
    } catch (e) {
      print('❌ Error loading order details: $e');
      if (mounted) {
        setState(() {
          // Extract user-friendly error message
          if (e is DioException) {
            error = ApiService.getDetailedErrorMessage(e);
          } else {
            error = e.toString().contains('Exception: ') 
                ? e.toString().replaceFirst('Exception: ', '') 
                : 'Error loading order material details. Please try again.';
          }
        });
      }
    }
  }

  Future<void> _refreshOrderDetails() async {
    await _loadOrderDetails();
  }

  Future<void> _deleteAllSubItems() async {
    try {
      print('clicking on delete');
      final response = await _orderService.deleteAllSubUnits(
        projectId: widget.project.id,
      );
      if (response) {
        ToastHelper.showSuccess('All sub-items deleted successfully');
        await _loadOrderDetails();
      }
    } catch (e) {
      String errorMessage = 'Failed to delete sub-items';
      if (e.toString().contains('Access denied')) {
        errorMessage = 'Access denied: you\'re not assigned to this stage';
      } else if (e.toString().contains('message:')) {
        final regex = RegExp(r'message:\s*([^,}]+)');
        final match = regex.firstMatch(e.toString());
        if (match != null) {
          errorMessage = match.group(1)?.trim() ?? errorMessage;
        }
      }
      ToastHelper.showError(errorMessage);
    }
  }

  String _capitalizeStatus(String status) {
    return status.toLowerCase().split(' ').map((word) =>
    word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : word
    ).join(' ');
  }

  bool _hasAccess() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff;
  }

  Widget _buildStageTimings(ResponsiveHelper r) {
    final timer = _orderDetails['timer'] as Map<String, dynamic>?;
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
          _stageRow(r, Icons.check_circle, 'Completed On', completedAt != null ? fmt(completedAt) : 'In Progress', 0xFF10B981),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.calendar_today, 'Deadline', fmt(deadline), 0xFFA855F7, onEdit: _hasAccess() ? _editDeadline : null),
          SizedBox(height: r.getSpacing(12)),
          _stageRow(r, Icons.access_time, 'Remaining', remainingText, 0xFFF59E0B),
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

  Future<void> _editDeadline() async {
    if (_orderDetails['_id'] == null) {
      ToastHelper.showError('Order stage ID not available. Please refresh the page.');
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
                await _orderService.updateDeadline(
                  projectId: widget.project.id,
                  formId: _orderDetails['_id'],
                  deadline: selectedDateTime,
                );
                ToastHelper.showSuccess('Deadline updated successfully');
                await _loadOrderDetails();
              } catch (e) {
                String errorMessage = 'Failed to update deadline';
                if (e.toString().contains('already completed')) {
                  errorMessage = 'Cannot update: Stage is already completed. Please reset the stage first.';
                }
                ToastHelper.showError(e.toString());
              }
            },
            child: const Text('Update Deadline'),
          ),
        ],
      ),
    );
  }


  void _showDeliveryEditDialog(BuildContext context) async {
    final deliveryDetails = _orderDetails['deliveryLocationDetails'] as Map<String, dynamic>? ?? {};

    final siteNameController = TextEditingController(text: deliveryDetails['siteName'] ?? '');
    final supervisorController = TextEditingController(text: deliveryDetails['siteSupervisor'] ?? '');
    final phoneController = TextEditingController(text: deliveryDetails['phoneNumber'] ?? '');
    final addressController = TextEditingController(text: deliveryDetails['address'] ?? '');

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.local_shipping, color: const Color(0xFF2563EB)),
            SizedBox(width: 8),
            Text('Edit Delivery Location'),
          ],
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: siteNameController,
                  decoration: InputDecoration(
                    labelText: 'Site Name *',
                    prefixIcon: Icon(Icons.business),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Required' : null,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: supervisorController,
                  decoration: InputDecoration(
                    labelText: 'Site Supervisor',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: 'Address',
                    prefixIcon: Icon(Icons.location_on),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                try {
                  await _orderService.updateDeliveryLocation(
                    projectId: widget.project.id,
                    siteName: siteNameController.text.trim(),
                    address: addressController.text.trim(),
                    siteSupervisor: supervisorController.text.trim(),
                    phoneNumber: phoneController.text.trim(),
                  );
                  Navigator.pop(context);
                  ToastHelper.showSuccess('Delivery location updated successfully');
                  await _loadOrderDetails();
                } catch (e) {
                  ToastHelper.showError(e.toString());
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF2563EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _loadAssignedStaff() async {
    try {
      final service = StaffAssignmentService();
      final assignment = await service.getStageAssignment(
        projectId: widget.project.id,
        stageName: 'OrderMaterialHistoryModel',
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

  Duration get _remainingTime => _deadline.difference(DateTime.now());

  String get _formattedRemainingTime {
    if (_remainingTime.isNegative) return 'Overdue';
    final days = _remainingTime.inDays;
    final hours = _remainingTime.inHours % 24;
    final minutes = _remainingTime.inMinutes % 60;
    final seconds = _remainingTime.inSeconds % 60;
    return '${days}d ${hours}h ${minutes}m ${seconds}s';
  }



  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        bool canAccess = false;
        bool isCompleted = false;

        if (state is ProjectStageLoaded) {
          canAccess = state.stageState.paymentCompleted;
          isCompleted = state.stageState.orderingMaterialCompleted;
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
                child: BackButtonWidget(
                  color: const Color(0xFF374151),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ModularUnitsPage(
                          project: widget.project,
                          organization: widget.organization,
                          userRole: widget.userRole,
                        ),
                      ),
                    );
                  },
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
                  Icon(Icons.shopping_cart, color: const Color(0xFF2563EB), size: r.getIconSize(22)),
                  SizedBox(width: r.getSpacing(10)),
                  Text('Order Material', style: TextStyle(fontSize: r.getFontSize(18), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
                ],
              ),
            ),
            body: !widget.paymentCompleted
                ? _buildAccessDeniedBox(r, 'Payment must be completed before accessing Order Material stage')
                : error != null && _orderDetails.isEmpty
                ? _buildErrorBox(r)
                :
            SingleChildScrollView(
              padding: EdgeInsets.all(r.getSpacing(12)),
              physics: AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  StageCompletionHelper.buildCompletionButton(
                    context: context,
                    stageIndex: 8,
                    canAccess: canAccess,
                    isLoading: _submittingComplete,
                    onPressed: () async {
                      if (StageCompletionHelper.checkAndShowIfCompleted(context, 8, onNavigateNext: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MaterialCheckPage(project: widget.project, organization: widget.organization, userRole: widget.userRole, ordermaterailCompleted: true,),
                          ),
                        );
                      })) return;

                      try {
                        print('✅ Completing stage for project: ${widget.project.id}');
                        final result = await _orderService.completeStage(projectId: widget.project.id);
                        print('✅ Stage completion result: $result');
                        context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 8));
                        ToastHelper.showSuccess('Order Material stage completed');

                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MaterialCheckPage(project: widget.project, organization: widget.organization, userRole: widget.userRole, ordermaterailCompleted: isCompleted,),
                          ),
                        );
                      } catch (e) {
                        ToastHelper.showError(e.toString());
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
                        context.read<ProjectStageBloc>().add(ResetStage(widget.project.id, 8));
                        ToastHelper.showSuccess('Order Material stage reset');
                      } : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFFDC2626) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.restart_alt, size: r.getIconSize(20)),
                      label: Text('Reset Stage', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  SizedBox(
                    width: double.infinity,
                    height: r.getButtonHeight(),
                    child: ElevatedButton.icon(
                      onPressed: canAccess ? () => ToastHelper.showSuccess('Document shared') : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAccess ? const Color(0xFF10B981) : const Color(0xFFD1D5DB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      icon: Icon(Icons.share, size: r.getIconSize(20)),
                      label: Text('Share Doc', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white)),
                    ),
                  ),
                  SizedBox(height: r.getSpacing(16)),

                  if (!canAccess)
                    _buildAccessDeniedBox(r, 'Payment stage must be completed before accessing Order Material stage')
                  else ...[
                    StaffAssignmentWidget(
                      project: widget.project,
                      organization: widget.organization,
                      userRole: widget.userRole,
                      stageName: 'OrderMaterialHistoryModel',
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
                    _ShopDetailsCard(
                      r: r,
                      organizationId: widget.organization.id,
                      shop: _currentShop,
                      onEdit: _hasAccess() ? () => _showShopEditDialog(context) : () => ToastHelper.showError('Access denied'),
                      onOpenLibrary: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ShopLibraryPage(organizationId: widget.organization.id)),
                        );
                      },
                    ),
                    SizedBox(height: r.getSpacing(12)),
                    _DeliveryLocationCard(
                      r: r,
                      deliveryDetails: _orderDetails['deliveryLocationDetails'],
                      onEdit: _hasAccess() ? () => _showDeliveryEditDialog(context) : () => ToastHelper.showError('Access denied'),
                    ),
                    SizedBox(height: r.getSpacing(12)),
                    _YourOrdersSection(
                      r: r,
                      selectedUnits: _orderDetails['selectedUnits'] ?? [],
                      onViewFromSite: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderMaterialsPage(projectId: widget.project.id, organizationId: widget.organization.id))),
                      onDeleteAll: _deleteAllSubItems,
                      projectId: widget.project.id,
                      onRefresh: _refreshOrderDetails,
                    ),
                    SizedBox(height: r.getSpacing(12)),
                    // Generate PDF Card
                    Card(
                      margin: EdgeInsets.symmetric(vertical: r.getSpacing(8)),
                      child: Padding(
                        padding: EdgeInsets.all(r.getSpacing(16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text('Export Order Material',
                                      style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.bold)),
                                ),
                                ElevatedButton.icon(
                                  onPressed: _hasAccess() ? () async {
                                    try {
                                      final result = await _orderService.generatePdfLink(
                                        projectId: widget.project.id,
                                        organizationId: widget.organization.id,
                                      );
                                      if (result.isNotEmpty) {
                                        await _loadOrderDetails();
                                        ToastHelper.showSuccess('PDF generated successfully');
                                      }
                                    } catch (e) {
                                      ToastHelper.showError(e.toString());
                                    }
                                  } : null,
                                  icon: Icon(Icons.picture_as_pdf),
                                  label: Text('Generate PDF',style: TextStyle(color: Colors.white)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _hasAccess() ? Colors.blue : Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: r.getSpacing(16)),
                            // Show all PDFs
                            if (_orderDetails['generatedLink']?.isNotEmpty == true)
                              ...(_orderDetails['generatedLink'] as List).map((pdf) =>
                                  ExportOrderMaterialCard(
                                    pdfRefId: pdf['refUniquePdf'] ?? 'N/A',
                                    pdfStatus: 'ready',
                                    pdfUrl: pdf['url'] ?? '',
                                    orderStatus: _capitalizeStatus(pdf['status'] ?? 'pending'),
                                    onGeneratePdf: null, // Hide generate button for individual cards
                                    onViewPdf: () async {
                                      final url = pdf['url'] ?? '';
                                      if (url.isNotEmpty) {
                                        try {
                                          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                                        } catch (e) {
                                          await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
                                        }
                                      }
                                    },
                                    onDownloadPdf: () async {
                                      final pdfUrl = pdf['url'] ?? '';
                                      if (pdfUrl.isNotEmpty) {
                                        try {
                                          final response = await WorkScheduleService.getDownloadUrl(pdfUrl);
                                          if (response.success && response.data?['downloadUrl'] != null) {
                                            await launchUrl(Uri.parse(response.data!['downloadUrl']));
                                          } else {
                                            await launchUrl(Uri.parse(pdfUrl));
                                          }
                                        } catch (e) {
                                          ToastHelper.showError(e.toString());
                                        }
                                      }
                                    },
                                    onOrderStatusChanged: _hasAccess() ? (status) async {
                                      if (status != null) {
                                        try {
                                          await _orderService.updatePdfStatus(
                                            projectId: widget.project.id,
                                            pdfId: pdf['_id'] ?? '',
                                            status: status.toLowerCase(),
                                          );
                                          await _loadOrderDetails();
                                          ToastHelper.showSuccess('Order status updated');
                                        } catch (e) {
                                          ToastHelper.showError(e.toString());
                                        }
                                      }
                                    } : null,
                                    onDeletePdf: _hasAccess() ? () async {
                                      try {
                                        final success = await _orderService.deletePdf(
                                          projectId: widget.project.id,
                                          pdfId: pdf['_id'] ?? '',
                                        );
                                        if (success) {
                                          await _loadOrderDetails();
                                          ToastHelper.showSuccess('PDF deleted successfully');
                                        }
                                      } catch (e) {
                                        ToastHelper.showError(e.toString());
                                      }
                                    } : null,
                                  )
                              ).toList()
                            else
                              Container(
                                padding: EdgeInsets.all(r.getSpacing(32)),
                                child: Column(
                                  children: [
                                    Icon(Icons.picture_as_pdf, size: 48, color: Colors.grey),
                                    SizedBox(height: r.getSpacing(8)),
                                    Text('No PDFs generated yet', style: TextStyle(color: Colors.grey)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            )   );
      },
    );
  }


  Widget _buildErrorBox(ResponsiveHelper r) {
    // Extract user-friendly error message
    final errorMessage = error != null 
        ? (error!.contains('API Error') || error!.contains('Exception')
            ? error!.replaceAll('Order Material API Error: ', '')
                     .replaceAll('Order Material Exception: ', '')
            : error!)
        : 'An error occurred while loading order material data';
    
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
                        errorMessage,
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
            ElevatedButton.icon(
              onPressed: () => _refreshOrderDetails(),
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccessDeniedBox(ResponsiveHelper r, String message) {
    return Center(
      child: Container(
        margin: EdgeInsets.all(r.getSpacing(16)),
        padding: EdgeInsets.all(r.getSpacing(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF3C7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCD34D)),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withOpacity(0.1),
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
                  Icons.lock_outline,
                  color: const Color(0xFFD97706),
                  size: r.getIconSize(32),
                ),
                SizedBox(width: r.getSpacing(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete Previous Stage',
                        style: TextStyle(
                          fontSize: r.getFontSize(16),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFD97706),
                        ),
                      ),
                      SizedBox(height: r.getSpacing(8)),
                      Text(
                        message,
                        style: TextStyle(
                          fontSize: r.getFontSize(14),
                          color: const Color(0xFF92400E),
                          height: 1.4,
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
    );
  }
}

// class _ActionButtonsRow extends StatelessWidget {
//   final VoidCallback onComplete;
//   final VoidCallback onReset;
//   final VoidCallback? onShare;
//   final ResponsiveHelper r;
//   const _ActionButtonsRow({Key? key, required this.onComplete, required this.onReset, required this.onShare, required this.r}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     Widget btn({required Color color, required IconData icon, required String text, required VoidCallback? onTap}) {
//       return SizedBox(
//         width: double.infinity,
//         height: r.getButtonHeight(),
//         child: ElevatedButton.icon(
//           onPressed: onTap,
//           style: ElevatedButton.styleFrom(backgroundColor: color, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
//           icon: Icon(icon, color: Colors.white, size: r.getIconSize(18)),
//           label: Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: r.getFontSize(14))),
//         ),
//       );
//     }
//
//     return Column(
//       children: [
//         btn(color: const Color(0xFF10B981), icon: Icons.check_circle, text: 'Mark as Complete', onTap: onComplete),
//         SizedBox(height: r.getSpacing(8)),
//         btn(color: const Color(0xFFDC2626), icon: Icons.restart_alt, text: 'Reset Stage', onTap: onReset),
//         SizedBox(height: r.getSpacing(8)),
//         btn(
//           color: const Color(0xFF9AD3AE), // muted green to match disabled look
//           icon: Icons.share,
//           text: 'Share Doc',
//           onTap: onShare, // pass null to disable
//         ),
//       ],
//     );
//   }
// }
//
// class _StaffMemberRow extends StatelessWidget {
//   final ResponsiveHelper r;
//   final String? name;
//   final VoidCallback onEdit;
//   const _StaffMemberRow({Key? key, required this.r, required this.name, required this.onEdit}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.all(r.getSpacing(10)),
//       decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
//       child: Row(
//         children: [
//           Expanded(
//             child: RichText(
//               text: TextSpan(
//                 text: 'Staff Member: ',
//                 style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280)),
//                 children: [
//                   TextSpan(
//                     text: name?.isNotEmpty == true ? name! : 'Not Assigned',
//                     style: TextStyle(fontStyle: FontStyle.italic, color: const Color(0xFF9CA3AF)),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           InkWell(onTap: onEdit, child: Icon(Icons.edit, color: const Color(0xFF2563EB), size: r.getIconSize(18))),
//         ],
//       ),
//     );
//   }
// }

class _ShopDetailsCard extends StatelessWidget {
  final ResponsiveHelper r;
  final VoidCallback onEdit;
  final VoidCallback onOpenLibrary;
  final Map<String, dynamic>? shop;
  final String organizationId;
  const _ShopDetailsCard({Key? key, required this.shop,required this.r,required this.organizationId, required this.onEdit, required this.onOpenLibrary}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shopName = shop?['shopName'] ?? '-';
    final contactPerson = shop?['contactPerson'] ?? '-';
    final phoneNumber = shop?['phoneNumber'] ?? '-';
    final address = shop?['address'] ?? '-';

    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.store, color: const Color(0xFF2563EB)),
            SizedBox(width: r.getSpacing(8)),
            Text('Shop Details', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
            const Spacer(),
            SizedBox(
              height: 32,
              child: ElevatedButton.icon(
                onPressed: onOpenLibrary,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.library_books, size: 16),
                label: const Text('Shop Library',style: TextStyle(color: Colors.white)),
              ),
            ),
            SizedBox(width: r.getSpacing(8)),
            InkWell(
              onTap: onEdit,
              child: const Icon(Icons.edit, color: Color(0xFF2563EB)),
            ),
          ]),
          SizedBox(height: r.getSpacing(10)),
          _kv('Shop Name', shopName, r),
          _kv('Contact Person', contactPerson, r),
          _kv('Phone', phoneNumber, r),
          _kv('Address', address, r),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, ResponsiveHelper r) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.getSpacing(6)),
      child: RichText(
        text: TextSpan(
          text: '$k: ',
          style: TextStyle(color: const Color(0xFF111827), fontWeight: FontWeight.w600, fontSize: r.getFontSize(12)),
          children: [TextSpan(text: v, style: TextStyle(color: const Color(0xFF6B7280), fontStyle: FontStyle.italic))],
        ),
      ),
    );
  }
}

class _DeliveryLocationCard extends StatelessWidget {
  final ResponsiveHelper r;
  final VoidCallback onEdit;
  final Map<String, dynamic>? deliveryDetails;
  const _DeliveryLocationCard({Key? key, required this.r, required this.onEdit, this.deliveryDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.local_shipping, color: const Color(0xFF2563EB)),
            SizedBox(width: r.getSpacing(8)),
            Text('Delivery Location', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
            const Spacer(),
            InkWell(onTap: onEdit, child: const Icon(Icons.edit, color: Color(0xFF2563EB))),
          ]),
          SizedBox(height: r.getSpacing(10)),
          _kv('Site Name', deliveryDetails?['siteName'] ?? '-'),
          _kv('Supervisor', deliveryDetails?['siteSupervisor'] ?? '-'),
          _kv('Phone', deliveryDetails?['phoneNumber'] ?? '-'),
          _kv('Address', deliveryDetails?['address'] ?? '-'),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
    padding: EdgeInsets.only(bottom: r.getSpacing(6)),
    child: RichText(
      text: TextSpan(
        text: '$k: ',
        style: TextStyle(color: const Color(0xFF111827), fontWeight: FontWeight.w600, fontSize: r.getFontSize(12)),
        children: [TextSpan(text: v, style: TextStyle(color: const Color(0xFF6B7280)))],
      ),
    ),
  );
}

class _YourOrdersSection extends StatelessWidget {
  final ResponsiveHelper r;
  final String projectId;
  final VoidCallback onViewFromSite;
  final VoidCallback onDeleteAll;
  final VoidCallback? onRefresh;
  final List<dynamic> selectedUnits;
  const _YourOrdersSection({Key? key, required this.r, required this.onViewFromSite, required this.onDeleteAll, required this.selectedUnits, required this.projectId, this.onRefresh}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Orders', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w800)),
          SizedBox(height: r.getSpacing(10)),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: onViewFromSite,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    icon: const Icon(Icons.view_list,color: Colors.white),
                    label: const Text('View Orders from Site',style: TextStyle(color: Colors.white),),
                  ),
                ),
              ),
              SizedBox(width: r.getSpacing(10)),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: onDeleteAll,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete All SubItems',style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          if (selectedUnits.isEmpty)
            Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(36)),
              child: Column(
                children: [
                  Icon(Icons.lock_outline, size: r.getIconSize(48), color: const Color(0xFFCBD5E1)),
                  SizedBox(height: r.getSpacing(8)),
                  Text('No Order History', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.getFontSize(14))),
                  SizedBox(height: r.getSpacing(4)),
                  Text('Your completed orders will appear here', style: TextStyle(color: const Color(0xFF9CA3AF), fontSize: r.getFontSize(12))),
                ],
              ),
            )
          else
          // ...selectedUnits.map((unit) => YourOrderCard(
          //   title: unit['unitName'] ?? 'Unknown Unit',
          //   description: unit['category'] ?? 'No category',
          //   quantity: unit['quantity'] ?? 0,
          //   unitPrice: (unit['singleUnitCost'] ?? 0).toDouble(),
          //   total: ((unit['singleUnitCost'] ?? 0) * (unit['quantity'] ?? 0)).toDouble(),
          //   subItemCount: (unit['subItems'] as List?)?.length ?? 0, projectId: unit['projectId'], unitId: unit['_id'], subItems: [],
          // )).toList(),

            ...selectedUnits.map((unit) => YourOrderCard(
              title: unit['unitName'] ?? 'Unknown Unit',
              description: unit['category'] ?? 'No category',
              quantity: unit['quantity'] ?? 0,
              unitPrice: (unit['singleUnitCost'] ?? 0).toDouble(),
              total: ((unit['singleUnitCost'] ?? 0) * (unit['quantity'] ?? 0)).toDouble(),
              subItemCount: (unit['subItems'] as List?)?.length ?? 0,
              projectId: projectId ,// Pass the project ID from the response
              unitId: unit['_id'] ?? '',
              subItems: (unit['subItems'] as List?)?.cast<Map<String, dynamic>>() ?? [],
              onRefresh: onRefresh,
            )).toList(),

        ],
      ),
    );
  }
}


class ExportOrderMaterialCard extends StatelessWidget {
  final String pdfRefId;
  final String pdfStatus; // "ready", "pending", etc.
  final String pdfUrl;
  final String orderStatus; // e.g. "Pending"
  final void Function()? onGeneratePdf;
  final void Function()? onViewPdf;
  final void Function()? onDownloadPdf;
  final void Function(String?)? onOrderStatusChanged;
  final void Function()? onDeletePdf;

  const ExportOrderMaterialCard({
    Key? key,
    required this.pdfRefId,
    required this.pdfStatus,
    required this.pdfUrl,
    required this.orderStatus,
    this.onGeneratePdf,
    this.onViewPdf,
    this.onDownloadPdf,
    this.onOrderStatusChanged,
    this.onDeletePdf,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 600;
    final isTall = MediaQuery.of(context).size.height > 700;

    // Sizes and paddings scale based on width/height/orientation
    final spacing = isWide ? 20.0 : 10.0;
    final iconSize = isWide ? 30.0 : 22.0;
    final headingSize = isWide ? 17.0 : 15.0;
    final messageSize = isWide ? 15.0 : 13.0;
    final statusColor = pdfStatus == "ready" ? Colors.green : Colors.orange;

    return Card(
      margin: EdgeInsets.all(spacing),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: spacing, horizontal: isWide ? 24 : 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row (Title and Generate PDF button)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Export Order Material",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: headingSize + 2),
                        ),
                        SizedBox(height: 3),
                        Text("Generate a PDF document of your order materials",
                            style: TextStyle(fontSize: messageSize - 1, color: Colors.grey[700])),
                      ],
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: onGeneratePdf,
                  icon: Icon(Icons.picture_as_pdf, size: iconSize, color: Colors.white),
                  label: Text("Generate PDF", style: TextStyle(fontSize: messageSize, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
                    elevation: 1,
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 18 : 8, vertical: 10),
                  ),
                ),
              ],
            ),
            Divider(height: spacing * 2, thickness: 1.2),

            // Main PDF info and actions (adapts to mobile!)
            if (pdfStatus == "ready")
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(3.5),
                        child: Icon(Icons.check_circle, color: statusColor, size: iconSize - 2),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Order Material",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: headingSize, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: spacing / 2),
                  Padding(
                    padding: EdgeInsets.only(left: iconSize + 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Pdf Reference Id: $pdfRefId", style: TextStyle(fontSize: messageSize)),
                        SizedBox(height: 1),
                        Text(
                          "Your order material PDF is ready to view or download",
                          style: TextStyle(fontSize: messageSize, color: Colors.green[700]),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing),
                  // Actions Row (responsive wrap)
                  Wrap(
                    spacing: 8,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        onPressed: onViewPdf,
                        icon: Icon(Icons.open_in_new, size: iconSize, color: Colors.blue[900]),
                        label: Text("View in New Tab", style: TextStyle(fontSize: messageSize, color: Colors.blue[900])),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: Colors.blue.shade700),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: onDownloadPdf,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade100,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text("Download PDF", style: TextStyle(color: Colors.blue[900], fontSize: messageSize)),
                      ),
                      SizedBox(
                        width: isWide ? 120 : (MediaQuery.of(context).size.width / 2.5),
                        child: DropdownButtonFormField<String>(
                          value: orderStatus,
                          items: ["Pending", "Delivered","Cancelled","Shipped","Ordered"]
                              .map((status) => DropdownMenuItem(
                              value: status, child: Text(status)))
                              .toList(),
                          onChanged: onOrderStatusChanged,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey[100],
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            labelText: "Order Status",
                          ),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: onDeletePdf,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text("Delete PDF", style: TextStyle(color: Colors.white, fontSize: messageSize)),
                      ),
                    ],
                  ),
                ],
              )
            else
              Padding(
                padding: EdgeInsets.only(left: 5, top: spacing),
                child: Row(children: [
                  Icon(Icons.sync, color: Colors.orange, size: iconSize),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        "No PDF available. Please generate your Order Material PDF.",
                        style: TextStyle(fontSize: messageSize, color: Colors.orange[700])),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}


class _ExportPdfSection extends StatelessWidget {
  final ResponsiveHelper r;
  final VoidCallback onGeneratePdf;
  final String? pdfUrl;
  const _ExportPdfSection({Key? key, required this.r, required this.onGeneratePdf, required this.pdfUrl}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(12)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Export Order Material', style: TextStyle(fontSize: r.getFontSize(16), fontWeight: FontWeight.w800)),
          SizedBox(height: r.getSpacing(6)),
          Text('Generate a PDF document of your order materials', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280))),
          SizedBox(height: r.getSpacing(12)),
          SizedBox(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: onGeneratePdf,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('Generate PDF'),
            ),
          ),
          SizedBox(height: r.getSpacing(16)),
          if (pdfUrl == null)
            Column(
              children: [
                Icon(Icons.insert_drive_file_outlined, size: r.getIconSize(38), color: const Color(0xFFCBD5E1)),
                SizedBox(height: r.getSpacing(6)),
                Text('No Pdf Found', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.getFontSize(14))),
                Text('No PDF Generated', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF9CA3AF))),
              ],
            ),
        ],
      ),
    );
  }
}