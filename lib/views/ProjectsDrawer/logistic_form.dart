// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import 'package:vertical_living/models/organization.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// import '../../services/logistics/logistics_apis.dart';

// class LogisticsShipmentFormPage extends StatefulWidget {
//   final Organization organization;
//   final String projectId;
//   final String projectName;
//   final Map<String, dynamic>? existing; // if not null, editing

//   const LogisticsShipmentFormPage({
//     Key? key,
//     required this.organization,
//     required this.projectId,
//     required this.projectName,
//     this.existing,
//   }) : super(key: key);

//   @override
//   State<LogisticsShipmentFormPage> createState() =>
//       _LogisticsShipmentFormPageState();
// }

// class _LogisticsShipmentFormPageState extends State<LogisticsShipmentFormPage> {
//   final _formKey = GlobalKey<FormState>();
//   bool _saving = false;

//   // fields
//   String _status = 'pending';
//   DateTime? _scheduledDate;

//   // vehicle
//   final _vehicleNumberCtrl = TextEditingController();
//   String _vehicleType = 'truck';
//   final _driverNameCtrl = TextEditingController();
//   final _driverPhoneCtrl = TextEditingController();
//   final _driverLicenseCtrl = TextEditingController();
//   final _driverUpiCtrl = TextEditingController();
//   final _driverChargeCtrl = TextEditingController(text: '0');

//   // origin/destination
//   final _originAddrCtrl = TextEditingController();
//   final _originContactCtrl = TextEditingController();
//   final _originPhoneCtrl = TextEditingController();
//   final _destAddrCtrl = TextEditingController();
//   final _destContactCtrl = TextEditingController();
//   final _destPhoneCtrl = TextEditingController();

//   // timing
//   DateTime? _actualPickupTime;
//   DateTime? _actualDeliveryTime;

//   // notes
//   final _notesCtrl = TextEditingController();

//   // dynamic shipment items
//   final List<TextEditingController> _itemNameCtrls = [];
//   final List<TextEditingController> _itemQtyCtrls = [];
//   final List<Map<String, dynamic>> _savedItems = [];

//   @override
//   void initState() {
//     super.initState();
//     if (widget.existing != null) {
//       _loadExisting();
//     } else {
//       _addItemRow();
//     }
//   }

//   void _loadExisting() {
//     final s = widget.existing!;
//     _status = (s['status'] ?? 'pending').toString();
//     if (s['scheduledDate'] != null) {
//       _scheduledDate = DateTime.tryParse(s['scheduledDate']);
//     }

//     final v = s['vehicleDetails'] ?? {};
//     _vehicleNumberCtrl.text = v['vehicleNumber'] ?? '';
//     _vehicleType = v['vehicleType'] ?? 'truck';
//     _driverNameCtrl.text = v['driver']?['name'] ?? '';
//     _driverPhoneCtrl.text = v['driver']?['phone'] ?? '';
//     _driverLicenseCtrl.text = v['driver']?['licenseNumber'] ?? '';
//     _driverUpiCtrl.text = v['driverUpiId'] ?? '';
//     _driverChargeCtrl.text = (v['driverCharge'] ?? 0).toString();

//     final o = s['origin'] ?? {};
//     _originAddrCtrl.text = o['address'] ?? '';
//     _originContactCtrl.text = o['contactPerson'] ?? '';
//     _originPhoneCtrl.text = o['contactPhone'] ?? '';

//     final d = s['destination'] ?? {};
//     _destAddrCtrl.text = d['address'] ?? '';
//     _destContactCtrl.text = d['contactPerson'] ?? '';
//     _destPhoneCtrl.text = d['contactPhone'] ?? '';

//     _notesCtrl.text = s['notes'] ?? '';

//     final items = (s['items'] as List?) ?? [];
//     if (items.isNotEmpty) {
//       _savedItems.addAll(items.map((i) => {
//         'name': i['name'] ?? '',
//         'quantity': i['quantity'] ?? 0,
//       }));
//     }
//     // one empty row for adding more
//     _addItemRow();
//   }

