// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../../../services/accounting/customers/customer_section_apis.dart';
// import '../../../services/accounting/sales_order_service.dart';
// import '../../../services/accounting/bills_service.dart';

// class CreateSalesOrderPage extends StatefulWidget {
//   final String organizationId;
//   const CreateSalesOrderPage({super.key, required this.organizationId});

//   @override
//   State<CreateSalesOrderPage> createState() => _CreateSalesOrderPageState();
// }

// class _CreateSalesOrderPageState extends State<CreateSalesOrderPage> {
//   final _formKey = GlobalKey<FormState>();
//   bool _isSubmitting = false;
//   bool _loadingCustomers = false;

//   // Fields
//   final _customerCtrl = TextEditingController();
//   final _salesPersonCtrl = TextEditingController();
//   final _remarksCtrl = TextEditingController();
//   final _notesCtrl = TextEditingController();

//   bool _manualCustomer = true;
//   String? _selectedCustomerId;
//   List<Map<String, dynamic>> _customers = [];
//   DateTime _salesDate = DateTime.now();
//   DateTime _shipmentDate = DateTime.now().add(const Duration(days: 7));

//   // Items
//   List<Map<String, dynamic>> _items = [];

//   // Taxes
//   double _discountPercent = 0;
//   double _taxPercent = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadCustomers();

//   }

//   void _loadCustomers() async {
//     setState(() => _loadingCustomers = true);

//     final queryParams = {
//       'organizationId': widget.organizationId,
//     };

//     final response = await CustomerSectionApiService.getAllCustomerNames(widget.organizationId);

//     setState(() {
//       _loadingCustomers = false;
//       if (response.success && response.data != null) {
//         _customers = List<Map<String, dynamic>>.from(response.data!);
//         } else {
//         _customers = [];
//       }
//     });
//   }
//   void _addItem() {
//     showDialog(
//       context: context,
//       builder: (context) => _AddItemDialog(
//         onAdd: (item) {
//           setState(() => _items.add(item));
//         },
//       ),
//     );
//   }

//   void _removeItem(int index) {
//     setState(() {
//       _items.removeAt(index);
//     });
//   }

//   double _calculateSubtotal() {
//     return _items.fold(0.0, (sum, item) => sum + (item['total'] ?? 0.0));
//   }

//   double _calculateGrandTotal() {
//     double sub = _calculateSubtotal();
//     double discount = (sub * _discountPercent) / 100;
//     double taxable = sub - discount;
//     double tax = (taxable * _taxPercent) / 100;
//     return taxable + tax;
//   }

//   Future<void> _createOrder() async {
//     if (!_formKey.currentState!.validate()) return;
//     if (_items.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please add at least one item")));
//       return;
//     }

//     setState(() => _isSubmitting = true);

//     try {
//       final res = await SalesOrderService.createOrder(
//         organizationId: widget.organizationId,
//         customerName: _customerCtrl.text,
//         salesPerson: _salesPersonCtrl.text.isEmpty ? null : _salesPersonCtrl.text,
//         salesOrderDate: _salesDate.toIso8601String(),
//         expectedShipmentDate: _shipmentDate.toIso8601String(),
//         items: _items,
//         discountPercentage: _discountPercent,
//         taxPercentage: _taxPercent,
//         customerNotes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
//         subject: _remarksCtrl.text.isEmpty ? null : _remarksCtrl.text, // Mapping remarks to subject
//       );

