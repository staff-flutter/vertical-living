// // ...existing code...
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/accounting/accounts_service.dart';
// import '../../../services/accounting/bills_service.dart';

// class CreateBillPage extends StatefulWidget {
//   final String organizationId;
//   const CreateBillPage({super.key, required this.organizationId});

//   @override
//   State<CreateBillPage> createState() => _CreateBillPageState();
// }

// class _CreateBillPageState extends State<CreateBillPage> {
//   final _formKey = GlobalKey<FormState>();

//   // Basic fields
//   String _vendorName = '';
//   String? _vendorId;
//   bool _manualVendor = false;
//   bool _allowManualVendor = false;
//   String _selectedVendorValue = 'Select Vendor';
//   final _manualVendorCtrl = TextEditingController();
//   final _remarksCtrl = TextEditingController();
//   DateTime _billDate = DateTime.now();
//   DateTime _dueDate = DateTime.now().add(const Duration(days: 10));

//   // Items list
//   List<Map<String, dynamic>> _items = [];
//   List<Map<String, dynamic>> _vendors = [];
//   String? _selectedVendorId;

//   final _discountCtrl = TextEditingController(text: '0');
//   final _taxCtrl = TextEditingController(text: '0');
//   bool _loadingVendors = true;
//   bool _submitting = false;
//   @override
//   void initState() {
//     super.initState();
//     _loadVendors();
//   }

//   @override
//   void dispose() {
//     _remarksCtrl.dispose();
//     _discountCtrl.dispose();
//     _taxCtrl.dispose();
//     _manualVendorCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadVendors() async {
//     try {
//       final response = await AccountsService.getAllVendorNames(
//         organizationId: widget.organizationId,
//       );

//       if (response.success) {
//         final vendorList = response.data ?? [];

//         if (vendorList.isNotEmpty) {}

//         setState(() {
//           _vendors = vendorList;
//           _loadingVendors = false;
//         });
//       } else {
//         setState(() {
//           _loadingVendors = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to load vendors: ${response.message}'),
//           ),
//         );
//       }
//     } catch (e, stackTrace) {
//       setState(() {
//         _loadingVendors = false;
//       });
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error loading vendors: $e')));
//     }
//   }

//   void _addItem() {
//     setState(() {
//       _items.add({'itemName': '', 'quantity': 1.0, 'rate': 0.0, 'total': 0.0});
//     });
//   }

//   void _removeItem(int index) {
//     setState(() {
//       _items.removeAt(index);
//     });
//   }

//   void _updateItemTotal(int index) {
//     setState(() {
//       final qty = _items[index]['quantity'] ?? 0.0;
//       final rate = _items[index]['rate'] ?? 0.0;
//       _items[index]['total'] = qty * rate;
//     });
//   }

//   Future<void> _pickDate(BuildContext ctx, bool isBillDate) async {
//     final d = await showDatePicker(
//       context: ctx,
//       initialDate: isBillDate ? _billDate : _dueDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (d != null) setState(() => isBillDate ? _billDate = d : _dueDate = d);
//   }

//   Future<void> _createBill() async {
//     if (_formKey.currentState?.validate() != true) return;

//     if (_items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please add at least one item')),
//       );
//       return;
//     }

//     setState(() => _submitting = true);

//     final subtotal = _items.fold<double>(
//       0,
//       (sum, item) => sum + (item['total'] ?? 0.0),
//     );
//     final discountPercent = double.tryParse(_discountCtrl.text) ?? 0;
//     final taxPercent = double.tryParse(_taxCtrl.text) ?? 0;
//     final afterDiscount = subtotal - (subtotal * discountPercent / 100);
//     final tax = afterDiscount * taxPercent / 100;
//     final grandTotal = afterDiscount + tax;

//     try {
//       final resp = await BillsService.createBill(
//         organizationId: widget.organizationId,
//         vendorId: _vendorId,
//         vendorName: _vendorName,
//         accountsPayable: 'Accounts Payable',
//         billDate: DateFormat('yyyy-MM-dd').format(_billDate),
//         dueDate: DateFormat('yyyy-MM-dd').format(_dueDate),
//         items: _items,
//         totalAmount: grandTotal,
//         discountPercentage: discountPercent,
//         taxPercentage: taxPercent,
//         notes: _remarksCtrl.text.trim().isEmpty
//             ? null
//             : _remarksCtrl.text.trim(),
//       );