//   @override
//   void dispose() {
//     _vehicleNumberCtrl.dispose();
//     _driverNameCtrl.dispose();
//     _driverPhoneCtrl.dispose();
//     _driverLicenseCtrl.dispose();
//     _driverUpiCtrl.dispose();
//     _driverChargeCtrl.dispose();
//     _originAddrCtrl.dispose();
//     _originContactCtrl.dispose();
//     _originPhoneCtrl.dispose();
//     _destAddrCtrl.dispose();
//     _destContactCtrl.dispose();
//     _destPhoneCtrl.dispose();
//     _notesCtrl.dispose();
//     for (final c in _itemNameCtrls) c.dispose();
//     for (final c in _itemQtyCtrls) c.dispose();
//     super.dispose();
//   }

//   void _addItemRow() {
//     setState(() {
//       _itemNameCtrls.add(TextEditingController());
//       _itemQtyCtrls.add(TextEditingController(text: '0'));
//     });
//   }

//   void _removeItemRow(int index) {
//     setState(() {
//       _itemNameCtrls[index].dispose();
//       _itemQtyCtrls[index].dispose();
//       _itemNameCtrls.removeAt(index);
//       _itemQtyCtrls.removeAt(index);
//       if (_itemNameCtrls.isEmpty) {
//         _addItemRow();
//       }
//     });
//   }

//   void _saveItemRow(int index) {
//     final name = _itemNameCtrls[index].text.trim();
//     final qty = int.tryParse(_itemQtyCtrls[index].text.trim()) ?? 0;
//     if (name.isEmpty) {
//       ToastHelper.showError('Enter item name');
//       return;
//     }
//     setState(() {
//       _savedItems.add({'name': name, 'quantity': qty});
//       _removeItemRow(index);
//     });
//   }

//   Future<void> _pickDateTime(
//       void Function(DateTime) setter, DateTime? current) async {
//     final now = DateTime.now();
//     final date = await showDatePicker(
//       context: context,
//       initialDate: current ?? now,
//       firstDate: DateTime(now.year - 1),
//       lastDate: DateTime(now.year + 2),
//     );
//     if (date == null) return;
//     final time = await showTimePicker(
//       context: context,
//       initialTime: current != null
//           ? TimeOfDay.fromDateTime(current)
//           : const TimeOfDay(hour: 9, minute: 0),
//     );
//     if (time == null) return;
//     setter(DateTime(date.year, date.month, date.day, time.hour, time.minute));
//     if (!mounted) return;
//     setState(() {});
//   }

//   Future<void> _submit() async {
//     if (!_formKey.currentState!.validate()) return;

//     // extra checks
//     if (_vehicleNumberCtrl.text.trim().isEmpty) {
//       ToastHelper.showError('Vehicle number is required');
//       return;
//     }
//     if (_savedItems.isEmpty) {
//       ToastHelper.showError('Add at least one shipment item');
//       return;
//     }

//     setState(() => _saving = true);

//     final body = {
//       'status': _status,
//       'scheduledDate': _scheduledDate?.toIso8601String() ?? '',
//       'origin': {
//         'address': _originAddrCtrl.text.trim(),
//         'contactPerson': _originContactCtrl.text.trim(),
//         'contactPhone': _originPhoneCtrl.text.trim(),
//       },
//       'destination': {
//         'address': _destAddrCtrl.text.trim(),
//         'contactPerson': _destContactCtrl.text.trim(),
//         'contactPhone': _destPhoneCtrl.text.trim(),
//       },
//       'vehicleDetails': {
//         'vehicleNumber': _vehicleNumberCtrl.text.trim(),
//         'vehicleType': _vehicleType,
//         'driver': {
//           'name': _driverNameCtrl.text.trim(),
//           'phone': _driverPhoneCtrl.text.trim(),
//           'licenseNumber': _driverLicenseCtrl.text.trim(),
//         },
//         'driverCharge': int.tryParse(_driverChargeCtrl.text.trim()) ?? 0,
//         'driverUpiId': _driverUpiCtrl.text.trim(),
//       },
//       'actualPickupTime': _actualPickupTime?.toIso8601String() ?? '',
//       'actualDeliveryTime': _actualDeliveryTime?.toIso8601String() ?? '',
//       'notes': _notesCtrl.text.trim(),
//       'items': _savedItems,
//     };