//       if (res.success) {
//         Navigator.pop(context, true);
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
//     } finally {
//       setState(() => _isSubmitting = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(title: const Text("Create Order"), elevation: 1, backgroundColor: Colors.white, foregroundColor: Colors.black),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _buildDetailsCard(),
//               const SizedBox(height: 16),
//               _buildItemsCard(),
//               const SizedBox(height: 16),
//               _buildTaxCard(),
//               const SizedBox(height: 16),
//               _buildSummaryCard(),
//               const SizedBox(height: 16),
//               _buildNotesCard(),
//               const SizedBox(height: 24),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
//                   const SizedBox(width: 12),
//                   ElevatedButton(
//                     onPressed: _isSubmitting ? null : _createOrder,
//                     style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//                     child: _isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text("Create Order"),
//                   ),
//                 ],
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailsCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Sales Order Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _label("Customer"),
//                        _loadingCustomers
//                           ? const CircularProgressIndicator()
//                           : DropdownButtonFormField<String>(
//                               value: _selectedCustomerId,
//                               decoration: _inputDecoration("Select customer"),
//                               items: _customers.map((c) => DropdownMenuItem<String>(
//                                 value: c['_id'] as String?,
//                                 child: Text(c['customerName'] ?? c['name'] ?? 'Unknown'),
//                               )).toList(),
//                               onChanged: (v) {
//                                 setState(() {
//                                   _selectedCustomerId = v;
//                                   final customer = _customers.firstWhere((c) => c['_id'] == v);
//                                   _customerCtrl.text = customer['customerName'] ?? customer['name'] ?? '';
//                                 });
//                               },
//                               validator: (v) => v == null ? "Required" : null,
//                             ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 TextButton(
//                   onPressed: () => setState(() => _manualCustomer = !_manualCustomer),
//                   child: Text(_manualCustomer ? "Select from list" : "Manual entry"),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _label("Sales Person"),
//                     TextFormField(controller: _salesPersonCtrl, decoration: _inputDecoration("Enter sales person name")),
//                   ],
//                 )),
//                 const SizedBox(width: 16),
//                 Expanded(child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _label("Remarks"),
//                     TextFormField(controller: _remarksCtrl, decoration: _inputDecoration("Enter Remarks")),
//                   ],
//                 )),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(child: _datePicker("Sales Order Date", _salesDate, (d) => _salesDate = d)),
//                 const SizedBox(width: 16),
//                 Expanded(child: _datePicker("Expected Shipment Date", _shipmentDate, (d) => _shipmentDate = d)),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildItemsCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text("Order Items *", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
//                 ElevatedButton.icon(
//                   onPressed: _addItem,
//                   icon: const Icon(Icons.add, size: 16),
//                   label: const Text("Add Item"),
//                   style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//                 )
//               ],
//             ),
//             const SizedBox(height: 16),
//             if (_items.isEmpty)
//               const Padding(padding: EdgeInsets.all(20), child: Center(child: Text("No items added yet.")))
//             else
//               ...List.generate(_items.length, (index) {
//                 final item = _items[index];
//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 12),
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(8)),
//                   child: Row(
//                     children: [
//                       Text("${index + 1}."),
//                       const SizedBox(width: 8),
//                       Expanded(flex: 3, child: TextFormField(
//                         initialValue: item['itemName'],
//                         decoration: _inputDecoration("Item Name"),
//                         onChanged: (v) => item['itemName'] = v,
//                       )),
//                       const SizedBox(width: 8),
//                       Expanded(flex: 1, child: TextFormField(
//                         initialValue: item['quantity'].toString(),
//                         keyboardType: TextInputType.number,
//                         decoration: _inputDecoration("Qty"),
//                         onChanged: (v) {
//                           setState(() {
//                             item['quantity'] = double.tryParse(v) ?? 0;
//                             item['total'] = (item['quantity'] * item['rate']);
//                           });
//                         },
//                       )),
//                       const SizedBox(width: 8),
//                       Expanded(flex: 1, child: TextFormField(
//                         initialValue: item['rate'].toString(),
//                         keyboardType: TextInputType.number,
//                         decoration: _inputDecoration("Rate"),
//                         onChanged: (v) {
//                           setState(() {
//                             item['rate'] = double.tryParse(v) ?? 0;
//                             item['total'] = (item['quantity'] * item['rate']);
//                           });
//                         },
//                       )),
//                       const SizedBox(width: 8),
//                       Text("₹${(item['total'] ?? 0).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
//                       IconButton(onPressed: () => _removeItem(index), icon: const Icon(Icons.delete, color: Colors.grey, size: 20))
//                     ],
//                   ),
//                 );
//               }),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTaxCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Discount & Tax", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _label("Discount Percentage (%)"),
//                     TextFormField(
//                       initialValue: "0",
//                       keyboardType: TextInputType.number,
//                       decoration: _inputDecoration("0"),
//                       onChanged: (v) => setState(() => _discountPercent = double.tryParse(v) ?? 0),
//                     ),
//                   ],
//                 )),
//                 const SizedBox(width: 16),
//                 Expanded(child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _label("Tax Percentage (%)"),
//                     TextFormField(
//                       initialValue: "0",
//                       keyboardType: TextInputType.number,
//                       decoration: _inputDecoration("0"),
//                       onChanged: (v) => setState(() => _taxPercent = double.tryParse(v) ?? 0),
//                     ),
//                   ],
//                 )),
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSummaryCard() {
//     return Card(
//       color: Colors.blue.shade50,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//               const Text("Subtotal:"),
//               Text("₹${_calculateSubtotal().toStringAsFixed(2)}"),
//             ]),
//             const SizedBox(height: 8),
//             Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//               const Text("Grand Total:", style: TextStyle(fontWeight: FontWeight.bold)),
//               Text("₹${_calculateGrandTotal().toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 16)),
//             ]),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildNotesCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Additional Information", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 8),
//             TextFormField(
//               controller: _notesCtrl,
//               maxLines: 3,
//               decoration: _inputDecoration("Add any notes for the customer..."),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _label(String text) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)));

//   InputDecoration _inputDecoration(String hint) {
//     return InputDecoration(
//       hintText: hint,
//       isDense: true,
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     );
//   }

