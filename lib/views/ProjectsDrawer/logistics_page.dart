// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';

// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import '../../services/logistics/logistics_apis.dart';
// import 'logistic_form.dart';
// import 'logistic_shippment_detail.dart';

// class LogisticsShipmentsPage extends StatefulWidget {
//   final Organization organization;
//   final UserRole userRole;

//   const LogisticsShipmentsPage({
//     Key? key,
//     required this.organization,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<LogisticsShipmentsPage> createState() => _LogisticsShipmentsPageState();
// }

// class _LogisticsShipmentsPageState extends State<LogisticsShipmentsPage> {
//   bool _loading = true;
//   bool _filtersExpanded = true;

//   // projects for filter + create
//   List<Map<String, dynamic>> _projects = [];
//   String? _selectedProjectId;
//   bool _loadingProjects = true;

//   // shipments
//   List<Map<String, dynamic>> _shipments = [];

//   // filters
//   String? _status;
//   DateTime? _scheduledDate;

//   @override
//   void initState() {
//     super.initState();
//     _loadProjects().then((_) => _fetchShipments());
//   }

//   Future<void> _loadProjects() async {
//     if (!mounted) return;
//     setState(() => _loadingProjects = true);
//     final apiService = ApiService();
//     final res = await apiService.getProjects(widget.organization.id);

//     if (!mounted) return;

//     if (res.success && res.data != null) {
//       setState(() {
//         _projects = List<Map<String, dynamic>>.from(res.data!);
//         if (_projects.isNotEmpty) {
//           _selectedProjectId = _projects.first['_id']?.toString();
//         }
//         _loadingProjects = false;
//       });
//     } else {
//       setState(() => _loadingProjects = false);
//       ToastHelper.showError(res.message ?? 'Failed to load projects');
//     }
//   }

//   Future<void> _fetchShipments() async {
//     if (!mounted) return;
//     setState(() => _loading = true);

//     final res = await LogisticsApiService.getShipments(
//       organizationId: widget.organization.id,
//       status: _status,
//       scheduledDate: _scheduledDate != null
//           ? DateFormat('yyyy-MM-dd').format(_scheduledDate!)
//           : null,
//       projectId: _selectedProjectId,
//     );
//     if (!mounted) return;

//     if (res.success && res.data != null) {
//       setState(() {
//         _shipments = List<Map<String, dynamic>>.from(res.data!);
//         _loading = false;
//       });
//     } else {
//       setState(() => _loading = false);
//       ToastHelper.showError(res.message ?? 'Failed to load shipments');
//     }
//   }

//   Future<void> _pickScheduledDate() async {
//     final now = DateTime.now();
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _scheduledDate ?? now,
//       firstDate: DateTime(now.year - 1),
//       lastDate: DateTime(now.year + 2),
//     );
//     if (picked != null) {
//       if (!mounted) return;
//       setState(() => _scheduledDate = picked);
//       _fetchShipments();
//     }
//   }

//   void _clearFilters() {
//     setState(() {
//       _status = null;
//       _scheduledDate = null;
//       // keep selected project as is
//     });
//     _fetchShipments();
//   }

//   bool get _canManage =>
//       widget.userRole == UserRole.owner ||
//           widget.userRole == UserRole.cto ||
//           widget.userRole == UserRole.staff;

