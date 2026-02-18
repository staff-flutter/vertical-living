import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:image_picker/image_picker.dart';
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
import 'package:vertical_living/widgets/image_gallery_viewer.dart';
import '../../services/staff/staff assignment service.dart';
import 'material_check.dart';
import 'package:vertical_living/widgets/stage_guideline_widget.dart';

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
  bool loading = true;
  final ImagePicker _imagePicker = ImagePicker();
  bool _uploadingImages = false;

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
    setState(() => {
      loading = true,
      error = null,
    });
    try {
      final response = await ApiService.getOrderingMaterialDetails(projectId: widget.project.id);

      if (response.success && response.data != null) {
        _orderDetails = response.data!;
        error = null;
        if (response.data!['timer']?['deadLine'] != null) {
          _deadline = DateTime.parse(response.data!['timer']['deadLine']);
        }
        if (response.data!['timer']?['startedAt'] != null) {
          _startDate = DateTime.parse(response.data!['timer']['startedAt']);
        }
      } else if (response.data != null) {
        // Handle case where success is false but data exists
        _orderDetails = response.data!;
        error = null;
        if (response.data!['timer']?['deadLine'] != null) {
          _deadline = DateTime.parse(response.data!['timer']['deadLine']);
        }
        if (response.data!['timer']?['startedAt'] != null) {
          _startDate = DateTime.parse(response.data!['timer']['startedAt']);
        }
      } else {
        _orderDetails = {};
        error = response.message.isNotEmpty 
            ? response.message 
            : 'Failed to load order material details. Please try again.';
      }
    } catch (e) {
      _orderDetails = {};
      if (e is DioException) {
        error = ApiService.getDetailedErrorMessage(e);
      } else {
        error = e.toString().contains('Exception: ') 
            ? e.toString().replaceFirst('Exception: ', '') 
            : 'Error loading order material details. Please try again.';
      }
    }
    setState(() => loading = false);
  }

  Future<void> _refreshOrderDetails() async {
    await _loadOrderDetails();
  }

  Future<void> _deleteAllSubItems() async {
    try {
      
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

  Future<void> _pickAndUploadImages() async {
    try {
      final List<XFile> images = await _imagePicker.pickMultiImage();
      if (images.isNotEmpty) {
        setState(() => _uploadingImages = true);

        final imagePaths = images.map((image) => image.path).toList();
        final response = await _orderService.uploadImages(
          projectId: widget.project.id,
          files: imagePaths,
        );

        if (response['ok'] == true) {
          ToastHelper.showSuccess('Images uploaded successfully');
          await _loadOrderDetails();
        } else {
          ToastHelper.showError('Failed to upload images');

        }
      }
    } catch (e) {
      ToastHelper.showError('Error uploading images');
      // print('Error uploading images: $e');
    } finally {
      setState(() => _uploadingImages = false);
    }
  }

  Future<void> _deleteImage(String imageId) async {
    try {
      final response = await _orderService.deleteImage(
        projectId: widget.project.id,
        imageId: imageId,
      );

      if (response['ok'] == true) {
        ToastHelper.showSuccess('Image deleted successfully');
        await _loadOrderDetails();
      } else {
        ToastHelper.showError('Failed to delete image');
      }
    } catch (e) {
      ToastHelper.showError('Error deleting image: $e');
    }
  }

  Future<void> _submitOrder() async {
    try {
      final response = await _orderService.submitOrder(projectId: widget.project.id);
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order submitted successfully');
        await _loadOrderDetails();
      } else {
        ToastHelper.showError('Failed to submit order');
      }
    } catch (e) {
      ToastHelper.showError('Error submitting order: $e');
    }
  }

  Widget _buildBody(ResponsiveHelper r, bool canAccess, bool isCompleted) {
    if (loading) {
      return Center(child: CircularProgressIndicator());
    }
    
    if (error != null && _orderDetails.isEmpty) {
      return _buildErrorBox(r);
    }
    
    // Use BlocBuilder canAccess state which is more reliable than widget parameter
    if (!canAccess) {
      return _buildAccessDeniedBox(r, 'Payment must be completed before accessing Order Material stage');
    }
    
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(r.getSpacing(12)),
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: r.getButtonHeight(),
                    child: StageCompletionHelper.buildCompletionButton(
                      context: context,
                      stageIndex: 8,
                      canAccess: canAccess,
                      isLoading: _submittingComplete,
                      onPressed: () async {
                        if (StageCompletionHelper.checkAndShowIfCompleted(context, 8, onNavigateNext: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MaterialCheckPage(project: widget.project, organization: widget.organization, userRole: widget.userRole, ordermaterailCompleted: true,),
                            ),
                          );
                        })) return;

                        try {
                          await _orderService.completeStage(projectId: widget.project.id);
                          context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 8));
                          ToastHelper.showSuccess('Order Material stage completed');

                          Navigator.push(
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
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: SizedBox(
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
              _ImageGallerySection(
                r: r,
                images: _orderDetails['images'] ?? [],
                onPickImages: _hasAccess() ? _pickAndUploadImages : null,
                onDeleteImage: _hasAccess() ? _deleteImage : null,
                isUploading: _uploadingImages,
              ),
              SizedBox(height: r.getSpacing(12)),
              _CurrentOrderSection(
                r: r,
                currentOrder: _orderDetails['currentOrder'],
                onViewFromSite: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OrderMaterialsPage(projectId: widget.project.id, organizationId: widget.organization.id))),
                onDeleteAll: _deleteAllSubItems,
                onSubmitOrder: _submitOrder,
                projectId: widget.project.id,
                onRefresh: _refreshOrderDetails,
              ),
              SizedBox(height: r.getSpacing(12)),
              _OrderedItemsSection(
                r: r,
                orderedItems: _orderDetails['orderedItems'] ?? [],
                projectId: widget.project.id,
                organizationId: widget.organization.id,
                onRefresh: _loadOrderDetails,
                hasAccess: _hasAccess(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return BlocBuilder<ProjectStageBloc, ProjectStageBlocState>(
      builder: (context, state) {
        // Show loading until BlocBuilder state is loaded
        if (state is! ProjectStageLoaded) {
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
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: const Color(0xFF374151)),
                onPressed: () {
                  Navigator.push(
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
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        bool canAccess = state.stageState.paymentCompleted;
        bool isCompleted = state.stageState.orderingMaterialCompleted;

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
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: const Color(0xFF374151)),
                onPressed: () {
                  Navigator.push(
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
            body: RefreshIndicator(
        onRefresh: _refreshOrderDetails,
        child: _buildBody(r, canAccess, isCompleted),
      ));
      },
    );
  }

  Widget _buildErrorBox(ResponsiveHelper r) {
    final errorMessage = error != null
        ? (error!.contains('API Error') || error!.contains('Exception')
            ? error!.replaceAll('Order Material API Error: ', '')
                     .replaceAll('Order Material Exception: ', '')
            : error!)
        : 'An error occurred while loading order material data';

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
                    onPressed: () => _refreshOrderDetails(),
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

  void _showGuidelinesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stage Guidelines'),
        content: SizedBox(
          width: double.maxFinite,
          child: StageGuidelineWidget(
            organizationId: widget.organization.id,
            stageName: 'ordermaterial',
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

  Widget _buildAccessDeniedBox(ResponsiveHelper r, String message) {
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
                message,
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
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_rounded, size: r.getIconSize(18)),
                label: Text('Go Back', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600)),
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
}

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

class _CurrentOrderSection extends StatefulWidget {
  final ResponsiveHelper r;
  final String projectId;
  final VoidCallback onViewFromSite;
  final VoidCallback onDeleteAll;
  final VoidCallback onSubmitOrder;
  final VoidCallback? onRefresh;
  final Map<String, dynamic>? currentOrder;
  const _CurrentOrderSection({Key? key, required this.r, required this.onViewFromSite, required this.onDeleteAll, required this.onSubmitOrder, required this.currentOrder, required this.projectId, this.onRefresh}) : super(key: key);

  @override
  State<_CurrentOrderSection> createState() => _CurrentOrderSectionState();
}

class _CurrentOrderSectionState extends State<_CurrentOrderSection> {
  late OrderMaterialService _orderService;
  Map<String, dynamic>? _currentOrder;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _orderService = OrderMaterialService(ApiService.dio);
    _currentOrder = widget.currentOrder;
  }

  @override
  void didUpdateWidget(_CurrentOrderSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentOrder != widget.currentOrder) {
      _currentOrder = widget.currentOrder;
    }
  }

  Future<void> _refreshCurrentOrder() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.getOrderingMaterialDetails(projectId: widget.projectId);
      if (response.success && response.data != null) {
        setState(() {
          _currentOrder = response.data!['currentOrder'];
        });
      }
    } catch (e) {
      // Handle error silently or show toast
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(widget.r.getSpacing(12)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Current Order', style: TextStyle(fontSize: widget.r.getFontSize(16), fontWeight: FontWeight.w800)),
              Spacer(),
              ElevatedButton.icon(
                onPressed: _showAddItemDialog,
                icon: Icon(Icons.add, size: 16),
                label: Text('Add Item'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.r.getSpacing(10)),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: widget.onViewFromSite,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    icon: const Icon(Icons.view_list,color: Colors.white),
                    label: const Text('View Orders from Site',style: TextStyle(color: Colors.white),),
                  ),
                ),
              ),
              SizedBox(width: widget.r.getSpacing(10)),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton.icon(
                    onPressed: widget.onSubmitOrder,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    icon: const Icon(Icons.send, color: Colors.white),
                    label: const Text('Submit Order',style: TextStyle(color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: widget.r.getSpacing(16)),
          if (_isLoading)
            Center(child: CircularProgressIndicator())
          else if (_currentOrder == null || (_currentOrder!['subItems'] as List?)?.isEmpty == true)
            Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(vertical: widget.r.getSpacing(36)),
              child: Column(
                children: [
                  Icon(Icons.shopping_cart_outlined, size: widget.r.getIconSize(48), color: const Color(0xFFCBD5E1)),
                  SizedBox(height: widget.r.getSpacing(8)),
                  Text('No Current Order', style: TextStyle(fontWeight: FontWeight.w700, fontSize: widget.r.getFontSize(14))),
                  SizedBox(height: widget.r.getSpacing(4)),
                  Text('Add items to create your order', style: TextStyle(color: const Color(0xFF9CA3AF), fontSize: widget.r.getFontSize(12))),
                ],
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Order ID: ${_currentOrder!['orderMaterialNumber'] ?? 'N/A'}',
                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: widget.r.getFontSize(14))),
                SizedBox(height: widget.r.getSpacing(12)),
                ...((_currentOrder!['subItems'] as List?) ?? []).map((subItem) =>
                  Card(
                    margin: EdgeInsets.only(bottom: widget.r.getSpacing(8)),
                    child: Padding(
                      padding: EdgeInsets.all(widget.r.getSpacing(12)),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(subItem['subItemName'] ?? 'Unknown Item',
                                     style: TextStyle(fontWeight: FontWeight.bold)),
                                Text('Ref: ${subItem['refId'] ?? 'N/A'}',
                                     style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          Text('${subItem['quantity'] ?? 0} ${subItem['unit'] ?? ''}',
                               style: TextStyle(fontWeight: FontWeight.bold)),
                          PopupMenuButton(
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, size: 16),
                                    SizedBox(width: 8),
                                    Text('Edit'),
                                  ],
                                ),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, size: 16, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showEditItemDialog(subItem);
                              } else if (value == 'delete') {
                                _deleteItem(subItem['_id']);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  )
                ).toList(),
              ],
            ),
        ],
      ),
    );
  }

  void _showAddItemDialog() {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final unitController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Item'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Item Name *'),
                validator: (val) => val?.isEmpty == true ? 'Required' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: quantityController,
                decoration: InputDecoration(labelText: 'Quantity *'),
                keyboardType: TextInputType.number,
                validator: (val) => val?.isEmpty == true ? 'Required' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: unitController,
                decoration: InputDecoration(labelText: 'Unit *'),
                validator: (val) => val?.isEmpty == true ? 'Required' : null,
              ),
            ],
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
                Navigator.pop(context);
                await _addItem(
                  nameController.text.trim(),
                  int.parse(quantityController.text.trim()),
                  unitController.text.trim(),
                );
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditItemDialog(Map<String, dynamic> subItem) {
    final nameController = TextEditingController(text: subItem['subItemName']);
    final quantityController = TextEditingController(text: subItem['quantity'].toString());
    final unitController = TextEditingController(text: subItem['unit']);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Item'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: 'Item Name *'),
                validator: (val) => val?.isEmpty == true ? 'Required' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: quantityController,
                decoration: InputDecoration(labelText: 'Quantity *'),
                keyboardType: TextInputType.number,
                validator: (val) => val?.isEmpty == true ? 'Required' : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: unitController,
                decoration: InputDecoration(labelText: 'Unit *'),
                validator: (val) => val?.isEmpty == true ? 'Required' : null,
              ),
            ],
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
                Navigator.pop(context);
                await _updateItem(
                  subItem['_id'],
                  nameController.text.trim(),
                  int.parse(quantityController.text.trim()),
                  unitController.text.trim(),
                );
              }
            },
            child: Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _addItem(String name, int quantity, String unit) async {
    try {
      final response = await _orderService.addSubItemToOrder(
        projectId: widget.projectId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Item added successfully');
        await _refreshCurrentOrder();
      } else {
        ToastHelper.showError('Failed to add item');
      }
    } catch (e) {
      ToastHelper.showError('Error adding item: $e');
    }
  }

  Future<void> _updateItem(String subItemId, String name, int quantity, String unit) async {
    try {
      final response = await _orderService.updateSubItem(
        projectId: widget.projectId,
        unitId: '',
        subItemId: subItemId,
        subItemName: name,
        quantity: quantity,
        unit: unit,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Item updated successfully');
        await _refreshCurrentOrder();
      } else {
        ToastHelper.showError('Failed to update item');
      }
    } catch (e) {
      ToastHelper.showError('Error updating item: $e');
    }
  }

  Future<void> _deleteItem(String subItemId) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Item'),
        content: Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                final success = await _orderService.deleteSubItem(
                  projectId: widget.projectId,
                  unitId: '',
                  subItemId: subItemId,
                );
                if (success) {
                  ToastHelper.showSuccess('Item deleted successfully');
                  await _refreshCurrentOrder();
                } else {
                  ToastHelper.showError('Failed to delete item');
                }
              } catch (e) {
                ToastHelper.showError('Error deleting item: $e');
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _ImageGallerySection extends StatelessWidget {
  final ResponsiveHelper r;
  final List<dynamic> images;
  final VoidCallback? onPickImages;
  final Function(String)? onDeleteImage;
  final bool isUploading;

  const _ImageGallerySection({
    Key? key,
    required this.r,
    required this.images,
    this.onPickImages,
    this.onDeleteImage,
    required this.isUploading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          Row(
            children: [
              Icon(Icons.photo_library, color: const Color(0xFF2563EB)),
              SizedBox(width: r.getSpacing(8)),
              Text('Image Gallery', style: TextStyle(
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1F2937),
              )),
              const Spacer(),
              if (onPickImages != null)
                ElevatedButton.icon(
                  onPressed: isUploading ? null : onPickImages,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: isUploading
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.add_photo_alternate, size: 16, color: Colors.white),
                  label: Text(
                    isUploading ? 'Uploading...' : 'Add Images',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          if (images.isEmpty)
            Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
              child: Column(
                children: [
                  Icon(Icons.photo_library_outlined, size: r.getIconSize(48), color: const Color(0xFFCBD5E1)),
                  SizedBox(height: r.getSpacing(8)),
                  Text('No Images Added', style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: r.getFontSize(14),
                  )),
                  SizedBox(height: r.getSpacing(4)),
                  Text('Upload images related to your order materials', style: TextStyle(
                    color: const Color(0xFF9CA3AF),
                    fontSize: r.getFontSize(12),
                  )),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: r.getSpacing(8),
                mainAxisSpacing: r.getSpacing(8),
                childAspectRatio: 1,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final image = images[index];
                final imageUrl = image['url'] ?? '';
                final imageId = image['_id'] ?? '';

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ImageGalleryViewer(
                          imageUrls: images.map((img) => img['url'] as String).toList(),
                          initialIndex: index,
                        ),
                      ),
                    );
                  },
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(child: CircularProgressIndicator());
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[200],
                                child: const Icon(Icons.error, color: Colors.grey),
                              );
                            },
                          ),
                        ),
                      ),
                      if (onDeleteImage != null)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _showDeleteConfirmation(context, imageId),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String imageId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Image'),
        content: const Text('Are you sure you want to delete this image?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onDeleteImage?.call(imageId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _OrderedItemsSection extends StatelessWidget {
  final ResponsiveHelper r;
  final List<dynamic> orderedItems;
  final String projectId;
  final String organizationId;
  final VoidCallback onRefresh;
  final bool hasAccess;

  const _OrderedItemsSection({
    Key? key,
    required this.r,
    required this.orderedItems,
    required this.projectId,
    required this.organizationId,
    required this.onRefresh,
    required this.hasAccess,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          Text('Export Orders', style: TextStyle(
            fontSize: r.getFontSize(16),
            fontWeight: FontWeight.w800,
          )),
          SizedBox(height: r.getSpacing(16)),
          if (orderedItems.isEmpty)
            Container(
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(vertical: r.getSpacing(32)),
              child: Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: r.getIconSize(48), color: const Color(0xFFCBD5E1)),
                  SizedBox(height: r.getSpacing(8)),
                  Text('No Orders Found', style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: r.getFontSize(14),
                  )),
                  SizedBox(height: r.getSpacing(4)),
                  Text('Submit orders to see them here', style: TextStyle(
                    color: const Color(0xFF9CA3AF),
                    fontSize: r.getFontSize(12),
                  )),
                ],
              ),
            )
          else
            ...orderedItems.map((order) => _OrderItemCard(
              r: r,
              order: order,
              projectId: projectId,
              organizationId: organizationId,
              onRefresh: onRefresh,
              hasAccess: hasAccess,
            )).toList(),
        ],
      ),
    );
  }
}