//       if (resp.success) {
//         Navigator.of(context).pop(true);
//       } else {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text(resp.message)));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error: $e')));
//     } finally {
//       setState(() => _submitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final billDateLabel = DateFormat('dd-MM-yyyy').format(_billDate);
//     final dueDateLabel = DateFormat('dd-MM-yyyy').format(_dueDate);
//     return Scaffold(
//       appBar: AppBar(title: const Text('Create Bill')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(12),
//         child: Card(
//           child: Padding(
//             padding: const EdgeInsets.all(12),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   // Bill details (top row)
//                   Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Text('Vendor'),
//                             _loadingVendors
//                                 ? const LinearProgressIndicator()
//                                 : DropdownButtonFormField<String>(
//                                     value: _selectedVendorValue,
//                                     items: [
//                                       const DropdownMenuItem(
//                                         value: 'Select Vendor',
//                                         child: Text('Select Vendor'),
//                                       ),
//                                       ..._vendors.map(
//                                         (vendor) => DropdownMenuItem(
//                                           value:
//                                               '${vendor['_id']} - ${vendor['name']}',
//                                           child: Text(
//                                             vendor['name'] ?? 'Unknown',
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                     onChanged: _allowManualVendor
//                                         ? null
//                                         : (value) {
//                                             setState(() {
//                                               _selectedVendorValue =
//                                                   value ?? 'Select Vendor';
//                                               if (value == 'Select Vendor') {
//                                                 _selectedVendorId = null;
//                                                 _vendorId = null;
//                                                 _vendorName = '';
//                                               } else {
//                                                 final vendorId = value
//                                                     ?.split(' - ')
//                                                     .first;
//                                                 final selectedVendor = _vendors
//                                                     .firstWhere(
//                                                       (v) =>
//                                                           v['_id'] == vendorId,
//                                                       orElse: () => {},
//                                                     );
//                                                 _selectedVendorId =
//                                                     selectedVendor['_id'];
//                                                 _vendorId =
//                                                     selectedVendor['_id'];
//                                                 _vendorName =
//                                                     selectedVendor['name'] ??
//                                                     '';
//                                               }
//                                             });
//                                           },
//                                     decoration: const InputDecoration(
//                                       border: OutlineInputBorder(),
//                                       isDense: true,
//                                       contentPadding: EdgeInsets.symmetric(
//                                         horizontal: 12,
//                                         vertical: 14,
//                                       ),
//                                     ),
//                                     validator: (v) {
//                                       if (!_allowManualVendor &&
//                                           (v == null || v == 'Select Vendor')) {
//                                         return 'Please select a vendor or enable manual entry';
//                                       }
//                                       return null;
//                                     },
//                                   ),
//                           ],
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Checkbox(
//                                   value: _allowManualVendor,
//                                   onChanged: (v) => setState(
//                                     () => _allowManualVendor = v ?? false,
//                                   ),
//                                 ),
//                                 const Text('Enter name manually'),
//                               ],
//                             ),
//                             TextFormField(
//                               controller: _manualVendorCtrl,
//                               enabled: _allowManualVendor,
//                               decoration: const InputDecoration(
//                                 hintText: 'Enter Vendor name',
//                               ),
//                               onChanged: (v) => _vendorName = v,
//                               validator: (s) {
//                                 if (_allowManualVendor &&
//                                     (s == null || s.trim().isEmpty))
//                                   return 'Enter vendor name';
//                                 return null;
//                               },
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextFormField(
//                           decoration: const InputDecoration(
//                             hintText: 'Remarks',
//                           ),
//                           controller: _remarksCtrl,
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: InkWell(
//                           onTap: () => _pickDate(context, true),
//                           child: InputDecorator(
//                             decoration: const InputDecoration(
//                               labelText: 'Bill Date',
//                             ),
//                             child: Text(billDateLabel),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: InkWell(
//                           onTap: () => _pickDate(context, false),
//                           child: InputDecorator(
//                             decoration: const InputDecoration(
//                               labelText: 'Due Date',
//                             ),
//                             child: Text(dueDateLabel),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),

//                   // Items section
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       const Text(
//                         'Items *',
//                         style: TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       ElevatedButton.icon(
//                         onPressed: _addItem,
//                         icon: const Icon(Icons.add, size: 16),
//                         label: const Text('Add Item'),
//                         style: ElevatedButton.styleFrom(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 12,
//                             vertical: 8,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   if (_items.isNotEmpty)
//                     Container(
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey.shade300),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Column(
//                         children: [
//                           // Header
//                           Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: Colors.grey.shade100,
//                               borderRadius: const BorderRadius.only(
//                                 topLeft: Radius.circular(8),
//                                 topRight: Radius.circular(8),
//                               ),
//                             ),
//                             child: const Row(
//                               children: [
//                                 Expanded(
//                                   flex: 3,
//                                   child: Text(
//                                     'Item Name',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 1,
//                                   child: Text(
//                                     'Quantity',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 1,
//                                   child: Text(
//                                     'Rate',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 1,
//                                   child: Text(
//                                     'Total',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                                 SizedBox(width: 8),
//                                 SizedBox(
//                                   width: 40,
//                                   child: Text(
//                                     'Action',
//                                     style: TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           // Items
//                           ...List.generate(_items.length, (index) {
//                             return Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 border: Border(
//                                   bottom: BorderSide(
//                                     color: index < _items.length - 1
//                                         ? Colors.grey.shade300
//                                         : Colors.transparent,
//                                   ),
//                                 ),
//                               ),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     flex: 3,
//                                     child: TextFormField(
//                                       initialValue: _items[index]['itemName'],
//                                       decoration: const InputDecoration(
//                                         hintText: 'Enter item name',
//                                         border: OutlineInputBorder(),
//                                         isDense: true,
//                                       ),
//                                       onChanged: (value) {
//                                         _items[index]['itemName'] = value;
//                                       },
//                                       validator: (value) {
//                                         if (value == null ||
//                                             value.trim().isEmpty) {
//                                           return 'Required';
//                                         }
//                                         return null;
//                                       },
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Expanded(
//                                     flex: 1,
//                                     child: TextFormField(
//                                       initialValue: _items[index]['quantity']
//                                           .toString(),
//                                       keyboardType: TextInputType.number,
//                                       decoration: const InputDecoration(
//                                         border: OutlineInputBorder(),
//                                         isDense: true,
//                                       ),
//                                       onChanged: (value) {
//                                         _items[index]['quantity'] =
//                                             double.tryParse(value) ?? 0.0;
//                                         _updateItemTotal(index);
//                                       },
//                                       validator: (value) {
//                                         if (value == null ||
//                                             double.tryParse(value) == null ||
//                                             double.parse(value) <= 0) {
//                                           return 'Required';
//                                         }
//                                         return null;
//                                       },
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Expanded(
//                                     flex: 1,
//                                     child: TextFormField(
//                                       initialValue: _items[index]['rate']
//                                           .toString(),
//                                       keyboardType: TextInputType.number,
//                                       decoration: const InputDecoration(
//                                         border: OutlineInputBorder(),
//                                         isDense: true,
//                                       ),
//                                       onChanged: (value) {
//                                         _items[index]['rate'] =
//                                             double.tryParse(value) ?? 0.0;
//                                         _updateItemTotal(index);
//                                       },
//                                       validator: (value) {
//                                         if (value == null ||
//                                             double.tryParse(value) == null ||
//                                             double.parse(value) <= 0) {
//                                           return 'Required';
//                                         }
//                                         return null;
//                                       },
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Expanded(
//                                     flex: 1,
//                                     child: Container(
//                                       padding: const EdgeInsets.all(12),
//                                       decoration: BoxDecoration(
//                                         color: Colors.grey.shade50,
//                                         border: Border.all(
//                                           color: Colors.grey.shade300,
//                                         ),
//                                         borderRadius: BorderRadius.circular(4),
//                                       ),
//                                       child: Text(
//                                         '₹${_items[index]['total'].toStringAsFixed(2)}',
//                                         style: const TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   SizedBox(
//                                     width: 40,
//                                     child: IconButton(
//                                       onPressed: () => _removeItem(index),
//                                       icon: const Icon(
//                                         Icons.delete,
//                                         color: Colors.red,
//                                         size: 20,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           }),
//                         ],
//                       ),
//                     ),
//                   if (_items.isEmpty)
//                     Container(
//                       padding: const EdgeInsets.all(32),
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.grey.shade300),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Center(
//                         child: Text(
//                           'No items added. Click "Add Item" to get started.',
//                           style: TextStyle(color: Colors.grey),
//                         ),
//                       ),
//                     ),
//                   const SizedBox(height: 12),

//                   // Discount & Tax
//                   Row(
//                     children: [
//                       Expanded(
//                         child: TextFormField(
//                           controller: _discountCtrl,
//                           decoration: const InputDecoration(
//                             labelText: 'Discount %',
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: TextFormField(
//                           controller: _taxCtrl,
//                           decoration: const InputDecoration(labelText: 'Tax %'),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),

//                   // Summary (computed locally)
//                   const Text('Bill Summary'),
//                   const SizedBox(height: 6),
//                   Card(
//                     color: Colors.blue.shade50,
//                     child: Padding(
//                       padding: const EdgeInsets.all(12),
//                       child: Builder(
//                         builder: (_) {
//                           final subtotal = _items.fold<double>(
//                             0,
//                             (sum, item) => sum + (item['total'] ?? 0.0),
//                           );
//                           final discountPercent =
//                               double.tryParse(_discountCtrl.text) ?? 0;
//                           final taxPercent =
//                               double.tryParse(_taxCtrl.text) ?? 0;
//                           final afterDiscount =
//                               subtotal - (subtotal * discountPercent / 100);
//                           final tax = afterDiscount * taxPercent / 100;
//                           final grandTotal = afterDiscount + tax;
//                           return Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Subtotal:'),
//                                   Text('₹ ${subtotal.toStringAsFixed(2)}'),
//                                 ],
//                               ),
//                               const SizedBox(height: 6),
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   const Text('Grand Total:'),
//                                   Text(
//                                     '₹ ${grandTotal.toStringAsFixed(2)}',
//                                     style: const TextStyle(
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 12),

//                   // Notes
//                   const Text('Additional Information'),
//                   const SizedBox(height: 6),
//                   TextFormField(
//                     controller: TextEditingController(),
//                     minLines: 2,
//                     maxLines: 4,
//                     decoration: const InputDecoration(
//                       hintText: 'Add any notes for the Vendor...',
//                     ),
//                   ),

//                   const SizedBox(height: 16),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton(
//                           onPressed: _submitting
//                               ? null
//                               : () => Navigator.of(context).pop(false),
//                           child: const Text('Cancel'),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: _submitting ? null : _createBill,
//                           child: _submitting
//                               ? const SizedBox(
//                                   height: 18,
//                                   width: 18,
//                                   child: CircularProgressIndicator(
//                                     color: Colors.white,
//                                     strokeWidth: 2,
//                                   ),
//                                 )
//                               : const Text('Create Bill'),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
// // ...existing code...
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/accounting/bills_service.dart';
import '../../../utils/responsive_helper.dart';

class CreateBillPage extends StatefulWidget {
  final String organizationId;
  const CreateBillPage({super.key, required this.organizationId});

  @override
  State<CreateBillPage> createState() => _CreateBillPageState();
}

class _CreateBillPageState extends State<CreateBillPage> {
  final _formKey = GlobalKey<FormState>();

  // ── Vendor ────────────────────────────────────────────────────────────────
  String _vendorName = '';
  String? _vendorId;
  bool _allowManualVendor = false;
  String _selectedVendorValue = 'Select Vendor';
  final _manualVendorCtrl = TextEditingController();

  // ── Fields ────────────────────────────────────────────────────────────────
  final _remarksCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _discountCtrl = TextEditingController(text: '0');
  final _taxCtrl = TextEditingController(text: '0');
  final _advancedAmountCtrl = TextEditingController(text: '0');

  DateTime _billDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 10));
  String? _paymentType;
  String? _selectedProjectId;

  // ── Lists ─────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> _vendors = [];
  List<Map<String, dynamic>> _projects = [];

  // ── File uploads ──────────────────────────────────────────────────────────
  List<File> _hotCopyFiles = [];
  List<File> _paymentProofFiles = [];

  // ── State flags ───────────────────────────────────────────────────────────
  bool _loadingVendors = true;
  bool _loadingProjects = true;
  bool _submitting = false;

  // ── Constants ─────────────────────────────────────────────────────────────
  static const List<String> _unitOptions = [
    'nos',
    'pieces',
    'litre',
    'dozens',
    'kg',
    'mm',
    'cm',
    'meter',
    'feet',
    'inch',
    'sqft',
    'sqmm',
    'packet',
    'roll',
    'sheet',
    'set',
    'coil',
    'pair',
    'gram',
  ];

  static const List<String> _paymentTypes = [
    'cash on carry',
    'credit based',
    'pay advanced, balance later',
    'post-inspection payment',
  ];

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _loadVendors();
    _loadProjects();
  }

  @override
  void dispose() {
    _remarksCtrl.dispose();
    _notesCtrl.dispose();
    _discountCtrl.dispose();
    _taxCtrl.dispose();
    _advancedAmountCtrl.dispose();
    for (var item in _items) {
      item['itemNameCtrl']?.dispose();
      item['quantityCtrl']?.dispose();
      item['rateCtrl']?.dispose();
    }
    _manualVendorCtrl.dispose();
    super.dispose();
  }

  // ── Data loading ──────────────────────────────────────────────────────────

  Future<void> _loadVendors() async {
    try {
      final response = await AccountsService.getAllVendorNames(
        organizationId: widget.organizationId,
      );
      if (mounted) {
        setState(() {
          _vendors = response.success ? (response.data ?? []) : [];
          _loadingVendors = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingVendors = false);
    }
  }

  Future<void> _loadProjects() async {
    try {
      final apiService = ApiService();
      final response = await apiService.getProjects(widget.organizationId);
      if (mounted) {
        setState(() {
          _projects = response.success && response.data != null
              ? response.data!
                    .map<Map<String, dynamic>>(
                      (p) => {
                        '_id': p['_id']?.toString() ?? '',
                        'projectName':
                            p['projectName']?.toString() ??
                            p['name']?.toString() ??
                            'Unnamed',
                      },
                    )
                    .toList()
              : [];
          _loadingProjects = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingProjects = false);
    }
  }

  // ── Items ─────────────────────────────────────────────────────────────────

  void _addItem() {
    setState(
      () => _items.add({
        'itemNameCtrl': TextEditingController(),
        'quantityCtrl': TextEditingController(text: '1.0'),
        'rateCtrl': TextEditingController(text: '0.0'),
        'unit': 'nos',
        'total': 0.0,
      }),
    );
  }

  void _removeItem(int index) {
    setState(() {
      _items[index]['itemNameCtrl']?.dispose();
      _items[index]['quantityCtrl']?.dispose();
      _items[index]['rateCtrl']?.dispose();
      _items.removeAt(index);
    });
  }

  void _updateItemTotal(int index) {
    setState(() {
      final qtyText = _items[index]['quantityCtrl'].text;
      final rateText = _items[index]['rateCtrl'].text;
      final qty = double.tryParse(qtyText) ?? 0.0;
      final rate = double.tryParse(rateText) ?? 0.0;
      _items[index]['total'] = qty * rate;
    });
  }

  // ── Computed totals ───────────────────────────────────────────────────────

  double get _subtotal =>
      _items.fold(0.0, (s, i) => s + (i['total'] as num).toDouble());
  double get _discountPercent => double.tryParse(_discountCtrl.text) ?? 0;
  double get _taxPercent => double.tryParse(_taxCtrl.text) ?? 0;
  double get _afterDiscount => _subtotal - (_subtotal * _discountPercent / 100);
  double get _taxAmount => _afterDiscount * _taxPercent / 100;
  double get _grandTotal => _afterDiscount + _taxAmount;

  // ── File picking ──────────────────────────────────────────────────────────

  Future<void> _pickHotCopyFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty && mounted) {
        setState(() {
          final existingPaths = _hotCopyFiles.map((f) => f.path).toSet();
          final newFiles = result.files
              .where((f) => f.path != null && !existingPaths.contains(f.path))
              .map((f) => File(f.path!))
              .toList();
          _hotCopyFiles.addAll(newFiles);
        });
      }
    } catch (e) {
      _showSnack('Failed to pick files: $e');
    }
  }

  Future<void> _pickPaymentProofFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty && mounted) {
        setState(() {
          final existingPaths = _paymentProofFiles.map((f) => f.path).toSet();
          final newFiles = result.files
              .where((f) => f.path != null && !existingPaths.contains(f.path))
              .map((f) => File(f.path!))
              .toList();
          _paymentProofFiles.addAll(newFiles);
        });
      }
    } catch (e) {
      _showSnack('Failed to pick files: $e');
    }
  }

  // ── Date picker ───────────────────────────────────────────────────────────

  Future<void> _pickDate(bool isBillDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isBillDate ? _billDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isBillDate ? _billDate = picked : _dueDate = picked);
    }
  }

  // ── Submit ────────────────────────────────────────────────────────────────

  Future<void> _createBill() async {
    if (_formKey.currentState?.validate() != true) return;

    if (!_allowManualVendor &&
        (_selectedVendorValue == 'Select Vendor' || _vendorName.isEmpty)) {
      _showSnack('Please select a vendor');
      return;
    }
    if (_allowManualVendor && _vendorName.trim().isEmpty) {
      _showSnack('Please enter a vendor name');
      return;
    }
    if (_items.isEmpty) {
      _showSnack('Please add at least one item');
      return;
    }
    if (_paymentType == null) {
      _showSnack('Please select a payment type');
      return;
    }

    setState(() => _submitting = true);
    try {
      final resp = await BillsService.createBill(
        organizationId: widget.organizationId,
        vendorId: _vendorId,
        vendorName: _vendorName,
        accountsPayable: 'Accounts Payable',
        billDate: DateFormat('yyyy-MM-dd').format(_billDate),
        dueDate: DateFormat('yyyy-MM-dd').format(_dueDate),
        items: _items
            .map(
              (i) => {
                'name': i['itemNameCtrl'].text,
                'quantity': double.tryParse(i['quantityCtrl'].text) ?? 0.0,
                'rate': double.tryParse(i['rateCtrl'].text) ?? 0.0,
                'unit': i['unit'],
              },
            )
            .toList(),
        paymentType: _paymentType!,
        advancedAmount: double.tryParse(_advancedAmountCtrl.text) ?? 0,
        totalAmount: _grandTotal,
        discountPercentage: _discountPercent > 0 ? _discountPercent : null,
        taxPercentage: _taxPercent > 0 ? _taxPercent : null,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        // Pass files directly — BillsService handles multipart upload
        hotCopyFiles: _hotCopyFiles.isNotEmpty ? _hotCopyFiles : null,
        paymentProofFiles: _paymentProofFiles.isNotEmpty
            ? _paymentProofFiles
            : null,
      );

      if (resp.success) {
        if (mounted) Navigator.of(context).pop(true);
      } else {
        _showSnack(resp.message);
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.textSecond,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(responsive.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVendorSection(responsive),
                const SizedBox(height: 14),
                _buildDatesAndPaymentSection(responsive),
                const SizedBox(height: 14),
                _buildRemarksSection(responsive),
                const SizedBox(height: 14),
                _buildItemsSection(responsive),
                const SizedBox(height: 14),
                _buildDiscountTaxSection(responsive),
                const SizedBox(height: 14),
                _buildSummarySection(responsive),
                const SizedBox(height: 14),
                _buildHotCopySection(responsive),
                const SizedBox(height: 14),
                _buildPaymentProofSection(responsive),
                const SizedBox(height: 14),
                _buildNotesSection(responsive),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.2),
      ),
    ),
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.of(context).pop(false),
    ),
    title: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Bill',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          'Fill in details',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: _submitting ? null : AppColors.gradient,
            color: _submitting ? AppColors.bgItem : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ElevatedButton(
            onPressed: _submitting ? null : _createBill,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _submitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Create Bill',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.bgItem,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: AppColors.textSecond,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );

  // ── Section: Vendor ───────────────────────────────────────────────────────

  Widget _buildVendorSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.store_outlined,
      title: 'Vendor Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                height: 20,
                width: 20,
                child: Checkbox(
                  value: _allowManualVendor,
                  activeColor: AppColors.accentBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  onChanged: (v) => setState(() {
                    _allowManualVendor = v ?? false;
                    if (_allowManualVendor) {
                      _vendorId = null;
                      _selectedVendorValue = 'Select Vendor';
                    } else {
                      _vendorName = '';
                      _manualVendorCtrl.clear();
                    }
                  }),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Manual Entry',
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  color: AppColors.textSecond,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vendor dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Vendor', responsive),
                    const SizedBox(height: 6),
                    _loadingVendors
                        ? const LinearProgressIndicator(
                            color: AppColors.accentBlue,
                            backgroundColor: AppColors.bgItem,
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: _allowManualVendor
                                  ? AppColors.bgItem
                                  : AppColors.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.borderColor.withOpacity(0.2),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedVendorValue,
                                isExpanded: true,
                                dropdownColor: AppColors.bgSurface,
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(13),
                                  color: AppColors.textPrimary,
                                ),
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: _allowManualVendor
                                      ? AppColors.textMuted
                                      : AppColors.accentBlue,
                                  size: 20,
                                ),
                                onChanged: _allowManualVendor
                                    ? null
                                    : (value) {
                                        setState(() {
                                          _selectedVendorValue =
                                              value ?? 'Select Vendor';
                                          if (value == null ||
                                              value == 'Select Vendor') {
                                            _vendorId = null;
                                            _vendorName = '';
                                          } else {
                                            final id = value.split(' - ').first;
                                            final found = _vendors.firstWhere(
                                              (v) => v['_id'] == id,
                                              orElse: () => {},
                                            );
                                            _vendorId = found['_id'];
                                            _vendorName =
                                                found['vendorName'] ?? '';
                                          }
                                        });
                                      },
                                items: [
                                  DropdownMenuItem(
                                    value: 'Select Vendor',
                                    child: Text(
                                      'Select Vendor',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: responsive.getFontSize(13),
                                      ),
                                    ),
                                  ),
                                  ..._vendors.map(
                                    (v) => DropdownMenuItem(
                                      value: '${v['_id']} - ${v['vendorName']}',
                                      child: Text(
                                        v['vendorName'] ?? 'Unknown',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: responsive.getFontSize(13),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Manual vendor name
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Vendor Name', responsive),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _manualVendorCtrl,
                      enabled: _allowManualVendor,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDecoration('Vendor Name', responsive),
                      onChanged: (v) => _vendorName = v,
                      validator: (s) {
                        if (_allowManualVendor &&
                            (s == null || s.trim().isEmpty))
                          return 'Enter vendor name';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Section: Dates + Project + Payment ───────────────────────────────────

  Widget _buildDatesAndPaymentSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.calendar_today_outlined,
      title: 'Bill Details',
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _datePicker(
                  label: 'Bill Date',
                  date: _billDate,
                  onTap: () => _pickDate(true),
                  responsive: responsive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _datePicker(
                  label: 'Due Date',
                  date: _dueDate,
                  onTap: () => _pickDate(false),
                  responsive: responsive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Project dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Project', responsive),
                    const SizedBox(height: 6),
                    _loadingProjects
                        ? const LinearProgressIndicator(
                            color: AppColors.accentBlue,
                            backgroundColor: AppColors.bgItem,
                          )
                        : Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AppColors.bgCard,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.borderColor.withOpacity(0.2),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String?>(
                                value: _selectedProjectId,
                                isExpanded: true,
                                dropdownColor: AppColors.bgSurface,
                                hint: Text(
                                  'Select Project',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: responsive.getFontSize(13),
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(13),
                                  color: AppColors.textPrimary,
                                ),
                                icon: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.accentBlue,
                                  size: 20,
                                ),
                                items: [
                                  DropdownMenuItem<String?>(
                                    value: null,
                                    child: Text(
                                      'Select Project',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: responsive.getFontSize(13),
                                      ),
                                    ),
                                  ),
                                  ..._projects.map(
                                    (p) => DropdownMenuItem<String?>(
                                      value: p['_id'].toString(),
                                      child: Text(
                                        p['projectName']?.toString() ??
                                            'Unknown',
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: responsive.getFontSize(13),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                onChanged: (v) =>
                                    setState(() => _selectedProjectId = v),
                              ),
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Payment type
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Payment Type', responsive),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _paymentType,
                          isExpanded: true,
                          dropdownColor: AppColors.bgSurface,
                          hint: Text(
                            'Select Payment Type',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: responsive.getFontSize(13),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: responsive.getFontSize(13),
                            color: AppColors.textPrimary,
                          ),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.accentBlue,
                            size: 20,
                          ),
                          items: _paymentTypes
                              .map(
                                (e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(
                                    e,
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: responsive.getFontSize(13),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(() => _paymentType = v),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Advanced Amount', responsive),
              const SizedBox(height: 6),
              TextFormField(
                controller: _advancedAmountCtrl,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDecoration('0', responsive),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    required ResponsiveHelper responsive,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.event_rounded,
              size: 16,
              color: AppColors.accentBlue,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(10),
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('dd-MM-yyyy').format(date),
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── Section: Remarks ──────────────────────────────────────────────────────

  Widget _buildRemarksSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.notes_rounded,
      title: 'Remarks',
      child: TextFormField(
        controller: _remarksCtrl,
        style: TextStyle(
          fontSize: responsive.getFontSize(13),
          color: AppColors.textPrimary,
        ),
        decoration: _inputDecoration('Add remarks (optional)', responsive),
        maxLines: 2,
        minLines: 1,
      ),
    );
  }

  // ── Section: Items ────────────────────────────────────────────────────────

  Widget _buildItemsSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.list_alt_rounded,
      title: 'Items *',
      trailing: GestureDetector(
        onTap: _addItem,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                'Add Item',
                style: TextStyle(
                  fontSize: responsive.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      child: _items.isEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 36,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No items added yet.\nTap "Add Item" to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: responsive.getFontSize(12),
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: Text(
                          '#',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Item Name',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 64,
                        child: Text(
                          'Unit',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'Qty',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        flex: 1,
                        child: Text(
                          'Rate',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 56,
                        child: Text(
                          'Total',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      const SizedBox(width: 32),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ...List.generate(_items.length, (i) => _itemRow(i, responsive)),
                // Subtotal
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Subtotal:',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(13),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecond,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          '₹${_subtotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(14),
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _itemRow(int index, ResponsiveHelper responsive) {
    if (_items[index]['itemNameCtrl'] == null) {
      _items[index]['itemNameCtrl'] = TextEditingController(text: _items[index]['itemName']?.toString() ?? '');
    }
    if (_items[index]['quantityCtrl'] == null) {
      _items[index]['quantityCtrl'] = TextEditingController(text: _items[index]['quantity']?.toString() ?? '1.0');
    }
    if (_items[index]['rateCtrl'] == null) {
      _items[index]['rateCtrl'] = TextEditingController(text: _items[index]['rate']?.toString() ?? '0.0');
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: _items[index]['itemNameCtrl'],
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              decoration: _compactInputDec('Item name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 64,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.3),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _items[index]['unit'] ?? 'nos',
                  isDense: true,
                  dropdownColor: AppColors.bgSurface,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: AppColors.textPrimary,
                  ),
                  icon: const SizedBox.shrink(),
                  items: _unitOptions
                      .map(
                        (u) => DropdownMenuItem(
                          value: u,
                          child: Text(u, style: const TextStyle(fontSize: 12)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _items[index]['unit'] = v),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: _items[index]['quantityCtrl'],
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              decoration: _compactInputDec('1'),
              onChanged: (v) {
                _updateItemTotal(index);
              },
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return (n == null || n <= 0) ? 'Req' : null;
              },
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 1,
            child: TextFormField(
              controller: _items[index]['rateCtrl'],
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              decoration: _compactInputDec('0'),
              onChanged: (v) {
                _updateItemTotal(index);
              },
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return (n == null || n < 0) ? 'Req' : null;
              },
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 56,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Text(
                '₹${(_items[index]['total'] as num).toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: responsive.getFontSize(11),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () => _removeItem(index),
            child: Container(
              width: 32,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Discount & Tax ───────────────────────────────────────────────

  Widget _buildDiscountTaxSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.percent_rounded,
      title: 'Discount & Tax',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Discount (%)', responsive),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _discountCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textPrimary,
                  ),
                  decoration: _inputDecoration('0', responsive),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Tax (%)', responsive),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _taxCtrl,
                  keyboardType: TextInputType.number,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textPrimary,
                  ),
                  decoration: _inputDecoration('0', responsive),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Summary ──────────────────────────────────────────────────────

  Widget _buildSummarySection(ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  blendMode: BlendMode.srcIn,
                  child: const Icon(
                    Icons.summarize_outlined,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Bill Summary',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _summaryRow(
                  'Subtotal:',
                  '₹${_subtotal.toStringAsFixed(2)}',
                  responsive,
                ),
                if (_discountPercent > 0)
                  _summaryRow(
                    'Discount (${_discountPercent.toStringAsFixed(1)}%):',
                    '-₹${(_subtotal * _discountPercent / 100).toStringAsFixed(2)}',
                    responsive,
                    valueColor: Colors.green,
                  ),
                if (_taxPercent > 0)
                  _summaryRow(
                    'Tax (${_taxPercent.toStringAsFixed(1)}%):',
                    '₹${_taxAmount.toStringAsFixed(2)}',
                    responsive,
                  ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Grand Total:',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: responsive.getFontSize(15),
                        ),
                      ),
                      Text(
                        '₹${_grandTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: responsive.getFontSize(18),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value,
    ResponsiveHelper responsive, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: responsive.getFontSize(13),
              color: AppColors.textSecond,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: responsive.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Hot Copy Upload ──────────────────────────────────────────────

  Widget _buildHotCopySection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.cloud_upload_outlined,
      title: 'Upload Hot Copy of Bill',
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickHotCopyFiles,
            child: Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.3),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_upload_outlined,
                    color: AppColors.accentBlue,
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap to upload hot copy',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: responsive.getFontSize(12),
                    ),
                  ),
                  Text(
                    'JPG, PNG, PDF',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: responsive.getFontSize(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_hotCopyFiles.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._hotCopyFiles.asMap().entries.map(
              (e) => _fileChip(
                e.value,
                e.key,
                isHotCopy: true,
                responsive: responsive,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Section: Payment Proof Upload ────────────────────────────────────────

  Widget _buildPaymentProofSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.receipt_long_outlined,
      title: 'Upload Payment Proof',
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickPaymentProofFiles,
            child: Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.3),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.upload_file_outlined,
                    color: AppColors.accentBlue,
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap to upload payment proof',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: responsive.getFontSize(12),
                    ),
                  ),
                  Text(
                    'JPG, PNG, PDF',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: responsive.getFontSize(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_paymentProofFiles.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._paymentProofFiles.asMap().entries.map(
              (e) => _fileChip(
                e.value,
                e.key,
                isHotCopy: false,
                responsive: responsive,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _fileChip(
    File file,
    int index, {
    required bool isHotCopy,
    required ResponsiveHelper responsive,
  }) {
    final name = file.path.split(Platform.pathSeparator).last;
    final ext = name.split('.').last.toLowerCase();
    final isPdf = ext == 'pdf';
    final sizeKb = file.lengthSync() / 1024;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
              color: isPdf ? Colors.red : AppColors.accentBlue,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${sizeKb.toStringAsFixed(1)} KB',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(10),
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() {
              if (isHotCopy) {
                _hotCopyFiles.removeAt(index);
              } else {
                _paymentProofFiles.removeAt(index);
              }
            }),
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Notes ────────────────────────────────────────────────────────

  Widget _buildNotesSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.sticky_note_2_outlined,
      title: 'Notes for Vendor',
      child: TextFormField(
        controller: _notesCtrl,
        style: TextStyle(
          fontSize: responsive.getFontSize(13),
          color: AppColors.textPrimary,
        ),
        decoration: _inputDecoration(
          'Add any notes for the vendor...',
          responsive,
        ),
        maxLines: 4,
        minLines: 2,
      ),
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  Widget _fieldLabel(String label, ResponsiveHelper responsive) {
    return Text(
      label,
      style: TextStyle(
        fontSize: responsive.getFontSize(12),
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _card({
    required ResponsiveHelper responsive,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  blendMode: BlendMode.srcIn,
                  child: Icon(icon, color: Colors.white, size: 17),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (trailing != null) ...[const Spacer(), trailing],
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, ResponsiveHelper responsive) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: responsive.getFontSize(13),
        color: AppColors.textMuted,
      ),
      filled: true,
      fillColor: AppColors.bgCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
    );
  }

  InputDecoration _compactInputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 11, color: AppColors.textMuted),
      isDense: true,
      filled: true,
      fillColor: AppColors.bgSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      errorStyle: const TextStyle(fontSize: 9, color: Colors.redAccent),
    );
  }
}