//     final isEdit = widget.existing != null;

//     final res = isEdit
//         ? await LogisticsApiService.updateShipment(
//       projectId: widget.projectId,
//       organizationId: widget.organization.id,
//       shipmentId: widget.existing!['_id'],
//       body: body,
//     )
//         : await LogisticsApiService.createShipment(
//       projectId: widget.projectId,
//       organizationId: widget.organization.id,
//       projectName: widget.projectName,
//       body: body,
//     );

//     if (!mounted) return;
//     setState(() => _saving = false);

//     if (res.success) {
//       ToastHelper.showSuccess(
//           isEdit ? 'Shipment updated' : 'Shipment created');
//       Navigator.pop(context, true);
//     } else {
//       ToastHelper.showError(res.message ?? 'Failed to save shipment');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     InputDecoration deco(String label, {String? hint}) => InputDecoration(
//       labelText: label,
//       hintText: hint,
//       labelStyle: const TextStyle(
//         fontWeight: FontWeight.w600,
//         fontSize: 13,
//       ),
//       isDense: true,
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//     );

//     const sectionTitleStyle = TextStyle(
//       fontWeight: FontWeight.w800,
//       fontSize: 15,
//     );

//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF9FAFB),
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 0.5,
//           title: Text(
//             widget.existing != null ? 'Edit Shipment' : 'Create Shipment',
//             style: const TextStyle(fontWeight: FontWeight.w800),
//           ),
//         ),
//         body: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text('Shipment Info', style: sectionTitleStyle),
//                 const SizedBox(height: 8),
//                 DropdownButtonFormField<String>(
//                   value: _status,
//                   decoration: deco('Status'),
//                   items: const [
//                     DropdownMenuItem(value: 'pending', child: Text('Pending')),
//                     DropdownMenuItem(
//                         value: 'in-progress', child: Text('In Progress')),
//                     DropdownMenuItem(
//                         value: 'completed', child: Text('Completed')),
//                   ],
//                   onChanged: (v) => setState(() => _status = v ?? 'pending'),
//                 ),
//                 const SizedBox(height: 10),
//                 InkWell(
//                   onTap: () =>
//                       _pickDateTime((d) => _scheduledDate = d, _scheduledDate),
//                   child: InputDecorator(
//                     decoration:
//                     deco('Scheduled Date', hint: 'dd-mm-yyyy --:--'),
//                     child: Text(
//                       _scheduledDate != null
//                           ? DateFormat('dd-MM-yyyy – HH:mm')
//                           .format(_scheduledDate!)
//                           : 'dd-mm-yyyy --:--',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: _scheduledDate == null
//                             ? Colors.grey.shade500
//                             : Colors.black,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 const Text('Vehicle Info', style: sectionTitleStyle),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _vehicleNumberCtrl,
//                   decoration:
//                   deco('Vehicle Number', hint: 'e.g. TN-09 AB 1234'),
//                   validator: (v) =>
//                   (v == null || v.trim().isEmpty)
//                       ? 'Vehicle number is required'
//                       : null,
//                 ),
//                 const SizedBox(height: 8),
//                 DropdownButtonFormField<String>(
//                   value: _vehicleType,
//                   decoration: deco('Vehicle Type'),
//                   items: const [
//                     DropdownMenuItem(value: 'truck', child: Text('Truck')),
//                     DropdownMenuItem(value: 'van', child: Text('Van')),
//                     DropdownMenuItem(value: 'car', child: Text('Car')),
//                     DropdownMenuItem(value: 'tempo', child: Text('Tempo')),
//                     DropdownMenuItem(value: 'bike', child: Text('Bike')),
//                     DropdownMenuItem(
//                         value: 'container', child: Text('Container')),
//                   ],
//                   onChanged: (v) =>
//                       setState(() => _vehicleType = v ?? 'truck'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _driverNameCtrl,
//                   decoration:
//                   deco('Driver Name', hint: 'Driver full name'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _driverPhoneCtrl,
//                   keyboardType: TextInputType.phone,
//                   decoration: deco('Driver Phone',
//                       hint: '10-digit phone number'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _driverLicenseCtrl,
//                   decoration: deco('License Number',
//                       hint: 'Vehicle license number'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _driverUpiCtrl,
//                   decoration:
//                   deco('Driver UPI ID', hint: 'optional UPI ID'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _driverChargeCtrl,
//                   keyboardType: TextInputType.number,
//                   decoration: deco('Driver Charge', hint: '0'),
//                 ),
//                 const SizedBox(height: 16),

