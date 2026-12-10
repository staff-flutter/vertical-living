// // import 'package:flutter/material.dart';
// // import 'package:url_launcher/url_launcher.dart';
// // import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
// // import 'package:vertical_living/services/accounting/retail_invoice/retail_invoice_apis.dart';
// // import 'package:vertical_living/services/project_service.dart';

// // import '../../../services/accounting/invoice/invoice_page_apis.dart';

// // class InvoiceDetailsPage extends StatefulWidget {
// //   final String invoiceId;

// //   const InvoiceDetailsPage({Key? key, required this.invoiceId}) : super(key: key);

// //   @override
// //   _InvoiceDetailsPageState createState() => _InvoiceDetailsPageState();
// // }

// // class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
// //   late Future<Map<String, dynamic>> _pageDataFuture;
// //   bool _isEditing = false;

// //   Map<String, dynamic>? _invoiceData;
// //   List<dynamic>? _customers;
// //   List<dynamic>? _projects;
// //   List<Map<String, dynamic>> _items = [];
// //   Map<String, dynamic>? _pdf;

// //   // Controllers for editing
// //   String? _selectedCustomerId;
// //   String? _selectedProjectId;
// //   final _discountController = TextEditingController();
// //   final _taxController = TextEditingController();
// //   final _customerNotesController = TextEditingController();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _pageDataFuture = _fetchPageData();
// //   }

// //   Future<Map<String, dynamic>> _fetchPageData() async {
// //     final invoiceResponse = await InvoiceSectionApiService.getSingleInvoice(widget.invoiceId);
// //     if (!invoiceResponse.success) {
// //       throw Exception('Failed to load invoice');
// //     }
// //     final invoiceData = invoiceResponse.data;
// //     final organizationId = invoiceData['organizationId'];

// //     if (organizationId == null) {
// //       throw Exception('Organization ID is missing');
// //     }

// //     // Fetch customers and projects in parallel
// //     final customersFuture = CustomerSectionApiService.getAllCustomerNames(organizationId);
// //     final projectsFuture = ProjectService.getProjects(organizationId: organizationId);

// //     final responses = await Future.wait([customersFuture, projectsFuture]);

// //     final customerResponse = responses[0] as dynamic;
// //     final projectResponse = responses[1] as Map<String, dynamic>;

// //     return {
// //       'invoice': invoiceData,
// //       'customers': customerResponse.success ? customerResponse.data : [],
// //       'projects': projectResponse['ok'] == true ? projectResponse['data'] : [],
// //     };
// //   }

// //   void _initializeData(Map<String, dynamic> data) {
// //     _invoiceData = data['invoice'];
// //     _customers = data['customers'];
// //     _projects = data['projects'];

// //     if (_invoiceData != null) {
// //       _selectedCustomerId = _invoiceData!['customerId'];
// //       _selectedProjectId = _invoiceData!['projectId'];
// //       _discountController.text = (_invoiceData!['discountPercentage'] ?? 0).toString();
// //       _taxController.text = (_invoiceData!['taxPercentage'] ?? 0).toString();
// //       _customerNotesController.text = _invoiceData!['customerNotes'] ?? '';

// //       final itemsData = _invoiceData!['items'];
// //       _items = (itemsData is List) ? List<Map<String, dynamic>>.from(itemsData) : [];

// //       _pdf = _invoiceData!['pdfData'];
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _discountController.dispose();
// //     _taxController.dispose();
// //     _customerNotesController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(
// //         title: Text(_isEditing ? 'Edit Retail Invoice Details' : 'Retail Invoice Details'),
// //         actions: [
// //           if (_isEditing)
// //             TextButton(
// //               onPressed: () {
// //                 setState(() {
// //                   _isEditing = false;
// //                   // Reset changes
// //                   _initializeData({
// //                     'invoice': _invoiceData,
// //                     'customers': _customers,
// //                     'projects': _projects
// //                   });
// //                 });
// //               },
// //               child: const Text('Cancel'),
// //             ),
// //           IconButton(
// //             icon: Icon(_isEditing ? Icons.save : Icons.edit),
// //             onPressed: () {
// //               if (_isEditing) {
// //                 _updateInvoice();
// //               } else {
// //                 setState(() => _isEditing = true);
// //               }
// //             },
// //           ),
// //         ],
// //       ),
// //       body: FutureBuilder<Map<String, dynamic>>(
// //         future: _pageDataFuture,
// //         builder: (context, snapshot) {
// //           if (snapshot.connectionState == ConnectionState.waiting) {
// //             return const Center(child: CircularProgressIndicator());
// //           } else if (snapshot.hasError) {
// //             return Center(child: Text('Error: ${snapshot.error}'));
// //           } else if (!snapshot.hasData) {
// //             return const Center(child: Text('Failed to load invoice data.'));
// //           } else {
// //             if (_invoiceData == null) {
// //               _initializeData(snapshot.data!);
// //             }
// //             return _buildInvoiceForm();
// //           }
// //         },
// //       ),
// //     );
// //   }

// //   Widget _buildInvoiceForm() {
// //     return SingleChildScrollView(
// //       padding: const EdgeInsets.all(16.0),
// //       child: Column(
// //         children: [
// //           _buildRetailInvoiceDetails(),
// //           const SizedBox(height: 16),
// //           _buildInvoiceItems(),
// //           const SizedBox(height: 16),
// //           _buildSummary(),
// //           const SizedBox(height: 16),
// //           _buildCustomerNotes(),
// //           const SizedBox(height: 16),
// //           _buildPdfSection(),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildRetailInvoiceDetails() {
// //     String projectName = 'N/A';
// //     if (_selectedProjectId != null && _projects != null) {
// //       final project = _projects!.firstWhere((p) => p['_id'] == _selectedProjectId, orElse: () => null);
// //       if (project != null) {
// //         projectName = project['projectName'] ?? 'N/A';
// //       }
// //     }

// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text('Invoice Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //             const SizedBox(height: 16),
// //             _isEditing
// //                 ? _buildCustomerDropdown()
// //                 : _buildDetailRow('Customer:', _invoiceData!['customerName'] ?? 'N/A'),
// //             const SizedBox(height: 12),
// //             _isEditing
// //                 ? _buildProjectDropdown()
// //                 : _buildDetailRow('Project:', projectName),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildCustomerDropdown() {
// //     final List<DropdownMenuItem<String>> menuItems = (_customers ?? [])
// //         .where((c) => c is Map<String, dynamic> && c['_id'] != null && c['firstName'] != null)
// //         .map<DropdownMenuItem<String>>((c) => DropdownMenuItem<String>(
// //       value: c['_id'],
// //       child: Text(c['firstName']),
// //     )).toList();

// //     if (_selectedCustomerId != null && !menuItems.any((item) => item.value == _selectedCustomerId)) {
// //       menuItems.insert(0, DropdownMenuItem<String>(
// //         value: _selectedCustomerId,
// //         child: Text(_invoiceData!['customerName'] ?? 'Unknown Customer'),
// //       ),
// //       );
// //     }

// //     return DropdownButtonFormField<String>(
// //       value: _selectedCustomerId,
// //       hint: const Text('Select Customer'),
// //       onChanged: (value) => setState(() => _selectedCustomerId = value),
// //       items: menuItems,
// //     );
// //   }

// //   Widget _buildProjectDropdown() {
// //     final List<DropdownMenuItem<String>> menuItems = (_projects ?? [])
// //         .where((p) => p is Map<String, dynamic> && p['_id'] != null && p['projectName'] != null)
// //         .map<DropdownMenuItem<String>>((p) => DropdownMenuItem<String>(
// //       value: p['_id'],
// //       child: Text(p['projectName']),
// //     )).toList();

// //     if (_selectedProjectId != null && !menuItems.any((item) => item.value == _selectedProjectId)) {
// //       String currentProjectName = 'Unknown Project';
// //       // Try to find the name from the full project list if it exists
// //       final currentProject = _projects?.firstWhere((p) => p['_id'] == _selectedProjectId, orElse: () => null);
// //       if(currentProject != null) {
// //         currentProjectName = currentProject['projectName'];
// //       }

// //       menuItems.insert(0, DropdownMenuItem<String>(
// //         value: _selectedProjectId,
// //         child: Text(currentProjectName),
// //       ),
// //       );
// //     }

// //     return DropdownButtonFormField<String>(
// //       value: _selectedProjectId,
// //       hint: const Text('Select Project'),
// //       onChanged: (value) => setState(() => _selectedProjectId = value),
// //       items: menuItems,
// //     );
// //   }

// //   Widget _buildDetailRow(String label, String value) {
// //     return Row(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         SizedBox(width: 80, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
// //         Expanded(child: Text(value)),
// //       ],
// //     );
// //   }