class _OrderItemCard extends StatelessWidget {
  final ResponsiveHelper r;
  final Map<String, dynamic> order;
  final String projectId;
  final String organizationId;
  final VoidCallback onRefresh;
  final bool hasAccess;

  const _OrderItemCard({
    Key? key,
    required this.r,
    required this.order,
    required this.projectId,
    required this.organizationId,
    required this.onRefresh,
    required this.hasAccess,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final orderNumber = order['orderMaterialNumber'] ?? 'N/A';
    final orderId = order['_id'] ?? '';
    final pdfLink = order['pdfLink'];
    final isSyncWithProcurement = order['isSyncWithProcurement'] ?? false;

    return Card(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Order ID: $orderNumber', style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: r.getFontSize(16),
                  )),
                ),
                if (isSyncWithProcurement)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Sent to Procurement', style: TextStyle(
                      color: Colors.green[800],
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.bold,
                    )),
                  ),
              ],
            ),
            SizedBox(height: r.getSpacing(12)),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: hasAccess ? () => _generatePdf(context, orderId) : null,
                  icon: Icon(Icons.picture_as_pdf, size: 16),
                  label: Text('Generate PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (pdfLink != null || pdfLink ==null) ...[
                  OutlinedButton.icon(
                    onPressed: () => _viewOrder(context, orderId),
                    icon: Icon(Icons.visibility, size: 16),
                    label: Text('View'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _downloadPdf(context, pdfLink['url']),
                    icon: Icon(Icons.download, size: 16),
                    label: Text('Download'),
                  ),
                ],
                if (!isSyncWithProcurement && hasAccess)
                  ElevatedButton.icon(
                    onPressed: () => _sendToProcurement(context, orderId),
                    icon: Icon(Icons.send, size: 16),
                    label: Text('Send to Procurement'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generatePdf(BuildContext context, String orderId) async {
    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await orderService.generateOrderPdf(
        projectId: projectId,
        organizationId: organizationId,
        orderItemId: orderId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('PDF generated successfully');
        onRefresh();
      } else {
        ToastHelper.showError('Failed to generate PDF');
      }
    } catch (e) {
      ToastHelper.showError('Error generating PDF: $e');
    }
  }

  Future<void> _sendToProcurement(BuildContext context, String orderId) async {
    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await orderService.sendToProcurement(
        projectId: projectId,
        orderItemId: orderId,
        organizationId: organizationId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order sent to procurement successfully');
        onRefresh();
      } else {
        ToastHelper.showError('Failed to send to procurement');
      }
    } catch (e) {
      ToastHelper.showError('Error sending to procurement: $e');
    }
  }

  Future<void> _viewOrder(BuildContext context, String orderId) async {
    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await orderService.getSingleOrderedItem(
        projectId: projectId,
        orderItemId: orderId,
      );
      if (response['ok'] == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderDetailPage(
              orderData: response['data'],
              organizationId: organizationId,
              projectId: projectId,
            ),
          ),
        );
      } else {
        ToastHelper.showError('Failed to load order details');
      }
    } catch (e) {
      ToastHelper.showError('Error loading order: $e');
    }
  }

  Future<void> _downloadPdf(BuildContext context, String pdfUrl) async {
    try {
      await launchUrl(Uri.parse(pdfUrl), mode: LaunchMode.externalApplication);
    } catch (e) {
      ToastHelper.showError('Error downloading PDF: $e');
    }
  }
}

