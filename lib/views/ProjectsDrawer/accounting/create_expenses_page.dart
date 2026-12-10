// // ...existing code...
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/accounting/accounts_service.dart';
// import '../../../services/accounting/expense_service.dart';

// class CreateExpensePage extends StatefulWidget {
//   final String organizationId;
//   const CreateExpensePage({super.key, required this.organizationId});

//   @override
//   State<CreateExpensePage> createState() => _CreateExpensePageState();
// }

// class _CreateExpensePageState extends State<CreateExpensePage> {
//   final _formKey = GlobalKey<FormState>();
//   final _amountCtrl = TextEditingController(text: '0');
//   final _manualVendorCtrl = TextEditingController();
//   final _notesCtrl = TextEditingController();

//   List<Map<String, dynamic>> _vendors = [];
//   String? _selectedVendorId;
//   String _selectedVendorValue = 'Select Vendor';
//   bool _allowManualVendor = false;
//   bool _loadingVendors = true;

//   final List<String> _paymentMethods = [
//     'Select payment method',
//     'Cash',
//     'Bank Transfer',
//     'Credit Card',
//     'Debit Card',
//     'Check',
//     'UPI',
//     'Other'
//   ];
//   String _selectedPaymentMethod = 'Select payment method';

//   DateTime _paymentDate = DateTime.now();

//   @override
//   void initState() {
//     super.initState();
//     _loadVendors();
//   }

//   @override
//   void dispose() {
//     _amountCtrl.dispose();
//     _manualVendorCtrl.dispose();
//     _notesCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadVendors() async {

//     try {

//       final response = await AccountsService.getAllVendorNames(
//         organizationId: widget.organizationId,
//       );

//       if (response.success) {
//         final vendorList = response.data ?? [];

//         if (vendorList.isNotEmpty) {

//         }

//         setState(() {
//           _vendors = vendorList;
//           _loadingVendors = false;
//         });

//       } else {

//         setState(() {
//           _loadingVendors = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to load vendors: ${response.message}')),
//         );
//       }
//     } catch (e, stackTrace) {

//       setState(() {
//         _loadingVendors = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error loading vendors: $e')),
//       );
//     }
//   }

//   Future<void> _pickDate() async {
//     final d = await showDatePicker(
//       context: context,
//       initialDate: _paymentDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//     );
//     if (d != null) setState(() => _paymentDate = d);
//   }

//   void _submit() async {
//     if (_formKey.currentState?.validate() != true) return;

//     final vendor = _allowManualVendor
//         ? _manualVendorCtrl.text.trim()
//         : _selectedVendorValue == 'Select Vendor'
//             ? ''
//             : _selectedVendorValue.split('_').skip(1).join('_');
//     final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '').replaceAll('₹', '').trim()) ?? 0;
//     final paymentMethod = _selectedPaymentMethod;
//     final notes = _notesCtrl.text.trim();

//     if (vendor.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vendor is required')));
//       return;
//     }

//     if (paymentMethod == 'Select payment method') {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment method is required')));
//       return;
//     }

//     if (amount <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Amount must be greater than 0')));
//       return;
//     }

//     // Prepare date string (ISO) or adjust to API expected format
//     final dateStr = DateFormat('yyyy-MM-dd').format(_paymentDate);

//     // show loading
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => const Center(child: CircularProgressIndicator()),
//     );

//     try {

//       final response = await ExpenseService.createExpense(
//         organizationId: widget.organizationId,
//         vendorId: _selectedVendorId,
//         vendorName: vendor,
//         dateOfPayment: dateStr,
//         amount: amount,
//         paidThrough: paymentMethod,
//         notes: notes.isEmpty ? null : notes,
//       );

//       Navigator.of(context).pop(); // hide loading

//       if (response.success || response.statusCode == 201) {
//         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense created successfully')));
//         Navigator.of(context).pop(true); // Return true to indicate success
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(response.message)));
//       }
//     } catch (e) {
//       Navigator.of(context).pop(); // hide loading
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//     }
//   }

// // ...existing code...

