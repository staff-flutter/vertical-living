// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/accounting/expense_service.dart';
// import '../../../utils/responsive_helper.dart'; // Assuming you have this helper
// import '../../../utils/toast_helper.dart';      // Assuming you have this helper
// import 'create_expenses_page.dart';

// class ExpenseAccountsPage extends StatefulWidget {
//   final String organizationId;
//   const ExpenseAccountsPage({super.key, required this.organizationId});

//   @override
//   State<ExpenseAccountsPage> createState() => _ExpenseAccountsPageState();
// }

// class _ExpenseAccountsPageState extends State<ExpenseAccountsPage> {
//   List<Map<String, dynamic>> _expenses = [];
//   bool _isLoading = true;
//   String? _error;

//   // Filters
//   final TextEditingController _searchController = TextEditingController();
//   final List<String> _paymentMethods = [
//     'All Methods', 'Cash', 'Bank Transfer', 'Credit Card', 'Debit Card', 'Check', 'UPI', 'Other'
//   ];
//   String _selectedPaymentMethod = 'All Methods';

//   // Sort
//   final List<String> _sortByOptions = ['Created Date', 'Payment Date', 'Amount', 'Vendor Name'];
//   String _selectedSortBy = 'Created Date';
//   final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
//   String _selectedSortOrder = 'Descending';

//   // Amount Range
//   final TextEditingController _minController = TextEditingController();
//   final TextEditingController _maxController = TextEditingController();

//   bool _isFilterExpanded = false;

//   @override
//   void initState() {
//     super.initState();
//     _loadExpenses();
//   }

//   @override
//   void dispose() {
//     _minController.dispose();
//     _maxController.dispose();
//     _searchController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadExpenses() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });

//     try {
//       final response = await ExpenseService.getAllExpenses(
//         organizationId: widget.organizationId,
//         search: _searchController.text.isEmpty ? null : _searchController.text,
//         minAmount: double.tryParse(_minController.text),
//         maxAmount: double.tryParse(_maxController.text),
//         paidThrough: _selectedPaymentMethod == 'All Methods' ? null : _selectedPaymentMethod,
//         sortBy: _selectedSortBy,
//         sortOrder: _selectedSortOrder.toLowerCase(),
//       );

//       if (response.success) {
//         setState(() {
//           _expenses = List<Map<String, dynamic>>.from(response.data?['expenses'] ?? []);
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _error = response.message;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _error = e.toString();
//         _isLoading = false;
//       });
//     }
//   }

//   // --- ACTIONS ---

//   void _showExpenseDetail(String expenseId) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => ExpenseDetailSheet(
//         expenseId: expenseId,
//         onUpdate: _loadExpenses, // Refresh list on update/sync
//       ),
//     );
//   }

//   void _confirmDelete(Map<String, dynamic> expense) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Expense'),
//         content: Text('Are you sure you want to delete this expense for ${expense['vendorName']}?'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () async {
//               Navigator.pop(context);
//               try {
//                 final response = await ExpenseService.deleteExpense(id: expense['_id'] ?? expense['id']);
//                 if (response.success) {
//                   ToastHelper.showSuccess('Expense deleted successfully');
//                   _loadExpenses();
//                 } else {
//                   ToastHelper.showError(response.message);
//                 }
//               } catch (e) {
//                 ToastHelper.showError('Error: $e');
//               }
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Basic responsive breakpoints
//     final width = MediaQuery.of(context).size.width;
//     final isDesktop = width > 900;
//     final isTablet = width > 600 && width <= 900;