class OrderDetailPage extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final String organizationId;
  final String projectId;

  const OrderDetailPage({
    Key? key,
    required this.orderData,
    required this.organizationId,
    required this.projectId,
  }) : super(key: key);

  Future<void> _sendToProcurement(BuildContext context, String orderId) async {
    try {
      final orderService = OrderMaterialService(ApiService.dio);
      final response = await orderService.sendToProcurement(
        projectId: projectId,
        orderItemId: orderId,
        organizationId: organizationId,
      );
      if (response['ok'] == true) {
        ToastHelper.showSuccess('Order sent to procurement successfully');
        Navigator.pop(context); // Go back to refresh the parent page
      } else {
        ToastHelper.showError('Failed to send to procurement');
      }
    } catch (e) {
      ToastHelper.showError('Error sending to procurement: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final shopDetails = orderData['shopDetails'] ?? {};
    final deliveryDetails = orderData['deliveryLocationDetails'] ?? {};
    final selectedUnits = orderData['selectedUnits'] as List? ?? [];
    final subItems = orderData['subItems'] as List? ?? [];
    final pdfLink = orderData['pdfLink'];
    final isSyncWithProcurement = orderData['isSyncWithProcurement'] ?? false;
    final isPublicOrder = orderData['isPublicOrder'] ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text('Order Details'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order: ${orderData['orderMaterialNumber'] ?? 'N/A'}',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: r.getSpacing(16)),

            // Action buttons and status indicators
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(r.getSpacing(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                children: [
                  if (!isSyncWithProcurement)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _sendToProcurement(context, orderData['_id']),
                        icon: Icon(Icons.send, size: 16),
                        label: Text('Send to Procurement'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  SizedBox(height: r.getSpacing(12)),
                  if (isPublicOrder)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.public, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text('Public Order', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: r.getSpacing(16)),

            // Shop Details Card
            _buildDetailsCard(r, 'Shop Details', Icons.store, [
              _buildDetailRow('Shop Name', shopDetails['shopName']),
              _buildDetailRow('Contact Person', shopDetails['contactPerson']),
              _buildDetailRow('Phone', shopDetails['phoneNumber']),
              _buildDetailRow('Address', shopDetails['address']),
            ]),

            SizedBox(height: r.getSpacing(16)),

            // Delivery Details Card
            _buildDetailsCard(r, 'Delivery Location', Icons.local_shipping, [
              _buildDetailRow('Site Name', deliveryDetails['siteName']),
              _buildDetailRow('Supervisor', deliveryDetails['siteSupervisor']),
              _buildDetailRow('Phone', deliveryDetails['phoneNumber']),
              _buildDetailRow('Address', deliveryDetails['address']),
            ]),

            SizedBox(height: r.getSpacing(16)),

            // Images Section
            _buildImagesSection(r, context),

            SizedBox(height: r.getSpacing(16)),

            // PDF Section
            _buildDetailsCard(r, 'PDF Document', Icons.picture_as_pdf,
              pdfLink != null
                  ? [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Status: ${pdfLink['status'] ?? 'N/A'}'),
                          ),
                          ElevatedButton.icon(
                            onPressed: () => _viewPdf(pdfLink['url']),
                            icon: Icon(Icons.open_in_new, size: 16),
                            label: Text('View PDF'),
                          ),
                          SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => _downloadPdf(pdfLink['url']),
                            icon: Icon(Icons.download, size: 16),
                            label: Text('Download'),
                          ),
                        ],
                      )
                    ]
                  : [
                      Container(
                        padding: EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'No PDF Found',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'No PDF generated for this order',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    ],
            ),

          SizedBox(height: r.getSpacing(16)),

            // Sub Items
            _buildDetailsCard(r, 'Materials', Icons.list,
              subItems.isNotEmpty
                  ? subItems.map((item) =>
                  Card(
                    margin: EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item['subItemName'] ?? 'Unknown',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold)),
                                Text('Ref: ${item['refId'] ?? 'N/A'}',
                                    style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          Text('${item['quantity'] ?? 0} ${item['unit'] ?? ''}',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  )
              ).toList()
                  : [Container(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.list_alt_outlined, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('No Materials Found',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    Text('No materials added to this order',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard(ResponsiveHelper r, String title, IconData icon,
      List<Widget> children) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF2563EB)),
              SizedBox(width: 8),
              Text(title, style: TextStyle(
                fontSize: r.getFontSize(16),
                fontWeight: FontWeight.bold,
              )),
            ],
          ),
          SizedBox(height: r.getSpacing(12)),
          ...children,
        ],
      ),
    );
  }

  Widget _buildImagesSection(ResponsiveHelper r, context) {
    final images = orderData['images'] as List? ?? [];
    return _buildDetailsCard(r, 'Images', Icons.photo_library,
      images.isNotEmpty
          ? [Wrap(
        children: images.map<Widget>((image) =>
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ImageGalleryViewer(
                          imageUrls: images
                              .map((img) => img['url'] as String)
                              .toList(),
                          initialIndex: images.indexOf(image),
                        ),
                  ),
                );
              },
              child: Container(
                width: 80,
                height: 80,
                margin: EdgeInsets.only(right: 8, bottom: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    image['url'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Icon(Icons.error, color: Colors.grey),
                  ),
                ),
              ),
            )
        ).toList(),
      )
      ]
          : [Container(
        padding: EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.photo_library_outlined, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('No Images Found',
                style: TextStyle(fontWeight: FontWeight.bold)),
            Text('No images uploaded for this order',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      )
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
                '$label:', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(
                value ?? 'N/A', style: TextStyle(color: Colors.grey[700])),
          ),
        ],
      ),
    );
  }
}
  Future<void> _viewPdf(String? url) async {
    if (url != null) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } catch (e) {
        await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
      }
    }
  }

  Future<void> _downloadPdf(String? url) async {
    if (url != null) {
      try {
        await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      } catch (e) {
        ToastHelper.showError('Error downloading PDF');
      }
    }
  }
//
//
//
//   Future<void> _viewPdf(String? url) async {
//     if (url != null) {
//       try {
//         await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
//       } catch (e) {
//         await launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
//       }
//     }
//   }
// }