//   Future<void> _openCreateShipment(String? projectId) async {
//     if (projectId == null) {
//       ToastHelper.showError('Please select a project');
//       return;
//     }
//     final created = await Navigator.of(context).push<bool>(
//       MaterialPageRoute(
//         builder: (_) => LogisticsShipmentFormPage(
//           organization: widget.organization,
//           projectId: projectId,
//           projectName: 'Logistics',
//         ),
//       ),
//     );
//     if (created == true) {
//       _fetchShipments();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final isDark = theme.brightness == Brightness.dark;
//     const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor:
//         isDark ? const Color(0xFF111827) : const Color(0xFFF3F4F6),
//         appBar: AppBar(
//           backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
//           elevation: 0.5,
//           titleSpacing: 0,
//           title: Row(
//             children: const [
//               Icon(Icons.local_shipping, color: Color(0xFF2563EB)),
//               SizedBox(width: 8),
//               Text(
//                 'Logistics Department',
//                 style: TextStyle(fontWeight: FontWeight.w700),
//               ),
//             ],
//           ),
//           actions: [
//             if (_canManage)
//               Padding(
//                 padding: const EdgeInsets.only(right: 12.0),
//                 child: ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2563EB),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 10, vertical: 6),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(999),
//                     ),
//                   ),
//                   onPressed: _loadingProjects
//                       ? null
//                       : () => _openCreateShipment(_selectedProjectId),
//                   icon: const Icon(Icons.add, size: 18),
//                   label: const Text(
//                     'Add Shipment',
//                     style:
//                     TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         body: RefreshIndicator(
//           onRefresh: _fetchShipments,
//           child: ListView(
//             padding: padding,
//             children: [
//               _buildFiltersCard(),
//               const SizedBox(height: 12),
//               if (_loading)
//                 const Center(
//                   child: Padding(
//                     padding: EdgeInsets.only(top: 40),
//                     child: CircularProgressIndicator(),
//                   ),
//                 )
//               else if (_shipments.isEmpty)
//                 Padding(
//                   padding: const EdgeInsets.only(top: 40),
//                   child: Column(
//                     children: const [
//                       Icon(Icons.inbox_outlined,
//                           size: 40, color: Colors.grey),
//                       SizedBox(height: 8),
//                       Text('No shipments found'),
//                     ],
//                   ),
//                 )
//               else
//                 ..._shipments.map(_buildShipmentCard),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildFiltersCard() {
//     final labelStyle = TextStyle(
//       fontSize: 12,
//       fontWeight: FontWeight.w600,
//       color: Colors.grey.shade700,
//     );
//     return Card(
//       margin: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       elevation: 1,
//       child: Column(
//         children: [
//           InkWell(
//             borderRadius: BorderRadius.circular(16),
//             onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
//             child: Padding(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//               child: Row(
//                 children: [
//                   const Icon(Icons.filter_list, color: Color(0xFF2563EB)),
//                   const SizedBox(width: 8),
//                   const Text(
//                     'Filters',
//                     style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
//                   ),
//                   const Spacer(),
//                   if (_status != null || _scheduledDate != null)
//                     TextButton(
//                       onPressed: _clearFilters,
//                       child: const Text('Clear',
//                           style: TextStyle(fontSize: 12)),
//                     ),
//                   Icon(
//                     _filtersExpanded
//                         ? Icons.expand_less
//                         : Icons.expand_more,
//                     color: Colors.grey.shade600,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (_filtersExpanded) const Divider(height: 1),
//           if (_filtersExpanded)
//             Padding(
//               padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
//               child: Column(
//                 children: [
//                   // Status filter
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text('Status', style: labelStyle),
//                   ),
//                   const SizedBox(height: 4),
//                   DropdownButtonFormField<String>(
//                     value: _status,
//                     decoration: _inputDecoration(),
//                     icon:
//                     const Icon(Icons.keyboard_arrow_down_rounded),
//                     items: const [
//                       DropdownMenuItem(
//                         value: null,
//                         child: Text('All Status'),
//                       ),
//                       DropdownMenuItem(
//                           value: 'pending', child: Text('Pending')),
//                       DropdownMenuItem(
//                           value: 'in-progress',
//                           child: Text('In Progress')),
//                       DropdownMenuItem(
//                           value: 'completed',
//                           child: Text('Completed')),
//                     ],
//                     onChanged: (val) {
//                       setState(() => _status = val);
//                       _fetchShipments();
//                     },
//                   ),
//                   const SizedBox(height: 10),
//                   // Schedule date
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text('Schedule Date', style: labelStyle),
//                   ),
//                   const SizedBox(height: 4),
//                   InkWell(
//                     onTap: _pickScheduledDate,
//                     child: InputDecorator(
//                       decoration: _inputDecoration(),
//                       child: Row(
//                         children: [
//                           Text(
//                             _scheduledDate != null
//                                 ? DateFormat('dd-MM-yyyy')
//                                 .format(_scheduledDate!)
//                                 : 'dd-mm-yyyy',
//                             style: TextStyle(
//                               color: _scheduledDate == null
//                                   ? Colors.grey.shade500
//                                   : Colors.black,
//                               fontSize: 13,
//                             ),
//                           ),
//                           const Spacer(),
//                           const Icon(Icons.calendar_today_outlined,
//                               size: 18),
//                         ],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   // Project dropdown
//                   Align(
//                     alignment: Alignment.centerLeft,
//                     child: Text('Select Project', style: labelStyle),
//                   ),
//                   const SizedBox(height: 4),
//                   IgnorePointer(
//                     ignoring: _loadingProjects,
//                     child: DropdownButtonFormField<String>(
//                       value: _selectedProjectId,
//                       decoration: _inputDecoration(),
//                       isExpanded: true,
//                       icon:
//                       const Icon(Icons.keyboard_arrow_down_rounded),
//                       hint: const Text('All Projects',
//                           style: TextStyle(fontSize: 13)),
//                       items: [
//                         const DropdownMenuItem<String>(
//                           value: null,
//                           child: Text('All Projects'),
//                         ),
//                         ..._projects.map((p) {
//                           final id = p['_id']?.toString();
//                           final name =
//                           (p['name'] ?? p['projectName'] ?? 'Project')
//                               .toString();
//                           return DropdownMenuItem<String>(
//                             value: id,
//                             child: Text(
//                               name,
//                               overflow: TextOverflow.ellipsis,
//                               style: const TextStyle(fontSize: 13),
//                             ),
//                           );
//                         }),
//                       ],
//                       onChanged: (value) {
//                         setState(() {
//                           _selectedProjectId = value;
//                         });
//                         _fetchShipments();
//                       },
//                     ),
//                   ),
//                   if (_loadingProjects)
//                     const Padding(
//                       padding: EdgeInsets.only(top: 6),
//                       child: LinearProgressIndicator(minHeight: 2),
//                     ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   InputDecoration _inputDecoration() {
//     return InputDecoration(
//       contentPadding:
//       const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(10),
//       ),
//       isDense: true,
//     );
//   }

