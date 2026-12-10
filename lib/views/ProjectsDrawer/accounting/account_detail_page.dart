// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../../../services/accounting/accounts_service.dart';
// import '../../../utils/responsive_helper.dart'; // Assuming you have this
// import '../../../utils/toast_helper.dart';      // Assuming you have this

// class AccountDetailPage extends StatefulWidget {
//   final String recordId;

//   const AccountDetailPage({Key? key, required this.recordId}) : super(key: key);

//   @override
//   State<AccountDetailPage> createState() => _AccountDetailPageState();
// }

// class _AccountDetailPageState extends State<AccountDetailPage> {
//   bool _isLoading = true;
//   Map<String, dynamic>? _recordData;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _fetchRecordDetails();
//   }

//   Future<void> _fetchRecordDetails() async {
//     final response = await AccountsService.getSingleRecord(id: widget.recordId);
//     if (mounted) {
//       setState(() {
//         _isLoading = false;
//         if (response.success && response.data != null) {
//           _recordData = response.data!;
//         } else {
//           _errorMessage = response.message;
//         }
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);

//     if (_isLoading) {
//       return const Scaffold(
//         body: Center(child: CircularProgressIndicator()),
//       );
//     }

//     if (_errorMessage != null || _recordData == null) {
//       return Scaffold(
//         appBar: AppBar(title: const Text("Details")),
//         body: Center(child: Text(_errorMessage ?? "Error loading data")),
//       );
//     }

//     // Extract Data safely
//     final recordNumber = _recordData?['recordNumber'] ?? 'N/A';
//     final createdAt = _recordData?['createdAt'] != null
//         ? DateTime.parse(_recordData!['createdAt'])
//         : DateTime.now();
//     final status = _recordData?['status'] ?? 'pending';
//     final amount = (_recordData?['amount'] ?? 0).toDouble();

//     // Nested Objects
//     final person = _recordData?['person'] ?? {};
//     final sourceDetails = _recordData?['sourceDetails'] ?? {};
//     final rawBill = _recordData?['raw']?['bill'] ?? {};

//     // Specific Fields
//     final payeeName = person['name'] ?? 'Unknown';
//     final sourceRef = rawBill['expenseNumber'] ?? sourceDetails['deptNumber'] ?? 'N/A';
//     final sourceDate = rawBill['expenseDate'] != null
//         ? DateFormat('dd-MM-yyyy').format(DateTime.parse(rawBill['expenseDate']))
//         : 'N/A';
//     final notes = sourceDetails['notes'] ?? rawBill['notes'] ?? 'No description provided';
//     final items = (sourceDetails['items'] as List?) ?? [];

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0.5,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black87),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               recordNumber,
//               style: TextStyle(
//                 color: Colors.black87,
//                 fontWeight: FontWeight.bold,
//                 fontSize: responsive.getFontSize(16),
//               ),
//             ),
//             Text(
//               'Created on ${DateFormat('dd-MM-yyyy').format(createdAt)}',
//               style: TextStyle(
//                 color: Colors.grey,
//                 fontSize: responsive.getFontSize(12),
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: Center(
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: _getStatusColor(status).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: _getStatusColor(status).withOpacity(0.5)),
//                 ),
//                 child: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(Icons.access_time_filled, size: 14, color: _getStatusColor(status)),
//                     const SizedBox(width: 4),
//                     Text(
//                       status.toString().toUpperCase(),
//                       style: TextStyle(
//                         color: _getStatusColor(status),
//                         fontWeight: FontWeight.bold,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           )
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 1. Top Info Row (Payee, Info, Payment, Total)
//             LayoutBuilder(
//                 builder: (context, constraints) {
//                   // Determine if we should stack vertically (mobile) or show row (desktop/tablet)
//                   bool isMobile = constraints.maxWidth < 800;