//     int crossAxisCount = isDesktop ? 3 : (isTablet ? 2 : 1);
//     double aspectRatio = isDesktop ? 2.2 : (isTablet ? 2.0 : 2.8); // Increased aspect ratio for more height

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         title: const Text('Expense Accounts', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
//         backgroundColor: Colors.white,
//         elevation: 1,
//         iconTheme: const IconThemeData(color: Colors.black87),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
//             child: ElevatedButton.icon(
//               onPressed: () async {
//                 final result = await Navigator.push(context, MaterialPageRoute(
//                     builder: (_) => CreateExpensePage(organizationId: widget.organizationId)
//                 ));
//                 if (result == true) _loadExpenses();
//               },
//               icon: const Icon(Icons.add, size: 18),
//               label: const Text('Add Expense'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2563EB),
//                 foregroundColor: Colors.white,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//               ),
//             ),
//           )
//         ],
//       ),
//       body: Column(
//         children: [
//           // Collapsible Filter Section
//           Container(
//             color: Colors.white,
//             child: Column(
//               children: [
//                 ListTile(
//                   title: const Text("Filters & Search", style: TextStyle(fontWeight: FontWeight.w600)),
//                   trailing: Icon(_isFilterExpanded ? Icons.expand_less : Icons.expand_more),
//                   onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
//                 ),
//                 if (_isFilterExpanded)
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     height: 300, // Fixed height for scrollable filter area
//                     child: SingleChildScrollView(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           TextField(
//                             controller: _searchController,
//                             decoration: const InputDecoration(
//                               labelText: 'Search Vendor',
//                               prefixIcon: Icon(Icons.search),
//                               border: OutlineInputBorder(),
//                               contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: DropdownButtonFormField<String>(
//                                   value: _selectedPaymentMethod,
//                                   isExpanded: true,
//                                   items: _paymentMethods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
//                                   onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
//                                   decoration: const InputDecoration(labelText: 'Payment Method', border: OutlineInputBorder()),
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: DropdownButtonFormField<String>(
//                                   value: _selectedSortBy,
//                                   isExpanded: true,
//                                   items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
//                                   onChanged: (v) => setState(() => _selectedSortBy = v!),
//                                   decoration: const InputDecoration(labelText: 'Sort By', border: OutlineInputBorder()),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           Row(
//                             children: [
//                               Expanded(child: TextField(
//                                 controller: _minController, keyboardType: TextInputType.number,
//                                 decoration: const InputDecoration(labelText: 'Min Amount', prefixText: '₹ ', border: OutlineInputBorder()),
//                               )),
//                               const SizedBox(width: 12),
//                               Expanded(child: TextField(
//                                 controller: _maxController, keyboardType: TextInputType.number,
//                                 decoration: const InputDecoration(labelText: 'Max Amount', prefixText: '₹ ', border: OutlineInputBorder()),
//                               )),
//                             ],
//                           ),
//                           const SizedBox(height: 16),
//                           Row(
//                             children: [
//                               Expanded(
//                                 child: OutlinedButton(
//                                   onPressed: () {
//                                     _searchController.clear();
//                                     _minController.clear();
//                                     _maxController.clear();
//                                     setState(() {
//                                       _selectedPaymentMethod = 'All Methods';
//                                       _selectedSortBy = 'Created Date';
//                                     });
//                                     _loadExpenses();
//                                   },
//                                   child: const Text("Reset"),
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: ElevatedButton(
//                                   onPressed: _loadExpenses,
//                                   style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
//                                   child: const Text("Apply Filters"),
//                                 ),
//                               ),
//                             ],
//                           )
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ),

//           const Divider(height: 1),

//           // Content Area
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _error != null
//                 ? Center(child: Text("Error: $_error"))
//                 : _expenses.isEmpty
//                 ? const Center(child: Text("No expenses found."))
//                 : GridView.builder(
//               padding: const EdgeInsets.all(16),
//               gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                 crossAxisCount: crossAxisCount,
//                 childAspectRatio: aspectRatio,
//                 crossAxisSpacing: 16,
//                 mainAxisSpacing: 16,
//               ),
//               itemCount: _expenses.length,
//               itemBuilder: (context, index) {
//                 return _buildExpenseCard(_expenses[index]);
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildExpenseCard(Map<String, dynamic> expense) {
//     // Extracting data safely
//     final vendorName = expense['vendorName'] ?? 'Unknown Vendor';
//     final amount = double.tryParse(expense['amount'].toString()) ?? 0.0;
//     final expenseDate = expense['dateOfPayment'] ?? expense['createdAt'] ?? '';
//     final formattedDate = expenseDate.toString().split('T')[0];
//     final payMethod = expense['paidThrough'] ?? 'N/A';
//     final isSynced = expense['isSyncWithPaymentsSection'] == true;
//     final expenseNumber = expense['expenseNumber'] ?? expense['invoiceNumber'] ?? 'EXP-#';

//     return GestureDetector(
//       onTap: () => _showExpenseDetail(expense['_id'] ?? expense['id']),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
//           ],
//           border: Border.all(color: Colors.grey.shade200),
//         ),
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Flexible(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Expanded(
//                         child: Text(
//                           vendorName,
//                           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1F2937)),
//                           maxLines: 1, overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                       Text(
//                         expenseNumber,
//                         style: TextStyle(fontSize: 10, color: Colors.grey[500]),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     "₹${NumberFormat('#,##,###').format(amount)}",
//                     style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: Color(0xFF2563EB)),
//                   ),
//                   const SizedBox(height: 2),
//                   Row(
//                     children: [
//                       const Icon(Icons.calendar_today, size: 11, color: Colors.grey),
//                       const SizedBox(width: 3),
//                       Expanded(child: Text(formattedDate, style: const TextStyle(fontSize: 11, color: Colors.grey))),
//                     ],
//                   ),
//                   const SizedBox(height: 1),
//                   Row(
//                     children: [
//                       const Icon(Icons.payment, size: 11, color: Colors.grey),
//                       const SizedBox(width: 3),
//                       Expanded(child: Text(payMethod, style: const TextStyle(fontSize: 11, color: Colors.grey))),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                   decoration: BoxDecoration(
//                     color: isSynced ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(3),
//                   ),
//                   child: Text(
//                     isSynced ? "Synced" : "Pending",
//                     style: TextStyle(
//                       fontSize: 9,
//                       fontWeight: FontWeight.bold,
//                       color: isSynced ? Colors.green : Colors.orange,
//                     ),
//                   ),
//                 ),
//                 SizedBox(
//                   width: 24,
//                   height: 24,
//                   child: IconButton(
//                     icon: const Icon(Icons.delete_outline, size: 14, color: Colors.red),
//                     onPressed: () => _confirmDelete(expense),
//                     padding: EdgeInsets.zero,
//                   ),
//                 )
//               ],
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ===================== DETAIL SHEET (THE FORM UI) =====================

// class ExpenseDetailSheet extends StatefulWidget {
//   final String expenseId;
//   final VoidCallback onUpdate;

//   const ExpenseDetailSheet({super.key, required this.expenseId, required this.onUpdate});

//   @override
//   State<ExpenseDetailSheet> createState() => _ExpenseDetailSheetState();
// }

// class _ExpenseDetailSheetState extends State<ExpenseDetailSheet> {
//   bool _isLoading = true;
//   bool _isSaving = false;
//   bool _isEditing = false;
//   Map<String, dynamic>? _data;
//   String? _error;

//   // Form Controllers
//   final TextEditingController _amountCtrl = TextEditingController();
//   final TextEditingController _notesCtrl = TextEditingController();
//   final TextEditingController _vendorNameCtrl = TextEditingController(); // For manual entry
//   String? _selectedVendorId; // If vendor is from dropdown
//   String _selectedPaymentMethod = 'Cash';
//   DateTime? _expenseDate;
//   DateTime? _dueDate;

//   // Dummy Vendor List (Replace with actual API call if needed)
//   final List<Map<String, String>> _dummyVendors = [
//     {'id': 'v1', 'name': 'woring'},
//     {'id': 'v2', 'name': 'Vendor B'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fetchDetails();
//   }

//   Future<void> _fetchDetails() async {
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//     try {
//       final response = await ExpenseService.getSingleExpense(id: widget.expenseId);
//       if (response.success && response.data != null) {

//         setState(() {
//           _data = response.data;
//           _error = null;
//           });
//         _populateFields();
//       } else {
//         setState(() {
//           _error = response.message ?? 'Failed to load expense details';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _error = 'Network error: ${e.toString()}';
//       });
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _populateFields() {
//     if (_data == null) return;
//     _amountCtrl.text = (_data!['amount'] ?? 0).toString();
//     _notesCtrl.text = _data!['notes'] ?? '';
//     _vendorNameCtrl.text = _data!['vendorName'] ?? '';
//     _selectedVendorId = _data!['vendorId'] is Map ? _data!['vendorId']['_id'] : _data!['vendorId'];

//     // Dates
//     if (_data!['expenseDate'] != null) _expenseDate = DateTime.parse(_data!['expenseDate']);
//     if (_data!['dueDate'] != null) _dueDate = DateTime.parse(_data!['dueDate']);

//     // PayThrough - handle empty string
//     final payThrough = _data!['payThrough'] ?? _data!['paidThrough'] ?? '';
//     _selectedPaymentMethod = payThrough.isEmpty ? 'Cash' : payThrough;
//   }

//   Future<void> _syncToPayments() async {
//     setState(() => _isSaving = true);
//     try {
//       final response = await ExpenseService.syncToPayments(expenseId: widget.expenseId);
//       if (response.success) {
//         ToastHelper.showSuccess("Expense synced to payments successfully");
//         _fetchDetails(); // Reload to update button state
//         widget.onUpdate();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError("Failed to sync: $e");
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }

//   Future<void> _updateExpense() async {
//     setState(() => _isSaving = true);
//     try {
//       final response = await ExpenseService.updateExpense(
//         id: widget.expenseId,
//         amount: double.tryParse(_amountCtrl.text),
//         notes: _notesCtrl.text,
//         vendorName: _vendorNameCtrl.text,
//         vendorId: _selectedVendorId,
//         paidThrough: _selectedPaymentMethod,
//         expenseDate: _expenseDate?.toIso8601String(),
//         dueDate: _dueDate?.toIso8601String(),
//       );

//       if (response.success) {
//         ToastHelper.showSuccess("Expense updated successfully");
//         setState(() => _isEditing = false);
//         _fetchDetails(); // Reload
//         widget.onUpdate();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError("Update failed: $e");
//     } finally {
//       setState(() => _isSaving = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Responsive adjustments for the sheet
//     final isLargeScreen = MediaQuery.of(context).size.width > 600;

//     return Container(
//       margin: isLargeScreen
//           ? EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.15, vertical: 40)
//           : EdgeInsets.only(top: 40),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: isLargeScreen ? BorderRadius.circular(16) : const BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       child: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _error != null
//           ? Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(24.0),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(
//                       Icons.error_outline,
//                       size: 64,
//                       color: Colors.red,
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Failed to load expense details',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.red,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       _error!,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Colors.grey,
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         OutlinedButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: const Text('Close'),
//                         ),
//                         const SizedBox(width: 12),
//                         ElevatedButton(
//                           onPressed: _fetchDetails,
//                           child: const Text('Retry'),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : Column(
//         children: [
//           // HEADER
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.arrow_back),
//                           onPressed: () => Navigator.pop(context),
//                           padding: EdgeInsets.zero,
//                           constraints: const BoxConstraints(),
//                         ),
//                         const SizedBox(width: 8),
//                         const Text(
//                           "Expense Details",
//                           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                         ),
//                       ],
//                     ),
//                     if (_data != null)
//                       Text(
//                         "Expense: ${_data!['expenseNumber'] ?? _data!['invoiceNumber'] ?? 'N/A'}",
//                         style: const TextStyle(fontSize: 12, color: Colors.grey),
//                       ),
//                   ],
//                 ),
//                 Column(
//                   children: [
//                     // Sync Button - always show, enabled/disabled based on sync status
//                     ElevatedButton(
//                       onPressed: (_data != null && _data!['isSyncWithPaymentsSection'] == true) || _isSaving ? null : _syncToPayments,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: (_data != null && _data!['isSyncWithPaymentsSection'] == true) ? Colors.grey : const Color(0xFF6366F1),
//                         foregroundColor: Colors.white,
//                         elevation: 0,
//                       ),
//                       child: _isSaving
//                           ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
//                           : Text((_data != null && _data!['isSyncWithPaymentsSection'] == true) ? "Already Synced" : "Send to Payments Section"),
//                     ),
//                     const SizedBox(width: 8),
//                     // Edit/Save Button
//                     if (!_isEditing)
//                       OutlinedButton.icon(
//                         onPressed: () => setState(() => _isEditing = true),
//                         icon: const Icon(Icons.edit, size: 16),
//                         label: const Text("Edit Expense"),
//                         style: OutlinedButton.styleFrom(
//                           foregroundColor: const Color(0xFF2563EB),
//                           side: const BorderSide(color: Color(0xFF2563EB)),
//                         ),
//                       )
//                     else
//                       Row(
//                         children: [
//                           TextButton(
//                             onPressed: () {
//                               setState(() => _isEditing = false);
//                               _populateFields(); // Reset fields
//                             },
//                             child: const Text("Cancel"),
//                           ),
//                           ElevatedButton(
//                             onPressed: _isSaving ? null : _updateExpense,
//                             child: const Text("Save"),
//                           ),
//                         ],
//                       ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1),

//           // FORM BODY
//           Expanded(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Vendor
//                   _buildLabel("Vendor"),
//                   if (_isEditing)
//                     TextFormField(
//                       controller: _vendorNameCtrl,
//                       decoration: _inputDecoration("Enter Vendor Name"),
//                     )
//                   else
//                     _buildReadBox(_data!['vendorName'] ?? 'N/A'),
//                   const SizedBox(height: 16),

//                   // Project (Read-only as per screenshot data, or add editing if needed)
//                   _buildLabel("Project"),
//                   _buildReadBox(_data!['projectId'] is String ? "Project ID: ${_data!['projectId']}" : "Project Linked"),
//                   const SizedBox(height: 16),

//                   // Amount
//                   _buildLabel("Amount *", isRequired: true),
//                   if (_isEditing)
//                     TextFormField(
//                       controller: _amountCtrl,
//                       keyboardType: TextInputType.number,
//                       decoration: _inputDecoration("0.00", prefix: "₹ "),
//                     )
//                   else
//                     _buildReadBox("₹ ${_data!['amount']}"),
//                   const SizedBox(height: 16),

//                   // Dates
//                   _buildLabel("Expense Date"),
//                   if (_isEditing)
//                     _buildDatePicker(_expenseDate, (d) => setState(() => _expenseDate = d))
//                   else
//                     _buildReadBox(_formatDate(_data!['expenseDate'])),
//                   const SizedBox(height: 16),

//                   _buildLabel("Due Date"),
//                   if (_isEditing)
//                     _buildDatePicker(_dueDate, (d) => setState(() => _dueDate = d))
//                   else
//                     _buildReadBox(_formatDate(_data!['dueDate'])),
//                   const SizedBox(height: 16),

//                   // Paid Through
//                   _buildLabel("Paid Through"),
//                   if (_isEditing)
//                     DropdownButtonFormField<String>(
//                       value: ['Cash', 'Credit Card', 'Debit Card', 'UPI', 'Bank Transfer', 'Check', 'Other'].contains(_selectedPaymentMethod) ? _selectedPaymentMethod : 'Cash',
//                       items: ['Cash', 'Credit Card', 'Debit Card', 'UPI', 'Bank Transfer', 'Check', 'Other']
//                           .map((m) => DropdownMenuItem(value: m, child: Text(m)))
//                           .toList(),
//                       onChanged: (v) => setState(() => _selectedPaymentMethod = v!),
//                       decoration: _inputDecoration("Select Method"),
//                     )
//                   else
//                     _buildReadBox(_data!['payThrough'] ?? _data!['paidThrough'] ?? 'N/A'),
//                   const SizedBox(height: 16),

//                   // Notes
//                   _buildLabel("Notes"),
//                   if (_isEditing)
//                     TextFormField(
//                       controller: _notesCtrl,
//                       maxLines: 4,
//                       decoration: _inputDecoration("Enter notes..."),
//                     )
//                   else
//                     Container(
//                       width: double.infinity,
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         border: Border.all(color: Colors.black),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: Text(_data!['notes'] ?? '', style: const TextStyle(fontSize: 14)),
//                     ),
//                   const SizedBox(height: 40),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // --- UI HELPERS ---

//   Widget _buildLabel(String text, {bool isRequired = false}) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 6),
//       child: RichText(
//         text: TextSpan(
//           text: text,
//           style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.black87),
//           children: [
//             if (isRequired) const TextSpan(text: " *", style: TextStyle(color: Colors.red)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildReadBox(String text) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade50,
//         border: Border.all(color: Colors.grey.shade300),
//         borderRadius: BorderRadius.circular(4),
//       ),
//       child: Text(text, style: const TextStyle(color: Colors.black87, fontSize: 14)),
//     );
//   }

//   InputDecoration _inputDecoration(String hint, {String? prefix}) {
//     return InputDecoration(
//       hintText: hint,
//       prefixText: prefix,
//       filled: true,
//       fillColor: Colors.white,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//       border: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.grey)),
//       enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: BorderSide(color: Colors.grey.shade300)),
//       focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(4), borderSide: const BorderSide(color: Colors.blue)),
//     );
//   }

//   Widget _buildDatePicker(DateTime? date, Function(DateTime) onSelect) {
//     return InkWell(
//       onTap: () async {
//         final d = await showDatePicker(
//           context: context,
//           initialDate: date ?? DateTime.now(),
//           firstDate: DateTime(2000),
//           lastDate: DateTime(2100),
//         );
//         if (d != null) onSelect(d);
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.black),
//           borderRadius: BorderRadius.circular(4),
//         ),
//         child: Row(
//           children: [
//             Text(
//               date != null ? DateFormat('dd-MM-yyyy').format(date) : "Select Date",
//               style: const TextStyle(fontSize: 14),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String _formatDate(String? dateStr) {
//     if (dateStr == null) return 'N/A';
//     try {
//       return DateFormat('dd-MM-yyyy').format(DateTime.parse(dateStr));
//     } catch (e) {
//       return dateStr;
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/accounting/expensedetailspage.dart';

import '../../../services/accounting/expense_service.dart';
import 'create_expenses_page.dart';

class ExpenseAccountsPage extends StatefulWidget {
  final String organizationId;
  const ExpenseAccountsPage({super.key, required this.organizationId});

  @override
  State<ExpenseAccountsPage> createState() => _ExpenseAccountsPageState();
}

class _ExpenseAccountsPageState extends State<ExpenseAccountsPage> {
  List<Map<String, dynamic>> _expenses = [];
  bool _isLoading = true;
  bool _filtersExpanded = false;

  // ── Filter state ───────────────────────────────────────────────────────────
  final _searchCtrl = TextEditingController();
  final _minCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();

  static const List<String> _paymentMethods = [
    'All Methods',
    'Cash',
    'Bank Transfer',
    'Credit Card',
    'Debit Card',
    'Check',
    'UPI',
    'Other',
  ];
  String _selectedPaymentMethod = 'All Methods';

  static const List<String> _sortByOptions = [
    'Created Date',
    'Payment Date',
    'Amount',
    'Vendor Name',
  ];
  String _selectedSortBy = 'Created Date';

  static const List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  int get _activeFilterCount {
    int c = 0;
    if (_searchCtrl.text.trim().isNotEmpty) c++;
    if (_minCtrl.text.trim().isNotEmpty) c++;
    if (_maxCtrl.text.trim().isNotEmpty) c++;
    if (_selectedPaymentMethod != 'All Methods') c++;
    return c;
  }

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    try {
      final response = await ExpenseService.getAllExpenses(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isEmpty
            ? null
            : _searchCtrl.text.trim(),
        minAmount: double.tryParse(_minCtrl.text),
        maxAmount: double.tryParse(_maxCtrl.text),
        paidThrough: _selectedPaymentMethod == 'All Methods'
            ? null
            : _selectedPaymentMethod,
        sortBy: _selectedSortBy,
        sortOrder: _selectedSortOrder.toLowerCase(),
      );
      if (response.success) {
        setState(
          () => _expenses = List<Map<String, dynamic>>.from(
            response.data?['expenses'] ?? [],
          ),
        );
      } else {
        _showSnack(response.message, isError: true);
      }
    } catch (e) {
      _showSnack('Error: $e', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _resetFilters() {
    setState(() {
      _searchCtrl.clear();
      _minCtrl.clear();
      _maxCtrl.clear();
      _selectedPaymentMethod = 'All Methods';
      _selectedSortBy = _sortByOptions.first;
      _selectedSortOrder = _sortOrderOptions.first;
    });
    _loadExpenses();
  }

  Future<void> _confirmDelete(Map<String, dynamic> expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Delete expense for ${expense['vendorName'] ?? 'this vendor'}?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'This action cannot be undone. Are you sure?',
          style: TextStyle(fontSize: 13, color: AppColors.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecond),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(ctx, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      final res = await ExpenseService.deleteExpense(
        id: expense['_id'] ?? expense['id'],
      );
      if (res.success) {
        ToastHelper.showSuccess('Expense deleted successfully');
        _loadExpenses();
      } else {
        ToastHelper.showError(res.message);
      }
    } catch (e) {
      ToastHelper.showError('Error: $e');
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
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

  Future<DateTime?> _pickDate(DateTime? initial) => showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
    builder: (ctx, child) => Theme(
      data: ThemeData.light().copyWith(
        colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
      ),
      child: child!,
    ),
  );

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    final isWide = MediaQuery.of(context).size.width >= 700;

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: AppColors.bgSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppColors.borderColor.withOpacity(0.15),
          ),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Expenses',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              'Account · Expenses',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: GestureDetector(
              onTap: () async {
                final res = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateExpensePage(
                      organizationId: widget.organizationId,
                    ),
                  ),
                );
                if (res == true) _loadExpenses();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 15),
                    SizedBox(width: 4),
                    Text(
                      'Add Expense',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 300,
                  color: AppColors.bgSurface,
                  child: SingleChildScrollView(
                    child: _buildFilterPanel(r, compact: false),
                  ),
                ),
                Container(
                  width: 1,
                  color: AppColors.borderColor.withOpacity(0.15),
                ),
                Expanded(child: _buildExpenseList(r)),
              ],
            )
          : Column(
              children: [
                _buildFilterPanel(r, compact: true),
                Expanded(child: _buildExpenseList(r)),
              ],
            ),
    );
  }

  // ── Filter panel ───────────────────────────────────────────────────────────

  Widget _buildFilterPanel(ResponsiveHelper r, {required bool compact}) {
    final body = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search
          TextField(
            controller: _searchCtrl,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search vendor...',
              hintStyle: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                color: AppColors.accentBlue,
                size: 18,
              ),
              filled: true,
              fillColor: AppColors.bgItem,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.accentBlue),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 11),
            ),
          ),
          const SizedBox(height: 12),

          // Amount range
          _filterLabel('Amount Range', r),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _amountField(_minCtrl, 'Min ₹', r)),
              const SizedBox(width: 8),
              Expanded(child: _amountField(_maxCtrl, 'Max ₹', r)),
            ],
          ),
          const SizedBox(height: 12),

          // Payment method
          _filterLabel('Payment Method', r),
          const SizedBox(height: 6),
          _dropdownFilter(
            _paymentMethods,
            _selectedPaymentMethod,
            (v) => setState(() => _selectedPaymentMethod = v ?? 'All Methods'),
            r,
          ),
          const SizedBox(height: 12),

          // Sort
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _filterLabel('Sort By', r),
                    const SizedBox(height: 6),
                    _dropdownFilter(
                      _sortByOptions,
                      _selectedSortBy,
                      (v) => setState(
                        () => _selectedSortBy = v ?? _sortByOptions.first,
                      ),
                      r,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _filterLabel('Order', r),
                    const SizedBox(height: 6),
                    _dropdownFilter(
                      _sortOrderOptions,
                      _selectedSortOrder,
                      (v) => setState(
                        () => _selectedSortOrder = v ?? _sortOrderOptions.first,
                      ),
                      r,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Actions
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _resetFilters,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.25),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: _loadExpenses,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Text(
                        'Apply Filters',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (compact) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.bgSurface,
          border: Border(
            bottom: BorderSide(color: AppColors.borderColor.withOpacity(0.15)),
          ),
        ),
        child: InkWell(
          onTap: () => setState(() => _filtersExpanded = !_filtersExpanded),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      blendMode: BlendMode.srcIn,
                      child: const Icon(
                        Icons.filter_list,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Filters',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    if (_activeFilterCount > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$_activeFilterCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (_activeFilterCount > 0)
                      GestureDetector(
                        onTap: _resetFilters,
                        child: const Text(
                          'Clear All',
                          style: TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Icon(
                      _filtersExpanded ? Icons.expand_less : Icons.expand_more,
                      color: AppColors.accentBlue,
                      size: 20,
                    ),
                  ],
                ),
              ),
              if (_filtersExpanded) body,
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                blendMode: BlendMode.srcIn,
                child: const Icon(
                  Icons.filter_list,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Filters',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              if (_activeFilterCount > 0) ...[
                const Spacer(),
                GestureDetector(
                  onTap: _resetFilters,
                  child: const Text(
                    'Clear All',
                    style: TextStyle(
                      color: AppColors.accentBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        body,
      ],
    );
  }

  Widget _filterLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(11),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _amountField(
    TextEditingController ctrl,
    String hint,
    ResponsiveHelper r,
  ) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.bgItem,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
      ),
    );
  }

  Widget _dropdownFilter(
    List<String> items,
    String value,
    ValueChanged<String?> onChanged,
    ResponsiveHelper r,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.bgSurface,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: r.getFontSize(12),
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.accentBlue,
            size: 16,
          ),
          items: items
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ── Expense list ───────────────────────────────────────────────────────────

  Widget _buildExpenseList(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }
    if (_expenses.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_outlined,
              size: 64,
              color: AppColors.textMuted.withOpacity(0.5),
            ),
            const SizedBox(height: 12),
            const Text(
              'No Expenses Found',
              style: TextStyle(color: AppColors.textMuted, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.accentBlue,
      onRefresh: _loadExpenses,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _expenses.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _buildExpenseCard(_expenses[i], i, r),
      ),
    );
  }

  Widget _buildExpenseCard(
    Map<String, dynamic> expense,
    int i,
    ResponsiveHelper r,
  ) {
    final vendorName = expense['vendorName'] ?? 'Unknown Vendor';
    final amount = double.tryParse(expense['amount'].toString()) ?? 0.0;
    final payMethod = expense['paidThrough'] ?? 'N/A';
    final isSynced = expense['isSyncWithPaymentsSection'] == true;
    final expenseNumber =
        expense['expenseNumber'] ?? expense['invoiceNumber'] ?? '-';
    final dateStr = expense['dateOfPayment'] ?? expense['createdAt'] ?? '';
    final formattedDate = _formatDate(dateStr);

    return GestureDetector(
      onTap: () async {
        final res = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExpenseDetailsPage(
              expenseId: expense['_id'] ?? expense['id'],
              onUpdate: _loadExpenses,
            ),
          ),
        );
        if (res == true) _loadExpenses();
      },
      child: Container(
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
            // Top row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person,
                          color: AppColors.accentBlue,
                          size: 15,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            vendorName,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Expense number chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      expenseNumber,
                      style: const TextStyle(
                        color: AppColors.accentBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Container(height: 1, color: AppColors.bgItem),

            // Info row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Row(
                children: [
                  _infoCol(Icons.calendar_today, 'Date', formattedDate, r),
                  _infoCol(Icons.payment, 'Paid Through', payMethod, r),
                  _infoCol(
                    isSynced
                        ? Icons.check_circle_rounded
                        : Icons.pending_outlined,
                    'Status',
                    isSynced ? 'Synced' : 'Pending',
                    r,
                    valueColor: isSynced ? AppColors.accentBlue : Colors.orange,
                  ),
                ],
              ),
            ),

            Container(height: 1, color: AppColors.bgItem),

            // Bottom row
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              child: Row(
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    blendMode: BlendMode.srcIn,
                    child: Text(
                      '₹${NumberFormat('#,##,###.##').format(amount)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => _confirmDelete(expense),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red.shade500,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCol(
    IconData icon,
    String label,
    String value,
    ResponsiveHelper r, {
    Color? valueColor,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 11, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 11,
                    color: valueColor ?? AppColors.textSecond,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      return DateFormat('dd-MM-yyyy').format(DateTime.parse(dateStr));
    } catch (_) {
      return dateStr.split('T').first;
    }
  }
}