// //   Widget _buildInvoiceItems() {
// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 const Text('Invoice Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                 if (_isEditing)
// //                   ElevatedButton.icon(
// //                     onPressed: _showAddItemDialog,
// //                     icon: const Icon(Icons.add),
// //                     label: const Text('Add Item'),
// //                   ),
// //               ],
// //             ),
// //             const SizedBox(height: 16),
// //             ..._items.asMap().entries.map((entry) {
// //               int index = entry.key;
// //               Map<String, dynamic> item = entry.value;
// //               return Card(
// //                 margin: const EdgeInsets.only(bottom: 8),
// //                 child: Padding(
// //                   padding: const EdgeInsets.all(8.0),
// //                   child: Column(
// //                     children: [
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           Expanded(
// //                             child: Text(item['itemName'], style: const TextStyle(fontWeight: FontWeight.bold)),
// //                           ),
// //                           if (_isEditing)
// //                             IconButton(
// //                                 icon: const Icon(Icons.delete, color: Colors.red),
// //                                 onPressed: () => setState(() => _items.removeAt(index)))
// //                         ],
// //                       ),
// //                       const Divider(),
// //                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Unit'), Text(item['unit'] ?? 'nos')]),
// //                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Quantity'), Text(item['quantity'].toString())]),
// //                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Rate'), Text(item['rate'].toString())]),
// //                       Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Total'), Text(item['totalCost'].toString())]),
// //                     ],
// //                   ),
// //                 ),
// //               );
// //             }),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildSummary() {
// //     double subtotal = _items.fold(0, (sum, item) => sum + (item['totalCost'] ?? 0));
// //     double discountPercentage = double.tryParse(_discountController.text) ?? 0;
// //     double taxPercentage = double.tryParse(_taxController.text) ?? 0;
// //     double discountAmount = subtotal * (discountPercentage / 100);
// //     double taxAmount = (subtotal - discountAmount) * (taxPercentage / 100);
// //     double grandTotal = subtotal - discountAmount + taxAmount;

// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text('Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //             const SizedBox(height: 16),
// //             _buildSummaryRow('Subtotal:', '₹${subtotal.toStringAsFixed(2)}'),
// //             _isEditing
// //                 ? _buildEditableSummaryRow('Discount (%)', _discountController)
// //                 : _buildSummaryRow('Discount:', '-₹${discountAmount.toStringAsFixed(2)}'),
// //             _isEditing
// //                 ? _buildEditableSummaryRow('Tax (%)', _taxController)
// //                 : _buildSummaryRow('Tax:', '₹${taxAmount.toStringAsFixed(2)}'),
// //             const Divider(thickness: 2),
// //             _buildSummaryRow('Grand Total:', '₹${grandTotal.toStringAsFixed(2)}', isTotal: true),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildEditableSummaryRow(String label, TextEditingController controller) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4),
// //       child: Row(children: [
// //         Text(label),
// //         const Spacer(),
// //         SizedBox(
// //             width: 100,
// //             child: TextFormField(
// //                 controller: controller,
// //                 keyboardType: TextInputType.number,
// //                 onChanged: (_) => setState(() {}),
// //                 decoration: const InputDecoration(border: OutlineInputBorder())))
// //       ]),
// //     );
// //   }

// //   Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4),
// //       child: Row(
// //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //           children: [
// //             Text(label, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal)),
// //             Text(value, style: TextStyle(fontWeight: isTotal ? FontWeight.bold : FontWeight.normal))
// //           ]),
// //     );
// //   }

// //   Widget _buildCustomerNotes() {
// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             ListTile(
// //               leading: Icon(Icons.note_alt_outlined, color: Theme.of(context).primaryColor),
// //               title: const Text('Customer Notes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //             ),
// //             const SizedBox(height: 8),
// //             Padding(
// //               padding: const EdgeInsets.symmetric(horizontal: 16.0),
// //               child: _isEditing
// //                   ? TextFormField(
// //                   controller: _customerNotesController,
// //                   maxLines: 3,
// //                   decoration:
// //                   const InputDecoration(
// //                       border: OutlineInputBorder(),
// //                       hintText: 'Add notes for the customer...'
// //                   ))
// //                   : Text(_invoiceData!['customerNotes']?.isNotEmpty == true
// //                   ? _invoiceData!['customerNotes']
// //                   : 'No notes provided.'),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildPdfSection() {
// //     if (_pdf == null || _pdf!['url'] == null) {
// //       return const SizedBox.shrink();
// //     }

// //     final pdfName = _pdf!['originalName'] ?? 'invoice.pdf';
// //     final pdfUrl = _pdf!['url'];

// //     return Card(
// //       child: Padding(
// //         padding: const EdgeInsets.all(16.0),
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             const Text('Invoice PDF', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //             const SizedBox(height: 16),
// //             ListTile(
// //               leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
// //               title: Text(pdfName),
// //               trailing: Row(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   IconButton(
// //                     icon: const Icon(Icons.remove_red_eye),
// //                     tooltip: 'View PDF',
// //                     onPressed: () async {
// //                       final url = Uri.parse(pdfUrl);
// //                       if (await canLaunchUrl(url)) {
// //                         await launchUrl(url, mode: LaunchMode.externalApplication);
// //                       }
// //                     },
// //                   ),
// //                   IconButton(
// //                     icon: const Icon(Icons.download),
// //                     tooltip: 'Download PDF',
// //                     onPressed: () async {
// //                       final url = Uri.parse(pdfUrl);
// //                       if (await canLaunchUrl(url)) {
// //                         await launchUrl(url, mode: LaunchMode.externalApplication);
// //                       }
// //                     },
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   void _showAddItemDialog() {
// //     final itemNameController = TextEditingController();
// //     final quantityController = TextEditingController();
// //     final rateController = TextEditingController();
// //     String selectedUnit = 'nos';
// //     final units = ['nos', 'pcs', 'kg', 'g', 'm', 'sqm', 'ltr', 'bunch'];

// //     showDialog(
// //       context: context,
// //       builder: (context) {
// //         return AlertDialog(
// //           title: const Text('Add Item'),
// //           content: StatefulBuilder(
// //             builder: (BuildContext context, StateSetter setState) {
// //               return Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   TextField(
// //                       controller: itemNameController,
// //                       decoration: const InputDecoration(labelText: 'Item Name')),
// //                   DropdownButtonFormField<String>(
// //                     value: selectedUnit,
// //                     decoration: const InputDecoration(labelText: 'Unit'),
// //                     items: units.map((String unit) {
// //                       return DropdownMenuItem<String>(
// //                         value: unit,
// //                         child: Text(unit),
// //                       );
// //                     }).toList(),
// //                     onChanged: (newValue) {
// //                       setState(() {
// //                         selectedUnit = newValue!;
// //                       });
// //                     },
// //                   ),
// //                   TextField(
// //                       controller: quantityController,
// //                       decoration: const InputDecoration(labelText: 'Quantity'),
// //                       keyboardType: TextInputType.number),
// //                   TextField(
// //                       controller: rateController,
// //                       decoration: const InputDecoration(labelText: 'Rate'),
// //                       keyboardType: TextInputType.number),
// //                 ],
// //               );
// //             },
// //           ),
// //           actions: [
// //             TextButton(
// //                 onPressed: () => Navigator.pop(context),
// //                 child: const Text('Cancel')),
// //             ElevatedButton(
// //               onPressed: () {
// //                 setState(() {
// //                   _items.add({
// //                     'itemName': itemNameController.text,
// //                     'quantity': int.parse(quantityController.text),
// //                     'rate': double.parse(rateController.text),
// //                     'unit': selectedUnit,
// //                     'totalCost': int.parse(quantityController.text) *
// //                         double.parse(rateController.text),
// //                   });
// //                   });
// //                 Navigator.pop(context);
// //               },
// //               child: const Text('Add'),
// //             ),
// //           ],
// //         );
// //       },
// //     );
// //   }

// //   void _updateInvoice() async {
// //     final invoiceData = {
// //       'customerId': _selectedCustomerId,
// //       'projectId': _selectedProjectId,
// //       'discountPercentage': double.tryParse(_discountController.text) ?? 0,
// //       'taxPercentage': double.tryParse(_taxController.text) ?? 0,
// //       'customerNotes': _customerNotesController.text,
// //       'items': _items,
// //     };

// //     final response = await InvoiceSectionApiService.updateInvoice(widget.invoiceId, invoiceData);
// //     if (response.success) {
// //       setState(() {
// //         _isEditing = false;
// //         // Reset data to trigger reload
// //         _invoiceData = null;
// //         _pageDataFuture = _fetchPageData();
// //       });
// //     } else {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text('Failed to update invoice: ${response.message}')),
// //       );
// //     }
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:url_launcher/url_launcher.dart';
// import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
// import 'package:vertical_living/services/project_service.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import '../../../services/accounting/invoice/invoice_page_apis.dart';

// class InvoiceDetailsPage extends StatefulWidget {
//   final String invoiceId;
//   const InvoiceDetailsPage({Key? key, required this.invoiceId})
//     : super(key: key);

//   @override
//   _InvoiceDetailsPageState createState() => _InvoiceDetailsPageState();
// }

// class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
//   late Future<Map<String, dynamic>> _pageDataFuture;
//   bool _isEditing = false;

//   Map<String, dynamic>? _invoiceData;
//   List<dynamic>? _customers;
//   List<dynamic>? _projects;
//   List<Map<String, dynamic>> _items = [];
//   Map<String, dynamic>? _pdf;

//   String? _selectedCustomerId;
//   String? _selectedProjectId;
//   final _discountController = TextEditingController();
//   final _taxController = TextEditingController();
//   final _customerNotesController = TextEditingController();
//   final _termsController = TextEditingController();

//   static const List<String> _unitOptions = [
//     'nos',
//     'pieces',
//     'litre',
//     'dozens',
//     'kg',
//     'mm',
//     'cm',
//     'meter',
//     'feet',
//     'inch',
//     'sqft',
//     'sqmm',
//     'packet',
//     'roll',
//     'sheet',
//     'set',
//     'coil',
//     'pair',
//     'gram',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _pageDataFuture = _fetchPageData();
//   }

//   @override
//   void dispose() {
//     _discountController.dispose();
//     _taxController.dispose();
//     _customerNotesController.dispose();
//     _termsController.dispose();
//     super.dispose();
//   }

//   Future<Map<String, dynamic>> _fetchPageData() async {
//     final invoiceResponse = await InvoiceSectionApiService.getSingleInvoice(
//       widget.invoiceId,
//     );
//     if (!invoiceResponse.success) throw Exception('Failed to load invoice');
//     final invoiceData = invoiceResponse.data;
//     final organizationId = invoiceData['organizationId'];
//     if (organizationId == null) throw Exception('Organization ID is missing');

//     final customersFuture = CustomerSectionApiService.getAllCustomerNames(
//       organizationId,
//     );
//     final projectsFuture = ProjectService.getProjects(
//       organizationId: organizationId,
//     );
//     final responses = await Future.wait([customersFuture, projectsFuture]);

//     final customerResponse = responses[0] as dynamic;
//     final projectResponse = responses[1] as Map<String, dynamic>;

//     return {
//       'invoice': invoiceData,
//       'customers': customerResponse.success ? customerResponse.data : [],
//       'projects': projectResponse['ok'] == true ? projectResponse['data'] : [],
//     };
//   }

//   void _initializeData(Map<String, dynamic> data) {
//     _invoiceData = data['invoice'];
//     _customers = data['customers'];
//     _projects = data['projects'];

//     if (_invoiceData != null) {
//       _selectedCustomerId = _invoiceData!['customerId'];
//       _selectedProjectId = _invoiceData!['projectId'];
//       _discountController.text = (_invoiceData!['discountPercentage'] ?? 0)
//           .toString();
//       _taxController.text = (_invoiceData!['taxPercentage'] ?? 0).toString();
//       _customerNotesController.text = _invoiceData!['customerNotes'] ?? '';
//       _termsController.text = _invoiceData!['termsAndConditions'] ?? '';
//       final itemsData = _invoiceData!['items'];
//       _items = (itemsData is List)
//           ? List<Map<String, dynamic>>.from(itemsData)
//           : [];
//       _pdf = _invoiceData!['pdfData'];
//     }
//   }

//   // ── Computed ───────────────────────────────────────────────────────────────
//   double get _subtotal => _items.fold(
//     0.0,
//     (s, i) => s + ((i['totalCost'] as num?)?.toDouble() ?? 0),
//   );
//   double get _discountPercent => double.tryParse(_discountController.text) ?? 0;
//   double get _taxPercent => double.tryParse(_taxController.text) ?? 0;
//   double get _discountAmount => _subtotal * _discountPercent / 100;
//   double get _taxAmount => (_subtotal - _discountAmount) * _taxPercent / 100;
//   double get _grandTotal => _subtotal - _discountAmount + _taxAmount;

//   void _updateItemTotal(int index) {
//     setState(() {
//       final qty = (_items[index]['quantity'] as num?)?.toDouble() ?? 0;
//       final rate = (_items[index]['rate'] as num?)?.toDouble() ?? 0;
//       _items[index]['totalCost'] = qty * rate;
//     });
//   }

//   String _fmt(DateTime? d) =>
//       d == null ? '—' : DateFormat('dd MMM yyyy').format(d);

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(r),
//       body: FutureBuilder<Map<String, dynamic>>(
//         future: _pageDataFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//               child: CircularProgressIndicator(color: AppColors.accentBlue),
//             );
//           } else if (snapshot.hasError) {
//             return Center(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const Icon(
//                     Icons.error_outline,
//                     size: 48,
//                     color: AppColors.textMuted,
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     'Failed to load invoice',
//                     style: TextStyle(
//                       fontSize: r.getFontSize(14),
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           } else if (!snapshot.hasData) {
//             return const Center(child: Text('No data found'));
//           }
//           if (_invoiceData == null) _initializeData(snapshot.data!);
//           return SafeArea(
//             child: SingleChildScrollView(
//               padding: EdgeInsets.all(r.getSpacing(16)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildHeaderBanner(r),
//                   const SizedBox(height: 14),
//                   _buildInvoiceDetailsSection(r),
//                   const SizedBox(height: 14),
//                   _buildItemsSection(r),
//                   const SizedBox(height: 14),
//                   _buildDiscountTaxSection(r),
//                   const SizedBox(height: 14),
//                   _buildSummarySection(r),
//                   const SizedBox(height: 14),
//                   _buildCustomerNotesSection(r),
//                   if (_termsController.text.isNotEmpty || _isEditing) ...[
//                     const SizedBox(height: 14),
//                     _buildTermsSection(r),
//                   ],
//                   if (_pdf != null && _pdf!['url'] != null) ...[
//                     const SizedBox(height: 14),
//                     _buildPdfSection(r),
//                   ],
//                   const SizedBox(height: 24),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
//     backgroundColor: AppColors.bgSurface,
//     elevation: 0,
//     surfaceTintColor: Colors.transparent,
//     bottom: PreferredSize(
//       preferredSize: const Size.fromHeight(1),
//       child: Container(
//         height: 1,
//         color: AppColors.borderColor.withOpacity(0.15),
//       ),
//     ),
//     leading: IconButton(
//       icon: const Icon(
//         Icons.arrow_back_ios_new,
//         color: AppColors.textPrimary,
//         size: 18,
//       ),
//       onPressed: () => Navigator.pop(context, _isEditing ? true : null),
//     ),
//     title: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           _isEditing ? 'Edit Invoice' : 'Invoice Details',
//           style: const TextStyle(
//             fontSize: 17,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textPrimary,
//           ),
//         ),
//         Row(
//           mainAxisSize: MainAxisSize.min,
//           children: const [
//             Text(
//               'Account',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//             ),
//             Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
//             Text(
//               'Invoice',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//             ),
//             Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
//             Text(
//               'Details',
//               style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//             ),
//           ],
//         ),
//       ],
//     ),
//     actions: [
//       if (_isEditing)
//         Padding(
//           padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
//           child: ElevatedButton(
//             onPressed: () {
//               setState(() {
//                 _isEditing = false;
//                 _initializeData({
//                   'invoice': _invoiceData,
//                   'customers': _customers,
//                   'projects': _projects,
//                 });
//               });
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.bgItem,
//               shadowColor: Colors.transparent,
//               padding: const EdgeInsets.symmetric(horizontal: 14),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(8),
//               ),
//             ),
//             child: const Text(
//               'Cancel',
//               style: TextStyle(
//                 color: AppColors.textSecond,
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ),
//       Padding(
//         padding: const EdgeInsets.only(right: 14, top: 8, bottom: 8),
//         child: _isEditing
//             ? DecoratedBox(
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: ElevatedButton.icon(
//                   onPressed: _updateInvoice,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.transparent,
//                     shadowColor: Colors.transparent,
//                     padding: const EdgeInsets.symmetric(horizontal: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   icon: const Icon(
//                     Icons.save_outlined,
//                     color: Colors.white,
//                     size: 15,
//                   ),
//                   label: const Text(
//                     'Save',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               )
//             : DecoratedBox(
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: ElevatedButton.icon(
//                   onPressed: () => setState(() => _isEditing = true),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.transparent,
//                     shadowColor: Colors.transparent,
//                     padding: const EdgeInsets.symmetric(horizontal: 14),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   icon: const Icon(
//                     Icons.edit_outlined,
//                     color: Colors.white,
//                     size: 15,
//                   ),
//                   label: const Text(
//                     'Edit',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               ),
//       ),
//     ],
//   );

//   // ── Header Banner ─────────────────────────────────────────────────────────

//   Widget _buildHeaderBanner(ResponsiveHelper r) {
//     final invoiceNumber = _invoiceData?['invoiceNumber'] ?? '—';
//     final invoiceDate = _invoiceData?['invoiceDate'] != null
//         ? _fmt(DateTime.tryParse(_invoiceData!['invoiceDate']))
//         : '—';
//     final dueDate = _invoiceData?['dueDate'] != null
//         ? _fmt(DateTime.tryParse(_invoiceData!['dueDate']))
//         : '—';
//     final grandTotal =
//         (_invoiceData?['grandTotal'] ?? _invoiceData?['totalAmount'] ?? 0)
//             .toDouble();

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         gradient: AppColors.gradient,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.accentBlue.withOpacity(0.3),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(
//                 Icons.receipt_long_outlined,
//                 color: Colors.white,
//                 size: 18,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 invoiceNumber,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 0.5,
//                 ),
//               ),
//               const Spacer(),
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 10,
//                   vertical: 4,
//                 ),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: const Text(
//                   'Invoice',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               _bannerChip(
//                 Icons.person_outline,
//                 'Customer',
//                 _invoiceData?['customerName'] ?? '—',
//               ),
//               const SizedBox(width: 16),
//               _bannerChip(
//                 Icons.calendar_today_outlined,
//                 'Invoice Date',
//                 invoiceDate,
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Row(
//             children: [
//               _bannerChip(Icons.schedule_outlined, 'Due Date', dueDate),
//               const SizedBox(width: 16),
//               if (_invoiceData?['salesPerson'] != null &&
//                   (_invoiceData!['salesPerson'] as String).isNotEmpty)
//                 _bannerChip(
//                   Icons.badge_outlined,
//                   'Sales Person',
//                   _invoiceData!['salesPerson'],
//                 ),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Grand Total',
//                   style: TextStyle(
//                     color: Colors.white70,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Text(
//                   '₹${grandTotal.toStringAsFixed(2)}',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.w800,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _bannerChip(IconData icon, String label, String value) => Expanded(
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Icon(icon, size: 11, color: Colors.white60),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: const TextStyle(color: Colors.white60, fontSize: 10),
//             ),
//           ],
//         ),
//         const SizedBox(height: 2),
//         Text(
//           value,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//           ),
//           overflow: TextOverflow.ellipsis,
//         ),
//       ],
//     ),
//   );

//   // ── Invoice Details Section ───────────────────────────────────────────────

//   Widget _buildInvoiceDetailsSection(ResponsiveHelper r) {
//     String projectName = '—';
//     if (_selectedProjectId != null && _projects != null) {
//       final project = _projects!.firstWhere(
//         (p) => p['_id'] == _selectedProjectId,
//         orElse: () => null,
//       );
//       if (project != null) projectName = project['projectName'] ?? '—';
//     }

//     final subject = _invoiceData?['subject'] ?? '';
//     final accountsReceivable = _invoiceData?['accountsReceivable'] ?? '';

//     return _card(
//       r: r,
//       icon: Icons.description_outlined,
//       title: 'Invoice Details',
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Customer
//           _fieldLabel('Customer', r),
//           const SizedBox(height: 6),
//           _isEditing
//               ? _buildCustomerDropdown(r)
//               : _readonlyField(_invoiceData?['customerName'] ?? '—', r),
//           const SizedBox(height: 12),

//           // Project
//           _fieldLabel('Project', r),
//           const SizedBox(height: 6),
//           _isEditing
//               ? _buildProjectDropdown(r)
//               : _readonlyField(projectName, r),
//           const SizedBox(height: 12),

//           // Sales Person + Accounts Receivable
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Sales Person', r),
//                     const SizedBox(height: 6),
//                     _readonlyField(_invoiceData?['salesPerson'] ?? '—', r),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Accounts Receivable', r),
//                     const SizedBox(height: 6),
//                     _readonlyField(
//                       accountsReceivable.isNotEmpty ? accountsReceivable : '—',
//                       r,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),

//           if (subject.isNotEmpty) ...[
//             const SizedBox(height: 12),
//             _fieldLabel('Remarks / Subject', r),
//             const SizedBox(height: 6),
//             _readonlyField(subject, r),
//           ],

//           const SizedBox(height: 12),
//           // Dates
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Invoice Date', r),
//                     const SizedBox(height: 6),
//                     _dateTile(
//                       _invoiceData?['invoiceDate'] != null
//                           ? _fmt(
//                               DateTime.tryParse(_invoiceData!['invoiceDate']),
//                             )
//                           : '—',
//                       r,
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Due Date', r),
//                     const SizedBox(height: 6),
//                     _dateTile(
//                       _invoiceData?['dueDate'] != null
//                           ? _fmt(DateTime.tryParse(_invoiceData!['dueDate']))
//                           : '—',
//                       r,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomerDropdown(ResponsiveHelper r) {
//     final menuItems = (_customers ?? [])
//         .where((c) => c is Map && c['_id'] != null && c['customerName'] != null)
//         .map<DropdownMenuItem<String>>(
//           (c) => DropdownMenuItem(
//             value: c['_id'],
//             child: Text(
//               c['customerName'],
//               style: TextStyle(
//                 fontSize: r.getFontSize(13),
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ),
//         )
//         .toList();
//     if (_selectedCustomerId != null &&
//         !menuItems.any((i) => i.value == _selectedCustomerId)) {
//       menuItems.insert(
//         0,
//         DropdownMenuItem(
//           value: _selectedCustomerId,
//           child: Text(
//             _invoiceData?['customerName'] ?? 'Unknown',
//             style: TextStyle(
//               fontSize: r.getFontSize(13),
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),
//       );
//     }
//     return _styledDropdown(
//       child: DropdownButton<String>(
//         value: _selectedCustomerId,
//         isExpanded: true,
//         dropdownColor: AppColors.bgSurface,
//         hint: Text(
//           'Select Customer',
//           style: TextStyle(
//             color: AppColors.textMuted,
//             fontSize: r.getFontSize(13),
//           ),
//         ),
//         icon: const Icon(
//           Icons.keyboard_arrow_down_rounded,
//           color: AppColors.accentBlue,
//           size: 20,
//         ),
//         style: TextStyle(
//           fontSize: r.getFontSize(13),
//           color: AppColors.textPrimary,
//         ),
//         items: menuItems,
//         onChanged: (v) => setState(() => _selectedCustomerId = v),
//       ),
//     );
//   }

//   Widget _buildProjectDropdown(ResponsiveHelper r) {
//     final menuItems = (_projects ?? [])
//         .where((p) => p is Map && p['_id'] != null && p['projectName'] != null)
//         .map<DropdownMenuItem<String>>(
//           (p) => DropdownMenuItem(
//             value: p['_id'],
//             child: Text(
//               p['projectName'],
//               style: TextStyle(
//                 fontSize: r.getFontSize(13),
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ),
//         )
//         .toList();
//     if (_selectedProjectId != null &&
//         !menuItems.any((i) => i.value == _selectedProjectId)) {
//       menuItems.insert(
//         0,
//         DropdownMenuItem(
//           value: _selectedProjectId,
//           child: Text(
//             _projects?.firstWhere(
//                   (p) => p['_id'] == _selectedProjectId,
//                   orElse: () => null,
//                 )?['projectName'] ??
//                 'Unknown Project',
//             style: TextStyle(
//               fontSize: r.getFontSize(13),
//               color: AppColors.textPrimary,
//             ),
//           ),
//         ),
//       );
//     }
//     return _styledDropdown(
//       child: DropdownButton<String>(
//         value: _selectedProjectId,
//         isExpanded: true,
//         dropdownColor: AppColors.bgSurface,
//         hint: Text(
//           'Select Project',
//           style: TextStyle(
//             color: AppColors.textMuted,
//             fontSize: r.getFontSize(13),
//           ),
//         ),
//         icon: const Icon(
//           Icons.keyboard_arrow_down_rounded,
//           color: AppColors.accentBlue,
//           size: 20,
//         ),
//         style: TextStyle(
//           fontSize: r.getFontSize(13),
//           color: AppColors.textPrimary,
//         ),
//         items: menuItems,
//         onChanged: (v) => setState(() => _selectedProjectId = v),
//       ),
//     );
//   }

//   // ── Items Section ─────────────────────────────────────────────────────────

//   Widget _buildItemsSection(ResponsiveHelper r) {
//     return _card(
//       r: r,
//       icon: Icons.list_alt_rounded,
//       title: 'Invoice Items',
//       trailing: _isEditing
//           ? GestureDetector(
//               onTap: _showAddItemDialog,
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 6,
//                 ),
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Icon(Icons.add, size: 14, color: Colors.white),
//                     const SizedBox(width: 4),
//                     Text(
//                       'Add Item',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(12),
//                         fontWeight: FontWeight.w600,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : Container(
//               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//               decoration: BoxDecoration(
//                 color: AppColors.accentBlue.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 '${_items.length} item${_items.length == 1 ? '' : 's'}',
//                 style: const TextStyle(
//                   fontSize: 11,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.accentBlue,
//                 ),
//               ),
//             ),
//       child: _items.isEmpty
//           ? Container(
//               padding: const EdgeInsets.symmetric(vertical: 28),
//               decoration: BoxDecoration(
//                 color: AppColors.bgCard,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(
//                   color: AppColors.borderColor.withOpacity(0.2),
//                 ),
//               ),
//               child: Center(
//                 child: Column(
//                   children: [
//                     const Icon(
//                       Icons.inbox_outlined,
//                       size: 36,
//                       color: AppColors.textMuted,
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'No items found',
//                       style: TextStyle(
//                         fontSize: r.getFontSize(12),
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : Column(
//               children: [
//                 ...List.generate(_items.length, (i) => _itemCard(i, r)),
//                 Container(
//                   margin: const EdgeInsets.only(top: 4),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 12,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Subtotal',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(13),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white.withOpacity(0.85),
//                         ),
//                       ),
//                       Text(
//                         '₹${_subtotal.toStringAsFixed(2)}',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(15),
//                           fontWeight: FontWeight.w800,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//     );
//   }

//   Widget _itemCard(int index, ResponsiveHelper r) {
//     final item = _items[index];
//     final name = item['itemName']?.toString() ?? '—';
//     final qty = (item['quantity'] as num?)?.toDouble() ?? 0;
//     final rate = (item['rate'] as num?)?.toDouble() ?? 0;
//     final total = (item['totalCost'] as num?)?.toDouble() ?? 0;
//     final unit = item['unit']?.toString() ?? 'nos';

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//         color: AppColors.bgCard,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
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
//                   width: 22,
//                   height: 22,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: Center(
//                     child: Text(
//                       '${index + 1}',
//                       style: const TextStyle(
//                         fontSize: 11,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: _isEditing
//                       ? TextFormField(
//                           initialValue: name,
//                           style: TextStyle(
//                             fontSize: r.getFontSize(13),
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textPrimary,
//                           ),
//                           decoration: _compactDec('Item name'),
//                           onChanged: (v) => _items[index]['itemName'] = v,
//                         )
//                       : Text(
//                           name,
//                           style: TextStyle(
//                             fontSize: r.getFontSize(13),
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                           ),
//                         ),
//                 ),
//                 if (_isEditing) ...[
//                   const SizedBox(width: 8),
//                   GestureDetector(
//                     onTap: () => setState(() => _items.removeAt(index)),
//                     child: Container(
//                       padding: const EdgeInsets.all(6),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.delete_outline_rounded,
//                         size: 16,
//                         color: Colors.redAccent,
//                       ),
//                     ),
//                   ),
//                 ],
//               ],
//             ),
//           ),

//           // Body
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               children: [
//                 // Unit
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Unit', r),
//                           const SizedBox(height: 6),
//                           _isEditing
//                               ? _styledDropdown(
//                                   child: DropdownButton<String>(
//                                     value: unit,
//                                     isExpanded: true,
//                                     dropdownColor: AppColors.bgSurface,
//                                     style: TextStyle(
//                                       fontSize: r.getFontSize(13),
//                                       color: AppColors.textPrimary,
//                                     ),
//                                     icon: const Icon(
//                                       Icons.keyboard_arrow_down_rounded,
//                                       color: AppColors.accentBlue,
//                                       size: 20,
//                                     ),
//                                     items: _unitOptions
//                                         .map(
//                                           (u) => DropdownMenuItem(
//                                             value: u,
//                                             child: Text(
//                                               u,
//                                               style: TextStyle(
//                                                 fontSize: r.getFontSize(13),
//                                                 color: AppColors.textPrimary,
//                                               ),
//                                             ),
//                                           ),
//                                         )
//                                         .toList(),
//                                     onChanged: (v) => setState(
//                                       () => _items[index]['unit'] = v,
//                                     ),
//                                   ),
//                                 )
//                               : _readonlyField(unit, r),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),

//                 // Quantity + Rate
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Quantity', r),
//                           const SizedBox(height: 6),
//                           _isEditing
//                               ? TextFormField(
//                                   initialValue: qty.toString(),
//                                   keyboardType:
//                                       const TextInputType.numberWithOptions(
//                                         decimal: true,
//                                       ),
//                                   style: TextStyle(
//                                     fontSize: r.getFontSize(14),
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                   decoration: _inputDecWithPrefix('Qty', r),
//                                   onChanged: (v) {
//                                     _items[index]['quantity'] =
//                                         double.tryParse(v) ?? 0;
//                                     _updateItemTotal(index);
//                                   },
//                                 )
//                               : _valueChip('Qty  $qty', r),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _fieldLabel('Rate (₹)', r),
//                           const SizedBox(height: 6),
//                           _isEditing
//                               ? TextFormField(
//                                   initialValue: rate.toString(),
//                                   keyboardType:
//                                       const TextInputType.numberWithOptions(
//                                         decimal: true,
//                                       ),
//                                   style: TextStyle(
//                                     fontSize: r.getFontSize(14),
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textPrimary,
//                                   ),
//                                   decoration: _inputDecWithPrefix('₹', r),
//                                   onChanged: (v) {
//                                     _items[index]['rate'] =
//                                         double.tryParse(v) ?? 0;
//                                     _updateItemTotal(index);
//                                   },
//                                 )
//                               : _valueChip('₹ ${rate.toStringAsFixed(2)}', r),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 10),

//                 // Total
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 14,
//                     vertical: 12,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentBlue.withOpacity(0.06),
//                     borderRadius: BorderRadius.circular(10),
//                     border: Border.all(
//                       color: AppColors.accentBlue.withOpacity(0.2),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         'Total Cost',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(12),
//                           color: AppColors.textSecond,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       Text(
//                         '₹${total.toStringAsFixed(2)}',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(15),
//                           fontWeight: FontWeight.w800,
//                           color: AppColors.accentBlue,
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

//   // ── Discount & Tax ─────────────────────────────────────────────────────────

//   Widget _buildDiscountTaxSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.percent_rounded,
//     title: 'Discount & Tax',
//     child: Row(
//       children: [
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _fieldLabel('Discount (%)', r),
//               const SizedBox(height: 6),
//               _isEditing
//                   ? TextFormField(
//                       controller: _discountController,
//                       keyboardType: const TextInputType.numberWithOptions(
//                         decimal: true,
//                       ),
//                       style: TextStyle(
//                         fontSize: r.getFontSize(13),
//                         color: AppColors.textPrimary,
//                       ),
//                       decoration: _inputDec('0', r),
//                       onChanged: (_) => setState(() {}),
//                     )
//                   : _valueChip('${_discountPercent.toStringAsFixed(1)}%', r),
//             ],
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _fieldLabel('Tax (%)', r),
//               const SizedBox(height: 6),
//               _isEditing
//                   ? TextFormField(
//                       controller: _taxController,
//                       keyboardType: const TextInputType.numberWithOptions(
//                         decimal: true,
//                       ),
//                       style: TextStyle(
//                         fontSize: r.getFontSize(13),
//                         color: AppColors.textPrimary,
//                       ),
//                       decoration: _inputDec('0', r),
//                       onChanged: (_) => setState(() {}),
//                     )
//                   : _valueChip('${_taxPercent.toStringAsFixed(1)}%', r),
//             ],
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Summary ────────────────────────────────────────────────────────────────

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
//               const Icon(
//                 Icons.summarize_outlined,
//                 color: AppColors.textSecond,
//                 size: 17,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Invoice Summary',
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
//               _sumRow('Subtotal:', '₹${_subtotal.toStringAsFixed(2)}', r),
//               if (_discountPercent > 0)
//                 _sumRow(
//                   'Discount (${_discountPercent.toStringAsFixed(1)}%):',
//                   '-₹${_discountAmount.toStringAsFixed(2)}',
//                   r,
//                   valueColor: Colors.green,
//                 ),
//               if (_taxPercent > 0)
//                 _sumRow(
//                   'Tax (${_taxPercent.toStringAsFixed(1)}%):',
//                   '₹${_taxAmount.toStringAsFixed(2)}',
//                   r,
//                 ),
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
//                       '₹${_grandTotal.toStringAsFixed(2)}',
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

//   Widget _sumRow(
//     String label,
//     String value,
//     ResponsiveHelper r, {
//     Color? valueColor,
//   }) => Padding(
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
//             color: valueColor ?? AppColors.textPrimary,
//           ),
//         ),
//       ],
//     ),
//   );

//   // ── Customer Notes ─────────────────────────────────────────────────────────

//   Widget _buildCustomerNotesSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.sticky_note_2_outlined,
//     title: 'Customer Notes',
//     child: _isEditing
//         ? TextFormField(
//             controller: _customerNotesController,
//             style: TextStyle(
//               fontSize: r.getFontSize(13),
//               color: AppColors.textPrimary,
//             ),
//             decoration: _inputDec('Add notes for the customer...', r),
//             maxLines: 4,
//             minLines: 2,
//           )
//         : _customerNotesController.text.isNotEmpty
//         ? Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: Text(
//               _customerNotesController.text,
//               style: TextStyle(
//                 fontSize: r.getFontSize(13),
//                 color: AppColors.textPrimary,
//                 height: 1.5,
//               ),
//             ),
//           )
//         : Text(
//             'No notes provided.',
//             style: TextStyle(
//               fontSize: r.getFontSize(13),
//               color: AppColors.textMuted,
//             ),
//           ),
//   );

//   // ── Terms & Conditions ─────────────────────────────────────────────────────

//   Widget _buildTermsSection(ResponsiveHelper r) => _card(
//     r: r,
//     icon: Icons.gavel_outlined,
//     title: 'Terms & Conditions',
//     child: _isEditing
//         ? TextFormField(
//             controller: _termsController,
//             style: TextStyle(
//               fontSize: r.getFontSize(13),
//               color: AppColors.textPrimary,
//             ),
//             decoration: _inputDec('Enter terms and conditions...', r),
//             maxLines: 4,
//             minLines: 2,
//           )
//         : Container(
//             width: double.infinity,
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: AppColors.bgCard,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: Text(
//               _termsController.text,
//               style: TextStyle(
//                 fontSize: r.getFontSize(13),
//                 color: AppColors.textPrimary,
//                 height: 1.5,
//               ),
//             ),
//           ),
//   );

//   // ── PDF Section ────────────────────────────────────────────────────────────

//   Widget _buildPdfSection(ResponsiveHelper r) {
//     final pdfName = _pdf!['originalName'] ?? 'invoice.pdf';
//     final pdfUrl = _pdf!['url'];

//     return _card(
//       r: r,
//       icon: Icons.picture_as_pdf_outlined,
//       title: 'Invoice PDF',
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//         decoration: BoxDecoration(
//           color: AppColors.bgCard,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 36,
//               height: 36,
//               decoration: BoxDecoration(
//                 color: Colors.red.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(
//                 Icons.picture_as_pdf,
//                 color: Colors.red,
//                 size: 20,
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 pdfName,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(13),
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             const SizedBox(width: 8),
//             GestureDetector(
//               onTap: () async {
//                 final url = Uri.parse(pdfUrl);
//                 if (await canLaunchUrl(url))
//                   await launchUrl(url, mode: LaunchMode.externalApplication);
//               },
//               child: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   gradient: AppColors.gradient,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Icon(
//                   Icons.open_in_new_rounded,
//                   color: Colors.white,
//                   size: 16,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ── Add Item Dialog ────────────────────────────────────────────────────────

//   void _showAddItemDialog() {
//     final itemNameCtrl = TextEditingController();
//     final qtyCtrl = TextEditingController(text: '1');
//     final rateCtrl = TextEditingController(text: '0');
//     String selectedUnit = 'nos';

//     showDialog(
//       context: context,
//       builder: (ctx) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
//         child: StatefulBuilder(
//           builder: (ctx, setDlgState) {
//             final qty = double.tryParse(qtyCtrl.text) ?? 0;
//             final rate = double.tryParse(rateCtrl.text) ?? 0;
//             final total = qty * rate;
//             return Container(
//               decoration: BoxDecoration(
//                 color: AppColors.bgSurface,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
//                     decoration: const BoxDecoration(
//                       gradient: LinearGradient(
//                         colors: [AppColors.accentBlue, Color(0xFF6B9FFF)],
//                       ),
//                       borderRadius: BorderRadius.only(
//                         topLeft: Radius.circular(20),
//                         topRight: Radius.circular(20),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(
//                           Icons.add_circle_outline,
//                           color: Colors.white,
//                           size: 18,
//                         ),
//                         const SizedBox(width: 8),
//                         const Text(
//                           'Add Item',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                         const Spacer(),
//                         GestureDetector(
//                           onTap: () => Navigator.pop(ctx),
//                           child: const Icon(
//                             Icons.close,
//                             color: Colors.white70,
//                             size: 20,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Padding(
//                     padding: const EdgeInsets.all(20),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           'Item Name',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         TextField(
//                           controller: itemNameCtrl,
//                           style: const TextStyle(
//                             fontSize: 13,
//                             color: AppColors.textPrimary,
//                           ),
//                           decoration: _inputDecSimple('Enter item name'),
//                         ),
//                         const SizedBox(height: 12),
//                         const Text(
//                           'Unit',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textMuted,
//                           ),
//                         ),
//                         const SizedBox(height: 6),
//                         _styledDropdown(
//                           child: DropdownButton<String>(
//                             value: selectedUnit,
//                             isExpanded: true,
//                             dropdownColor: AppColors.bgSurface,
//                             style: const TextStyle(
//                               fontSize: 13,
//                               color: AppColors.textPrimary,
//                             ),
//                             icon: const Icon(
//                               Icons.keyboard_arrow_down_rounded,
//                               color: AppColors.accentBlue,
//                               size: 20,
//                             ),
//                             items: _unitOptions
//                                 .map(
//                                   (u) => DropdownMenuItem(
//                                     value: u,
//                                     child: Text(
//                                       u,
//                                       style: const TextStyle(
//                                         fontSize: 13,
//                                         color: AppColors.textPrimary,
//                                       ),
//                                     ),
//                                   ),
//                                 )
//                                 .toList(),
//                             onChanged: (v) =>
//                                 setDlgState(() => selectedUnit = v ?? 'nos'),
//                           ),
//                         ),
//                         const SizedBox(height: 12),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Text(
//                                     'Quantity',
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.textMuted,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   TextField(
//                                     controller: qtyCtrl,
//                                     keyboardType:
//                                         const TextInputType.numberWithOptions(
//                                           decimal: true,
//                                         ),
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.textPrimary,
//                                     ),
//                                     decoration: _inputDecSimple('1'),
//                                     onChanged: (_) => setDlgState(() {}),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   const Text(
//                                     'Rate (₹)',
//                                     style: TextStyle(
//                                       fontSize: 12,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.textMuted,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 6),
//                                   TextField(
//                                     controller: rateCtrl,
//                                     keyboardType:
//                                         const TextInputType.numberWithOptions(
//                                           decimal: true,
//                                         ),
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.textPrimary,
//                                     ),
//                                     decoration: _inputDecSimple('0'),
//                                     onChanged: (_) => setDlgState(() {}),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 12),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 14,
//                             vertical: 12,
//                           ),
//                           decoration: BoxDecoration(
//                             color: AppColors.accentBlue.withOpacity(0.06),
//                             borderRadius: BorderRadius.circular(10),
//                             border: Border.all(
//                               color: AppColors.accentBlue.withOpacity(0.2),
//                             ),
//                           ),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               const Text(
//                                 'Total Cost',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: AppColors.textSecond,
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                               ),
//                               Text(
//                                 '₹${total.toStringAsFixed(2)}',
//                                 style: const TextStyle(
//                                   fontSize: 15,
//                                   fontWeight: FontWeight.w800,
//                                   color: AppColors.accentBlue,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 16),
//                         Row(
//                           children: [
//                             Expanded(
//                               child: OutlinedButton(
//                                 onPressed: () => Navigator.pop(ctx),
//                                 style: OutlinedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(
//                                     vertical: 13,
//                                   ),
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(12),
//                                   ),
//                                   side: BorderSide(
//                                     color: AppColors.borderColor.withOpacity(
//                                       0.3,
//                                     ),
//                                   ),
//                                 ),
//                                 child: const Text(
//                                   'Cancel',
//                                   style: TextStyle(
//                                     color: AppColors.textSecond,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Expanded(
//                               child: DecoratedBox(
//                                 decoration: BoxDecoration(
//                                   gradient: AppColors.gradient,
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: ElevatedButton(
//                                   onPressed: () {
//                                     if (itemNameCtrl.text.trim().isEmpty)
//                                       return;
//                                     setState(() {
//                                       _items.add({
//                                         'itemName': itemNameCtrl.text.trim(),
//                                         'quantity':
//                                             double.tryParse(qtyCtrl.text) ?? 1,
//                                         'rate':
//                                             double.tryParse(rateCtrl.text) ?? 0,
//                                         'unit': selectedUnit,
//                                         'totalCost':
//                                             (double.tryParse(qtyCtrl.text) ??
//                                                 1) *
//                                             (double.tryParse(rateCtrl.text) ??
//                                                 0),
//                                       });
//                                     });
//                                     Navigator.pop(ctx);
//                                   },
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: Colors.transparent,
//                                     shadowColor: Colors.transparent,
//                                     padding: const EdgeInsets.symmetric(
//                                       vertical: 13,
//                                     ),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                   ),
//                                   child: const Text(
//                                     'Add Item',
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   // ── Update ─────────────────────────────────────────────────────────────────

//   void _updateInvoice() async {
//     final invoiceData = {
//       'customerId': _selectedCustomerId,
//       'projectId': _selectedProjectId,
//       'discountPercentage': double.tryParse(_discountController.text) ?? 0,
//       'taxPercentage': double.tryParse(_taxController.text) ?? 0,
//       'customerNotes': _customerNotesController.text,
//       'termsAndConditions': _termsController.text,
//       'items': _items,
//     };

//     final response = await InvoiceSectionApiService.updateInvoice(
//       widget.invoiceId,
//       invoiceData,
//     );
//     if (response.success) {
//       setState(() {
//         _isEditing = false;
//         _invoiceData = null;
//         _pageDataFuture = _fetchPageData();
//       });
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: const Text('Invoice updated successfully'),
//             backgroundColor: Colors.green,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//         );
//       }
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Failed to update: ${response.message}'),
//             backgroundColor: Colors.red,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//           ),
//         );
//       }
//     }
//   }

//   // ── Shared Helpers ─────────────────────────────────────────────────────────

//   Widget _readonlyField(String value, ResponsiveHelper r) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: Text(
//       value,
//       style: TextStyle(
//         fontSize: r.getFontSize(13),
//         color: AppColors.textPrimary,
//         fontWeight: FontWeight.w500,
//       ),
//     ),
//   );

//   Widget _valueChip(String value, ResponsiveHelper r) => Container(
//     width: double.infinity,
//     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     decoration: BoxDecoration(
//       color: AppColors.accentBlue.withOpacity(0.06),
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.accentBlue.withOpacity(0.15)),
//     ),
//     child: Text(
//       value,
//       style: TextStyle(
//         fontSize: r.getFontSize(14),
//         fontWeight: FontWeight.w700,
//         color: AppColors.accentBlue,
//       ),
//     ),
//   );

//   Widget _dateTile(String value, ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: Row(
//       children: [
//         const Icon(Icons.event_rounded, size: 16, color: AppColors.accentBlue),
//         const SizedBox(width: 8),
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

//   Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
//     label,
//     style: TextStyle(
//       fontSize: r.getFontSize(12),
//       fontWeight: FontWeight.w600,
//       color: AppColors.textMuted,
//     ),
//   );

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
//               Icon(icon, color: AppColors.textSecond, size: 17),
//               const SizedBox(width: 8),
//               Text(
//                 title,
//                 style: TextStyle(
//                   fontSize: r.getFontSize(14),
//                   fontWeight: FontWeight.w700,
//                   color: AppColors.textPrimary,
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

//   InputDecoration _inputDec(String hint, ResponsiveHelper r) => InputDecoration(
//     hintText: hint,
//     hintStyle: TextStyle(
//       fontSize: r.getFontSize(13),
//       color: AppColors.textMuted,
//     ),
//     filled: true,
//     fillColor: AppColors.bgCard,
//     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//     ),
//     errorBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: Colors.redAccent),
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
//         hintText: '0',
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
//           borderSide: const BorderSide(color: Colors.redAccent),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(10),
//           borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
//         ),
//         errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
//       );

//   InputDecoration _compactDec(String hint) => InputDecoration(
//     hintText: hint,
//     hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
//     isDense: true,
//     filled: true,
//     fillColor: AppColors.bgSurface,
//     contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8),
//       borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//     ),
//   );

//   InputDecoration _inputDecSimple(String hint) => InputDecoration(
//     hintText: hint,
//     hintStyle: const TextStyle(fontSize: 13, color: AppColors.textMuted),
//     filled: true,
//     fillColor: AppColors.bgCard,
//     contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(10),
//       borderSide: const BorderSide(color: AppColors.accentBlue, width: 1.5),
//     ),
//   );
// }

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
import 'package:vertical_living/services/project_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/accounting/invoice/invoice_page_apis.dart';

class InvoiceDetailsPage extends StatefulWidget {
  final String invoiceId;
  const InvoiceDetailsPage({Key? key, required this.invoiceId})
    : super(key: key);

  @override
  _InvoiceDetailsPageState createState() => _InvoiceDetailsPageState();
}

class _InvoiceDetailsPageState extends State<InvoiceDetailsPage> {
  late Future<Map<String, dynamic>> _pageDataFuture;
  bool _isEditing = false;

  Map<String, dynamic>? _invoiceData;
  List<dynamic>? _customers;
  List<dynamic>? _projects;
  List<Map<String, dynamic>> _items = [];
  Map<String, dynamic>? _pdf;

  String? _selectedCustomerId;
  String? _selectedProjectId;
  final _discountController = TextEditingController();
  final _taxController = TextEditingController();
  final _customerNotesController = TextEditingController();
  final _termsController = TextEditingController();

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

  @override
  void initState() {
    super.initState();
    _pageDataFuture = _fetchPageData();
  }

  @override
  void dispose() {
    _discountController.dispose();
    _taxController.dispose();
    _customerNotesController.dispose();
    _termsController.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetchPageData() async {
    final invoiceResponse = await InvoiceSectionApiService.getSingleInvoice(
      widget.invoiceId,
    );
    if (!invoiceResponse.success) throw Exception('Failed to load invoice');
    final invoiceData = invoiceResponse.data;
    final organizationId = invoiceData['organizationId'];
    if (organizationId == null) throw Exception('Organization ID is missing');

    final customersFuture = CustomerSectionApiService.getAllCustomerNames(
      organizationId,
    );
    final projectsFuture = ProjectService.getProjects(
      organizationId: organizationId,
    );
    final responses = await Future.wait([customersFuture, projectsFuture]);

    final customerResponse = responses[0] as dynamic;
    final projectResponse = responses[1] as Map<String, dynamic>;

    return {
      'invoice': invoiceData,
      'customers': customerResponse.success ? customerResponse.data : [],
      'projects': projectResponse['ok'] == true ? projectResponse['data'] : [],
    };
  }

  void _initializeData(Map<String, dynamic> data) {
    _invoiceData = data['invoice'];
    _customers = data['customers'];
    _projects = data['projects'];

    if (_invoiceData != null) {
      _selectedCustomerId = _invoiceData!['customerId'];
      _selectedProjectId = _invoiceData!['projectId'];
      _discountController.text = (_invoiceData!['discountPercentage'] ?? 0)
          .toString();
      _taxController.text = (_invoiceData!['taxPercentage'] ?? 0).toString();
      _customerNotesController.text = _invoiceData!['customerNotes'] ?? '';
      _termsController.text = _invoiceData!['termsAndConditions'] ?? '';
      final itemsData = _invoiceData!['items'];
      _items = (itemsData is List)
          ? List<Map<String, dynamic>>.from(itemsData)
          : [];
      _pdf = _invoiceData!['pdfData'];
    }
  }

  // ── Computed ───────────────────────────────────────────────────────────────
  double get _subtotal => _items.fold(
    0.0,
    (s, i) => s + ((i['totalCost'] as num?)?.toDouble() ?? 0),
  );
  double get _discountPercent => double.tryParse(_discountController.text) ?? 0;
  double get _taxPercent => double.tryParse(_taxController.text) ?? 0;
  double get _discountAmount => _subtotal * _discountPercent / 100;
  double get _taxAmount => (_subtotal - _discountAmount) * _taxPercent / 100;
  double get _grandTotal => _subtotal - _discountAmount + _taxAmount;

  void _updateItemTotal(int index) {
    setState(() {
      final qty = (_items[index]['quantity'] as num?)?.toDouble() ?? 0;
      final rate = (_items[index]['rate'] as num?)?.toDouble() ?? 0;
      _items[index]['totalCost'] = qty * rate;
    });
  }

  String _fmt(DateTime? d) =>
      d == null ? '—' : DateFormat('dd MMM yyyy').format(d);

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(r),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _pageDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load invoice',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data found'));
          }
          if (_invoiceData == null) _initializeData(snapshot.data!);
          return SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderBanner(r),
                  const SizedBox(height: 14),
                  _buildInvoiceDetailsSection(r),
                  const SizedBox(height: 14),
                  _buildItemsSection(r),
                  const SizedBox(height: 14),
                  _buildDiscountTaxSection(r),
                  const SizedBox(height: 14),
                  _buildSummarySection(r),
                  const SizedBox(height: 14),
                  _buildCustomerNotesSection(r),
                  if (_termsController.text.isNotEmpty || _isEditing) ...[
                    const SizedBox(height: 14),
                    _buildTermsSection(r),
                  ],
                  if (_pdf != null && _pdf!['url'] != null) ...[
                    const SizedBox(height: 14),
                    _buildPdfSection(r),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
    titleSpacing: 0,
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.15),
      ),
    ),
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context, _isEditing ? true : null),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _isEditing ? 'Edit Invoice' : 'Invoice Details',
          style: TextStyle(
            fontSize: r.getFontSize(17),
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (!_isEditing)
          const Text(
            'Account › Invoice › Details',
            style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    ),
    actions: [
      if (_isEditing)
        // Cancel: icon-only to save space
        IconButton(
          icon: const Icon(Icons.close, color: AppColors.textSecond, size: 20),
          tooltip: 'Cancel',
          onPressed: () {
            setState(() {
              _isEditing = false;
              _initializeData({
                'invoice': _invoiceData,
                'customers': _customers,
                'projects': _projects,
              });
            });
          },
        ),
      Padding(
        padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
        child: _isEditing
            ? DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton.icon(
                  onPressed: _updateInvoice,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(
                    Icons.save_outlined,
                    color: Colors.white,
                    size: 15,
                  ),
                  label: const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _isEditing = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 15,
                  ),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
      ),
    ],
  );

  // ── Header Banner ─────────────────────────────────────────────────────────

  Widget _buildHeaderBanner(ResponsiveHelper r) {
    final invoiceNumber = _invoiceData?['invoiceNumber'] ?? '—';
    final invoiceDate = _invoiceData?['invoiceDate'] != null
        ? _fmt(DateTime.tryParse(_invoiceData!['invoiceDate']))
        : '—';
    final dueDate = _invoiceData?['dueDate'] != null
        ? _fmt(DateTime.tryParse(_invoiceData!['dueDate']))
        : '—';
    final grandTotal =
        (_invoiceData?['grandTotal'] ?? _invoiceData?['totalAmount'] ?? 0)
            .toDouble();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                invoiceNumber,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Invoice',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _bannerChip(
                Icons.person_outline,
                'Customer',
                _invoiceData?['customerName'] ?? '—',
              ),
              const SizedBox(width: 16),
              _bannerChip(
                Icons.calendar_today_outlined,
                'Invoice Date',
                invoiceDate,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _bannerChip(Icons.schedule_outlined, 'Due Date', dueDate),
              const SizedBox(width: 16),
              if (_invoiceData?['salesPerson'] != null &&
                  (_invoiceData!['salesPerson'] as String).isNotEmpty)
                _bannerChip(
                  Icons.badge_outlined,
                  'Sales Person',
                  _invoiceData!['salesPerson'],
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Grand Total',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '₹${grandTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _bannerChip(IconData icon, String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 11, color: Colors.white60),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );

  // ── Invoice Details Section ───────────────────────────────────────────────

  Widget _buildInvoiceDetailsSection(ResponsiveHelper r) {
    String projectName = '—';
    if (_selectedProjectId != null && _projects != null) {
      final project = _projects!.firstWhere(
        (p) => p['_id'] == _selectedProjectId,
        orElse: () => null,
      );
      if (project != null) projectName = project['projectName'] ?? '—';
    }

    final subject = _invoiceData?['subject'] ?? '';
    final accountsReceivable = _invoiceData?['accountsReceivable'] ?? '';

    return _card(
      r: r,
      icon: Icons.description_outlined,
      title: 'Invoice Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer
          _fieldLabel('Customer', r),
          const SizedBox(height: 6),
          _isEditing
              ? _buildCustomerDropdown(r)
              : _readonlyField(_invoiceData?['customerName'] ?? '—', r),
          const SizedBox(height: 12),

          // Project
          _fieldLabel('Project', r),
          const SizedBox(height: 6),
          _isEditing
              ? _buildProjectDropdown(r)
              : _readonlyField(projectName, r),
          const SizedBox(height: 12),

          // Sales Person + Accounts Receivable
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Sales Person', r),
                    const SizedBox(height: 6),
                    _readonlyField(_invoiceData?['salesPerson'] ?? '—', r),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Accounts Receivable', r),
                    const SizedBox(height: 6),
                    _readonlyField(
                      accountsReceivable.isNotEmpty ? accountsReceivable : '—',
                      r,
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (subject.isNotEmpty) ...[
            const SizedBox(height: 12),
            _fieldLabel('Remarks / Subject', r),
            const SizedBox(height: 6),
            _readonlyField(subject, r),
          ],

          const SizedBox(height: 12),
          // Dates
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Invoice Date', r),
                    const SizedBox(height: 6),
                    _dateTile(
                      _invoiceData?['invoiceDate'] != null
                          ? _fmt(
                              DateTime.tryParse(_invoiceData!['invoiceDate']),
                            )
                          : '—',
                      r,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Due Date', r),
                    const SizedBox(height: 6),
                    _dateTile(
                      _invoiceData?['dueDate'] != null
                          ? _fmt(DateTime.tryParse(_invoiceData!['dueDate']))
                          : '—',
                      r,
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

  Widget _buildCustomerDropdown(ResponsiveHelper r) {
    final menuItems = (_customers ?? [])
        .where((c) => c is Map && c['_id'] != null && c['customerName'] != null)
        .map<DropdownMenuItem<String>>(
          (c) => DropdownMenuItem(
            value: c['_id'],
            child: Text(
              c['customerName'],
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: AppColors.textPrimary,
              ),
            ),
          ),
        )
        .toList();
    if (_selectedCustomerId != null &&
        !menuItems.any((i) => i.value == _selectedCustomerId)) {
      menuItems.insert(
        0,
        DropdownMenuItem(
          value: _selectedCustomerId,
          child: Text(
            _invoiceData?['customerName'] ?? 'Unknown',
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }
    return _styledDropdown(
      child: DropdownButton<String>(
        value: _selectedCustomerId,
        isExpanded: true,
        dropdownColor: AppColors.bgSurface,
        hint: Text(
          'Select Customer',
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
        items: menuItems,
        onChanged: (v) => setState(() => _selectedCustomerId = v),
      ),
    );
  }

  Widget _buildProjectDropdown(ResponsiveHelper r) {
    final menuItems = (_projects ?? [])
        .where((p) => p is Map && p['_id'] != null && p['projectName'] != null)
        .map<DropdownMenuItem<String>>(
          (p) => DropdownMenuItem(
            value: p['_id'],
            child: Text(
              p['projectName'],
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: AppColors.textPrimary,
              ),
            ),
          ),
        )
        .toList();
    if (_selectedProjectId != null &&
        !menuItems.any((i) => i.value == _selectedProjectId)) {
      menuItems.insert(
        0,
        DropdownMenuItem(
          value: _selectedProjectId,
          child: Text(
            _projects?.firstWhere(
                  (p) => p['_id'] == _selectedProjectId,
                  orElse: () => null,
                )?['projectName'] ??
                'Unknown Project',
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }
    return _styledDropdown(
      child: DropdownButton<String>(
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
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.accentBlue,
          size: 20,
        ),
        style: TextStyle(
          fontSize: r.getFontSize(13),
          color: AppColors.textPrimary,
        ),
        items: menuItems,
        onChanged: (v) => setState(() => _selectedProjectId = v),
      ),
    );
  }

  // ── Items Section ─────────────────────────────────────────────────────────

  Widget _buildItemsSection(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.list_alt_rounded,
      title: 'Invoice Items',
      trailing: _isEditing
          ? GestureDetector(
              onTap: _showAddItemDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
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
            )
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_items.length} item${_items.length == 1 ? '' : 's'}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accentBlue,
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
                      'No items found',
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
                ...List.generate(_items.length, (i) => _itemCard(i, r)),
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

  Widget _itemCard(int index, ResponsiveHelper r) {
    final item = _items[index];
    final name = item['itemName']?.toString() ?? '—';
    final qty = (item['quantity'] as num?)?.toDouble() ?? 0;
    final rate = (item['rate'] as num?)?.toDouble() ?? 0;
    final total = (item['totalCost'] as num?)?.toDouble() ?? 0;
    final unit = item['unit']?.toString() ?? 'nos';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                Expanded(
                  child: _isEditing
                      ? TextFormField(
                          initialValue: name,
                          style: TextStyle(
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _compactDec('Item name'),
                          onChanged: (v) => _items[index]['itemName'] = v,
                        )
                      : Text(
                          name,
                          style: TextStyle(
                            fontSize: r.getFontSize(13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                ),
                if (_isEditing) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _items.removeAt(index)),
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
              ],
            ),
          ),

          // Body
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                // Unit
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Unit', r),
                          const SizedBox(height: 6),
                          _isEditing
                              ? _styledDropdown(
                                  child: DropdownButton<String>(
                                    value: unit,
                                    isExpanded: true,
                                    dropdownColor: AppColors.bgSurface,
                                    style: TextStyle(
                                      fontSize: r.getFontSize(13),
                                      color: AppColors.textPrimary,
                                    ),
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: AppColors.accentBlue,
                                      size: 20,
                                    ),
                                    items: _unitOptions
                                        .map(
                                          (u) => DropdownMenuItem(
                                            value: u,
                                            child: Text(
                                              u,
                                              style: TextStyle(
                                                fontSize: r.getFontSize(13),
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (v) => setState(
                                      () => _items[index]['unit'] = v,
                                    ),
                                  ),
                                )
                              : _readonlyField(unit, r),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Quantity + Rate
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Quantity', r),
                          const SizedBox(height: 6),
                          _isEditing
                              ? TextFormField(
                                  initialValue: qty.toString(),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontSize: r.getFontSize(14),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: _inputDecWithPrefix('Qty', r),
                                  onChanged: (v) {
                                    _items[index]['quantity'] =
                                        double.tryParse(v) ?? 0;
                                    _updateItemTotal(index);
                                  },
                                )
                              : _valueChip('Qty  $qty', r),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _fieldLabel('Rate (₹)', r),
                          const SizedBox(height: 6),
                          _isEditing
                              ? TextFormField(
                                  initialValue: rate.toString(),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontSize: r.getFontSize(14),
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: _inputDecWithPrefix('₹', r),
                                  onChanged: (v) {
                                    _items[index]['rate'] =
                                        double.tryParse(v) ?? 0;
                                    _updateItemTotal(index);
                                  },
                                )
                              : _valueChip('₹ ${rate.toStringAsFixed(2)}', r),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Total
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
                      Text(
                        'Total Cost',
                        style: TextStyle(
                          fontSize: r.getFontSize(12),
                          color: AppColors.textSecond,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '₹${total.toStringAsFixed(2)}',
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
  }

  // ── Discount & Tax ─────────────────────────────────────────────────────────

  Widget _buildDiscountTaxSection(ResponsiveHelper r) => _card(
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
              _isEditing
                  ? TextFormField(
                      controller: _discountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('0', r),
                      onChanged: (_) => setState(() {}),
                    )
                  : _valueChip('${_discountPercent.toStringAsFixed(1)}%', r),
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
              _isEditing
                  ? TextFormField(
                      controller: _taxController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('0', r),
                      onChanged: (_) => setState(() {}),
                    )
                  : _valueChip('${_taxPercent.toStringAsFixed(1)}%', r),
            ],
          ),
        ),
      ],
    ),
  );

  // ── Summary ────────────────────────────────────────────────────────────────

  Widget _buildSummarySection(ResponsiveHelper r) => Container(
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
                'Invoice Summary',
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

  // ── Customer Notes ─────────────────────────────────────────────────────────

  Widget _buildCustomerNotesSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.sticky_note_2_outlined,
    title: 'Customer Notes',
    child: _isEditing
        ? TextFormField(
            controller: _customerNotesController,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Add notes for the customer...', r),
            maxLines: 4,
            minLines: 2,
          )
        : _customerNotesController.text.isNotEmpty
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Text(
              _customerNotesController.text,
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          )
        : Text(
            'No notes provided.',
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textMuted,
            ),
          ),
  );

  // ── Terms & Conditions ─────────────────────────────────────────────────────

  Widget _buildTermsSection(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.gavel_outlined,
    title: 'Terms & Conditions',
    child: _isEditing
        ? TextFormField(
            controller: _termsController,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter terms and conditions...', r),
            maxLines: 4,
            minLines: 2,
          )
        : Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Text(
              _termsController.text,
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
          ),
  );

  // ── PDF Section ────────────────────────────────────────────────────────────

  Widget _buildPdfSection(ResponsiveHelper r) {
    final pdfName = _pdf!['originalName'] ?? 'invoice.pdf';
    final pdfUrl = _pdf!['url'];

    return _card(
      r: r,
      icon: Icons.picture_as_pdf_outlined,
      title: 'Invoice PDF',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.picture_as_pdf,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                pdfName,
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () async {
                final url = Uri.parse(pdfUrl);
                if (await canLaunchUrl(url))
                  await launchUrl(url, mode: LaunchMode.externalApplication);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.open_in_new_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Add Item Dialog ────────────────────────────────────────────────────────

  void _showAddItemDialog() {
    final itemNameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '1');
    final rateCtrl = TextEditingController(text: '0');
    String selectedUnit = 'nos';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: StatefulBuilder(
          builder: (ctx, setDlgState) {
            final qty = double.tryParse(qtyCtrl.text) ?? 0;
            final rate = double.tryParse(rateCtrl.text) ?? 0;
            final total = qty * rate;
            return Container(
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                        TextField(
                          controller: itemNameCtrl,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _inputDecSimple('Enter item name'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Unit',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _styledDropdown(
                          child: DropdownButton<String>(
                            value: selectedUnit,
                            isExpanded: true,
                            dropdownColor: AppColors.bgSurface,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.accentBlue,
                              size: 20,
                            ),
                            items: _unitOptions
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(
                                      u,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setDlgState(() => selectedUnit = v ?? 'nos'),
                          ),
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
                                  TextField(
                                    controller: qtyCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: _inputDecSimple('1'),
                                    onChanged: (_) => setDlgState(() {}),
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
                                  TextField(
                                    controller: rateCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textPrimary,
                                    ),
                                    decoration: _inputDecSimple('0'),
                                    onChanged: (_) => setDlgState(() {}),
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
                                '₹${total.toStringAsFixed(2)}',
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
                                    if (itemNameCtrl.text.trim().isEmpty)
                                      return;
                                    setState(() {
                                      _items.add({
                                        'itemName': itemNameCtrl.text.trim(),
                                        'quantity':
                                            double.tryParse(qtyCtrl.text) ?? 1,
                                        'rate':
                                            double.tryParse(rateCtrl.text) ?? 0,
                                        'unit': selectedUnit,
                                        'totalCost':
                                            (double.tryParse(qtyCtrl.text) ??
                                                1) *
                                            (double.tryParse(rateCtrl.text) ??
                                                0),
                                      });
                                    });
                                    Navigator.pop(ctx);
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
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ── Update ─────────────────────────────────────────────────────────────────

  void _updateInvoice() async {
    final invoiceData = {
      'customerId': _selectedCustomerId,
      'projectId': _selectedProjectId,
      'discountPercentage': double.tryParse(_discountController.text) ?? 0,
      'taxPercentage': double.tryParse(_taxController.text) ?? 0,
      'customerNotes': _customerNotesController.text,
      'termsAndConditions': _termsController.text,
      'items': _items,
    };

    final response = await InvoiceSectionApiService.updateInvoice(
      widget.invoiceId,
      invoiceData,
    );
    if (response.success) {
      setState(() {
        _isEditing = false;
        _invoiceData = null;
        _pageDataFuture = _fetchPageData();
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Invoice updated successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update: ${response.message}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  // ── Shared Helpers ─────────────────────────────────────────────────────────

  Widget _readonlyField(String value, ResponsiveHelper r) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Text(
      value,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 2,
    ),
  );

  Widget _valueChip(String value, ResponsiveHelper r) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.accentBlue.withOpacity(0.06),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.accentBlue.withOpacity(0.15)),
    ),
    child: Text(
      value,
      style: TextStyle(
        fontSize: r.getFontSize(14),
        fontWeight: FontWeight.w700,
        color: AppColors.accentBlue,
      ),
    ),
  );

  Widget _dateTile(String value, ResponsiveHelper r) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.event_rounded, size: 14, color: AppColors.accentBlue),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              fontSize: r.getFontSize(12),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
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
      borderSide: const BorderSide(color: Colors.redAccent),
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

  InputDecoration _compactDec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
    isDense: true,
    filled: true,
    fillColor: AppColors.bgSurface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
  );

  InputDecoration _inputDecSimple(String hint) => InputDecoration(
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
  );
}