//   Widget _buildShipmentCard(Map<String, dynamic> s) {
//     final status = (s['status'] ?? '').toString();
//     final vehicle = (s['vehicleDetails']?['vehicleNumber'] ?? '').toString();
//     final vehicleType = (s['vehicleDetails']?['vehicleType'] ?? '').toString();
//     final number = (s['shipmentNumber'] ?? '').toString();
//     final origin = (s['origin']?['address'] ?? '-').toString();
//     final dest = (s['destination']?['address'] ?? '-').toString();

//     Color statusColor;
//     String statusLabel;
//     switch (status) {
//       case 'completed':
//         statusColor = const Color(0xFF16A34A);
//         statusLabel = 'Completed';
//         break;
//       case 'in-progress':
//         statusColor = const Color(0xFFF59E0B);
//         statusLabel = 'In Progress';
//         break;
//       default:
//         statusColor = const Color(0xFF6B7280);
//         statusLabel = 'Pending';
//     }

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//       elevation: 2,
//       clipBehavior: Clip.antiAlias,
//       child: InkWell(
//         onTap: () => _openShipmentDetail(s['_id'] as String),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [Color(0xFFFFFFFF), Color(0xFFF9FAFB)],
//             ),
//           ),
//           padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Top row: number + status + overflow actions
//               Row(
//                 children: [
//                   Container(
//                     padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFE5EDFF),
//                       borderRadius: BorderRadius.circular(999),
//                     ),
//                     child: Text(
//                       number.isEmpty ? 'No Number' : number.toUpperCase(),
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w800,
//                         fontSize: 12,
//                         letterSpacing: 0.4,
//                         color: Color(0xFF1D4ED8),
//                       ),
//                     ),
//                   ),
//                   const Spacer(),
//                   Container(
//                     padding:
//                     const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: statusColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(999),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           status == 'completed'
//                               ? Icons.check_circle
//                               : Icons.timelapse,
//                           size: 14,
//                           color: statusColor,
//                         ),
//                         const SizedBox(width: 4),
//                         Text(
//                           statusLabel,
//                           style: TextStyle(
//                             fontSize: 11,
//                             fontWeight: FontWeight.w600,
//                             color: statusColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 8),

