// import 'package:intl/intl.dart';

// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/models/user_role.dart';
// import 'package:flutter/material.dart';

// import 'package:vertical_living/utils/toast_helper.dart';
// import '../../services/logistics/logistics_apis.dart';
// import 'logistic_form.dart';

// class LogisticsShipmentDetailPage extends StatefulWidget {
//   final String shipmentId;
//   final Organization organization;
//   final String projectId;
//   final String projectName;
//   final UserRole userRole;
//   final bool editOnOpen;

//   const LogisticsShipmentDetailPage({
//     Key? key,
//     required this.shipmentId,
//     required this.organization,
//     required this.projectId,
//     required this.projectName,
//     required this.userRole,
//     this.editOnOpen = false,
//   }) : super(key: key);

//   @override
//   State<LogisticsShipmentDetailPage> createState() =>
//       _LogisticsShipmentDetailPageState();
// }

// class _LogisticsShipmentDetailPageState
//     extends State<LogisticsShipmentDetailPage> {
//   bool _loading = true;
//   Map<String, dynamic>? _shipment;

//   bool get _canManage =>
//       widget.userRole == UserRole.owner ||
//           widget.userRole == UserRole.cto ||
//           widget.userRole == UserRole.staff;

//   @override
//   void initState() {
//     super.initState();
//     _fetchShipment().then((_) {
//       if (widget.editOnOpen && _canManage && _shipment != null) {
//         WidgetsBinding.instance.addPostFrameCallback((_) => _openEditForm());
//       }
//     });
//   }

//   Future<void> _fetchShipment() async {
//     setState(() => _loading = true);
//     final res = await LogisticsApiService.getSingleShipment(widget.shipmentId);
//     if (res.success && res.data != null) {
//       setState(() {
//         _shipment = res.data!['data'] ?? res.data!;
//         _loading = false;
//       });
//     } else {
//       setState(() => _loading = false);
//       ToastHelper.showError(res.message ?? 'Failed to load shipment');
//     }
//   }

//   Future<void> _syncAccounting() async {
//     if (_shipment == null) return;
//     setState(() => _loading = true);
//     final body = {
//       'shipmentNumber': _shipment!['shipmentNumber'],
//       // extend payload if backend requires more
//     };
//     final res = await LogisticsApiService.syncAccounting(
//       organizationId: widget.organization.id,
//       projectId: widget.projectId,
//       body: body,
//     );
//     if (res.success) {
//       ToastHelper.showSuccess('Synced to accounts: ${res.data?['transactionNumber'] ?? ''}');
//       await _fetchShipment();
//     } else {
//       setState(() => _loading = false);
//       ToastHelper.showError(res.message ?? 'Failed to sync');
//     }
//   }

