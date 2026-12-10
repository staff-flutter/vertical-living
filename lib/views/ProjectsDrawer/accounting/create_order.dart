// // ...existing code...
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/accounting/accounts_service.dart';
// import '../../../services/procurement/purchase_order_service.dart';

// class CreateOrderPage extends StatefulWidget {
//   final String organizationId;
//   const CreateOrderPage({super.key, required this.organizationId});

//   @override
//   State<CreateOrderPage> createState() => _CreateOrderPageState();
// }

// class _CreateOrderPageState extends State<CreateOrderPage> {
//   final _formKey = GlobalKey<FormState>();
//   PurchaseOrderService _service = PurchaseOrderService();

//   // Purchase Details
//   String? _vendorId;
//   String _vendorName = '';
//   bool _manualVendor = false;
//   final _manualVendorCtrl = TextEditingController();
//   List<Map<String, dynamic>> _vendors = [];
//   bool _loadingVendors = true;
//   DateTime _purchaseDate = DateTime.now();
//   DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));

//   // Items list
//   final List<Map<String, dynamic>> _items = [
//     {'name': '', 'quantity': 1, 'rate': 0.0}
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
//           SnackBar(content: Text('Failed to load vendors: ${response.message}')),
//         );
//       }
//     } catch (e) {
//       setState(() => _loadingVendors = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error loading vendors: $e')),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _manualVendorCtrl.dispose();
//     _notesCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _pickDate(bool isPurchaseDate) async {
//     final d = await showDatePicker(
//       context: context,
//       initialDate: isPurchaseDate ? _purchaseDate : _deliveryDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (d != null) {
//       setState(() {
//         if (isPurchaseDate) _purchaseDate = d;
//         else _deliveryDate = d;
//       });
//     }
//   }

//   void _addItem() {
//     setState(() => _items.add({'name': '', 'quantity': 1, 'rate': 0.0}));
//   }

//   void _removeItem(int index) {
//     setState(() => _items.removeAt(index));
//   }

//   double _calculateSubtotal() {
//     return _items.fold(0, (sum, item) => sum + ((item['quantity'] ?? 1) * (item['rate'] ?? 0.0)));
//   }

//   Future<void> _createOrder() async {
//     if (_formKey.currentState?.validate() != true) return;
//     if (_items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one item')));
//       return;
//     }

//     setState(() => _submitting = true);

//     final vendor = _manualVendor ? _manualVendorCtrl.text.trim() : _vendorName;
//     final subtotal = _calculateSubtotal();

//     // Validate required fields
//     if (vendor.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select or enter a vendor')));
//       setState(() => _submitting = false);
//       return;
//     }

//     if (_items.any((item) => item['name']?.toString().trim().isEmpty == true)) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all item names')));
//       setState(() => _submitting = false);
//       return;
//     }

//     // Convert items to API format
//     final apiItems = _items.map((item) => {
//       'itemName': item['name']?.toString() ?? '',
//       'quantity': item['quantity'] ?? 1,
//       'rate': item['rate'] ?? 0.0,
//     }).toList();

//     try {
//       final resp = await PurchaseOrderService.createPurchase(
//         vendorId: _vendorId ?? '',
//         organizationId: widget.organizationId,
//         vendorName: vendor,
//         deliveryAddress: 'Default Address',
//         deliveryDate: _deliveryDate,
//         purchaseDate: _purchaseDate,
//         items: apiItems,
//         totalAmount: subtotal,
//         discountPercentage: 0.0,
//         taxPercentage: 0.0,
//         notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
//       );

//       if (resp.success) {
//         Navigator.of(context).pop(true);
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order created successfully')));
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message)));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//     } finally {
//       setState(() => _submitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final purchaseDateLabel = DateFormat('dd-MM-yyyy').format(_purchaseDate);
//     final deliveryDateLabel = DateFormat('dd-MM-yyyy').format(_deliveryDate);
//     final subtotal = _calculateSubtotal();