//               // Middle: route + vehicle
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Vertical route visual
//                   Column(
//                     children: [
//                       Container(
//                         width: 10,
//                         height: 10,
//                         decoration: BoxDecoration(
//                           color: const Color(0xFF22C55E),
//                           borderRadius: BorderRadius.circular(999),
//                         ),
//                       ),
//                       Container(
//                         width: 2,
//                         height: 26,
//                         color: Colors.grey.shade300,
//                       ),
//                       Container(
//                         width: 10,
//                         height: 10,
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFEF4444),
//                           borderRadius: BorderRadius.circular(999),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Origin
//                         Text(
//                           origin.isEmpty ? 'Origin not set' : origin,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF111827),
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         Row(
//                           children: const [
//                             Icon(Icons.arrow_downward,
//                                 size: 12, color: Color(0xFF9CA3AF)),
//                             SizedBox(width: 4),
//                             Text(
//                               'to',
//                               style: TextStyle(
//                                   fontSize: 11, color: Color(0xFF9CA3AF)),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 2),
//                         // Destination
//                         Text(
//                           dest.isEmpty ? 'Destination not set' : dest,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                             color: Color(0xFF111827),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 8),

//               // Vehicle chip row
//               Row(
//                 children: [
//                   Icon(
//                     Icons.local_shipping,
//                     size: 16,
//                     color: Colors.grey.shade600,
//                   ),
//                   const SizedBox(width: 6),
//                   Expanded(
//                     child: Text(
//                       vehicle.isEmpty ? 'Vehicle not assigned' : vehicle,
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                       style: const TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: Color(0xFF4B5563),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 4),
//                   Container(
//                     padding:
//                     const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFFEF3C7),
//                       borderRadius: BorderRadius.circular(999),
//                     ),
//                     child: Text(
//                       vehicleType.isEmpty
//                           ? 'Vehicle'
//                           : vehicleType.toUpperCase(),
//                       style: const TextStyle(
//                         fontSize: 10,
//                         fontWeight: FontWeight.w700,
//                         color: Color(0xFF92400E),
//                         letterSpacing: 0.4,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 10),