//   void _openEditForm() async {
//     if (_shipment == null) return;
//     final updated = await Navigator.of(context).push<bool>(
//       MaterialPageRoute(
//         fullscreenDialog: true,
//         builder: (_) => LogisticsShipmentFormPage(
//           organization: widget.organization,
//           projectId: widget.projectId,
//           projectName: widget.projectName,
//           existing: _shipment,
//         ),
//       ),
//     );
//     if (updated == true) {
//       await _fetchShipment();
//       Navigator.of(context).pop(true); // notify parent to refresh list
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = MediaQuery.of(context).size;
//     final padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF9FAFB),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 0.5,
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () => Navigator.pop(context, false),
//           ),
//           title: Text(
//             _shipment != null
//                 ? 'Shipment: ${_shipment!['shipmentNumber']}'
//                 : 'Shipment',
//             style: const TextStyle(fontWeight: FontWeight.w700),
//           ),
//           actions: [
//             if (_canManage)
//               TextButton(
//                 onPressed: _loading ? null : _syncAccounting,
//                 child: const Text(
//                   'Send To Accounts Dept',
//                   style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
//                 ),
//               ),
//             if (_canManage)
//               IconButton(
//                 icon: const Icon(Icons.edit, color: Colors.blue),
//                 onPressed: _loading ? null : _openEditForm,
//               ),
//           ],
//         ),
//         body: _loading
//             ? const Center(child: CircularProgressIndicator())
//             : _shipment == null
//             ? const Center(child: Text('No data'))
//             : SingleChildScrollView(
//           padding: padding,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _sectionCard(
//                 title: 'Shipment Info',
//                 rows: [
//                   _infoRow(
//                     'Scheduled Date',
//                     _shipment!['scheduledDate'] != null
//                         ? DateFormat('dd-MM-yyyy – HH:mm')
//                         .format(DateTime.parse(
//                         _shipment!['scheduledDate']))
//                         : '-',
//                   ),
//                   _infoRow('Shipment Status',
//                       (_shipment!['status'] ?? '').toString()),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               _sectionCard(
//                 title: 'Vehicle Info',
//                 rows: [
//                   _infoRow(
//                       'Vehicle Number',
//                       _shipment!['vehicleDetails']
//                       ?['vehicleNumber'] ??
//                           '-'),
//                   _infoRow(
//                       'Vehicle Type',
//                       _shipment!['vehicleDetails']
//                       ?['vehicleType'] ??
//                           '-'),
//                   _infoRow(
//                       'Driver Name',
//                       _shipment!['vehicleDetails']?['driver']
//                       ?['name'] ??
//                           '-'),
//                   _infoRow(
//                       'Driver Phone',
//                       _shipment!['vehicleDetails']?['driver']
//                       ?['phone'] ??
//                           '-'),
//                   _infoRow(
//                       'Driver Charge',
//                       '₹ ${_shipment!['vehicleDetails']?['driverCharge'] ?? 0}'),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               _sectionCard(
//                 title: 'Origin & Destination',
//                 rows: [
//                   _infoRow(
//                       'Origin Address',
//                       _shipment!['origin']?['address'] ??
//                           '-'),
//                   _infoRow(
//                       'Origin Contact',
//                       _shipment!['origin']?['contactPerson'] ??
//                           '-'),
//                   _infoRow(
//                       'Origin Phone',
//                       _shipment!['origin']?['contactPhone'] ??
//                           '-'),
//                   _infoRow(
//                       'Destination Address',
//                       _shipment!['destination']?['address'] ??
//                           '-'),
//                   _infoRow(
//                       'Destination Contact',
//                       _shipment!['destination']?['contactPerson'] ??
//                           '-'),
//                   _infoRow(
//                       'Destination Phone',
//                       _shipment!['destination']?['contactPhone'] ??
//                           '-'),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               _sectionCard(
//                 title: 'Timing Schedule',
//                 rows: [
//                   _infoRow(
//                       'Actual Pickup Time',
//                       _shipment!['actualPickupTime'] != null
//                           ? _shipment!['actualPickupTime']
//                           : '-'),
//                   _infoRow(
//                       'Actual Delivery Time',
//                       _shipment!['actualDeliveryTime'] != null
//                           ? _shipment!['actualDeliveryTime']
//                           : '-'),
//                 ],
//               ),
//               const SizedBox(height: 10),
//               _sectionCard(
//                 title: 'Shipment Items',
//                 rows: (_shipment!['items'] as List)
//                     .map<Widget>((i) => Padding(
//                   padding:
//                   const EdgeInsets.symmetric(vertical: 2),
//                   child: Text(
//                       '- ${i['name']} x ${i['quantity']}'),
//                 ))
//                     .toList()
//                     .cast<Widget>(),
//               ),
//               const SizedBox(height: 10),
//               _sectionCard(
//                 title: 'Notes',
//                 rows: [
//                   Text(
//                     (_shipment!['notes'] ?? '').toString().isEmpty
//                         ? '-'
//                         : _shipment!['notes'],
//                     style: const TextStyle(fontSize: 13),
//                   )
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _sectionCard({required String title, required List<Widget> rows}) {
//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//       child: Padding(
//         padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(title,
//                 style: const TextStyle(
//                     fontWeight: FontWeight.w700, fontSize: 14)),
//             const SizedBox(height: 6),
//             const Divider(height: 1),
//             const SizedBox(height: 6),
//             ...rows,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _infoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 3),
//       child: Row(
//         children: [
//           Expanded(
//             flex: 2,
//             child: Text(
//               label,
//               style: const TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Color(0xFF6B7280)),
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             flex: 3,
//             child: Text(
//               value,
//               style: const TextStyle(fontSize: 13),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:flutter/material.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import '../../services/logistics/logistics_apis.dart';
import 'logistic_form.dart';

class LogisticsShipmentDetailPage extends StatefulWidget {
  final String shipmentId;
  final Organization organization;
  final String projectId;
  final String projectName;
  final UserRole userRole;
  final bool editOnOpen;

  const LogisticsShipmentDetailPage({
    Key? key,
    required this.shipmentId,
    required this.organization,
    required this.projectId,
    required this.projectName,
    required this.userRole,
    this.editOnOpen = false,
  }) : super(key: key);

  @override
  State<LogisticsShipmentDetailPage> createState() =>
      _LogisticsShipmentDetailPageState();
}

class _LogisticsShipmentDetailPageState
    extends State<LogisticsShipmentDetailPage> {
  bool _loading = true;
  Map<String, dynamic>? _shipment;

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
      widget.userRole == UserRole.cto ||
      widget.userRole == UserRole.staff;

  @override
  void initState() {
    super.initState();
    _fetchShipment().then((_) {
      if (widget.editOnOpen && _canManage && _shipment != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _openEditForm());
      }
    });
  }

  Future<void> _fetchShipment() async {
    setState(() => _loading = true);
    final res = await LogisticsApiService.getSingleShipment(widget.shipmentId);
    if (res.success && res.data != null) {
      setState(() {
        _shipment = res.data!['data'] ?? res.data!;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ToastHelper.showError(res.message ?? 'Failed to load shipment');
    }
  }

  Future<void> _syncAccounting() async {
    if (_shipment == null) return;
    setState(() => _loading = true);
    final body = {'shipmentNumber': _shipment!['shipmentNumber']};
    final res = await LogisticsApiService.syncAccounting(
      organizationId: widget.organization.id,
      projectId: widget.projectId,
      body: body,
    );
    if (res.success) {
      ToastHelper.showSuccess(
        'Synced to accounts: ${res.data?['transactionNumber'] ?? ''}',
      );
      await _fetchShipment();
    } else {
      setState(() => _loading = false);
      ToastHelper.showError(res.message ?? 'Failed to sync');
    }
  }

  void _openEditForm() async {
    if (_shipment == null) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => LogisticsShipmentFormPage(
          organization: widget.organization,
          projectId: widget.projectId,
          projectName: widget.projectName,
          existing: _shipment,
        ),
      ),
    );
    if (updated == true) {
      await _fetchShipment();
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : _shipment == null
          ? _buildEmpty()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatusBanner(),
                  const SizedBox(height: 14),
                  _sectionCard(
                    icon: Icons.info_outline,
                    title: 'Shipment Info',
                    rows: [
                      _infoRow(
                        'Scheduled Date',
                        _shipment!['scheduledDate'] != null
                            ? DateFormat('dd MMM yyyy – HH:mm').format(
                                DateTime.parse(_shipment!['scheduledDate']),
                              )
                            : '-',
                      ),
                      _infoRow(
                        'Status',
                        (_shipment!['status'] ?? '').toString(),
                        isStatus: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _sectionCard(
                    icon: Icons.local_shipping_outlined,
                    title: 'Vehicle Info',
                    rows: [
                      _infoRow(
                        'Vehicle Number',
                        _shipment!['vehicleDetails']?['vehicleNumber'] ?? '-',
                      ),
                      _infoRow(
                        'Vehicle Type',
                        _shipment!['vehicleDetails']?['vehicleType'] ?? '-',
                      ),
                      _infoRow(
                        'Driver Name',
                        _shipment!['vehicleDetails']?['driver']?['name'] ?? '-',
                      ),
                      _infoRow(
                        'Driver Phone',
                        _shipment!['vehicleDetails']?['driver']?['phone'] ??
                            '-',
                      ),
                      _infoRow(
                        'Driver Charge',
                        '₹ ${_shipment!['vehicleDetails']?['driverCharge'] ?? 0}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _sectionCard(
                    icon: Icons.route_outlined,
                    title: 'Origin & Destination',
                    rows: [
                      _infoRow(
                        'Origin Address',
                        _shipment!['origin']?['address'] ?? '-',
                      ),
                      _infoRow(
                        'Origin Contact',
                        _shipment!['origin']?['contactPerson'] ?? '-',
                      ),
                      _infoRow(
                        'Origin Phone',
                        _shipment!['origin']?['contactPhone'] ?? '-',
                      ),
                      _dividerRow(),
                      _infoRow(
                        'Destination Address',
                        _shipment!['destination']?['address'] ?? '-',
                      ),
                      _infoRow(
                        'Destination Contact',
                        _shipment!['destination']?['contactPerson'] ?? '-',
                      ),
                      _infoRow(
                        'Destination Phone',
                        _shipment!['destination']?['contactPhone'] ?? '-',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _sectionCard(
                    icon: Icons.access_time_outlined,
                    title: 'Timing Schedule',
                    rows: [
                      _infoRow(
                        'Actual Pickup',
                        _shipment!['actualPickupTime'] ?? '-',
                      ),
                      _infoRow(
                        'Actual Delivery',
                        _shipment!['actualDeliveryTime'] ?? '-',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildItemsCard(),
                  const SizedBox(height: 12),
                  _sectionCard(
                    icon: Icons.notes_outlined,
                    title: 'Notes',
                    rows: [
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          (_shipment!['notes'] ?? '').toString().isEmpty
                              ? 'No notes added'
                              : _shipment!['notes'],
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.textSecond,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context, false),
      ),
      // FIX: titleSpacing so title doesn't collide with leading/actions
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _shipment != null
                ? 'Shipment #${_shipment!['shipmentNumber']}'
                : 'Shipment Detail',
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15, // FIX: reduced from 16 to prevent overflow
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
                  'Shipment details',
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
          GestureDetector(
            onTap: _loading ? null : _syncAccounting,
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Text(
                  'Sync', // FIX: shortened label to prevent overflow
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        if (_canManage)
          IconButton(
            icon: ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.edit_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            onPressed: _loading ? null : _openEditForm,
          ),
      ],
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: const Icon(
              Icons.inbox_outlined,
              size: 56,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No shipment data found',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    final status = (_shipment!['status'] ?? '').toString();
    final number = (_shipment!['shipmentNumber'] ?? '').toString();

    Color color;
    IconData icon;
    String label;
    switch (status) {
      case 'completed':
        color = const Color(0xFF10B981);
        icon = Icons.check_circle_outline;
        label = 'Completed';
        break;
      case 'in-progress':
        color = const Color(0xFFF59E0B);
        icon = Icons.timelapse_outlined;
        label = 'In Progress';
        break;
      default:
        color = AppColors.textSecond;
        icon = Icons.hourglass_empty_outlined;
        label = 'Pending';
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  number.isEmpty ? 'No Number' : number.toUpperCase(),
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Shipment',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 13, color: color),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> rows,
  }) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(icon, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard() {
    final items = (_shipment!['items'] as List?) ?? [];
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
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
                    Icons.inventory_2_outlined,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Shipment Items',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${items.length} items',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                'No items added',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
              itemBuilder: (_, i) {
                final item = items[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item['name']?.toString() ?? '-',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.bgItem,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.borderColor.withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          '×${item['quantity']}',
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecond,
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

  Widget _infoRow(String label, String value, {bool isStatus = false}) {
    Color? valueColor;
    if (isStatus) {
      switch (value.toLowerCase()) {
        case 'completed':
          valueColor = const Color(0xFF10B981);
          break;
        case 'in-progress':
          valueColor = const Color(0xFFF59E0B);
          break;
        default:
          valueColor = AppColors.textSecond;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: isStatus ? FontWeight.w600 : FontWeight.w400,
                color: valueColor ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dividerRow() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 6),
    child: Divider(height: 1, color: Color(0xFFEEEEEE)),
  );
}