//                 const Text('Origin & Destination', style: sectionTitleStyle),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _originAddrCtrl,
//                   decoration:
//                   deco('Origin Address', hint: 'Pickup address'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _originContactCtrl,
//                   decoration:
//                   deco('Origin Contact Person', hint: 'Name'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _originPhoneCtrl,
//                   keyboardType: TextInputType.phone,
//                   decoration: deco('Origin Contact Phone',
//                       hint: 'Phone number'),
//                 ),
//                 const SizedBox(height: 12),
//                 TextFormField(
//                   controller: _destAddrCtrl,
//                   decoration: deco('Destination Address',
//                       hint: 'Delivery address'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _destContactCtrl,
//                   decoration: deco('Destination Contact Person',
//                       hint: 'Name'),
//                 ),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _destPhoneCtrl,
//                   keyboardType: TextInputType.phone,
//                   decoration: deco('Destination Contact Phone',
//                       hint: 'Phone number'),
//                 ),
//                 const SizedBox(height: 16),

//                 const Text('Timing Schedule', style: sectionTitleStyle),
//                 const SizedBox(height: 8),
//                 InkWell(
//                   onTap: () => _pickDateTime(
//                           (d) => _actualPickupTime = d, _actualPickupTime),
//                   child: InputDecorator(
//                     decoration: deco('Actual Pickup Time',
//                         hint: 'dd-mm-yyyy --:--'),
//                     child: Text(
//                       _actualPickupTime != null
//                           ? DateFormat('dd-MM-yyyy – HH:mm')
//                           .format(_actualPickupTime!)
//                           : 'dd-mm-yyyy --:--',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: _actualPickupTime == null
//                             ? Colors.grey.shade500
//                             : Colors.black,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 InkWell(
//                   onTap: () => _pickDateTime(
//                           (d) => _actualDeliveryTime = d, _actualDeliveryTime),
//                   child: InputDecorator(
//                     decoration: deco('Actual Delivery Time',
//                         hint: 'dd-mm-yyyy --:--'),
//                     child: Text(
//                       _actualDeliveryTime != null
//                           ? DateFormat('dd-MM-yyyy – HH:mm')
//                           .format(_actualDeliveryTime!)
//                           : 'dd-mm-yyyy --:--',
//                       style: TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: _actualDeliveryTime == null
//                             ? Colors.grey.shade500
//                             : Colors.black,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 const Text('Notes', style: sectionTitleStyle),
//                 const SizedBox(height: 8),
//                 TextFormField(
//                   controller: _notesCtrl,
//                   decoration: deco('Notes',
//                       hint: 'Any special instructions'),
//                   minLines: 3,
//                   maxLines: 5,
//                 ),
//                 const SizedBox(height: 16),

//                 const Text('Shipment Items', style: sectionTitleStyle),
//                 const SizedBox(height: 8),