//   @override
//   Widget build(BuildContext context) {
//     final dateLabel = DateFormat('dd-MM-yyyy').format(_paymentDate);
//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
//         title: const Text('Create New Expense'),
//         actions: [
//           TextButton.icon(
//             onPressed: () {}, // edit mode handler
//             icon: const Icon(Icons.edit, color: Colors.white),
//             label: const Text('Edit Expense', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   // Vendor dropdown
//                   Align(alignment: Alignment.centerLeft, child: Text('Vendor', style: Theme.of(context).textTheme.bodyLarge)),
//                   const SizedBox(height: 6),
//                   _loadingVendors
//                       ? const LinearProgressIndicator()
//                       : _vendors.isEmpty
//                           ? Container(
//                               padding: const EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 border: Border.all(color: Colors.grey),
//                                 borderRadius: BorderRadius.circular(4),
//                               ),
//                               child: const Text('No vendors found'),
//                             )
//                           : DropdownButtonFormField<String>(
//                               value: _selectedVendorValue,
//                               items: [
//                                 const DropdownMenuItem<String>(value: 'Select Vendor', child: Text('Select Vendor')),
//                                 ..._vendors.map<DropdownMenuItem<String>>((vendor) {
//                                   final vendorName = vendor['vendorName']?.toString() ??
//                                                    vendor['name']?.toString() ??
//                                                    vendor['companyName']?.toString() ??
//                                                    'Unknown Vendor';
//                                   final uniqueValue = '${vendor['_id']}_$vendorName';
//                                   return DropdownMenuItem<String>(
//                                     value: uniqueValue,
//                                     child: Text(vendorName),
//                                   );
//                                 }).toList(),
//                               ],
//                           onChanged: _allowManualVendor ? null : (value) {
//                             setState(() {
//                               _selectedVendorValue = value ?? 'Select Vendor';
//                               if (value == 'Select Vendor') {
//                                 _selectedVendorId = null;
//                               } else {
//                                 final vendorId = value?.split('_').first;
//                                 final selectedVendor = _vendors.firstWhere(
//                                   (v) => v['_id'] == vendorId,
//                                   orElse: () => {},
//                                 );
//                                 _selectedVendorId = selectedVendor['_id'];
//                               }
//                             });
//                           },
//                           decoration: const InputDecoration(
//                             border: OutlineInputBorder(),
//                             isDense: true,
//                             contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//                           ),
//                           validator: (v) {
//                             if (!_allowManualVendor && (v == null || v == 'Select Vendor')) {
//                               return 'Please select a vendor or enable manual entry';
//                             }
//                             return null;
//                           },
//                         ),
//                   const SizedBox(height: 8),

//                   // Manual vendor toggle + input
//                   Row(children: [
//                     Checkbox(value: _allowManualVendor, onChanged: (val) => setState(() => _allowManualVendor = val ?? false)),
//                     const SizedBox(width: 6),
//                     const Expanded(child: Text('Click the check box to enter the name manually, if not available from the drop down')),
//                   ]),
//                   const SizedBox(height: 6),
//                   TextFormField(
//                     controller: _manualVendorCtrl,
//                     enabled: _allowManualVendor,
//                     decoration: const InputDecoration(
//                       hintText: 'Enter customer name',
//                       border: OutlineInputBorder(),
//                       isDense: true,
//                     ),
//                     validator: (s) {
//                       if (_allowManualVendor && (s == null || s.trim().isEmpty)) return 'Enter vendor name';
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),

//                   // Amount
//                   Align(alignment: Alignment.centerLeft, child: Row(children: const [Text('Amount *'), SizedBox(width: 6)])),
//                   const SizedBox(height: 6),
//                   TextFormField(
//                     controller: _amountCtrl,
//                     keyboardType: const TextInputType.numberWithOptions(decimal: true),
//                     decoration: const InputDecoration(prefixText: '₹ ', border: OutlineInputBorder(), isDense: true),
//                     validator: (s) {
//                       final v = double.tryParse((s ?? '').replaceAll(',', ''));
//                       if (v == null || v <= 0) return 'Enter a valid amount';
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),

//                   // Date of Payment
//                   Align(alignment: Alignment.centerLeft, child: const Text('Date of Payment')),
//                   const SizedBox(height: 6),
//                   InkWell(
//                     onTap: _pickDate,
//                     child: InputDecorator(
//                       decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [Text(dateLabel), const Icon(Icons.calendar_today_outlined, size: 18)],
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),

//                   // Paid Through (Payment method)
//                   Align(alignment: Alignment.centerLeft, child: const Text('Paid Through')),
//                   const SizedBox(height: 6),
//                   DropdownButtonFormField<String>(
//                     value: _selectedPaymentMethod,
//                     items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
//                     onChanged: (v) => setState(() => _selectedPaymentMethod = v ?? _paymentMethods.first),
//                     decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
//                     validator: (v) {
//                       if (v == null || v == 'Select payment method') return 'Select payment method';
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),

//                   // Notes
//                   Align(alignment: Alignment.centerLeft, child: const Text('Notes')),
//                   const SizedBox(height: 6),
//                   TextFormField(
//                     controller: _notesCtrl,
//                     maxLines: 4,
//                     decoration: const InputDecoration(hintText: 'Add any additional notes...', border: OutlineInputBorder()),
//                   ),

