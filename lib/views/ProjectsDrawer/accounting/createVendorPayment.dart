// // ...existing code...
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/accounting/accounts_service.dart';
// import '../../../services/payment/vendor_payment_service.dart';

// class CreateVendorPayment extends StatefulWidget {
//   final String organizationId;
//   const CreateVendorPayment({super.key, required this.organizationId});

//   @override
//   State<CreateVendorPayment> createState() => _CreateVendorPaymentState();
// }

// class _CreateVendorPaymentState extends State<CreateVendorPayment> {
//   final _formKey = GlobalKey<FormState>();

//   final List<String> _paymentMethods = [
//     'All Methods',
//     'Cash',
//     'Bank Transfer',
//     'Credit Card',
//     'Debit Card',
//     'Check',
//     'UPI',
//     'Other',
//   ];
//   String _selectedPaymentMethod = 'All Methods';
//   // Purchase Details
//   String? _vendorId;
//   String _vendorName = '';
//   bool _manualVendor = false;
//   final _manualVendorCtrl = TextEditingController();
//   List<Map<String, dynamic>> _vendors = [];
//   bool _loadingVendors = true;
//   DateTime __paymentdate = DateTime.now();

//   // Items list
//   final List<Map<String, dynamic>> _items = [
//     {
//       'date': DateTime.now(),
//       'billAmount': 0.0,
//       'amountDue': 0.0,
//       'paymentMadeOn': DateTime.now(),
//     },
//   ];

//   final _notesCtrl = TextEditingController();

//   bool _submitting = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadVendors();
//   }

//   Future<void> _loadVendors() async {
//     try {
//       final response = await AccountsService.getAllVendorNames(
//         organizationId: widget.organizationId,
//       );

//       if (response.success) {
//         setState(() {
//           _vendors = response.data ?? [];
//           _loadingVendors = false;
//         });
//       } else {
//         setState(() => _loadingVendors = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to load vendors: ${response.message}'),
//           ),
//         );
//       }
//     } catch (e) {
//       setState(() => _loadingVendors = false);
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text('Error loading vendors: $e')));
//     }
//   }