//   Widget _datePicker(String label, DateTime date, Function(DateTime) onChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _label(label),
//         InkWell(
//           onTap: () async {
//             final d = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
//             if (d != null) setState(() => onChanged(d));
//           },
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//             decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(4)),
//             child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//               Text(DateFormat('dd-MM-yyyy').format(date)),
//               const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
//             ]),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class _AddItemDialog extends StatefulWidget {
//   final Function(Map<String, dynamic>) onAdd;
//   const _AddItemDialog({required this.onAdd});

//   @override
//   State<_AddItemDialog> createState() => _AddItemDialogState();
// }

// class _AddItemDialogState extends State<_AddItemDialog> {
//   final _itemNameCtrl = TextEditingController();
//   final _quantityCtrl = TextEditingController(text: '1');
//   final _rateCtrl = TextEditingController(text: '0');
//   final _formKey = GlobalKey<FormState>();

//   double get _total => (double.tryParse(_quantityCtrl.text) ?? 0) * (double.tryParse(_rateCtrl.text) ?? 0);

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       title: const Text('Add Item'),
//       content: Form(
//         key: _formKey,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextFormField(
//               controller: _itemNameCtrl,
//               decoration: const InputDecoration(labelText: 'Item Name *', border: OutlineInputBorder()),
//               validator: (v) => v?.isEmpty == true ? 'Required' : null,
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextFormField(
//                     controller: _quantityCtrl,
//                     keyboardType: TextInputType.number,
//                     decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()),
//                     onChanged: (_) => setState(() {}),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: TextFormField(
//                     controller: _rateCtrl,
//                     keyboardType: TextInputType.number,
//                     decoration: const InputDecoration(labelText: 'Rate', border: OutlineInputBorder()),
//                     onChanged: (_) => setState(() {}),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Text('Total: ₹${_total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: const Text('Cancel'),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             if (_formKey.currentState!.validate()) {
//               widget.onAdd({
//                 'itemName': _itemNameCtrl.text,
//                 'quantity': double.tryParse(_quantityCtrl.text) ?? 1,
//                 'rate': double.tryParse(_rateCtrl.text) ?? 0,
//                 'total': _total,
//               });
//               Navigator.pop(context);
//             }
//           },
//           child: const Text('Add'),
//         ),
//       ],
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/accounting/customers/customer_section_apis.dart';
import '../../../services/accounting/sales_order_service.dart';

class CreateSalesOrderPage extends StatefulWidget {
  final String organizationId;
  const CreateSalesOrderPage({super.key, required this.organizationId});

  @override
  State<CreateSalesOrderPage> createState() => _CreateSalesOrderPageState();
}

class _CreateSalesOrderPageState extends State<CreateSalesOrderPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;
  bool _loadingCustomers = false;

  final _customerCtrl = TextEditingController();
  final _salesPersonCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _selectedCustomerId;
  List<Map<String, dynamic>> _customers = [];
  DateTime _salesDate = DateTime.now();
  DateTime _shipmentDate = DateTime.now().add(const Duration(days: 7));

  List<Map<String, dynamic>> _items = [];
  double _discountPercent = 0;
  double _taxPercent = 0;

  // ── Computed ───────────────────────────────────────────────────────────────
  double get _subtotal =>
      _items.fold(0.0, (s, i) => s + ((i['total'] as num?)?.toDouble() ?? 0));
  double get _discountAmount => _subtotal * _discountPercent / 100;
  double get _taxAmount => (_subtotal - _discountAmount) * _taxPercent / 100;
  double get _grandTotal => _subtotal - _discountAmount + _taxAmount;

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _customerCtrl.dispose();
    _salesPersonCtrl.dispose();
    _remarksCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _loadCustomers() async {
    setState(() => _loadingCustomers = true);
    final response = await CustomerSectionApiService.getAllCustomerNames(
      widget.organizationId,
    );
    setState(() {
      _loadingCustomers = false;
      _customers = response.success && response.data != null
          ? List<Map<String, dynamic>>.from(response.data!)
          : [];
    });
  }

  void _addItem() {
    showDialog(
      context: context,
      builder: (context) =>
          _AddItemDialog(onAdd: (item) => setState(() => _items.add(item))),
    );
  }

  void _removeItem(int index) => setState(() => _items.removeAt(index));

  Future<void> _createOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_items.isEmpty) {
      _showSnack('Please add at least one item');
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      final res = await SalesOrderService.createOrder(
        organizationId: widget.organizationId,
        customerName: _customerCtrl.text,
        salesPerson: _salesPersonCtrl.text.isEmpty
            ? null
            : _salesPersonCtrl.text,
        salesOrderDate: _salesDate.toIso8601String(),
        expectedShipmentDate: _shipmentDate.toIso8601String(),
        items: _items,
        discountPercentage: _discountPercent,
        taxPercentage: _taxPercent,
        customerNotes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
        subject: _remarksCtrl.text.isEmpty ? null : _remarksCtrl.text,
      );
      if (res.success) {
        Navigator.pop(context, true);
      } else {
        _showSnack(res.message);
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      setState(() => _isSubmitting = false);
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
                _buildDetailsCard(r),
                const SizedBox(height: 14),
                _buildItemsCard(r),
                const SizedBox(height: 14),
                _buildDiscountTaxCard(r),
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

  // ── AppBar ─────────────────────────────────────────────────────────────────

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
      onPressed: () => Navigator.of(context).pop(false),
    ),
    title: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Sales Order',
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
            gradient: _isSubmitting ? null : AppColors.gradient,
            color: _isSubmitting ? AppColors.bgItem : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ElevatedButton(
            onPressed: _isSubmitting ? null : _createOrder,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Create',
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

  // ── Details Card ───────────────────────────────────────────────────────────

  Widget _buildDetailsCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.description_outlined,
      title: 'Sales Order Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Customer', r),
          const SizedBox(height: 6),
          _loadingCustomers
              ? const LinearProgressIndicator(
                  color: AppColors.accentBlue,
                  backgroundColor: AppColors.bgItem,
                )
              : _styledDropdown(
                  child: DropdownButton<String>(
                    value: _selectedCustomerId,
                    isExpanded: true,
                    dropdownColor: AppColors.bgSurface,
                    hint: Text(
                      'Select customer',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: r.getFontSize(13),
                      ),
                    ),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.accentBlue,
                      size: 20,
                    ),
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    items: _customers
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c['_id'] as String?,
                            child: Text(
                              c['customerName'] ?? c['name'] ?? 'Unknown',
                              style: TextStyle(
                                fontSize: r.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedCustomerId = v;
                        final c = _customers.firstWhere((c) => c['_id'] == v);
                        _customerCtrl.text =
                            c['customerName'] ?? c['name'] ?? '';
                      });
                    },
                  ),
                ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Sales Person', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _salesPersonCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter sales person', r),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Remarks', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _remarksCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter remarks', r),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Order Date', r),
                    const SizedBox(height: 6),
                    _datePickerWidget(
                      label: 'Order Date',
                      date: _salesDate,
                      onTap: () async {
                        final d = await _pickDate(_salesDate);
                        if (d != null) setState(() => _salesDate = d);
                      },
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
                    _fieldLabel('Shipment Date', r),
                    const SizedBox(height: 6),
                    _datePickerWidget(
                      label: 'Shipment Date',
                      date: _shipmentDate,
                      onTap: () async {
                        final d = await _pickDate(_shipmentDate);
                        if (d != null) setState(() => _shipmentDate = d);
                      },
                      r: r,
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

  // ── Items Card ─────────────────────────────────────────────────────────────

  Widget _buildItemsCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.list_alt_rounded,
      title: 'Order Items *',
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
                    const Icon(
                      Icons.inbox_outlined,
                      size: 36,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No items added yet.\nTap "Add Item" to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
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
                ...List.generate(_items.length, (index) {
                  final item = _items[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              topRight: Radius.circular(12),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradient,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Item ${index + 1}',
                                style: TextStyle(
                                  fontSize: r.getFontSize(13),
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () => _removeItem(index),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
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
                        ),
                        // Fields
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _fieldLabel('Item Name', r),
                              const SizedBox(height: 6),
                              TextFormField(
                                initialValue: item['itemName'],
                                style: TextStyle(
                                  fontSize: r.getFontSize(13),
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _inputDec('Enter item name', r),
                                onChanged: (v) => item['itemName'] = v,
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? 'Required'
                                    : null,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('Quantity', r),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          initialValue: item['quantity']
                                              .toString(),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          style: TextStyle(
                                            fontSize: r.getFontSize(14),
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                          decoration: _inputDecWithPrefix(
                                            'Qty',
                                            r,
                                          ),
                                          onChanged: (v) {
                                            setState(() {
                                              item['quantity'] =
                                                  double.tryParse(v) ?? 0;
                                              item['total'] =
                                                  (item['quantity'] as num) *
                                                  (item['rate'] as num);
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _fieldLabel('Rate (₹)', r),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          initialValue: item['rate'].toString(),
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          style: TextStyle(
                                            fontSize: r.getFontSize(14),
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                          decoration: _inputDecWithPrefix(
                                            '₹',
                                            r,
                                          ),
                                          onChanged: (v) {
                                            setState(() {
                                              item['rate'] =
                                                  double.tryParse(v) ?? 0;
                                              item['total'] =
                                                  (item['quantity'] as num) *
                                                  (item['rate'] as num);
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accentBlue.withOpacity(0.06),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.accentBlue.withOpacity(
                                      0.2,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Total Cost',
                                      style: TextStyle(
                                        fontSize: r.getFontSize(12),
                                        color: AppColors.textSecond,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      '₹${((item['total'] ?? 0) as num).toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: r.getFontSize(15),
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.accentBlue,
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
                }),
                // Subtotal bar
                Container(
                  margin: const EdgeInsets.only(top: 4),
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

  // ── Discount & Tax Card ────────────────────────────────────────────────────

  Widget _buildDiscountTaxCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.percent_rounded,
    title: 'Discount & Tax',
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Discount (%)', r),
              const SizedBox(height: 6),
              TextFormField(
                initialValue: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDec('0', r),
                onChanged: (v) =>
                    setState(() => _discountPercent = double.tryParse(v) ?? 0),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _fieldLabel('Tax (%)', r),
              const SizedBox(height: 6),
              TextFormField(
                initialValue: '0',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDec('0', r),
                onChanged: (v) =>
                    setState(() => _taxPercent = double.tryParse(v) ?? 0),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // ── Summary Card ───────────────────────────────────────────────────────────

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
              if (_discountPercent > 0)
                _sumRow(
                  'Discount (${_discountPercent.toStringAsFixed(1)}%):',
                  '-₹${_discountAmount.toStringAsFixed(2)}',
                  r,
                  valueColor: Colors.green,
                ),
              if (_taxPercent > 0)
                _sumRow(
                  'Tax (${_taxPercent.toStringAsFixed(1)}%):',
                  '₹${_taxAmount.toStringAsFixed(2)}',
                  r,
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
                        fontSize: r.getFontSize(15),
                      ),
                    ),
                    Text(
                      '₹${_grandTotal.toStringAsFixed(2)}',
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

  // ── Notes Card ─────────────────────────────────────────────────────────────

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
      decoration: _inputDec('Add any notes for the customer...', r),
      maxLines: 4,
      minLines: 2,
    ),
  );

  // ── Shared Helpers ─────────────────────────────────────────────────────────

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

  Widget _styledDropdown({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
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
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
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

  InputDecoration _inputDecWithPrefix(String prefix, ResponsiveHelper r) =>
      InputDecoration(
        prefixText: '$prefix  ',
        prefixStyle: TextStyle(
          fontSize: r.getFontSize(13),
          color: AppColors.textMuted,
          fontWeight: FontWeight.w500,
        ),
        hintText: '0',
        hintStyle: TextStyle(
          fontSize: r.getFontSize(13),
          color: AppColors.textMuted,
        ),
        filled: true,
        fillColor: AppColors.bgCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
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
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// ADD ITEM DIALOG — themed
// ═══════════════════════════════════════════════════════════════════════════

class _AddItemDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  const _AddItemDialog({required this.onAdd});

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _itemNameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController(text: '1');
  final _rateCtrl = TextEditingController(text: '0');
  final _formKey = GlobalKey<FormState>();

  double get _total =>
      (double.tryParse(_quantityCtrl.text) ?? 0) *
      (double.tryParse(_rateCtrl.text) ?? 0);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: StatefulBuilder(
        builder: (ctx, setDlg) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.accentBlue, Color(0xFF6B9FFF)],
                    ),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.add_circle_outline,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Add Item',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Item Name',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _itemNameCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _simpleInputDec('Enter item name *'),
                          validator: (v) =>
                              (v?.isEmpty == true) ? 'Required' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Quantity',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _quantityCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: _simpleInputDec('1'),
                                    onChanged: (_) => setDlg(() {}),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Rate (₹)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  TextFormField(
                                    controller: _rateCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: _simpleInputDec('0'),
                                    onChanged: (_) => setDlg(() {}),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.accentBlue.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total Cost',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecond,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '₹${_total.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accentBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  side: BorderSide(
                                    color: AppColors.borderColor.withOpacity(
                                      0.3,
                                    ),
                                  ),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                    color: AppColors.textSecond,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: AppColors.gradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (_formKey.currentState!.validate()) {
                                      widget.onAdd({
                                        'itemName': _itemNameCtrl.text,
                                        'quantity':
                                            double.tryParse(
                                              _quantityCtrl.text,
                                            ) ??
                                            1,
                                        'rate':
                                            double.tryParse(_rateCtrl.text) ??
                                            0,
                                        'total': _total,
                                      });
                                      Navigator.pop(ctx);
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    'Add Item',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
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
              ],
            ),
          );
        },
      ),
    );
  }

  InputDecoration _simpleInputDec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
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
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
  );
}
