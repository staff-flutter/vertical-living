import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/views/shopLibrary.dart';
import '../bloc/project_stage/project_stage_bloc.dart';
import '../bloc/project_stage/project_stage_event.dart';
import '../bloc/project_stage/project_stage_state.dart';
import '../models/project.dart';
import '../models/organization.dart';
import '../models/user_role.dart';
import '../services/shop_library_service.dart';
import '../utiils/responsive_helper.dart';
import '../utiils/toast_helper.dart';
import '../utils/stage_completion_helper.dart';
import '../widgets/stage_timings_card.dart';
import '../widgets/staff_assignment_widget.dart';
import '../widgets/project_detail_page_drawer.dart';
import '../services/staff assignment service.dart';
import 'material_check.dart';

class OrderMaterialPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  const OrderMaterialPage({Key? key, required this.project, required this.organization, required this.userRole}) : super(key: key);

  @override
  State<OrderMaterialPage> createState() => _OrderMaterialPageState();
}

class _OrderMaterialPageState extends State<OrderMaterialPage> {
  late DateTime _startDate;
  late DateTime _deadline;
  String? _assignedStaffId;
  String? _assignedStaffName;

  @override
  void initState() {
    super.initState();
    context.read<ProjectStageBloc>().add(LoadProjectStage(widget.project.id));
    _startDate = widget.project.startDate ?? DateTime.now();
    _deadline = widget.project.dueDate ?? DateTime.now().add(const Duration(days: 15));
    _loadAssignedStaff();
    _loadCurrentShop();
  }
  Map<String, dynamic>? _currentShop; // Holds the current selected shop

  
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
            leading: Builder(
              builder: (context) => IconButton(
                icon: Icon(Icons.menu, color: const Color(0xFF374151), size: r.getIconSize(22)),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            titleSpacing: 0,
            title: Row(
              children: [
                Icon(Icons.shopping_cart, color: const Color(0xFF2563EB), size: r.getIconSize(22)),
                SizedBox(width: r.getSpacing(10)),
                Text('Order Material', style: TextStyle(fontSize: r.getFontSize(18), fontWeight: FontWeight.w800, color: const Color(0xFF1F2937))),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StageCompletionHelper.buildCompletionButton(
                  context: context,
                  stageIndex: 8,
                  canAccess: canAccess,
                  onPressed: () {
                    if (StageCompletionHelper.checkAndShowIfCompleted(context, 8, onNavigateNext: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MaterialCheckPage(project: widget.project, organization: widget.organization, userRole: widget.userRole),
                        ),
                      );
                    })) return;
                    
                    context.read<ProjectStageBloc>().add(CompleteStage(widget.project.id, 8));
                    ToastHelper.showSuccess('Order Material stage completed');
                    
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MaterialCheckPage(project: widget.project, organization: widget.organization, userRole: widget.userRole),
                      ),
                    );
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
                  _buildErrorBox(r)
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
                  
                  StageTimingsCard(
                    stageName: 'Order Material',
                    projectId: widget.project.id,
                    startedAt: _startDate,
                    deadline: _deadline,
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  _ShopDetailsCard(
                    r: r,
                    organizationId: widget.organization.id,
                    shop: _currentShop,
                    onEdit: () => _showShopEditDialog(context),
                    onOpenLibrary: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ShopLibraryPage(organizationId: widget.organization.id)),
                      );
                    },
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  _DeliveryLocationCard(r: r, onEdit: () {}),
                  SizedBox(height: r.getSpacing(12)),
                  _YourOrdersSection(
                    r: r,
                    onViewFromSite: () {},
                    onDeleteAll: () {},
                    hasOrders: false,
                  ),
                  SizedBox(height: r.getSpacing(12)),
                  _ExportPdfSection(r: r, onGeneratePdf: () {}, pdfUrl: null),
                ],
              ],
            ),
          ),
        );
      },
    );
  }


  Widget _buildErrorBox(ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFFEE2E2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: const Color(0xFFDC2626), size: r.getIconSize(24)),
          SizedBox(width: r.getSpacing(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Previous Stage Required', style: TextStyle(fontSize: r.getFontSize(14), fontWeight: FontWeight.w600, color: const Color(0xFFDC2626))),
                SizedBox(height: r.getSpacing(2)),
                Text('Please complete Payment stage first', style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFFA5161D))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButtonsRow extends StatelessWidget {
  final VoidCallback onComplete;
  final VoidCallback onReset;
  final VoidCallback? onShare;
  final ResponsiveHelper r;
  const _ActionButtonsRow({Key? key, required this.onComplete, required this.onReset, required this.onShare, required this.r}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget btn({required Color color, required IconData icon, required String text, required VoidCallback? onTap}) {
      return SizedBox(
        width: double.infinity,
        height: r.getButtonHeight(),
        child: ElevatedButton.icon(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(backgroundColor: color, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          icon: Icon(icon, color: Colors.white, size: r.getIconSize(18)),
          label: Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: r.getFontSize(14))),
        ),
      );
    }

    return Column(
      children: [
        btn(color: const Color(0xFF10B981), icon: Icons.check_circle, text: 'Mark as Complete', onTap: onComplete),
        SizedBox(height: r.getSpacing(8)),
        btn(color: const Color(0xFFDC2626), icon: Icons.restart_alt, text: 'Reset Stage', onTap: onReset),
        SizedBox(height: r.getSpacing(8)),
        btn(
          color: const Color(0xFF9AD3AE), // muted green to match disabled look
          icon: Icons.share,
          text: 'Share Doc',
          onTap: onShare, // pass null to disable
        ),
      ],
    );
  }
}

class _StaffMemberRow extends StatelessWidget {
  final ResponsiveHelper r;
  final String? name;
  final VoidCallback onEdit;
  const _StaffMemberRow({Key? key, required this.r, required this.name, required this.onEdit}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(10)),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                text: 'Staff Member: ',
                style: TextStyle(fontSize: r.getFontSize(12), color: const Color(0xFF6B7280)),
                children: [
                  TextSpan(
                    text: name?.isNotEmpty == true ? name! : 'Not Assigned',
                    style: TextStyle(fontStyle: FontStyle.italic, color: const Color(0xFF9CA3AF)),
                  ),
                ],
              ),
            ),
          ),
          InkWell(onTap: onEdit, child: Icon(Icons.edit, color: const Color(0xFF2563EB), size: r.getIconSize(18))),
        ],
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
                label: const Text('Shop Library'),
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
  const _DeliveryLocationCard({Key? key, required this.r, required this.onEdit}) : super(key: key);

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
          _kv('Site Name', '-'),
          _kv('Supervisor', '-'),
          _kv('Phone', '-'),
          _kv('Address', '-'),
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
  final VoidCallback onViewFromSite;
  final VoidCallback onDeleteAll;
  final bool hasOrders;
  const _YourOrdersSection({Key? key, required this.r, required this.onViewFromSite, required this.onDeleteAll, required this.hasOrders}) : super(key: key);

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
                    icon: const Icon(Icons.view_list),
                    label: const Text('View Orders from Site'),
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
                    label: const Text('Delete All SubItems'),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          if (!hasOrders)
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
            ),
        ],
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