//                   return Container(
//                     padding: const EdgeInsets.all(20),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
//                       ],
//                     ),
//                     child: isMobile
//                         ? Column(
//                       children: [
//                         _buildInfoColumn("PAYEE DETAILS", payeeName, "Vendor", Icons.person_outline, Colors.blue),
//                         const Divider(height: 24),
//                         _buildInfoColumn("EXPENSE INFO", sourceRef, "Date: $sourceDate", Icons.receipt_long, Colors.purple),
//                         const Divider(height: 24),
//                         _buildInfoColumn("PAYMENT RECORD", "No payment record linked.", "", Icons.payment, Colors.grey),
//                         const Divider(height: 24),
//                         _buildTotalColumn(amount),
//                       ],
//                     )
//                         : Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Expanded(child: _buildInfoColumn("PAYEE DETAILS", payeeName, "Vendor", Icons.person_outline, Colors.blue)),
//                         Container(width: 1, height: 60, color: Colors.grey[200]),
//                         Expanded(child: Padding(
//                           padding: const EdgeInsets.only(left: 16.0),
//                           child: _buildInfoColumn("EXPENSE INFO", sourceRef, "Date: $sourceDate", Icons.receipt_long, Colors.purple),
//                         )),
//                         Container(width: 1, height: 60, color: Colors.grey[200]),
//                         Expanded(child: Padding(
//                           padding: const EdgeInsets.only(left: 16.0),
//                           child: _buildInfoColumn("PAYMENT RECORD", "No payment record linked.", "", Icons.payment, Colors.grey),
//                         )),
//                         Expanded(child: _buildTotalColumn(amount)),
//                       ],
//                     ),
//                   );
//                 }
//             ),

//             const SizedBox(height: 24),

//             // 2. Expense Details (Description)
//             Row(
//               children: [
//                 const Icon(Icons.info_outline, size: 18, color: Colors.pink),
//                 const SizedBox(width: 8),
//                 Text(
//                   "Expense Details",
//                   style: TextStyle(
//                     fontSize: responsive.getFontSize(14),
//                     fontWeight: FontWeight.bold,
//                     color: const Color(0xFF1F2937),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(color: Colors.grey.shade100),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "DESCRIPTION / PURPOSE",
//                     style: TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey[500],
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     notes,
//                     style: TextStyle(
//                       fontSize: 15,
//                       color: Colors.grey[800],
//                       height: 1.4,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 24),

//             // 3. Transactions / Items
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     const Icon(Icons.money, size: 18, color: Colors.green),
//                     const SizedBox(width: 8),
//                     Text(
//                       "Payment Transactions",
//                       style: TextStyle(
//                         fontSize: responsive.getFontSize(14),
//                         fontWeight: FontWeight.bold,
//                         color: const Color(0xFF1F2937),
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: Colors.green.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(12),
//                     border: Border.all(color: Colors.green.withOpacity(0.3)),
//                   ),
//                   child: Text(
//                     "${items.length} Transactions",
//                     style: TextStyle(fontSize: 11, color: Colors.green[700], fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),

//             if (items.isEmpty)
//               Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.all(30),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Center(
//                   child: Text(
//                     "No transaction breakdown available.",
//                     style: TextStyle(color: Colors.grey[400], fontStyle: FontStyle.italic),
//                   ),
//                 ),
//               )
//             else
//               ListView.builder(
//                 shrinkWrap: true,
//                 physics: const NeverScrollableScrollPhysics(),
//                 itemCount: items.length,
//                 itemBuilder: (context, index) {
//                   final item = items[index];
//                   return Card(
//                     elevation: 0,
//                     margin: const EdgeInsets.only(bottom: 12),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       side: BorderSide(color: Colors.grey.shade200),
//                     ),
//                     color: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 item['itemName'] ?? 'Item #${index+1}',
//                                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
//                               ),
//                               if(item['description'] != null)
//                                 Text(
//                                   item['description'],
//                                   style: TextStyle(color: Colors.grey[500], fontSize: 12),
//                                 ),
//                             ],
//                           ),
//                           Text(
//                             "₹${item['amount'] ?? 0}",
//                             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoColumn(String label, String value, String subValue, IconData icon, Color color) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Optional Icon logic could go here
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     label,
//                     style: TextStyle(
//                       fontSize: 11,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.grey[400],
//                     ),
//                   ),
//                   Icon(icon, size: 16, color: color.withOpacity(0.5)),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontSize: 15,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1F2937),
//                 ),
//               ),
//               if (subValue.isNotEmpty) ...[
//                 const SizedBox(height: 4),
//                 Text(
//                   subValue,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey[500],
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTotalColumn(double amount) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         Text(
//           "GRAND TOTAL",
//           style: TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.bold,
//             color: Colors.blue[700],
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(amount),
//           style: const TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.w800,
//             color: Color(0xFF2563EB),
//           ),
//         ),
//       ],
//     );
//   }

//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'pending': return Colors.orange;
//       case 'paid': return Colors.green;
//       case 'overdue': return Colors.red;
//       default: return Colors.grey;
//     }
//   }
// }