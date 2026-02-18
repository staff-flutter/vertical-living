import 'package:intl/intl.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:flutter/material.dart';

import 'package:vertical_living/utils/toast_helper.dart';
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
    final body = {
      'shipmentNumber': _shipment!['shipmentNumber'],
      // extend payload if backend requires more
    };
    final res = await LogisticsApiService.syncAccounting(
      organizationId: widget.organization.id,
      projectId: widget.projectId,
      body: body,
    );
    if (res.success) {
      ToastHelper.showSuccess('Synced to accounts: ${res.data?['transactionNumber'] ?? ''}');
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
      Navigator.of(context).pop(true); // notify parent to refresh list
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = MediaQuery.of(context).size;
    final padding = EdgeInsets.symmetric(horizontal: 16, vertical: 12);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, false),
          ),
          title: Text(
            _shipment != null
                ? 'Shipment: ${_shipment!['shipmentNumber']}'
                : 'Shipment',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          actions: [
            if (_canManage)
              TextButton(
                onPressed: _loading ? null : _syncAccounting,
                child: const Text(
                  'Send To Accounts Dept',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            if (_canManage)
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue),
                onPressed: _loading ? null : _openEditForm,
              ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _shipment == null
            ? const Center(child: Text('No data'))
            : SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionCard(
                title: 'Shipment Info',
                rows: [
                  _infoRow(
                    'Scheduled Date',
                    _shipment!['scheduledDate'] != null
                        ? DateFormat('dd-MM-yyyy – HH:mm')
                        .format(DateTime.parse(
                        _shipment!['scheduledDate']))
                        : '-',
                  ),
                  _infoRow('Shipment Status',
                      (_shipment!['status'] ?? '').toString()),
                ],
              ),
              const SizedBox(height: 10),
              _sectionCard(
                title: 'Vehicle Info',
                rows: [
                  _infoRow(
                      'Vehicle Number',
                      _shipment!['vehicleDetails']
                      ?['vehicleNumber'] ??
                          '-'),
                  _infoRow(
                      'Vehicle Type',
                      _shipment!['vehicleDetails']
                      ?['vehicleType'] ??
                          '-'),
                  _infoRow(
                      'Driver Name',
                      _shipment!['vehicleDetails']?['driver']
                      ?['name'] ??
                          '-'),
                  _infoRow(
                      'Driver Phone',
                      _shipment!['vehicleDetails']?['driver']
                      ?['phone'] ??
                          '-'),
                  _infoRow(
                      'Driver Charge',
                      '₹ ${_shipment!['vehicleDetails']?['driverCharge'] ?? 0}'),
                ],
              ),
              const SizedBox(height: 10),
              _sectionCard(
                title: 'Origin & Destination',
                rows: [
                  _infoRow(
                      'Origin Address',
                      _shipment!['origin']?['address'] ??
                          '-'),
                  _infoRow(
                      'Origin Contact',
                      _shipment!['origin']?['contactPerson'] ??
                          '-'),
                  _infoRow(
                      'Origin Phone',
                      _shipment!['origin']?['contactPhone'] ??
                          '-'),
                  _infoRow(
                      'Destination Address',
                      _shipment!['destination']?['address'] ??
                          '-'),
                  _infoRow(
                      'Destination Contact',
                      _shipment!['destination']?['contactPerson'] ??
                          '-'),
                  _infoRow(
                      'Destination Phone',
                      _shipment!['destination']?['contactPhone'] ??
                          '-'),
                ],
              ),
              const SizedBox(height: 10),
              _sectionCard(
                title: 'Timing Schedule',
                rows: [
                  _infoRow(
                      'Actual Pickup Time',
                      _shipment!['actualPickupTime'] != null
                          ? _shipment!['actualPickupTime']
                          : '-'),
                  _infoRow(
                      'Actual Delivery Time',
                      _shipment!['actualDeliveryTime'] != null
                          ? _shipment!['actualDeliveryTime']
                          : '-'),
                ],
              ),
              const SizedBox(height: 10),
              _sectionCard(
                title: 'Shipment Items',
                rows: (_shipment!['items'] as List)
                    .map<Widget>((i) => Padding(
                  padding:
                  const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                      '- ${i['name']} x ${i['quantity']}'),
                ))
                    .toList()
                    .cast<Widget>(),
              ),
              const SizedBox(height: 10),
              _sectionCard(
                title: 'Notes',
                rows: [
                  Text(
                    (_shipment!['notes'] ?? '').toString().isEmpty
                        ? '-'
                        : _shipment!['notes'],
                    style: const TextStyle(fontSize: 13),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> rows}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w700, fontSize: 14)),
            const SizedBox(height: 6),
            const Divider(height: 1),
            const SizedBox(height: 6),
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