//               // Bottom actions
//               Row(
//                 children: [
//                   TextButton.icon(
//                     onPressed: () => _openShipmentDetail(s['_id'] as String),
//                     icon:
//                     const Icon(Icons.visibility_outlined, size: 16),
//                     label: const Text(
//                       'View details',
//                       style: TextStyle(fontSize: 12),
//                     ),
//                     style: TextButton.styleFrom(
//                       foregroundColor: const Color(0xFF2563EB),
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 8, vertical: 4),
//                     ),
//                   ),
//                   const Spacer(),
//                   if (_canManage) ...[
//                     IconButton(
//                       tooltip: 'Edit',
//                       icon: const Icon(Icons.edit,
//                           size: 18, color: Color(0xFF2563EB)),
//                       onPressed: () => _openShipmentDetail(
//                           s['_id'] as String,
//                           edit: true),
//                     ),
//                     IconButton(
//                       tooltip: 'Delete',
//                       icon: const Icon(Icons.delete_outline,
//                           size: 18, color: Color(0xFFDC2626)),
//                       onPressed: () =>
//                           _confirmDeleteShipment(s['_id'] as String),
//                     ),
//                   ],
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   void _openShipmentDetail(String shipmentId, {bool edit = false}) async {
//     final refreshed = await Navigator.of(context).push<bool>(
//       MaterialPageRoute(
//         builder: (_) => LogisticsShipmentDetailPage(
//           shipmentId: shipmentId,
//           organization: widget.organization,
//           projectId: _selectedProjectId ?? '',
//           projectName: 'Logistics',
//           userRole: widget.userRole,
//           editOnOpen: edit,
//         ),
//       ),
//     );
//     if (refreshed == true) _fetchShipments();
//   }

//   Future<void> _confirmDeleteShipment(String id) async {
//     final ok = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Delete Shipment'),
//         content: const Text(
//             'Are you sure you want to delete this shipment?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child: const Text('Delete',
//                 style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//     if (ok == true) {
//       final res = await LogisticsApiService.deleteShipment(
//         organizationId: widget.organization.id,
//         shipmentId: id,
//       );
//       if (res.success) {
//         ToastHelper.showSuccess('Shipment deleted');
//         _fetchShipments();
//       } else {
//         ToastHelper.showError(res.message ?? 'Failed to delete');
//       }
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import '../../services/logistics/logistics_apis.dart';
import 'logistic_form.dart';
import 'logistic_shippment_detail.dart';

class LogisticsShipmentsPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const LogisticsShipmentsPage({
    Key? key,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<LogisticsShipmentsPage> createState() => _LogisticsShipmentsPageState();
}

class _LogisticsShipmentsPageState extends State<LogisticsShipmentsPage> {
  bool _loading = true;
  bool _filtersExpanded = true;

  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  bool _loadingProjects = true;

  List<Map<String, dynamic>> _shipments = [];

  String? _status;
  DateTime? _scheduledDate;

  @override
  void initState() {
    super.initState();
    _loadProjects().then((_) => _fetchShipments());
  }

  Future<void> _loadProjects() async {
    if (!mounted) return;
    setState(() => _loadingProjects = true);
    final apiService = ApiService();
    final res = await apiService.getProjects(widget.organization.id);
    if (!mounted) return;
    if (res.success && res.data != null) {
      setState(() {
        _projects = List<Map<String, dynamic>>.from(res.data!);
        if (_projects.isNotEmpty) {
          _selectedProjectId = _projects.first['_id']?.toString();
        }
        _loadingProjects = false;
      });
    } else {
      setState(() => _loadingProjects = false);
      ToastHelper.showError(res.message ?? 'Failed to load projects');
    }
  }

  Future<void> _fetchShipments() async {
    if (!mounted) return;
    setState(() => _loading = true);
    final res = await LogisticsApiService.getShipments(
      organizationId: widget.organization.id,
      status: _status,
      scheduledDate: _scheduledDate != null
          ? DateFormat('yyyy-MM-dd').format(_scheduledDate!)
          : null,
      projectId: _selectedProjectId,
    );
    if (!mounted) return;
    if (res.success && res.data != null) {
      setState(() {
        _shipments = List<Map<String, dynamic>>.from(res.data!);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ToastHelper.showError(res.message ?? 'Failed to load shipments');
    }
  }

  Future<void> _pickScheduledDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _scheduledDate = picked);
      _fetchShipments();
    }
  }

  void _clearFilters() {
    setState(() {
      _status = null;
      _scheduledDate = null;
    });
    _fetchShipments();
  }

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
      widget.userRole == UserRole.cto ||
      widget.userRole == UserRole.staff;

  Future<void> _openCreateShipment(String? projectId) async {
    if (projectId == null) {
      ToastHelper.showError('Please select a project');
      return;
    }
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LogisticsShipmentFormPage(
          organization: widget.organization,
          projectId: projectId,
          projectName: 'Logistics',
        ),
      ),
    );
    if (created == true) _fetchShipments();
  }

  void _openShipmentDetail(String shipmentId, {bool edit = false}) async {
    final refreshed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LogisticsShipmentDetailPage(
          shipmentId: shipmentId,
          organization: widget.organization,
          projectId: _selectedProjectId ?? '',
          projectName: 'Logistics',
          userRole: widget.userRole,
          editOnOpen: edit,
        ),
      ),
    );
    if (refreshed == true) _fetchShipments();
  }

  Future<void> _confirmDeleteShipment(String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete Shipment',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this shipment?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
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
    );
    if (ok == true) {
      final res = await LogisticsApiService.deleteShipment(
        organizationId: widget.organization.id,
        shipmentId: id,
      );
      if (res.success) {
        ToastHelper.showSuccess('Shipment deleted');
        _fetchShipments();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to delete');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(),
        body: RefreshIndicator(
          color: AppColors.accentBlue,
          onRefresh: _fetchShipments,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFiltersCard(),
              const SizedBox(height: 14),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(top: 40),
                    child: CircularProgressIndicator(
                      color: AppColors.accentBlue,
                    ),
                  ),
                )
              else if (_shipments.isEmpty)
                _buildEmpty()
              else
                ..._shipments.map(_buildShipmentCard),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      titleSpacing: 0, // FIX: prevent title/leading collision
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Logistics', // FIX: shortened — 'Logistics Department' overflows with action button
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis, // FIX: added
          ),
          Row(
            mainAxisSize: MainAxisSize.min, // FIX: constrain row width
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Text(
                  'Track and manage shipments',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        if (_canManage)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _loadingProjects
                  ? null
                  : () => _openCreateShipment(_selectedProjectId),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12, // FIX: reduced from 14 to save space
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Add', // FIX: shortened from 'Add Shipment'
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Center(
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.local_shipping_outlined,
                size: 52,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No shipments found',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Try changing filters or add a new shipment',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersCard() {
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
      child: Column(
        children: [
          // Filter header
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.filter_list,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  if (_status != null || _scheduledDate != null)
                    GestureDetector(
                      onTap: _clearFilters,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Clear',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 8),
                  Icon(
                    _filtersExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textSecond,
                  ),
                ],
              ),
            ),
          ),
          if (_filtersExpanded) ...[
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                children: [
                  // Status filter
                  _filterLabel('Status'),
                  const SizedBox(height: 6),
                  _styledDropdown<String>(
                    value: _status,
                    hint: 'All Status',
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All Status')),
                      DropdownMenuItem(
                        value: 'pending',
                        child: Text('Pending'),
                      ),
                      DropdownMenuItem(
                        value: 'in-progress',
                        child: Text('In Progress'),
                      ),
                      DropdownMenuItem(
                        value: 'completed',
                        child: Text('Completed'),
                      ),
                    ],
                    onChanged: (val) {
                      setState(() => _status = val);
                      _fetchShipments();
                    },
                  ),
                  const SizedBox(height: 12),

                  // Schedule date
                  _filterLabel('Schedule Date'),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _pickScheduledDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.calendar_today_outlined,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _scheduledDate != null
                                ? DateFormat(
                                    'dd MMM yyyy',
                                  ).format(_scheduledDate!)
                                : 'Select date',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: _scheduledDate == null
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Project dropdown
                  _filterLabel('Select Project'),
                  const SizedBox(height: 6),
                  IgnorePointer(
                    ignoring: _loadingProjects,
                    child: _styledDropdown<String>(
                      value: _selectedProjectId,
                      hint: 'All Projects',
                      items: [
                        const DropdownMenuItem<String>(
                          value: null,
                          child: Text('All Projects'),
                        ),
                        ..._projects.map((p) {
                          final id = p['_id']?.toString();
                          final name =
                              (p['name'] ?? p['projectName'] ?? 'Project')
                                  .toString();
                          return DropdownMenuItem<String>(
                            value: id,
                            child: Text(
                              name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                              ),
                            ),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedProjectId = value);
                        _fetchShipments();
                      },
                    ),
                  ),
                  if (_loadingProjects)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: const LinearProgressIndicator(
                          minHeight: 3,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filterLabel(String text) => Align(
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.4,
      ),
    ),
  );

  Widget _styledDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          dropdownColor: AppColors.bgCard,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildShipmentCard(Map<String, dynamic> s) {
    final status = (s['status'] ?? '').toString();
    final vehicle = (s['vehicleDetails']?['vehicleNumber'] ?? '').toString();
    final vehicleType = (s['vehicleDetails']?['vehicleType'] ?? '').toString();
    final number = (s['shipmentNumber'] ?? '').toString();
    final origin = (s['origin']?['address'] ?? '-').toString();
    final dest = (s['destination']?['address'] ?? '-').toString();

    Color statusColor;
    String statusLabel;
    IconData statusIcon;
    switch (status) {
      case 'completed':
        statusColor = const Color(0xFF10B981);
        statusLabel = 'Completed';
        statusIcon = Icons.check_circle_outline;
        break;
      case 'in-progress':
        statusColor = const Color(0xFFF59E0B);
        statusLabel = 'In Progress';
        statusIcon = Icons.timelapse_outlined;
        break;
      default:
        statusColor = AppColors.textSecond;
        statusLabel = 'Pending';
        statusIcon = Icons.hourglass_empty_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openShipmentDetail(s['_id'] as String),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top: shipment number + status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        number.isEmpty ? 'No Number' : number.toUpperCase(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          letterSpacing: 0.4,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(statusIcon, size: 12, color: statusColor),
                          const SizedBox(width: 4),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Route visual
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dot-line-dot
                    Column(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 24,
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            origin.isEmpty ? 'Origin not set' : origin,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            dest.isEmpty ? 'Destination not set' : dest,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Vehicle row
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      size: 15,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        vehicle.isEmpty ? 'Vehicle not assigned' : vehicle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 12,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                    if (vehicleType.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          vehicleType.toUpperCase(),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 8),

                // Bottom actions
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _openShipmentDetail(s['_id'] as String),
                      child: Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.visibility_outlined,
                              size: 15,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 5),
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Text(
                              'View Details',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (_canManage) ...[
                      GestureDetector(
                        onTap: () =>
                            _openShipmentDetail(s['_id'] as String, edit: true),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.edit_outlined,
                            size: 15,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _confirmDeleteShipment(s['_id'] as String),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            size: 15,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