//                 if (_savedItems.isNotEmpty)
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: _savedItems
//                         .map(
//                           (i) => Padding(
//                         padding:
//                         const EdgeInsets.symmetric(vertical: 2),
//                         child: Text(
//                           '- ${i['name']} x ${i['quantity']}',
//                           style: const TextStyle(
//                               fontWeight: FontWeight.w600),
//                         ),
//                       ),
//                     )
//                         .toList(),
//                   )
//                 else
//                   const Text(
//                     'No items saved yet',
//                     style: TextStyle(fontSize: 12, color: Colors.grey),
//                   ),
//                 const SizedBox(height: 8),

//                 ..._itemNameCtrls.asMap().entries.map((entry) {
//                   final idx = entry.key;
//                   final nameCtrl = entry.value;
//                   final qtyCtrl = _itemQtyCtrls[idx];

//                   return Padding(
//                     padding: const EdgeInsets.only(bottom: 8),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           flex: 3,
//                           child: TextFormField(
//                             controller: nameCtrl,
//                             decoration: deco('Item Name',
//                                 hint: 'e.g. Wooden Pallets'),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           flex: 2,
//                           child: TextFormField(
//                             controller: qtyCtrl,
//                             keyboardType: TextInputType.number,
//                             decoration: deco('Qty', hint: '0'),
//                           ),
//                         ),
//                         IconButton(
//                           tooltip: 'Save item',
//                           icon: const Icon(Icons.check_circle,
//                               color: Colors.green),
//                           onPressed: () => _saveItemRow(idx),
//                         ),
//                         IconButton(
//                           tooltip: 'Delete row',
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () => _removeItemRow(idx),
//                         ),
//                       ],
//                     ),
//                   );
//                 }),

//                 Align(
//                   alignment: Alignment.centerLeft,
//                   child: TextButton.icon(
//                     onPressed: _addItemRow,
//                     icon: const Icon(Icons.add),
//                     label: const Text(
//                       'Add Item',
//                       style: TextStyle(fontWeight: FontWeight.w600),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         bottomNavigationBar: SafeArea(
//           child: Padding(
//             padding:
//             const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//             child: SizedBox(
//               width: double.infinity,
//               height: 48,
//               child: ElevatedButton(
//                 onPressed: _saving ? null : _submit,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2563EB),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 child: Text(
//                   widget.existing != null ? 'Update' : 'Create',
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w800,
//                     color: Colors.white,
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';
import '../../services/logistics/logistics_apis.dart';

class LogisticsShipmentFormPage extends StatefulWidget {
  final Organization organization;
  final String projectId;
  final String projectName;
  final Map<String, dynamic>? existing;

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

  String _status = 'pending';
  DateTime? _scheduledDate;

  final _vehicleNumberCtrl = TextEditingController();
  String _vehicleType = 'truck';
  final _driverNameCtrl = TextEditingController();
  final _driverPhoneCtrl = TextEditingController();
  final _driverLicenseCtrl = TextEditingController();
  final _driverUpiCtrl = TextEditingController();
  final _driverChargeCtrl = TextEditingController(text: '0');

  final _originAddrCtrl = TextEditingController();
  final _originContactCtrl = TextEditingController();
  final _originPhoneCtrl = TextEditingController();
  final _destAddrCtrl = TextEditingController();
  final _destContactCtrl = TextEditingController();
  final _destPhoneCtrl = TextEditingController();

  DateTime? _actualPickupTime;
  DateTime? _actualDeliveryTime;

  final _notesCtrl = TextEditingController();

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
    final statusValue = (s['status'] ?? 'pending')
        .toString()
        .toLowerCase()
        .trim();

    const validStatuses = ['pending', 'in-progress', 'completed'];