//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
//         title: const Text('Create Order'),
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
//                         Text('Purchase Details', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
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
//                               const Text('Vendor', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
//                               const SizedBox(height: 6),
// _loadingVendors
//                                   ? const LinearProgressIndicator()
//                                   : _vendors.isEmpty
//                                       ? Container(
//                                           padding: const EdgeInsets.all(16),
//                                           decoration: BoxDecoration(
//                                             border: Border.all(color: Colors.grey),
//                                             borderRadius: BorderRadius.circular(4),
//                                           ),
//                                           child: const Text('No vendors found'),
//                                         )
//                                       : DropdownButtonFormField<String>(
//                                           value: _vendorName.isEmpty ? null : _vendorName,
//                                           items: [
//                                             const DropdownMenuItem(value: '', child: Text('Select Vendor')),
//                                             ..._vendors.map<DropdownMenuItem<String>>((vendor) {
//                                               final vendorName = vendor['vendorName']?.toString() ??
//                                                                vendor['name']?.toString() ??
//                                                                vendor['companyName']?.toString() ??
//                                                                'Unknown Vendor';
//                                               return DropdownMenuItem<String>(
//                                                 value: vendorName,
//                                                 child: Text(vendorName),
//                                               );
//                                             }).toList(),
//                                           ],
//                                           onChanged: _manualVendor ? null : (v) => setState(() {
//                                             _vendorName = v ?? '';
//                                             if (v != null && v.isNotEmpty) {
//                                               final selectedVendor = _vendors.firstWhere(
//                                                 (vendor) => (vendor['vendorName']?.toString() ??
//                                                            vendor['name']?.toString() ??
//                                                            vendor['companyName']?.toString()) == v,
//                                                 orElse: () => {},
//                                               );
//                                               _vendorId = selectedVendor['_id'];
//                                             } else {
//                                               _vendorId = null;
//                                             }
//                                             _manualVendor = false;
//                                             _manualVendorCtrl.clear();
//                                           }),
//                                           decoration: InputDecoration(
//                                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                                             isDense: true,
//                                             contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//                                           ),
//                                         ),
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
//                                       if (!_manualVendor) _manualVendorCtrl.clear();
//                                     }),
//                                   ),
//                                   const Text('Enter name manually', style: TextStyle(fontSize: 11)),
//                                 ],
//                               ),
//                               const SizedBox(height: 4),
//                               TextFormField(
//                                 controller: _manualVendorCtrl,
//                                 enabled: _manualVendor,
//                                 decoration: InputDecoration(
//                                   hintText: 'Enter Vendor name',
//                                   border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                                   isDense: true,
//                                   contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
//                               const Text('Purchase Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
//                               const SizedBox(height: 6),
//                               InkWell(
//                                 onTap: () => _pickDate(true),
//                                 child: InputDecorator(
//                                   decoration: InputDecoration(
//                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                                     isDense: true,
//                                     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//                                   ),
//                                   child: Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(purchaseDateLabel, style: const TextStyle(fontSize: 13)),
//                                       const Icon(Icons.calendar_today_outlined, size: 18),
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
//                               const Text('Delivery Date', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
//                               const SizedBox(height: 6),
//                               InkWell(
//                                 onTap: () => _pickDate(false),
//                                 child: InputDecorator(
//                                   decoration: InputDecoration(
//                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                                     isDense: true,
//                                     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//                                   ),
//                                   child: Row(
//                                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(deliveryDateLabel, style: const TextStyle(fontSize: 13)),
//                                       const Icon(Icons.calendar_today_outlined, size: 18),
//                                     ],
//                                   ),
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
//                       Text('Items *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//                     ],
//                   ),
//                   ElevatedButton.icon(
//                     onPressed: _addItem,
//                     icon: const Icon(Icons.add, size: 18),
//                     label: const Text('Add Item'),
//                     style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),