//                   const SizedBox(height: 18),
//                   const Divider(),
//                   const SizedBox(height: 12),

//                   // Buttons
//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: _submit,
//                           style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
//                           child: const Text('Create Expense'),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: OutlinedButton(
//                           onPressed: () => Navigator.of(context).pop(),
//                           style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
//                           child: const Text('Cancel'),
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
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

import '../../../services/accounting/accounts_service.dart';
import '../../../services/accounting/expense_service.dart';
import '../../../services/core/api_service_auth.dart';

class CreateExpensePage extends StatefulWidget {
  final String organizationId;
  const CreateExpensePage({super.key, required this.organizationId});

  @override
  State<CreateExpensePage> createState() => _CreateExpensePageState();
}

class _CreateExpensePageState extends State<CreateExpensePage> {
  final _formKey = GlobalKey<FormState>();

  // ── Controllers ────────────────────────────────────────────────────────────
  final _amountCtrl = TextEditingController(text: '0');
  final _manualVendorCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  // ── Vendor ─────────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _vendors = [];
  String? _selectedVendorId;
  String _selectedVendorName = '';
  bool _allowManualVendor = false;
  bool _loadingVendors = true;

  // ── Projects ───────────────────────────────────────────────────────────────
  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  bool _loadingProjects = true;