    _status = validStatuses.contains(statusValue) ? statusValue : 'pending';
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
      _savedItems.addAll(
        items.map(
          (i) => {'name': i['name'] ?? '', 'quantity': i['quantity'] ?? 0},
        ),
      );
    }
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
      if (_itemNameCtrls.isEmpty) _addItemRow();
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
    void Function(DateTime) setter,
    DateTime? current,
  ) async {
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
      ToastHelper.showSuccess(isEdit ? 'Shipment updated' : 'Shipment created');
      Navigator.pop(context, true);
    } else {
      ToastHelper.showError(res.message ?? 'Failed to save shipment');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(isEdit),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Shipment Info', Icons.info_outline),
                const SizedBox(height: 10),
                _styledDropdown<String>(
                  label: 'Status',
                  value: _status,
                  items: const [
                    DropdownMenuItem(value: 'pending', child: Text('Pending')),
                    DropdownMenuItem(
                      value: 'in-progress',
                      child: Text('In Progress'),
                    ),
                    DropdownMenuItem(
                      value: 'completed',
                      child: Text('Completed'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'pending'),
                ),
                const SizedBox(height: 10),
                _datePickerField(
                  label: 'Scheduled Date',
                  value: _scheduledDate,
                  onTap: () =>
                      _pickDateTime((d) => _scheduledDate = d, _scheduledDate),
                ),
                const SizedBox(height: 20),

                _sectionHeader('Vehicle Info', Icons.local_shipping_outlined),
                const SizedBox(height: 10),
                _field(
                  _vehicleNumberCtrl,
                  'Vehicle Number',
                  hint: 'e.g. TN-09 AB 1234',
                  icon: Icons.numbers,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Vehicle number is required'
                      : null,
                ),
                const SizedBox(height: 10),
                _styledDropdown<String>(
                  label: 'Vehicle Type',
                  value: _vehicleType,
                  items: const [
                    DropdownMenuItem(value: 'truck', child: Text('Truck')),
                    DropdownMenuItem(value: 'van', child: Text('Van')),
                    DropdownMenuItem(value: 'car', child: Text('Car')),
                    DropdownMenuItem(value: 'tempo', child: Text('Tempo')),
                    DropdownMenuItem(value: 'bike', child: Text('Bike')),
                    DropdownMenuItem(
                      value: 'container',
                      child: Text('Container'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _vehicleType = v ?? 'truck'),
                ),
                const SizedBox(height: 10),
                _field(
                  _driverNameCtrl,
                  'Driver Name',
                  hint: 'Driver full name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 10),
                _field(
                  _driverPhoneCtrl,
                  'Driver Phone',
                  hint: '10-digit phone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                _field(
                  _driverLicenseCtrl,
                  'License Number',
                  hint: 'Vehicle license',
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 10),
                _field(
                  _driverUpiCtrl,
                  'Driver UPI ID',
                  hint: 'optional UPI ID',
                  icon: Icons.account_balance_wallet_outlined,
                ),
                const SizedBox(height: 10),
                _field(
                  _driverChargeCtrl,
                  'Driver Charge',
                  hint: '0',
                  icon: Icons.currency_rupee,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),

                _sectionHeader('Origin & Destination', Icons.route_outlined),
                const SizedBox(height: 10),
                _field(
                  _originAddrCtrl,
                  'Origin Address',
                  hint: 'Pickup address',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 10),
                _field(
                  _originContactCtrl,
                  'Origin Contact Person',
                  hint: 'Name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 10),
                _field(
                  _originPhoneCtrl,
                  'Origin Contact Phone',
                  hint: 'Phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                _field(
                  _destAddrCtrl,
                  'Destination Address',
                  hint: 'Delivery address',
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 10),
                _field(
                  _destContactCtrl,
                  'Destination Contact Person',
                  hint: 'Name',
                  icon: Icons.person_outline,
                ),
                const SizedBox(height: 10),
                _field(
                  _destPhoneCtrl,
                  'Destination Contact Phone',
                  hint: 'Phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),

                _sectionHeader('Timing Schedule', Icons.access_time_outlined),
                const SizedBox(height: 10),
                _datePickerField(
                  label: 'Actual Pickup Time',
                  value: _actualPickupTime,
                  onTap: () => _pickDateTime(
                    (d) => _actualPickupTime = d,
                    _actualPickupTime,
                  ),
                ),
                const SizedBox(height: 10),
                _datePickerField(
                  label: 'Actual Delivery Time',
                  value: _actualDeliveryTime,
                  onTap: () => _pickDateTime(
                    (d) => _actualDeliveryTime = d,
                    _actualDeliveryTime,
                  ),
                ),
                const SizedBox(height: 20),

                _sectionHeader('Notes', Icons.notes_outlined),
                const SizedBox(height: 10),
                _field(
                  _notesCtrl,
                  'Notes',
                  hint: 'Any special instructions',
                  icon: Icons.edit_note_outlined,
                  minLines: 3,
                  maxLines: 5,
                ),
                const SizedBox(height: 20),

                _sectionHeader('Shipment Items', Icons.inventory_2_outlined),
                const SizedBox(height: 10),

                // Saved items
                if (_savedItems.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.15),
                      ),
                    ),
                    child: Column(
                      children: _savedItems.asMap().entries.map((e) {
                        final i = e.key;
                        final item = e.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 10,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item['name'].toString(),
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
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.bgItem,
                                  borderRadius: BorderRadius.circular(8),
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
                      }).toList(),
                    ),
                  )
                else
                  const Text(
                    'No items saved yet',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),

                const SizedBox(height: 10),

                // Dynamic item rows
                ..._itemNameCtrls.asMap().entries.map((entry) {
                  final idx = entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: entry.value,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDeco(
                              'Item Name',
                              hint: 'e.g. Wooden Pallets',
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _itemQtyCtrls[idx],
                            keyboardType: TextInputType.number,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            decoration: _inputDeco('Qty', hint: '0'),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => _saveItemRow(idx),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: Color(0xFF10B981),
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => _removeItemRow(idx),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              color: Colors.red,
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _addItemRow,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.2),
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: AppColors.accentBlue, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'Add Item',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: _buildSubmitBar(isEdit),
      ),
    );
  }

  AppBar _buildAppBar(bool isEdit) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textSecond,
        size: 20,
      ),
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isEdit ? 'Edit Shipment' : 'Create Shipment',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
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
              child: Text(
                isEdit ? 'Update shipment details' : 'Fill in shipment details',
                style: const TextStyle(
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
  );

  Widget _buildSubmitBar(bool isEdit) => SafeArea(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: _saving ? null : _submit,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 52,
          decoration: BoxDecoration(
            gradient: _saving ? null : AppColors.gradient,
            color: _saving ? AppColors.bgItem : null,
            borderRadius: BorderRadius.circular(14),
            boxShadow: _saving
                ? []
                : [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _saving
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.accentBlue,
                      ),
                    )
                  : const Icon(
                      Icons.check_circle_outline,
                      color: Colors.white,
                      size: 20,
                    ),
              const SizedBox(width: 8),
              Text(
                _saving
                    ? 'Saving...'
                    : (isEdit ? 'Update Shipment' : 'Create Shipment'),
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: _saving ? AppColors.textSecond : Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _sectionHeader(String title, IconData icon) => Row(
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          gradient: AppColors.gradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 15),
      ),
      const SizedBox(width: 10),
      Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  Widget _field(
    TextEditingController ctrl,
    String label, {
    String? hint,
    IconData? icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int minLines = 1,
    int? maxLines = 1,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textSecond,
        ),
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textMuted,
        ),
        prefixIcon: icon != null
            ? Icon(icon, size: 17, color: AppColors.textSecond)
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.accentBlue.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 12,
      color: AppColors.textSecond,
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(
        color: AppColors.accentBlue.withOpacity(0.5),
        width: 1.5,
      ),
    ),
  );

  Widget _styledDropdown<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecond,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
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
        ),
      ],
    );
  }

  Widget _datePickerField({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textSecond,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value != null
                        ? DateFormat('dd MMM yyyy – HH:mm').format(value)
                        : 'Tap to select',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: value != null
                          ? FontWeight.w500
                          : FontWeight.w400,
                      color: value != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