//               // Items table
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: DataTable(
//                   columns: const [
//                     DataColumn(label: Text('#')),
//                     DataColumn(label: Text('Item Name *')),
//                     DataColumn(label: Text('Quantity')),
//                     DataColumn(label: Text('Rate *')),
//                     DataColumn(label: Text('Total')),
//                     DataColumn(label: Text('Action')),
//                   ],
//                   rows: List.generate(
//                     _items.length,
//                         (i) => DataRow(cells: [
//                       DataCell(Text('${i + 1}')),
//                       DataCell(
//                         SizedBox(
//                           width: 150,
//                           child: TextFormField(
//                             initialValue: _items[i]['name'],
//                             onChanged: (v) => _items[i]['name'] = v,
//                             decoration: InputDecoration(
//                               hintText: 'Enter item name',
//                               border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                               isDense: true,
//                               contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataCell(
//                         SizedBox(
//                           width: 80,
//                           child: TextFormField(
//                             initialValue: _items[i]['quantity'].toString(),
//                             keyboardType: TextInputType.number,
//                             onChanged: (v) => _items[i]['quantity'] = int.tryParse(v) ?? 1,
//                             decoration: InputDecoration(
//                               border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                               isDense: true,
//                               contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataCell(
//                         SizedBox(
//                           width: 100,
//                           child: TextFormField(
//                             initialValue: _items[i]['rate'].toString(),
//                             keyboardType: TextInputType.number,
//                             onChanged: (v) => _items[i]['rate'] = double.tryParse(v) ?? 0.0,
//                             decoration: InputDecoration(
//                               border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                               isDense: true,
//                               contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//                             ),
//                           ),
//                         ),
//                       ),
//                       DataCell(
//                         Text('₹ ${((_items[i]['quantity'] ?? 1) * (_items[i]['rate'] ?? 0.0)).toStringAsFixed(2)}'),
//                       ),
//                       DataCell(
//                         IconButton(
//                           icon: const Icon(Icons.delete, size: 18, color: Colors.red),
//                           onPressed: _items.length > 1 ? () => _removeItem(i) : null,
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                         ),
//                       ),
//                     ]),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Container(
//                 padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//                 decoration: BoxDecoration(
//                   color: Colors.blue.shade50,
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     const Text('Subtotal:', style: TextStyle(fontWeight: FontWeight.w600)),
//                     const SizedBox(width: 12),
//                     Text('₹ ${subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue)),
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
//                         Text('Additional Information', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     const Text('Notes', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
//                     const SizedBox(height: 6),
//                     TextFormField(
//                       controller: _notesCtrl,
//                       maxLines: 3,
//                       decoration: InputDecoration(
//                         hintText: 'Add any notes for the Vendor...',
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
//                         isDense: true,
//                         contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
//                       onPressed: _submitting ? null : () => Navigator.of(context).pop(),
//                       style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
//                       child: const Text('Cancel'),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: _submitting ? null : _createOrder,
//                       style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
//                       child: _submitting
//                           ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//                           : const Text('Create Order'),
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
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/accounting/accounts_service.dart';
import '../../../services/procurement/purchase_order_service.dart';

class CreateOrderPage extends StatefulWidget {
  final String organizationId;
  const CreateOrderPage({super.key, required this.organizationId});

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  final _formKey = GlobalKey<FormState>();

  String? _vendorId;
  String _vendorName = '';
  bool _manualVendor = false;
  final _manualVendorCtrl = TextEditingController();
  List<Map<String, dynamic>> _vendors = [];
  bool _loadingVendors = true;

