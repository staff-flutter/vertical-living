import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import '../../services/logistics/logistics_apis.dart';

class LogisticsShipmentFormPage extends StatefulWidget {
  final Organization organization;
  final String projectId;
  final String projectName;
  final Map<String, dynamic>? existing; // if not null, editing

  const LogisticsShipmentFormPage({
    Key? key,
    required this.organization,
    required this.projectId,
    required this.projectName,
    this.existing,
  }) : super(key: key);

  @override
  State<LogisticsShipmentFormPage> createState() =>
      _LogisticsShipmentFormPageState();
}

class _LogisticsShipmentFormPageState extends State<LogisticsShipmentFormPage> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  // fields
  String _status = 'pending';
  DateTime? _scheduledDate;

  // vehicle
  final _vehicleNumberCtrl = TextEditingController();
  String _vehicleType = 'truck';
  final _driverNameCtrl = TextEditingController();
  final _driverPhoneCtrl = TextEditingController();
  final _driverLicenseCtrl = TextEditingController();
  final _driverUpiCtrl = TextEditingController();
  final _driverChargeCtrl = TextEditingController(text: '0');

  // origin/destination
  final _originAddrCtrl = TextEditingController();
  final _originContactCtrl = TextEditingController();
  final _originPhoneCtrl = TextEditingController();
  final _destAddrCtrl = TextEditingController();
  final _destContactCtrl = TextEditingController();
  final _destPhoneCtrl = TextEditingController();

  // timing
  DateTime? _actualPickupTime;
  DateTime? _actualDeliveryTime;

  // notes
  final _notesCtrl = TextEditingController();

  // dynamic shipment items
  final List<TextEditingController> _itemNameCtrls = [];
  final List<TextEditingController> _itemQtyCtrls = [];
  final List<Map<String, dynamic>> _savedItems = [];

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _loadExisting();
    } else {
      _addItemRow();
    }
  }

  void _loadExisting() {
    final s = widget.existing!;
    _status = (s['status'] ?? 'pending').toString();
    if (s['scheduledDate'] != null) {
      _scheduledDate = DateTime.tryParse(s['scheduledDate']);
    }

    final v = s['vehicleDetails'] ?? {};
    _vehicleNumberCtrl.text = v['vehicleNumber'] ?? '';
    _vehicleType = v['vehicleType'] ?? 'truck';
    _driverNameCtrl.text = v['driver']?['name'] ?? '';
    _driverPhoneCtrl.text = v['driver']?['phone'] ?? '';
    _driverLicenseCtrl.text = v['driver']?['licenseNumber'] ?? '';
    _driverUpiCtrl.text = v['driverUpiId'] ?? '';
    _driverChargeCtrl.text = (v['driverCharge'] ?? 0).toString();

    final o = s['origin'] ?? {};
    _originAddrCtrl.text = o['address'] ?? '';
    _originContactCtrl.text = o['contactPerson'] ?? '';
    _originPhoneCtrl.text = o['contactPhone'] ?? '';

    final d = s['destination'] ?? {};
    _destAddrCtrl.text = d['address'] ?? '';
    _destContactCtrl.text = d['contactPerson'] ?? '';
    _destPhoneCtrl.text = d['contactPhone'] ?? '';

    _notesCtrl.text = s['notes'] ?? '';

    final items = (s['items'] as List?) ?? [];
    if (items.isNotEmpty) {
      _savedItems.addAll(items.map((i) => {
        'name': i['name'] ?? '',
        'quantity': i['quantity'] ?? 0,
      }));
    }
    // one empty row for adding more
    _addItemRow();
  }

  @override
  void dispose() {
    _vehicleNumberCtrl.dispose();
    _driverNameCtrl.dispose();
    _driverPhoneCtrl.dispose();
    _driverLicenseCtrl.dispose();
    _driverUpiCtrl.dispose();
    _driverChargeCtrl.dispose();
    _originAddrCtrl.dispose();
    _originContactCtrl.dispose();
    _originPhoneCtrl.dispose();
    _destAddrCtrl.dispose();
    _destContactCtrl.dispose();
    _destPhoneCtrl.dispose();
    _notesCtrl.dispose();
    for (final c in _itemNameCtrls) c.dispose();
    for (final c in _itemQtyCtrls) c.dispose();
    super.dispose();
  }

  void _addItemRow() {
    setState(() {
      _itemNameCtrls.add(TextEditingController());
      _itemQtyCtrls.add(TextEditingController(text: '0'));
    });
  }

  void _removeItemRow(int index) {
    setState(() {
      _itemNameCtrls[index].dispose();
      _itemQtyCtrls[index].dispose();
      _itemNameCtrls.removeAt(index);
      _itemQtyCtrls.removeAt(index);
      if (_itemNameCtrls.isEmpty) {
        _addItemRow();
      }
    });
  }

  void _saveItemRow(int index) {
    final name = _itemNameCtrls[index].text.trim();
    final qty = int.tryParse(_itemQtyCtrls[index].text.trim()) ?? 0;
    if (name.isEmpty) {
      ToastHelper.showError('Enter item name');
      return;
    }
    setState(() {
      _savedItems.add({'name': name, 'quantity': qty});
      _removeItemRow(index);
    });
  }

  Future<void> _pickDateTime(
      void Function(DateTime) setter, DateTime? current) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: current != null
          ? TimeOfDay.fromDateTime(current)
          : const TimeOfDay(hour: 9, minute: 0),
    );
    if (time == null) return;
    setter(DateTime(date.year, date.month, date.day, time.hour, time.minute));
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // extra checks
    if (_vehicleNumberCtrl.text.trim().isEmpty) {
      ToastHelper.showError('Vehicle number is required');
      return;
    }
    if (_savedItems.isEmpty) {
      ToastHelper.showError('Add at least one shipment item');
      return;
    }

    setState(() => _saving = true);

    final body = {
      'status': _status,
      'scheduledDate': _scheduledDate?.toIso8601String() ?? '',
      'origin': {
        'address': _originAddrCtrl.text.trim(),
        'contactPerson': _originContactCtrl.text.trim(),
        'contactPhone': _originPhoneCtrl.text.trim(),
      },
      'destination': {
        'address': _destAddrCtrl.text.trim(),
        'contactPerson': _destContactCtrl.text.trim(),
        'contactPhone': _destPhoneCtrl.text.trim(),
      },
      'vehicleDetails': {
        'vehicleNumber': _vehicleNumberCtrl.text.trim(),
        'vehicleType': _vehicleType,
        'driver': {
          'name': _driverNameCtrl.text.trim(),
          'phone': _driverPhoneCtrl.text.trim(),
          'licenseNumber': _driverLicenseCtrl.text.trim(),
        },
        'driverCharge': int.tryParse(_driverChargeCtrl.text.trim()) ?? 0,
        'driverUpiId': _driverUpiCtrl.text.trim(),
      },
      'actualPickupTime': _actualPickupTime?.toIso8601String() ?? '',
      'actualDeliveryTime': _actualDeliveryTime?.toIso8601String() ?? '',
      'notes': _notesCtrl.text.trim(),
      'items': _savedItems,
    };

    final isEdit = widget.existing != null;

    final res = isEdit
        ? await LogisticsApiService.updateShipment(
      projectId: widget.projectId,
      organizationId: widget.organization.id,
      shipmentId: widget.existing!['_id'],
      body: body,
    )
        : await LogisticsApiService.createShipment(
      projectId: widget.projectId,
      organizationId: widget.organization.id,
      projectName: widget.projectName,
      body: body,
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (res.success) {
      ToastHelper.showSuccess(
          isEdit ? 'Shipment updated' : 'Shipment created');
      Navigator.pop(context, true);
    } else {
      ToastHelper.showError(res.message ?? 'Failed to save shipment');
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String label, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );

    const sectionTitleStyle = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: 15,
    );

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFB),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          title: Text(
            widget.existing != null ? 'Edit Shipment' : 'Create Shipment',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Shipment Info', style: sectionTitleStyle),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: deco('Status'),
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(
                        value: 'in-progress', child: Text('In Progress')),
                    DropdownMenuItem(
                        value: 'completed', child: Text('Completed')),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'pending'),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () =>
                      _pickDateTime((d) => _scheduledDate = d, _scheduledDate),
                  child: InputDecorator(
                    decoration:
                    deco('Scheduled Date', hint: 'dd-mm-yyyy --:--'),
                    child: Text(
                      _scheduledDate != null
                          ? DateFormat('dd-MM-yyyy – HH:mm')
                          .format(_scheduledDate!)
                          : 'dd-mm-yyyy --:--',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _scheduledDate == null
                            ? Colors.grey.shade500
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Vehicle Info', style: sectionTitleStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _vehicleNumberCtrl,
                  decoration:
                  deco('Vehicle Number', hint: 'e.g. TN-09 AB 1234'),
                  validator: (v) =>
                  (v == null || v.trim().isEmpty)
                      ? 'Vehicle number is required'
                      : null,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _vehicleType,
                  decoration: deco('Vehicle Type'),
                  items: const [
                    DropdownMenuItem(value: 'truck', child: Text('Truck')),
                    DropdownMenuItem(value: 'van', child: Text('Van')),
                    DropdownMenuItem(value: 'car', child: Text('Car')),
                    DropdownMenuItem(value: 'tempo', child: Text('Tempo')),
                    DropdownMenuItem(value: 'bike', child: Text('Bike')),
                    DropdownMenuItem(
                        value: 'container', child: Text('Container')),
                  ],
                  onChanged: (v) =>
                      setState(() => _vehicleType = v ?? 'truck'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _driverNameCtrl,
                  decoration:
                  deco('Driver Name', hint: 'Driver full name'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _driverPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: deco('Driver Phone',
                      hint: '10-digit phone number'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _driverLicenseCtrl,
                  decoration: deco('License Number',
                      hint: 'Vehicle license number'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _driverUpiCtrl,
                  decoration:
                  deco('Driver UPI ID', hint: 'optional UPI ID'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _driverChargeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: deco('Driver Charge', hint: '0'),
                ),
                const SizedBox(height: 16),

                const Text('Origin & Destination', style: sectionTitleStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _originAddrCtrl,
                  decoration:
                  deco('Origin Address', hint: 'Pickup address'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _originContactCtrl,
                  decoration:
                  deco('Origin Contact Person', hint: 'Name'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _originPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: deco('Origin Contact Phone',
                      hint: 'Phone number'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _destAddrCtrl,
                  decoration: deco('Destination Address',
                      hint: 'Delivery address'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _destContactCtrl,
                  decoration: deco('Destination Contact Person',
                      hint: 'Name'),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _destPhoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: deco('Destination Contact Phone',
                      hint: 'Phone number'),
                ),
                const SizedBox(height: 16),

                const Text('Timing Schedule', style: sectionTitleStyle),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _pickDateTime(
                          (d) => _actualPickupTime = d, _actualPickupTime),
                  child: InputDecorator(
                    decoration: deco('Actual Pickup Time',
                        hint: 'dd-mm-yyyy --:--'),
                    child: Text(
                      _actualPickupTime != null
                          ? DateFormat('dd-MM-yyyy – HH:mm')
                          .format(_actualPickupTime!)
                          : 'dd-mm-yyyy --:--',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _actualPickupTime == null
                            ? Colors.grey.shade500
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _pickDateTime(
                          (d) => _actualDeliveryTime = d, _actualDeliveryTime),
                  child: InputDecorator(
                    decoration: deco('Actual Delivery Time',
                        hint: 'dd-mm-yyyy --:--'),
                    child: Text(
                      _actualDeliveryTime != null
                          ? DateFormat('dd-MM-yyyy – HH:mm')
                          .format(_actualDeliveryTime!)
                          : 'dd-mm-yyyy --:--',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _actualDeliveryTime == null
                            ? Colors.grey.shade500
                            : Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Notes', style: sectionTitleStyle),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notesCtrl,
                  decoration: deco('Notes',
                      hint: 'Any special instructions'),
                  minLines: 3,
                  maxLines: 5,
                ),
                const SizedBox(height: 16),

                const Text('Shipment Items', style: sectionTitleStyle),
                const SizedBox(height: 8),

                if (_savedItems.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _savedItems
                        .map(
                          (i) => Padding(
                        padding:
                        const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '- ${i['name']} x ${i['quantity']}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    )
                        .toList(),
                  )
                else
                  const Text(
                    'No items saved yet',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                const SizedBox(height: 8),

                ..._itemNameCtrls.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final nameCtrl = entry.value;
                  final qtyCtrl = _itemQtyCtrls[idx];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: nameCtrl,
                            decoration: deco('Item Name',
                                hint: 'e.g. Wooden Pallets'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: deco('Qty', hint: '0'),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Save item',
                          icon: const Icon(Icons.check_circle,
                              color: Colors.green),
                          onPressed: () => _saveItemRow(idx),
                        ),
                        IconButton(
                          tooltip: 'Delete row',
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _removeItemRow(idx),
                        ),
                      ],
                    ),
                  );
                }),

                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _addItemRow,
                    icon: const Icon(Icons.add),
                    label: const Text(
                      'Add Item',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _saving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  widget.existing != null ? 'Update' : 'Create',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