  // ── Payment ────────────────────────────────────────────────────────────────
  static const List<String> _paymentMethods = [
    'Cash',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Check',
    'UPI',
    'Other',
  ];
  String? _selectedPaymentMethod;
  DateTime _paymentDate = DateTime.now();

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadVendors();
    _loadProjects();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _manualVendorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // ── Data loading ───────────────────────────────────────────────────────────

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
    } catch (_) {
      if (mounted) setState(() => _loadingVendors = false);
    }
  }

  Future<void> _loadProjects() async {
    try {
      final response = await ApiService().getProjects(widget.organizationId);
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
    } catch (_) {
      if (mounted) setState(() => _loadingProjects = false);
    }
  }

  // ── Date picker ────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
        ),
        child: child!,
      ),
    );
    if (d != null) setState(() => _paymentDate = d);
  }

  // ── Submit ─────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;

    final vendorName = _allowManualVendor
        ? _manualVendorCtrl.text.trim()
        : _selectedVendorName;

    if (vendorName.isEmpty) {
      _showSnack('Please select or enter a vendor');
      return;
    }
    if (_selectedPaymentMethod == null) {
      _showSnack('Please select a payment method');
      return;
    }
    final amount =
        double.tryParse(_amountCtrl.text.replaceAll(',', '').trim()) ?? 0;
    if (amount <= 0) {
      _showSnack('Amount must be greater than 0');
      return;
    }

    setState(() => _submitting = true);
    try {
      final response = await ExpenseService.createExpense(
        organizationId: widget.organizationId,
        vendorId: _allowManualVendor ? null : _selectedVendorId,
        vendorName: vendorName,
        dateOfPayment: DateFormat('yyyy-MM-dd').format(_paymentDate),
        amount: amount,
        paidThrough: _selectedPaymentMethod!,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        projectId: _selectedProjectId,
      );

      if (response.success || response.statusCode == 201) {
        if (mounted) Navigator.of(context).pop(true);
      } else {
        _showSnack(response.message);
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
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(),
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
                _buildAmountSection(r),
                const SizedBox(height: 14),
                _buildProjectSection(r),
                const SizedBox(height: 14),
                _buildPaymentSection(r),
                const SizedBox(height: 14),
                _buildNotesSection(r),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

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
          'Create Expense',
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
            onPressed: _submitting ? null : _submit,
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
                    'Create Expense',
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

  // ── Section: Vendor ────────────────────────────────────────────────────────

  Widget _buildVendorSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.store_outlined,
    title: 'Vendor Details',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Manual toggle
        Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: Checkbox(
                value: _allowManualVendor,
                activeColor: AppColors.accentBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                onChanged: (v) => setState(() {
                  _allowManualVendor = v ?? false;
                  if (_allowManualVendor) {
                    _selectedVendorId = null;
                    _selectedVendorName = '';
                  } else {
                    _manualVendorCtrl.clear();
                  }
                }),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Manual Entry',
              style: TextStyle(
                fontSize: r.getFontSize(13),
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
                  _fieldLabel('Vendor', r),
                  const SizedBox(height: 6),
                  _loadingVendors
                      ? const LinearProgressIndicator(
                          color: AppColors.accentBlue,
                          backgroundColor: AppColors.bgItem,
                        )
                      : _styledDropdown(
                          enabled: !_allowManualVendor,
                          child: DropdownButton<String>(
                            value: _selectedVendorId,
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
                              color: _allowManualVendor
                                  ? AppColors.textMuted
                                  : AppColors.accentBlue,
                              size: 20,
                            ),
                            onChanged: _allowManualVendor
                                ? null
                                : (v) => setState(() {
                                    _selectedVendorId = v;
                                    final found = _vendors.firstWhere(
                                      (x) => x['_id'] == v,
                                      orElse: () => {},
                                    );
                                    _selectedVendorName =
                                        found['vendorName'] ??
                                        found['name'] ??
                                        '';
                                  }),
                            items: _vendors
                                .map(
                                  (v) => DropdownMenuItem(
                                    value: v['_id']?.toString(),
                                    child: Text(
                                      v['vendorName'] ?? v['name'] ?? 'Unknown',
                                      style: TextStyle(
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

            // Manual name field
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Vendor Name', r),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _manualVendorCtrl,
                    enabled: _allowManualVendor,
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    decoration: _inputDec(
                      'Enter vendor name',
                      r,
                      enabled: _allowManualVendor,
                    ),
                    validator: (s) {
                      if (_allowManualVendor && (s == null || s.trim().isEmpty))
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

  // ── Section: Amount ────────────────────────────────────────────────────────

  Widget _buildAmountSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.currency_rupee_rounded,
    title: 'Expense Amount',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Amount *', r),
        const SizedBox(height: 6),
        TextFormField(
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(
            fontSize: r.getFontSize(15),
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            prefixText: '₹  ',
            prefixStyle: TextStyle(
              fontSize: r.getFontSize(15),
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
            hintText: '0.00',
            hintStyle: TextStyle(
              fontSize: r.getFontSize(15),
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: AppColors.bgCard,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.borderColor.withOpacity(0.2),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.borderColor.withOpacity(0.2),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
          validator: (s) {
            final v = double.tryParse((s ?? '').replaceAll(',', '').trim());
            if (v == null || v <= 0) return 'Enter a valid amount';
            return null;
          },
        ),
      ],
    ),
  );

  // ── Section: Project ───────────────────────────────────────────────────────

  Widget _buildProjectSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.folder_outlined,
    title: 'Project (Optional)',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Link to Project', r),
        const SizedBox(height: 6),
        _loadingProjects
            ? const LinearProgressIndicator(
                color: AppColors.accentBlue,
                backgroundColor: AppColors.bgItem,
              )
            : _styledDropdown(
                child: DropdownButton<String?>(
                  value: _selectedProjectId,
                  isExpanded: true,
                  dropdownColor: AppColors.bgSurface,
                  hint: Text(
                    'Select Project',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: r.getFontSize(13),
                    ),
                  ),
                  style: TextStyle(
                    fontSize: r.getFontSize(13),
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
                        'No Project',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: r.getFontSize(13),
                        ),
                      ),
                    ),
                    ..._projects.map(
                      (p) => DropdownMenuItem<String?>(
                        value: p['_id']?.toString(),
                        child: Text(
                          p['projectName']?.toString() ?? 'Unknown',
                          style: TextStyle(fontSize: r.getFontSize(13)),
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _selectedProjectId = v),
                ),
              ),
      ],
    ),
  );

  // ── Section: Payment ───────────────────────────────────────────────────────

  Widget _buildPaymentSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.payment_outlined,
    title: 'Payment Details',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Date of Payment', r),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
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
                                'Payment Date',
                                style: TextStyle(
                                  fontSize: r.getFontSize(10),
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateFormat('dd-MM-yyyy').format(_paymentDate),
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
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Payment method
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Paid Through *', r),
                  const SizedBox(height: 6),
                  _styledDropdown(
                    child: DropdownButton<String>(
                      value: _selectedPaymentMethod,
                      isExpanded: true,
                      dropdownColor: AppColors.bgSurface,
                      hint: Text(
                        'Select Method',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: r.getFontSize(13),
                        ),
                      ),
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.accentBlue,
                        size: 20,
                      ),
                      items: _paymentMethods
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                m,
                                style: TextStyle(fontSize: r.getFontSize(13)),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _selectedPaymentMethod = v),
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

  // ── Section: Notes ─────────────────────────────────────────────────────────

  Widget _buildNotesSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.sticky_note_2_outlined,
    title: 'Notes',
    child: TextFormField(
      controller: _notesCtrl,
      maxLines: 4,
      minLines: 2,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: _inputDec('Add any additional notes...', r),
    ),
  );

  // ── Shared helpers ─────────────────────────────────────────────────────────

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
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                blendMode: BlendMode.srcIn,
                child: Icon(icon, color: Colors.white, size: 17),
              ),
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

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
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
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
  );
}