  DateTime _purchaseDate = DateTime.now();
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));

  final List<Map<String, dynamic>> _items = [
    {'name': '', 'quantity': 1, 'rate': 0.0},
  ];

  final _notesCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadVendors();
  }

  @override
  void dispose() {
    _manualVendorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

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

  Future<void> _pickDate(bool isPurchaseDate) async {
    final d = await showDatePicker(
      context: context,
      initialDate: isPurchaseDate ? _purchaseDate : _deliveryDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
        ),
        child: child!,
      ),
    );
    if (d != null) {
      setState(() {
        if (isPurchaseDate)
          _purchaseDate = d;
        else
          _deliveryDate = d;
      });
    }
  }

  void _addItem() =>
      setState(() => _items.add({'name': '', 'quantity': 1, 'rate': 0.0}));

  void _removeItem(int index) => setState(() => _items.removeAt(index));

  double get _subtotal => _items.fold(
    0,
    (sum, item) => sum + ((item['quantity'] ?? 1) * (item['rate'] ?? 0.0)),
  );

  Future<void> _createOrder() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_items.isEmpty) {
      _showSnack('Add at least one item');
      return;
    }
    final vendor = _manualVendor ? _manualVendorCtrl.text.trim() : _vendorName;
    if (vendor.isEmpty) {
      _showSnack('Please select or enter a vendor');
      return;
    }
    if (_items.any((item) => item['name']?.toString().trim().isEmpty == true)) {
      _showSnack('Please fill all item names');
      return;
    }

    setState(() => _submitting = true);
    try {
      final apiItems = _items
          .map(
            (item) => {
              'itemName': item['name']?.toString() ?? '',
              'quantity': item['quantity'] ?? 1,
              'rate': item['rate'] ?? 0.0,
            },
          )
          .toList();

      final resp = await PurchaseOrderService.createPurchase(
        vendorId: _vendorId ?? '',
        organizationId: widget.organizationId,
        vendorName: vendor,
        deliveryAddress: 'Default Address',
        deliveryDate: _deliveryDate,
        purchaseDate: _purchaseDate,
        items: apiItems,
        totalAmount: _subtotal,
        discountPercentage: 0.0,
        taxPercentage: 0.0,
        notes: _notesCtrl.text.trim().isNotEmpty
            ? _notesCtrl.text.trim()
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

  void _showSnack(String msg, {bool isError = true}) {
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

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVendorCard(r),
                const SizedBox(height: 14),
                _buildDatesCard(r),
                const SizedBox(height: 14),
                _buildItemsCard(r),
                const SizedBox(height: 14),
                _buildSummaryCard(r),
                const SizedBox(height: 14),
                _buildNotesCard(r),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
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
      onPressed: () => Navigator.of(context).pop(),
    ),
    title: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Purchase Order',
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
            onPressed: _submitting ? null : _createOrder,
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
                    'Create Order',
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
        padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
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

  Widget _buildVendorCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.store_outlined,
      title: 'Vendor Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                              value: _vendorName.isEmpty ? null : _vendorName,
                              isExpanded: true,
                              dropdownColor: AppColors.bgSurface,
                              hint: Text(
                                'Select Vendor',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: r.getFontSize(13),
                                ),
                              ),
                              style: TextStyle(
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
                                      _vendorName = v ?? '';
                                      if (v != null && v.isNotEmpty) {
                                        final sel = _vendors.firstWhere(
                                          (vend) =>
                                              (vend['vendorName']?.toString() ??
                                                  vend['name']?.toString() ??
                                                  '') ==
                                              v,
                                          orElse: () => {},
                                        );
                                        _vendorId = sel['_id'];
                                      } else {
                                        _vendorId = null;
                                      }
                                    }),
                              items: [
                                DropdownMenuItem(
                                  value: '',
                                  child: Text(
                                    'Select Vendor',
                                    style: TextStyle(
                                      color: AppColors.textMuted,
                                      fontSize: r.getFontSize(13),
                                    ),
                                  ),
                                ),
                                ..._vendors.map((v) {
                                  final name =
                                      v['vendorName']?.toString() ??
                                      v['name']?.toString() ??
                                      'Unknown';
                                  return DropdownMenuItem(
                                    value: name,
                                    child: Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: r.getFontSize(13),
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  );
                                }),
                              ],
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
                        const SizedBox(width: 6),
                        Text(
                          'Manual Entry',
                          style: TextStyle(
                            fontSize: r.getFontSize(12),
                            color: AppColors.textSecond,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _manualVendorCtrl,
                      enabled: _manualVendor,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter vendor name', r),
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

  Widget _buildDatesCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.calendar_today_outlined,
      title: 'Dates',
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Purchase Date', r),
                const SizedBox(height: 6),
                _datePickerWidget(
                  label: 'Purchase Date',
                  date: _purchaseDate,
                  onTap: () => _pickDate(true),
                  r: r,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _fieldLabel('Delivery Date', r),
                const SizedBox(height: 6),
                _datePickerWidget(
                  label: 'Delivery Date',
                  date: _deliveryDate,
                  onTap: () => _pickDate(false),
                  r: r,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemsCard(ResponsiveHelper r) {
    return _card(
      r: r,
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
                  fontSize: r.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                SizedBox(width: 24, child: _hdrText('#', r)),
                Expanded(flex: 3, child: _hdrText('Item Name *', r)),
                const SizedBox(width: 6),
                SizedBox(
                  width: 56,
                  child: _hdrText('Qty', r, align: TextAlign.center),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 70,
                  child: _hdrText('Rate', r, align: TextAlign.right),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 70,
                  child: _hdrText('Total', r, align: TextAlign.right),
                ),
                const SizedBox(width: 32),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(_items.length, (i) => _itemRow(i, r)),
          // Subtotal
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Subtotal',
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withOpacity(0.85),
                  ),
                ),
                Text(
                  '₹${_subtotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: r.getFontSize(15),
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemRow(int index, ResponsiveHelper r) {
    final item = _items[index];
    final total = ((item['quantity'] ?? 1) * (item['rate'] ?? 0.0));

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
            width: 24,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item['name'],
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              decoration: _compactDec('Item name'),
              onChanged: (v) => item['name'] = v,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 56,
            child: TextFormField(
              initialValue: item['quantity'].toString(),
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              decoration: _compactDec('1'),
              textAlign: TextAlign.center,
              onChanged: (v) {
                setState(() {
                  item['quantity'] = int.tryParse(v) ?? 1;
                });
              },
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 70,
            child: TextFormField(
              initialValue: item['rate'].toString(),
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              decoration: _compactDec('0'),
              textAlign: TextAlign.right,
              onChanged: (v) {
                setState(() {
                  item['rate'] = double.tryParse(v) ?? 0.0;
                });
              },
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 70,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Text(
                '₹${total.toStringAsFixed(2)}',
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: r.getFontSize(11),
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: _items.length > 1 ? () => _removeItem(index) : null,
            child: Container(
              width: 32,
              height: 44,
              decoration: BoxDecoration(
                color: _items.length > 1
                    ? Colors.red.withOpacity(0.08)
                    : AppColors.bgItem,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 16,
                color: _items.length > 1
                    ? Colors.redAccent
                    : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(ResponsiveHelper r) => Container(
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
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14),
              topRight: Radius.circular(14),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.summarize_outlined,
                color: AppColors.textSecond,
                size: 17,
              ),
              const SizedBox(width: 8),
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: r.getFontSize(14),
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
              _sumRow('Subtotal:', '₹${_subtotal.toStringAsFixed(2)}', r),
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
                      'Total Amount:',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: r.getFontSize(15),
                      ),
                    ),
                    Text(
                      '₹${_subtotal.toStringAsFixed(2)}',
                      style: TextStyle(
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

  Widget _buildNotesCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.sticky_note_2_outlined,
    title: 'Additional Information',
    child: TextFormField(
      controller: _notesCtrl,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: _inputDec('Add any notes for the vendor...', r),
      maxLines: 4,
      minLines: 2,
    ),
  );

  Widget _hdrText(String t, ResponsiveHelper r, {TextAlign? align}) => Text(
    t,
    textAlign: align,
    style: TextStyle(
      fontSize: r.getFontSize(11),
      fontWeight: FontWeight.w700,
      color: AppColors.textSecond,
    ),
  );

  Widget _sumRow(
    String label,
    String value,
    ResponsiveHelper r, {
    Color? valueColor,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: r.getFontSize(13),
            color: AppColors.textSecond,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: r.getFontSize(13),
            fontWeight: FontWeight.w600,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );

  Widget _datePickerWidget({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    required ResponsiveHelper r,
  }) => GestureDetector(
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
                  fontSize: r.getFontSize(10),
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('dd-MM-yyyy').format(date),
                style: TextStyle(
                  fontSize: r.getFontSize(13),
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

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _card({
    required ResponsiveHelper r,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) => Container(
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
              Icon(icon, color: AppColors.textSecond, size: 17),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: r.getFontSize(14),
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

  InputDecoration _inputDec(String hint, ResponsiveHelper r) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontSize: r.getFontSize(13),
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

  InputDecoration _compactDec(String hint) => InputDecoration(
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