//   @override
//   void dispose() {
//     _manualVendorCtrl.dispose();
//     _notesCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _pickDate(bool is_paymentdate) async {
//     final d = await showDatePicker(
//       context: context,
//       initialDate: is_paymentdate ? __paymentdate : DateTime.now(),
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (d != null) {
//       setState(() {
//         if (is_paymentdate) __paymentdate = d;
//       });
//     }
//   }

//   void _addItem() {
//     setState(
//       () => _items.add({
//         'date': DateTime.now(),
//         'billAmount': 0.0,
//         'amountDue': 0.0,
//         'paymentMadeOn': DateTime.now(),
//       }),
//     );
//   }

//   void _removeItem(int index) {
//     setState(() => _items.removeAt(index));
//   }

//   double _calculateSubtotal() {
//     return _items.fold(
//       0,
//       (sum, item) =>
//           sum + (item['billAmount'] ?? 0.0) + (item['amountDue'] ?? 0.0),
//     );
//   }

//   Future<void> _createOrder() async {
//     if (_formKey.currentState?.validate() != true) return;
//     if (_items.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text('Add at least one item')));
//       return;
//     }

//     setState(() => _submitting = true);

//     final vendor = _manualVendor ? _manualVendorCtrl.text.trim() : _vendorName;
//     final subtotal = _calculateSubtotal();

//     // Validate required fields
//     if (vendor.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please select or enter a vendor')),
//       );
//       setState(() => _submitting = false);
//       return;
//     }

//     if (!_manualVendor && (_vendorId == null || _vendorId!.isEmpty)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Please select a vendor from the dropdown'),
//         ),
//       );
//       setState(() => _submitting = false);
//       return;
//     }

//     if (_selectedPaymentMethod == 'All Methods' ||
//         _selectedPaymentMethod.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please select a payment method')),
//       );
//       setState(() => _submitting = false);
//       return;
//     }

//     if (_items.any((item) => (item['billAmount'] ?? 0.0) <= 0)) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter valid bill amounts')),
//       );
//       setState(() => _submitting = false);
//       return;
//     }

//     // Convert items to API format
//     final apiItems = _items
//         .map(
//           (item) => {
//             'date': DateFormat(
//               'yyyy-MM-dd',
//             ).format(item['date'] ?? DateTime.now()),
//             'billAmount': item['billAmount'] ?? 0.0,
//             'amountDue': item['amountDue'] ?? 0.0,
//             'paymentMadeOn': DateFormat(
//               'yyyy-MM-dd',
//             ).format(item['paymentMadeOn'] ?? DateTime.now()),
//           },
//         )
//         .toList();

//     try {
//       final resp = await VendorPaymentService.createVendorPayment(
//         vendorId: _vendorId ?? '',
//         organizationId: widget.organizationId,
//         vendorName: vendor,
//         paymentDate: __paymentdate,
//         paymentMode: _selectedPaymentMethod,
//         paidThrough: _selectedPaymentMethod,
//         items: apiItems,
//         totalAmount: subtotal,
//         totalDueAmount: 0.0,
//         notes: _notesCtrl.text.trim().isNotEmpty
//             ? _notesCtrl.text.trim()
//             : null,
//       );
//       if (resp.success) {
//         Navigator.of(context).pop(true);
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Vendor payment created successfully')),
//         );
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
//     final _paymentdateLabel = DateFormat('dd-MM-yyyy').format(__paymentdate);

//     final subtotal = _calculateSubtotal();

//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         title: const Text('Create Order'),
//         backgroundColor: Colors.blue[800],
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Purchase Details section
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Row(
//                       children: [
//                         Icon(Icons.folder, size: 18, color: Colors.blue),
//                         SizedBox(width: 8),
//                         Text(
//                           'Purchase Details',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 16),

//                     // Vendor row
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 'Vendor',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                               const SizedBox(height: 6),
//                               _loadingVendors
//                                   ? const LinearProgressIndicator()
//                                   : _vendors.isEmpty
//                                   ? Container(
//                                       padding: const EdgeInsets.all(16),
//                                       decoration: BoxDecoration(
//                                         border: Border.all(color: Colors.grey),
//                                         borderRadius: BorderRadius.circular(4),
//                                       ),
//                                       child: const Text('No vendors found'),
//                                     )
//                                   : DropdownButtonFormField<String>(
//                                       value: _vendorName.isEmpty
//                                           ? null
//                                           : _vendorName,
//                                       items: [
//                                         const DropdownMenuItem(
//                                           value: '',
//                                           child: Text('Select Vendor'),
//                                         ),
//                                         ..._vendors
//                                             .map<DropdownMenuItem<String>>((
//                                               vendor,
//                                             ) {
//                                               final vendorName =
//                                                   vendor['vendorName']
//                                                       ?.toString() ??
//                                                   vendor['name']?.toString() ??
//                                                   vendor['companyName']
//                                                       ?.toString() ??
//                                                   'Unknown Vendor';
//                                               return DropdownMenuItem<String>(
//                                                 value: vendorName,
//                                                 child: Text(vendorName),
//                                               );
//                                             })
//                                             .toList(),
//                                       ],
//                                       onChanged: _manualVendor
//                                           ? null
//                                           : (v) => setState(() {
//                                               _vendorName = v ?? '';
//                                               if (v != null && v.isNotEmpty) {
//                                                 final selectedVendor = _vendors
//                                                     .firstWhere(
//                                                       (vendor) =>
//                                                           (vendor['vendorName']
//                                                                   ?.toString() ??
//                                                               vendor['name']
//                                                                   ?.toString() ??
//                                                               vendor['companyName']
//                                                                   ?.toString()) ==
//                                                           v,
//                                                       orElse: () => {},
//                                                     );
//                                                 _vendorId =
//                                                     selectedVendor['_id'];
//                                               } else {
//                                                 _vendorId = null;
//                                               }
//                                               _manualVendor = false;
//                                               _manualVendorCtrl.clear();
//                                             }),
//                                       decoration: InputDecoration(
//                                         border: OutlineInputBorder(
//                                           borderRadius: BorderRadius.circular(
//                                             4,
//                                           ),
//                                         ),
//                                         isDense: true,
//                                         contentPadding:
//                                             const EdgeInsets.symmetric(
//                                               horizontal: 12,
//                                               vertical: 12,
//                                             ),
//                                       ),
//                                     ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Checkbox(
//                                     value: _manualVendor,
//                                     onChanged: (v) => setState(() {
//                                       _manualVendor = v ?? false;
//                                       if (!_manualVendor)
//                                         _manualVendorCtrl.clear();
//                                     }),
//                                   ),
//                                   const Text(
//                                     'Enter name manually',
//                                     style: TextStyle(fontSize: 11),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 4),
//                               TextFormField(
//                                 controller: _manualVendorCtrl,
//                                 enabled: _manualVendor,
//                                 decoration: InputDecoration(
//                                   hintText: 'Enter Vendor name',
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   isDense: true,
//                                   contentPadding: const EdgeInsets.symmetric(
//                                     horizontal: 12,
//                                     vertical: 12,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),

//                     // Dates row
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 'Purchase Date',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                               const SizedBox(height: 6),
//                               InkWell(
//                                 onTap: () => _pickDate(true),
//                                 child: InputDecorator(
//                                   decoration: InputDecoration(
//                                     border: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(4),
//                                     ),
//                                     isDense: true,
//                                     contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 12,
//                                       vertical: 12,
//                                     ),
//                                   ),
//                                   child: Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         _paymentdateLabel,
//                                         style: const TextStyle(fontSize: 13),
//                                       ),
//                                       const Icon(
//                                         Icons.calendar_today_outlined,
//                                         size: 18,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 'Payment Mode',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                               const SizedBox(height: 6),
//                               Text(
//                                 'Payment Mode',
//                                 style: Theme.of(context).textTheme.bodySmall,
//                               ),
//                               const SizedBox(height: 6),
//                               DropdownButtonFormField<String>(
//                                 value: _selectedPaymentMethod,
//                                 items: _paymentMethods
//                                     .map(
//                                       (m) => DropdownMenuItem(
//                                         value: m,
//                                         child: Text(m),
//                                       ),
//                                     )
//                                     .toList(),
//                                 onChanged: (v) {
//                                   setState(() {
//                                     _selectedPaymentMethod = v ?? 'All Methods';
//                                   });
//                                   if (v == 'All Methods') {
//                                     _selectedPaymentMethod = '';
//                                   }
//                                 },
//                                 decoration: const InputDecoration(
//                                   border: OutlineInputBorder(),
//                                   isDense: true,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Items section
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.list, size: 18, color: Colors.blue),
//                       SizedBox(width: 8),
//                       Text(
//                         'Items *',
//                         style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ],
//                   ),
//                   ElevatedButton.icon(
//                     onPressed: _addItem,
//                     icon: const Icon(Icons.add, size: 18),
//                     label: const Text('Add Item'),
//                     style: ElevatedButton.styleFrom(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 8,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),

//               // Items table
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: DataTable(
//                   columns: const [
//                     DataColumn(label: Text('S.No')),
//                     DataColumn(label: Text('Date *')),
//                     DataColumn(label: Text('Bill Amount *')),
//                     DataColumn(label: Text('Amount Due')),
//                     DataColumn(label: Text('Payment Made On *')),
//                     DataColumn(label: Text('Action')),
//                   ],
//                   rows: List.generate(
//                     _items.length,
//                     (i) => DataRow(
//                       cells: [
//                         DataCell(Text('${i + 1}')),
//                         DataCell(
//                           SizedBox(
//                             width: 120,
//                             child: InkWell(
//                               onTap: () async {
//                                 final d = await showDatePicker(
//                                   context: context,
//                                   initialDate:
//                                       _items[i]['date'] ?? DateTime.now(),
//                                   firstDate: DateTime(2000),
//                                   lastDate: DateTime(2100),
//                                 );
//                                 if (d != null)
//                                   setState(() => _items[i]['date'] = d);
//                               },
//                               child: InputDecorator(
//                                 decoration: InputDecoration(
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   isDense: true,
//                                   contentPadding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 8,
//                                   ),
//                                 ),
//                                 child: Text(
//                                   DateFormat(
//                                     'dd-MM-yyyy',
//                                   ).format(_items[i]['date'] ?? DateTime.now()),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           SizedBox(
//                             width: 100,
//                             child: TextFormField(
//                               initialValue: _items[i]['billAmount'].toString(),
//                               keyboardType: TextInputType.number,
//                               onChanged: (v) => setState(
//                                 () => _items[i]['billAmount'] =
//                                     double.tryParse(v) ?? 0.0,
//                               ),
//                               decoration: InputDecoration(
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                                 isDense: true,
//                                 contentPadding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 8,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           SizedBox(
//                             width: 100,
//                             child: TextFormField(
//                               initialValue: _items[i]['amountDue'].toString(),
//                               keyboardType: TextInputType.number,
//                               onChanged: (v) => setState(
//                                 () => _items[i]['amountDue'] =
//                                     double.tryParse(v) ?? 0.0,
//                               ),
//                               decoration: InputDecoration(
//                                 border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(4),
//                                 ),
//                                 isDense: true,
//                                 contentPadding: const EdgeInsets.symmetric(
//                                   horizontal: 8,
//                                   vertical: 8,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           SizedBox(
//                             width: 120,
//                             child: InkWell(
//                               onTap: () async {
//                                 final d = await showDatePicker(
//                                   context: context,
//                                   initialDate:
//                                       _items[i]['paymentMadeOn'] ??
//                                       DateTime.now(),
//                                   firstDate: DateTime(2000),
//                                   lastDate: DateTime(2100),
//                                 );
//                                 if (d != null)
//                                   setState(
//                                     () => _items[i]['paymentMadeOn'] = d,
//                                   );
//                               },
//                               child: InputDecorator(
//                                 decoration: InputDecoration(
//                                   border: OutlineInputBorder(
//                                     borderRadius: BorderRadius.circular(4),
//                                   ),
//                                   isDense: true,
//                                   contentPadding: const EdgeInsets.symmetric(
//                                     horizontal: 8,
//                                     vertical: 8,
//                                   ),
//                                 ),
//                                 child: Text(
//                                   DateFormat('dd-MM-yyyy').format(
//                                     _items[i]['paymentMadeOn'] ??
//                                         DateTime.now(),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         DataCell(
//                           IconButton(
//                             icon: const Icon(
//                               Icons.delete,
//                               size: 18,
//                               color: Colors.red,
//                             ),
//                             onPressed: _items.length > 1
//                                 ? () => _removeItem(i)
//                                 : null,
//                             padding: EdgeInsets.zero,
//                             constraints: const BoxConstraints(),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: 8,
//                   horizontal: 12,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.blue.shade50,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     const Text(
//                       'Subtotal:',
//                       style: TextStyle(fontWeight: FontWeight.w600),
//                     ),
//                     const SizedBox(width: 12),
//                     Text(
//                       '₹ ${subtotal.toStringAsFixed(2)}',
//                       style: const TextStyle(
//                         fontWeight: FontWeight.w600,
//                         color: Colors.blue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // Additional Information section
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade300),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Row(
//                       children: [
//                         Icon(Icons.info, size: 18, color: Colors.blue),
//                         SizedBox(width: 8),
//                         Text(
//                           'Additional Information',
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     const Text(
//                       'Notes',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     TextFormField(
//                       controller: _notesCtrl,
//                       maxLines: 3,
//                       decoration: InputDecoration(
//                         hintText: 'Add any notes for the Vendor...',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         isDense: true,
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 12,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),

//               // Action buttons
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: _submitting
//                           ? null
//                           : () => Navigator.of(context).pop(),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       child: const Text('Cancel'),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: _submitting ? null : _createOrder,
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       child: _submitting
//                           ? const SizedBox(
//                               height: 20,
//                               width: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 color: Colors.white,
//                               ),
//                             )
//                           : const Text('Create Payment'),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';

// import '../../../services/accounting/accounts_service.dart';
// import '../../../services/payment/vendor_payment_service.dart';

// class CreateVendorPayment extends StatefulWidget {
//   final String organizationId;
//   const CreateVendorPayment({super.key, required this.organizationId});

//   @override
//   State<CreateVendorPayment> createState() => _CreateVendorPaymentState();
// }

// class _CreateVendorPaymentState extends State<CreateVendorPayment> {
//   final _formKey = GlobalKey<FormState>();

//   // ── Payment terms ──────────────────────────────────────────────────────────
//   static const List<String> _paymentTerms = [
//     'Cash EOD',
//     'weekly salary',
//     'pay advance and balance after completion',
//     'credit pay as you go',
//   ];
//   String? _selectedPaymentTerm;

//   // ── Vendor ─────────────────────────────────────────────────────────────────
//   String? _vendorId;
//   String _vendorName = '';
//   bool _manualVendor = false;
//   final _manualVendorCtrl = TextEditingController();
//   List<Map<String, dynamic>> _vendors = [];
//   bool _loadingVendors = true;

//   // ── Payment date ───────────────────────────────────────────────────────────
//   DateTime _paymentDate = DateTime.now();

//   // ── Items ──────────────────────────────────────────────────────────────────
//   final List<Map<String, dynamic>> _items = [
//     {
//       'date': DateTime.now(),
//       'billAmount': 0.0,
//       'amountDue': 0.0,
//       'paymentMadeOn': DateTime.now(),
//     },
//   ];

//   // ── Notes ──────────────────────────────────────────────────────────────────
//   final _notesCtrl = TextEditingController();

//   bool _submitting = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadVendors();
//   }

//   @override
//   void dispose() {
//     _manualVendorCtrl.dispose();
//     _notesCtrl.dispose();
//     super.dispose();
//   }

//   // ── Data ───────────────────────────────────────────────────────────────────

//   Future<void> _loadVendors() async {
//     try {
//       final response = await AccountsService.getAllVendorNames(
//         organizationId: widget.organizationId,
//       );
//       if (mounted) {
//         setState(() {
//           _vendors = response.success ? (response.data ?? []) : [];
//           _loadingVendors = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) setState(() => _loadingVendors = false);
//       _showSnack('Error loading vendors: $e', isError: true);
//     }
//   }

//   // ── Helpers ─────────────────────────────────────────────────────────────────

//   Future<DateTime?> _pickDate(DateTime initial) => showDatePicker(
//     context: context,
//     initialDate: initial,
//     firstDate: DateTime(2000),
//     lastDate: DateTime(2100),
//     builder: (ctx, child) => Theme(
//       data: ThemeData.light().copyWith(
//         colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
//       ),
//       child: child!,
//     ),
//   );

//   void _addItem() => setState(
//     () => _items.add({
//       'date': DateTime.now(),
//       'billAmount': 0.0,
//       'amountDue': 0.0,
//       'paymentMadeOn': DateTime.now(),
//     }),
//   );

//   void _removeItem(int index) => setState(() => _items.removeAt(index));

//   double get _subtotal => _items.fold(
//     0,
//     (s, i) => s + ((i['billAmount'] ?? 0.0) as num).toDouble(),
//   );

//   double get _totalDue =>
//       _items.fold(0, (s, i) => s + ((i['amountDue'] ?? 0.0) as num).toDouble());

//   void _showSnack(String msg, {bool isError = false}) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//       ),
//     );
//   }

//   // ── Submit ──────────────────────────────────────────────────────────────────

//   Future<void> _submit() async {
//     if (_formKey.currentState?.validate() != true) return;

//     final vendor = _manualVendor ? _manualVendorCtrl.text.trim() : _vendorName;
//     if (vendor.isEmpty) {
//       _showSnack('Please select or enter a vendor', isError: true);
//       return;
//     }
//     if (!_manualVendor && (_vendorId == null || _vendorId!.isEmpty)) {
//       _showSnack('Please select a vendor from the dropdown', isError: true);
//       return;
//     }
//     if (_selectedPaymentTerm == null) {
//       _showSnack('Please select a payment term', isError: true);
//       return;
//     }
//     if (_items.isEmpty) {
//       _showSnack('Add at least one item', isError: true);
//       return;
//     }
//     if (_items.any((i) => ((i['billAmount'] ?? 0.0) as num) <= 0)) {
//       _showSnack('Please enter valid bill amounts', isError: true);
//       return;
//     }

//     setState(() => _submitting = true);

//     final apiItems = _items
//         .map(
//           (item) => {
//             'date': DateFormat(
//               'yyyy-MM-dd',
//             ).format(item['date'] ?? DateTime.now()),
//             'billAmount': item['billAmount'] ?? 0.0,
//             'amountDue': item['amountDue'] ?? 0.0,
//             'paymentMadeOn': DateFormat(
//               'yyyy-MM-dd',
//             ).format(item['paymentMadeOn'] ?? DateTime.now()),
//           },
//         )
//         .toList();

//     try {
//       final resp = await VendorPaymentService.createVendorPayment(
//         vendorId: _vendorId ?? '',
//         organizationId: widget.organizationId,
//         vendorName: vendor,
//         paymentDate: _paymentDate,
//         paymentMode: _selectedPaymentTerm!,
//         paidThrough: _selectedPaymentTerm!,
//         items: apiItems,
//         totalAmount: _subtotal,
//         totalDueAmount: _totalDue,
//         notes: _notesCtrl.text.trim().isNotEmpty
//             ? _notesCtrl.text.trim()
//             : null,
//       );

//       if (resp.success) {
//         if (mounted) Navigator.of(context).pop(true);
//         _showSnack('Vendor payment created successfully');
//       } else {
//         _showSnack(resp.message, isError: true);
//       }
//     } catch (e) {
//       _showSnack('Error: $e', isError: true);
//     } finally {
//       if (mounted) setState(() => _submitting = false);
//     }
//   }

//   // ── Build ───────────────────────────────────────────────────────────────────

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             padding: EdgeInsets.all(r.getSpacing(16)),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildVendorSection(r),
//                 const SizedBox(height: 14),
//                 _buildPaymentDetailsSection(r),
//                 const SizedBox(height: 14),
//                 _buildItemsSection(r),
//                 const SizedBox(height: 14),
//                 _buildSummarySection(r),
//                 const SizedBox(height: 14),
//                 _buildNotesSection(r),
//                 const SizedBox(height: 24),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ── AppBar ──────────────────────────────────────────────────────────────────

//   AppBar _buildAppBar() => AppBar(
//     backgroundColor: AppColors.bgSurface,
//     elevation: 0,
//     surfaceTintColor: Colors.transparent,
//     bottom: PreferredSize(
//       preferredSize: const Size.fromHeight(1),
//       child: Container(
//         height: 1,
//         color: AppColors.borderColor.withOpacity(0.2),
//       ),
//     ),
//     leading: IconButton(
//       icon: const Icon(
//         Icons.arrow_back_ios_new_rounded,
//         color: AppColors.textPrimary,
//         size: 18,
//       ),
//       onPressed: () => Navigator.of(context).pop(),
//     ),
//     title: const Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Create Vendor Payment',
//           style: TextStyle(
//             fontSize: 17,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Text(
//           'Fill in payment details',
//           style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//         ),
//       ],
//     ),
//     actions: [
//       Padding(
//         padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
//         child: DecoratedBox(
//           decoration: BoxDecoration(
//             gradient: _submitting ? null : AppColors.gradient,
//             color: _submitting ? AppColors.bgItem : null,
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: ElevatedButton(
//             onPressed: _submitting ? null : _submit,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.transparent,
//               shadowColor: Colors.transparent,
//               padding: const EdgeInsets.symmetric(horizontal: 14),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: _submitting
//                 ? const SizedBox(
//                     width: 16,
//                     height: 16,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                       strokeWidth: 2,
//                     ),
//                   )
//                 : const Text(
//                     'Create Payment',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//           ),
//         ),
//       ),
//       Padding(
//         padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
//         child: ElevatedButton(
//           onPressed: () => Navigator.of(context).pop(),
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppColors.bgItem,
//             shadowColor: Colors.transparent,
//             padding: const EdgeInsets.symmetric(horizontal: 14),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//           child: const Text(
//             'Cancel',
//             style: TextStyle(
//               color: AppColors.textSecond,
//               fontSize: 13,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ),
//     ],
//   );

//   // ── Section: Vendor ─────────────────────────────────────────────────────────

//   Widget _buildVendorSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.store_outlined,
//     title: 'Vendor Details',
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Manual toggle
//         Row(
//           children: [
//             SizedBox(
//               width: 20,
//               height: 20,
//               child: Checkbox(
//                 value: _manualVendor,
//                 activeColor: AppColors.accentBlue,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 onChanged: (v) => setState(() {
//                   _manualVendor = v ?? false;
//                   if (!_manualVendor) _manualVendorCtrl.clear();
//                 }),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'Manual Entry',
//               style: TextStyle(
//                 fontSize: r.getFontSize(13),
//                 color: AppColors.textSecond,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),

//         Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Vendor dropdown
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _fieldLabel('Vendor', r),
//                   const SizedBox(height: 6),
//                   _loadingVendors
//                       ? const LinearProgressIndicator(
//                           color: AppColors.accentBlue,
//                           backgroundColor: AppColors.bgItem,
//                         )
//                       : _styledDropdown(
//                           enabled: !_manualVendor,
//                           child: DropdownButton<String>(
//                             value: _vendorId,
//                             isExpanded: true,
//                             dropdownColor: AppColors.bgSurface,
//                             hint: Text(
//                               'Select Vendor',
//                               style: TextStyle(
//                                 color: AppColors.textMuted,
//                                 fontSize: r.getFontSize(13),
//                               ),
//                             ),
//                             style: TextStyle(
//                               fontSize: r.getFontSize(13),
//                               color: AppColors.textPrimary,
//                             ),
//                             icon: Icon(
//                               Icons.keyboard_arrow_down_rounded,
//                               color: _manualVendor
//                                   ? AppColors.textMuted
//                                   : AppColors.accentBlue,
//                               size: 20,
//                             ),
//                             onChanged: _manualVendor
//                                 ? null
//                                 : (v) => setState(() {
//                                     _vendorId = v;
//                                     final found = _vendors.firstWhere(
//                                       (x) => x['_id'] == v,
//                                       orElse: () => {},
//                                     );
//                                     _vendorName =
//                                         found['vendorName'] ??
//                                         found['name'] ??
//                                         '';
//                                   }),
//                             items: _vendors
//                                 .map(
//                                   (v) => DropdownMenuItem(
//                                     value: v['_id']?.toString(),
//                                     child: Text(
//                                       v['vendorName'] ?? v['name'] ?? 'Unknown',
//                                       style: TextStyle(
//                                         fontSize: r.getFontSize(13),
//                                       ),
//                                     ),
//                                   ),
//                                 )
//                                 .toList(),
//                           ),
//                         ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 12),

//             // Manual name
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _fieldLabel('Vendor Name', r),
//                   const SizedBox(height: 6),
//                   TextFormField(
//                     controller: _manualVendorCtrl,
//                     enabled: _manualVendor,
//                     style: TextStyle(
//                       fontSize: r.getFontSize(13),
//                       color: AppColors.textPrimary,
//                     ),
//                     decoration: _inputDec(
//                       'Enter vendor name',
//                       r,
//                       enabled: _manualVendor,
//                     ),
//                     validator: (s) {
//                       if (_manualVendor && (s == null || s.trim().isEmpty))
//                         return 'Enter vendor name';
//                       return null;
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   // ── Section: Payment Details ────────────────────────────────────────────────

//   Widget _buildPaymentDetailsSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.payment_outlined,
//     title: 'Payment Details',
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             // Payment date
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _fieldLabel('Payment Date', r),
//                   const SizedBox(height: 6),
//                   GestureDetector(
//                     onTap: () async {
//                       final d = await _pickDate(_paymentDate);
//                       if (d != null) setState(() => _paymentDate = d);
//                     },
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 12,
//                         vertical: 13,
//                       ),
//                       decoration: BoxDecoration(
//                         color: AppColors.bgCard,
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(
//                           color: AppColors.borderColor.withOpacity(0.2),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           const Icon(
//                             Icons.event_rounded,
//                             size: 16,
//                             color: AppColors.accentBlue,
//                           ),
//                           const SizedBox(width: 8),
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Payment Date',
//                                 style: TextStyle(
//                                   fontSize: r.getFontSize(10),
//                                   color: AppColors.textMuted,
//                                 ),
//                               ),
//                               const SizedBox(height: 2),
//                               Text(
//                                 DateFormat('dd-MM-yyyy').format(_paymentDate),
//                                 style: TextStyle(
//                                   fontSize: r.getFontSize(13),
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textPrimary,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 12),

//             // Payment term
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _fieldLabel('Payment Terms *', r),
//                   const SizedBox(height: 6),
//                   _styledDropdown(
//                     child: DropdownButton<String>(
//                       value: _selectedPaymentTerm,
//                       isExpanded: true,
//                       dropdownColor: AppColors.bgSurface,
//                       hint: Text(
//                         'Select Payment Term',
//                         style: TextStyle(
//                           color: AppColors.textMuted,
//                           fontSize: r.getFontSize(13),
//                         ),
//                       ),
//                       style: TextStyle(
//                         fontSize: r.getFontSize(13),
//                         color: AppColors.textPrimary,
//                       ),
//                       icon: const Icon(
//                         Icons.keyboard_arrow_down_rounded,
//                         color: AppColors.accentBlue,
//                         size: 20,
//                       ),
//                       items: _paymentTerms
//                           .map(
//                             (m) => DropdownMenuItem(
//                               value: m,
//                               child: Text(
//                                 m,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: TextStyle(fontSize: r.getFontSize(13)),
//                               ),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (v) =>
//                           setState(() => _selectedPaymentTerm = v),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ],
//     ),
//   );

//   // ── Section: Items ──────────────────────────────────────────────────────────

//   Widget _buildItemsSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.list_alt_rounded,
//     title: 'Payment Items *',
//     trailing: GestureDetector(
//       onTap: _addItem,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//         decoration: BoxDecoration(
//           gradient: AppColors.gradient,
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Icon(Icons.add, size: 14, color: Colors.white),
//             const SizedBox(width: 4),
//             Text(
//               'Add Item',
//               style: TextStyle(
//                 fontSize: r.getFontSize(12),
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//     child: _items.isEmpty
//         ? Container(
//             padding: const EdgeInsets.symmetric(vertical: 28),
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: Center(
//               child: Column(
//                 children: [
//                   const Icon(
//                     Icons.inbox_outlined,
//                     size: 36,
//                     color: AppColors.textMuted,
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'No items added yet. Tap "Add Item".',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(12),
//                       color: AppColors.textMuted,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           )
//         : Column(
//             children: [
//               // Info hint
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 8),
//                 child: Row(
//                   children: [
//                     const Icon(
//                       Icons.info_outline_rounded,
//                       size: 13,
//                       color: AppColors.textMuted,
//                     ),
//                     const SizedBox(width: 5),
//                     Text(
//                       '${_items.length} item${_items.length == 1 ? '' : 's'}',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(11),
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               ...List.generate(_items.length, (i) => _itemCard(i, r)),
//             ],
//           ),
//   );

//   Widget _itemCard(int index, ResponsiveHelper r) {
//     final item = _items[index];
//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.accentBlue.withOpacity(0.18)),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.04),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           // Header
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: const BorderRadius.only(
//                 topLeft: Radius.circular(12),
//                 topRight: Radius.circular(12),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Container(
//                   width: 24,
//                   height: 24,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: Center(
//                     child: Text(
//                       '${index + 1}',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: r.getFontSize(11),
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   'Payment Item ${index + 1}',
//                   style: TextStyle(
//                     fontSize: r.getFontSize(13),
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textSecond,
//                   ),
//                 ),
//                 const Spacer(),
//                 if (_items.length > 1)
//                   GestureDetector(
//                     onTap: () => _removeItem(index),
//                     child: Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 10,
//                         vertical: 5,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(
//                             Icons.delete_outline_rounded,
//                             size: 14,
//                             color: Colors.red.shade500,
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             'Remove',
//                             style: TextStyle(
//                               fontSize: r.getFontSize(11),
//                               color: Colors.red.shade500,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           // Fields
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Bill Date + Payment Made On
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Bill Date *', r),
//                           const SizedBox(height: 5),
//                           GestureDetector(
//                             onTap: () async {
//                               final d = await _pickDate(
//                                 item['date'] ?? DateTime.now(),
//                               );
//                               if (d != null) setState(() => item['date'] = d);
//                             },
//                             child: _dateChip(item['date'] ?? DateTime.now(), r),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Payment Made On *', r),
//                           const SizedBox(height: 5),
//                           GestureDetector(
//                             onTap: () async {
//                               final d = await _pickDate(
//                                 item['paymentMadeOn'] ?? DateTime.now(),
//                               );
//                               if (d != null)
//                                 setState(() => item['paymentMadeOn'] = d);
//                             },
//                             child: _dateChip(
//                               item['paymentMadeOn'] ?? DateTime.now(),
//                               r,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),

//                 // Bill Amount + Amount Due
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Bill Amount *', r),
//                           const SizedBox(height: 5),
//                           TextFormField(
//                             initialValue: (item['billAmount'] ?? 0.0)
//                                 .toString(),
//                             keyboardType: const TextInputType.numberWithOptions(
//                               decimal: true,
//                             ),
//                             style: TextStyle(
//                               fontSize: r.getFontSize(13),
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textPrimary,
//                             ),
//                             decoration: _inputDecWithPrefix('₹', r),
//                             onChanged: (v) => setState(
//                               () => item['billAmount'] =
//                                   double.tryParse(v) ?? 0.0,
//                             ),
//                             validator: (v) {
//                               final n = double.tryParse(v ?? '');
//                               return (n == null || n <= 0) ? 'Required' : null;
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Amount Due', r),
//                           const SizedBox(height: 5),
//                           TextFormField(
//                             initialValue: (item['amountDue'] ?? 0.0).toString(),
//                             keyboardType: const TextInputType.numberWithOptions(
//                               decimal: true,
//                             ),
//                             style: TextStyle(
//                               fontSize: r.getFontSize(13),
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textPrimary,
//                             ),
//                             decoration: _inputDecWithPrefix('₹', r),
//                             onChanged: (v) => setState(
//                               () =>
//                                   item['amountDue'] = double.tryParse(v) ?? 0.0,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),

//                 // Live total chip
//                 const SizedBox(height: 10),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 10,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue.withOpacity(0.07),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: AppColors.accentBlue.withOpacity(0.18),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Bill Amount',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                       ShaderMask(
//                         shaderCallback: (b) =>
//                             AppColors.gradient.createShader(b),
//                         blendMode: BlendMode.srcIn,
//                         child: Text(
//                           '₹${((item['billAmount'] ?? 0.0) as num).toStringAsFixed(2)}',
//                           style: TextStyle(
//                             fontSize: r.getFontSize(14),
//                             fontWeight: FontWeight.w800,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ── Section: Summary ────────────────────────────────────────────────────────

//   Widget _buildSummarySection(ResponsiveHelper r) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.05),
//           blurRadius: 8,
//           offset: const Offset(0, 2),
//         ),
//       ],
//     ),
//     child: Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(14),
//               topRight: Radius.circular(14),
//             ),
//           ),
//           child: Row(
//             children: [
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 blendMode: BlendMode.srcIn,
//                 child: const Icon(
//                   Icons.summarize_outlined,
//                   color: Colors.white,
//                   size: 17,
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Payment Summary',
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               _sumRow(
//                 'Total Bill Amount:',
//                 '₹${_subtotal.toStringAsFixed(2)}',
//                 r,
//               ),
//               _sumRow(
//                 'Total Amount Due:',
//                 '₹${_totalDue.toStringAsFixed(2)}',
//                 r,
//               ),
//               const SizedBox(height: 8),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 14,
//                   vertical: 12,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Grand Total:',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w700,
//                         fontSize: r.getFontSize(15),
//                       ),
//                     ),
//                     Text(
//                       '₹${(_subtotal + _totalDue).toStringAsFixed(2)}',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.w800,
//                         fontSize: r.getFontSize(18),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _sumRow(String label, String value, ResponsiveHelper r) => Padding(
//     padding: const EdgeInsets.only(bottom: 6),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: r.getFontSize(13),
//             color: AppColors.textSecond,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: r.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Section: Notes ──────────────────────────────────────────────────────────

//   Widget _buildNotesSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.sticky_note_2_outlined,
//     title: 'Notes',
//     child: TextFormField(
//       controller: _notesCtrl,
//       maxLines: 4,
//       minLines: 2,
//       style: TextStyle(
//         fontSize: r.getFontSize(13),
//         color: AppColors.textPrimary,
//       ),
//       decoration: _inputDec('Add any notes for the vendor...', r),
//     ),
//   );

//   // ── Shared helpers ──────────────────────────────────────────────────────────

//   Widget _card({
//     required ResponsiveHelper r,
//     required IconData icon,
//     required String title,
//     required Widget child,
//     Widget? trailing,
//   }) => Container(
//     decoration: BoxDecoration(
//       color: AppColors.bgSurface,
//       borderRadius: BorderRadius.circular(14),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.accentBlue.withOpacity(0.05),
//           blurRadius: 8,
//           offset: const Offset(0, 2),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: const BorderRadius.only(
//               topLeft: Radius.circular(14),
//               topRight: Radius.circular(14),
//             ),
//           ),
//           child: Row(
//             children: [
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 blendMode: BlendMode.srcIn,
//                 child: Icon(icon, color: Colors.white, size: 17),
//               ),
//               const SizedBox(width: 8),
//               Flexible(
//                 child: Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: r.getFontSize(14),
//                     fontWeight: FontWeight.w700,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ),
//               if (trailing != null) ...[const Spacer(), trailing],
//             ],
//           ),
//         ),
//         Padding(padding: const EdgeInsets.all(14), child: child),
//       ],
//     ),
//   );

//   Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
//     label,
//     style: TextStyle(
//       fontSize: r.getFontSize(12),
//       fontWeight: FontWeight.w600,
//       color: AppColors.textMuted,
//     ),
//   );

//   Widget _dateChip(DateTime date, ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: Row(
//       children: [
//         const Icon(Icons.event_rounded, size: 15, color: AppColors.accentBlue),
//         const SizedBox(width: 8),
//         Text(
//           DateFormat('dd-MM-yyyy').format(date),
//           style: TextStyle(
//             fontSize: r.getFontSize(13),
//             fontWeight: FontWeight.w600,
//             color: AppColors.textPrimary,
//           ),
//         ),
//       ],
//     ),
//   );

//   Widget _styledDropdown({required Widget child, bool enabled = true}) =>
//       Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         decoration: BoxDecoration(
//           color: enabled ? AppColors.bgCard : AppColors.bgItem,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         child: DropdownButtonHideUnderline(child: child),
//       );

//   InputDecoration _inputDec(
//     String hint,
//     ResponsiveHelper r, {
//     bool enabled = true,
//   }) => InputDecoration(
//     hintText: hint,
//     hintStyle: TextStyle(
//       fontSize: r.getFontSize(13),
//       color: AppColors.textMuted,
//     ),
//     filled: true,
//     fillColor: enabled ? AppColors.bgCard : AppColors.bgItem,
//     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     disabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//     ),
//     errorBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: Colors.redAccent, width: 1),
//     ),
//     focusedErrorBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
//     ),
//     errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
//   );

//   InputDecoration _inputDecWithPrefix(String prefix, ResponsiveHelper r) =>
//       InputDecoration(
//         prefixText: '$prefix  ',
//         prefixStyle: TextStyle(
//           fontSize: r.getFontSize(13),
//           color: AppColors.textMuted,
//           fontWeight: FontWeight.w500,
//         ),
//         hintText: '0.00',
//         hintStyle: TextStyle(
//           fontSize: r.getFontSize(13),
//           color: AppColors.textMuted,
//         ),
//         filled: true,
//         fillColor: AppColors.bgCard,
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 12,
//           vertical: 12,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.redAccent, width: 1),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
//         ),
//         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
//       );
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../services/core/api_service_auth.dart';
import '../../../services/payment/vendor_payment_service.dart';

class CreateVendorPayment extends StatefulWidget {
  final String organizationId;
  const CreateVendorPayment({super.key, required this.organizationId});

  @override
  State<CreateVendorPayment> createState() => _CreateVendorPaymentState();
}

class _CreateVendorPaymentState extends State<CreateVendorPayment> {
  final _formKey = GlobalKey<FormState>();

  // ── Payment terms ──────────────────────────────────────────────────────────
  static const List<String> _paymentTerms = [
    'Cash EOD',
    'weekly salary',
    'pay advance and balance after completion',
    'credit pay as you go',
  ];
  String? _selectedPaymentTerm;

  // ── Payment mode ───────────────────────────────────────────────────────────
  static const List<String> _paymentModes = [
    'Cash',
    'Bank Transfer',
    'Cheque',
    'UPI',
    'Credit Card',
    'Debit Card',
    'Net Banking',
    'Other',
  ];
  String? _selectedPaymentMode;

  // ── Vendor ─────────────────────────────────────────────────────────────────
  String? _vendorId;
  String _vendorName = '';
  bool _manualVendor = false;
  final _manualVendorCtrl = TextEditingController();
  List<Map<String, dynamic>> _vendors = [];
  bool _loadingVendors = true;

  // ── Project ────────────────────────────────────────────────────────────────
  String? _selectedProjectId;
  List<Map<String, dynamic>> _projects = [];
  bool _loadingProjects = true;

  // ── Payment date ───────────────────────────────────────────────────────────
  DateTime _paymentDate = DateTime.now();

  // ── Items ──────────────────────────────────────────────────────────────────
  final List<Map<String, dynamic>> _items = [
    {
      'itemName': '',
      'date': DateTime.now(),
      'billAmount': 0.0,
      'amountDue': 0.0,
      'paymentMadeOn': DateTime.now(),
    },
  ];

  // ── Notes ──────────────────────────────────────────────────────────────────
  final _notesCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadVendors();
    _loadProjects();
  }

  @override
  void dispose() {
    _manualVendorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // ── Loaders ────────────────────────────────────────────────────────────────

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
      _snack('Error loading vendors: $e', isError: true);
    }
  }

  Future<void> _loadProjects() async {
    try {
      final apiService = ApiService();
      // Use getAllProjects with orgId parameter
      final response = await apiService.getAllProjects(
        orgId: widget.organizationId,
      );
      if (mounted) {
        setState(() {
          if (response.success && response.data != null) {
            _projects = response.data!
                .map<Map<String, dynamic>>(
                  (p) => {
                    '_id': (p['_id'] ?? p['id'] ?? '').toString(),
                    'projectName': (p['projectName'] ?? p['name'] ?? 'Unnamed')
                        .toString(),
                  },
                )
                .toList();
          } else {
            _projects = [];
          }
          _loadingProjects = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingProjects = false);
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Future<DateTime?> _pickDate(DateTime initial) => showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    builder: (ctx, child) => Theme(
      data: ThemeData.light().copyWith(
        colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
      ),
      child: child!,
    ),
  );

  void _addItem() => setState(
    () => _items.add({
      'itemName': '',
      'date': DateTime.now(),
      'billAmount': 0.0,
      'amountDue': 0.0,
      'paymentMadeOn': DateTime.now(),
    }),
  );

  void _removeItem(int index) => setState(() => _items.removeAt(index));

  double get _subtotal => _items.fold(
    0,
    (s, i) => s + ((i['billAmount'] ?? 0.0) as num).toDouble(),
  );

  double get _totalDue =>
      _items.fold(0, (s, i) => s + ((i['amountDue'] ?? 0.0) as num).toDouble());

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;

    final vendor = _manualVendor ? _manualVendorCtrl.text.trim() : _vendorName;
    if (vendor.isEmpty) {
      _snack('Please select or enter a vendor', isError: true);
      return;
    }
    if (!_manualVendor && (_vendorId == null || _vendorId!.isEmpty)) {
      _snack('Please select a vendor from the dropdown', isError: true);
      return;
    }
    if (_selectedPaymentTerm == null) {
      _snack('Please select a payment term', isError: true);
      return;
    }
    if (_selectedPaymentMode == null) {
      _snack('Please select a payment mode', isError: true);
      return;
    }
    if (_items.isEmpty) {
      _snack('Add at least one item', isError: true);
      return;
    }
    if (_items.any((i) => ((i['billAmount'] ?? 0.0) as num) <= 0)) {
      _snack('Please enter valid bill amounts', isError: true);
      return;
    }

    setState(() => _submitting = true);

    final apiItems = _items
        .map(
          (item) => {
            'itemName': item['itemName'] ?? '',
            'date': DateFormat(
              'yyyy-MM-dd',
            ).format(item['date'] ?? DateTime.now()),
            'billAmount': item['billAmount'] ?? 0.0,
            'amountDue': item['amountDue'] ?? 0.0,
            'paymentMadeOn': DateFormat(
              'yyyy-MM-dd',
            ).format(item['paymentMadeOn'] ?? DateTime.now()),
          },
        )
        .toList();

    try {
      final resp = await VendorPaymentService.createVendorPayment(
        vendorId: _vendorId ?? '',
        organizationId: widget.organizationId,
        vendorName: vendor,
        paymentDate: _paymentDate,
        paymentMode: _selectedPaymentMode!,
        paidThrough: _selectedPaymentMode!,
        items: apiItems,
        totalAmount: _subtotal,
        totalDueAmount: _totalDue,
        notes: _notesCtrl.text.trim().isNotEmpty
            ? _notesCtrl.text.trim()
            : null,
      );

      if (resp.success) {
        _snack('Vendor payment created successfully');
        if (mounted) Navigator.of(context).pop(true);
      } else {
        _snack(resp.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVendorSection(r),
                const SizedBox(height: 14),
                _buildItemsSection(r),
                const SizedBox(height: 14),
                _buildSummarySection(r),
                const SizedBox(height: 14),
                _buildNotesSection(r),
                const SizedBox(height: 14),
                _buildSubmitButton(r),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── AppBar — no overflow, single back + title, no action buttons ───────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.of(context).pop(),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Vendor Payment',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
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
                'Create new payment',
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
  );

  // ── Full-width submit button at bottom (replaces appbar action buttons) ────

  Widget _buildSubmitButton(ResponsiveHelper r) => GestureDetector(
    onTap: _submitting ? null : _submit,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        gradient: _submitting ? null : AppColors.gradient,
        color: _submitting ? AppColors.bgCard : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: _submitting
            ? []
            : [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Center(
        child: _submitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Create Vendor Payment',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // SECTIONS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _buildVendorSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.store_outlined,
    title: 'Vendor Payment Details',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Vendor dropdown ──────────────────────────────────────────────
        _fieldLabel('Vendor', r),
        const SizedBox(height: 6),
        _loadingVendors
            ? const LinearProgressIndicator(
                color: AppColors.accentBlue,
                backgroundColor: AppColors.bgItem,
              )
            : _styledDropdown(
                enabled: !_manualVendor,
                child: DropdownButton<String>(
                  value: _vendorId,
                  isExpanded: true,
                  dropdownColor: Colors.white,
                  hint: Text(
                    'Select Vendor',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: r.getFontSize(13),
                    ),
                  ),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(13),
                    color: AppColors.textPrimary,
                  ),
                  icon: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: _manualVendor
                        ? AppColors.textMuted
                        : AppColors.accentBlue,
                    size: 20,
                  ),
                  onChanged: _manualVendor
                      ? null
                      : (v) => setState(() {
                          _vendorId = v;
                          final found = _vendors.firstWhere(
                            (x) => x['_id'] == v,
                            orElse: () => {},
                          );
                          _vendorName =
                              (found['vendorName'] ?? found['name'] ?? '')
                                  .toString();
                        }),
                  items: _vendors
                      .map(
                        (v) => DropdownMenuItem(
                          value: v['_id']?.toString(),
                          child: Text(
                            (v['vendorName'] ?? v['name'] ?? 'Unknown')
                                .toString(),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(13),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
        const SizedBox(height: 10),

        // ── Manual vendor toggle ─────────────────────────────────────────
        Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: Checkbox(
                value: _manualVendor,
                activeColor: AppColors.accentBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                onChanged: (v) => setState(() {
                  _manualVendor = v ?? false;
                  if (!_manualVendor) _manualVendorCtrl.clear();
                }),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Enter vendor name manually',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(11),
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
        if (_manualVendor) ...[
          const SizedBox(height: 8),
          TextFormField(
            controller: _manualVendorCtrl,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter vendor name', r),
            validator: (s) {
              if (_manualVendor && (s == null || s.trim().isEmpty)) {
                return 'Enter vendor name';
              }
              return null;
            },
          ),
        ],
        const SizedBox(height: 12),

        // ── Project + Date ───────────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Project', r),
                  const SizedBox(height: 6),
                  _loadingProjects
                      ? const LinearProgressIndicator(
                          color: AppColors.accentBlue,
                          backgroundColor: AppColors.bgItem,
                        )
                      : _styledDropdown(
                          child: DropdownButton<String>(
                            value: _selectedProjectId,
                            isExpanded: true,
                            dropdownColor: Colors.white,
                            hint: Text(
                              'Select Project',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: AppColors.textMuted,
                                fontSize: r.getFontSize(13),
                              ),
                            ),
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(13),
                              color: AppColors.textPrimary,
                            ),
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.accentBlue,
                              size: 20,
                            ),
                            onChanged: (v) =>
                                setState(() => _selectedProjectId = v),
                            items: _projects
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p['_id']?.toString(),
                                    child: Text(
                                      (p['projectName'] ?? 'Unnamed')
                                          .toString(),
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: r.getFontSize(13),
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Payment Date', r),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () async {
                      final d = await _pickDate(_paymentDate);
                      if (d != null) setState(() => _paymentDate = d);
                    },
                    child: _dateChip(_paymentDate, r),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Payment Mode + Terms ─────────────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Payment Mode', r),
                  const SizedBox(height: 6),
                  _styledDropdown(
                    child: DropdownButton<String>(
                      value: _selectedPaymentMode,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      hint: Text(
                        'Select Mode',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textMuted,
                          fontSize: r.getFontSize(13),
                        ),
                      ),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.accentBlue,
                        size: 20,
                      ),
                      onChanged: (v) =>
                          setState(() => _selectedPaymentMode = v),
                      items: _paymentModes
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                m,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(13),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Payment Terms', r),
                  const SizedBox(height: 6),
                  _styledDropdown(
                    child: DropdownButton<String>(
                      value: _selectedPaymentTerm,
                      isExpanded: true,
                      dropdownColor: Colors.white,
                      hint: Text(
                        'Select Term',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textMuted,
                          fontSize: r.getFontSize(13),
                        ),
                      ),
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.accentBlue,
                        size: 20,
                      ),
                      onChanged: (v) =>
                          setState(() => _selectedPaymentTerm = v),
                      items: _paymentTerms
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                m,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: r.getFontSize(13),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Items Section ──────────────────────────────────────────────────────────

  Widget _buildItemsSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.list_alt_rounded,
    title: 'Items',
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
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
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
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.inbox_outlined,
                    size: 36,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No items added yet. Tap "Add Item".',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(12),
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          )
        : Column(
            children: [
              // Table header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 24,
                      child: Text(
                        '#',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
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
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 90,
                      child: Text(
                        'Bill Amt',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const SizedBox(width: 30),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              ...List.generate(_items.length, (i) => _itemRow(i, r)),
            ],
          ),
  );

  Widget _itemRow(int index, ResponsiveHelper r) {
    final item = _items[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(12),
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item['itemName'] ?? '',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(13),
                color: AppColors.textPrimary,
              ),
              decoration: _dec('Item name').copyWith(isDense: true),
              onChanged: (v) => item['itemName'] = v,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 90,
            child: TextFormField(
              initialValue: (item['billAmount'] ?? 0.0).toString(),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.getFontSize(13),
                color: AppColors.textPrimary,
              ),
              decoration: _dec('0.00').copyWith(isDense: true),
              onChanged: (v) => setState(
                () => item['billAmount'] = double.tryParse(v) ?? 0.0,
              ),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return (n == null || n < 0) ? 'Invalid' : null;
              },
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 30,
            child: GestureDetector(
              onTap: _items.length > 1 ? () => _removeItem(index) : null,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _items.length > 1
                      ? Colors.red.withOpacity(0.08)
                      : AppColors.bgItem,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.delete_outline,
                  size: 16,
                  color: _items.length > 1 ? Colors.red : AppColors.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Summary Section ────────────────────────────────────────────────────────

  Widget _buildSummarySection(ResponsiveHelper r) => Container(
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.summarize_outlined,
                  color: Colors.white,
                  size: 15,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Payment Summary',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.getFontSize(12),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _sumRow(
                'Total Bill Amount',
                '₹${_subtotal.toStringAsFixed(2)}',
                r,
              ),
              const SizedBox(height: 6),
              _sumRow(
                'Total Amount Due',
                '₹${_totalDue.toStringAsFixed(2)}',
                r,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Grand Total',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: r.getFontSize(14),
                      ),
                    ),
                    Text(
                      '₹${(_subtotal + _totalDue).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: r.getFontSize(18),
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

  Widget _sumRow(String label, String value, ResponsiveHelper r) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(13),
          color: AppColors.textSecond,
        ),
      ),
      Text(
        value,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.getFontSize(13),
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );

  // ── Notes Section ──────────────────────────────────────────────────────────

  Widget _buildNotesSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.sticky_note_2_outlined,
    title: 'Notes',
    child: TextFormField(
      controller: _notesCtrl,
      maxLines: 4,
      minLines: 2,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: _inputDec('Add any notes for the vendor...', r),
    ),
  );

  // ══════════════════════════════════════════════════════════════════════════
  // SHARED HELPERS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _card({
    required ResponsiveHelper r,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) => Container(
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
            ),
          ),
          child: Row(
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
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(12),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.textPrimary,
                  ),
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

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _dateChip(DateTime date, ResponsiveHelper r) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.event_rounded, size: 15, color: AppColors.accentBlue),
        const SizedBox(width: 8),
        Text(
          DateFormat('dd MMM yyyy').format(date),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  Widget _styledDropdown({required Widget child, bool enabled = true}) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: enabled ? AppColors.bgCard : AppColors.bgItem,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: DropdownButtonHideUnderline(child: child),
      );

  InputDecoration _inputDec(
    String hint,
    ResponsiveHelper r, {
    bool enabled = true,
  }) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(13),
      color: AppColors.textMuted,
    ),
    filled: true,
    fillColor: enabled ? AppColors.bgCard : AppColors.bgItem,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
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
    errorStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: Colors.redAccent,
      fontSize: 10,
    ),
  );

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textMuted,
    ),
    filled: true,
    fillColor: AppColors.bgItem,
    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 9),
  );
}
