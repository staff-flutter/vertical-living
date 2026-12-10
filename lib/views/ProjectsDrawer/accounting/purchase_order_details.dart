// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/procurement/purchase_order_service.dart';

// class PurchaseOrderDetailsPage extends StatefulWidget {
//   final String orderId;
//   const PurchaseOrderDetailsPage({super.key, required this.orderId});

//   @override
//   State<PurchaseOrderDetailsPage> createState() => _PurchaseOrderDetailsPageState();
// }

// class _PurchaseOrderDetailsPageState extends State<PurchaseOrderDetailsPage> {
//   Map<String, dynamic>? _orderData;
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadOrderDetails();
//   }

//   Future<void> _loadOrderDetails() async {
//     try {
//       final response = await PurchaseOrderService.getSinglePurchase(id: widget.orderId);
//       if (response.success) {
//         setState(() {
//           _orderData = response.data;
//           _loading = false;
//         });
//       } else {
//         setState(() => _loading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to load order: ${response.message}')),
//         );
//       }
//     } catch (e) {
//       setState(() => _loading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Error: $e')),
//       );
//     }
//   }

//   String _formatDate(dynamic date) {
//     if (date == null) return 'N/A';
//     try {
//       final dateTime = DateTime.parse(date.toString());
//       return DateFormat('dd-MM-yyyy').format(dateTime);
//     } catch (e) {
//       return 'N/A';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_loading) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Order Details')),
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }

//     if (_orderData == null) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Order Details')),
//         body: const Center(child: Text('Order not found')),
//       );
//     }

//     final order = _orderData!;
//     final items = List<Map<String, dynamic>>.from(order['items'] ?? []);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Purchase Order Details'),
//         elevation: 0,
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Purchase Details section
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 border: Border.all(color: Colors.grey.shade300),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Row(
//                     children: [
//                       Icon(Icons.folder, size: 18, color: Colors.blue),
//                       SizedBox(width: 8),
//                       Text('Purchase Details', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//                     ],
//                   ),
//                   const SizedBox(height: 16),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildDetailField('Vendor', order['vendorName']?.toString() ?? 'N/A'),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: _buildDetailField('Order ID', order['_id']?.toString() ?? 'N/A'),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildDetailField('Purchase Date', _formatDate(order['purchaseDate'])),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: _buildDetailField('Delivery Date', _formatDate(order['deliveryDate'])),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),

//             // Items section
//             const Row(
//               children: [
//                 Icon(Icons.list, size: 18, color: Colors.blue),
//                 SizedBox(width: 8),
//                 Text('Items', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
//               ],
//             ),
//             const SizedBox(height: 12),

//             // Items table
//             SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 columns: const [
//                   DataColumn(label: Text('#')),
//                   DataColumn(label: Text('Item Name')),
//                   DataColumn(label: Text('Quantity')),
//                   DataColumn(label: Text('Rate')),
//                   DataColumn(label: Text('Total')),
//                 ],
//                 rows: List.generate(
//                   items.length,
//                   (i) => DataRow(cells: [
//                     DataCell(Text('${i + 1}')),
//                     DataCell(Text(items[i]['itemName']?.toString() ?? 'N/A')),
//                     DataCell(Text(items[i]['quantity']?.toString() ?? '0')),
//                     DataCell(Text('₹${items[i]['rate']?.toString() ?? '0'}')),
//                     DataCell(Text('₹${((items[i]['quantity'] ?? 0) * (items[i]['rate'] ?? 0)).toStringAsFixed(2)}')),
//                   ]),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 8),
//             Container(
//               padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//               decoration: BoxDecoration(
//                 color: Colors.blue.shade50,
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   const Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.w600)),
//                   const SizedBox(width: 12),
//                   Text('₹${order['totalAmount']?.toString() ?? '0'}', style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blue)),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),

//             // Additional Information section
//             if (order['notes'] != null && order['notes'].toString().isNotEmpty)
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
//                     _buildDetailField('Notes', order['notes']?.toString() ?? ''),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailField(String label, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
//         const SizedBox(height: 6),
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//           decoration: BoxDecoration(
//             border: Border.all(color: Colors.grey.shade300),
//             borderRadius: BorderRadius.circular(4),
//             color: Colors.grey.shade50,
//           ),
//           child: Text(value, style: const TextStyle(fontSize: 13)),
//         ),
//       ],
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/theme/app_colors.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import '../../../services/procurement/purchase_order_service.dart';

// class PurchaseOrderDetailsPage extends StatefulWidget {
//   final String orderId;
//   const PurchaseOrderDetailsPage({super.key, required this.orderId});

//   @override
//   State<PurchaseOrderDetailsPage> createState() =>
//       _PurchaseOrderDetailsPageState();
// }

// class _PurchaseOrderDetailsPageState extends State<PurchaseOrderDetailsPage> {
//   Map<String, dynamic>? _orderData;
//   bool _loading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadOrderDetails();
//   }

//   Future<void> _loadOrderDetails() async {
//     try {
//       final response = await PurchaseOrderService.getSinglePurchase(
//         id: widget.orderId,
//       );
//       if (response.success) {
//         setState(() {
//           _orderData = response.data;
//           _loading = false;
//         });
//       } else {
//         setState(() => _loading = false);
//         _showSnack('Failed to load: ${response.message}', isError: true);
//       }
//     } catch (e) {
//       setState(() => _loading = false);
//       _showSnack('Error: $e', isError: true);
//     }
//   }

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

//   String _formatDate(dynamic date) {
//     if (date == null) return '—';
//     try {
//       return DateFormat('dd MMM yyyy').format(DateTime.parse(date.toString()));
//     } catch (_) {
//       return '—';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final r = ResponsiveHelper(context);

//     if (_loading) {
//       return const Scaffold(
//         backgroundColor: AppColors.bgMain,
//         body: Center(
//           child: CircularProgressIndicator(color: AppColors.accentBlue),
//         ),
//       );
//     }
//     if (_orderData == null) {
//       return Scaffold(
//         backgroundColor: AppColors.bgMain,
//         appBar: _buildAppBar(r, null),
//         body: const Center(child: Text('Order not found')),
//       );
//     }

//     final order = _orderData!;
//     final items = List<Map<String, dynamic>>.from(order['items'] ?? []);

//     return Scaffold(
//       backgroundColor: AppColors.bgMain,
//       appBar: _buildAppBar(r, order),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.all(r.getSpacing(16)),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildHeaderBanner(order, r),
//               const SizedBox(height: 14),
//               _buildDetailsCard(order, r),
//               const SizedBox(height: 14),
//               _buildItemsCard(items, order, r),
//               if ((order['notes'] ?? '').toString().isNotEmpty) ...[
//                 const SizedBox(height: 14),
//                 _buildNotesCard(order, r),
//               ],
//               const SizedBox(height: 24),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   AppBar _buildAppBar(ResponsiveHelper r, Map<String, dynamic>? order) =>
//       AppBar(
//         backgroundColor: AppColors.bgSurface,
//         elevation: 0,
//         surfaceTintColor: Colors.transparent,
//         bottom: PreferredSize(
//           preferredSize: const Size.fromHeight(1),
//           child: Container(
//             height: 1,
//             color: AppColors.borderColor.withOpacity(0.15),
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(
//             Icons.arrow_back_ios_new,
//             color: AppColors.textPrimary,
//             size: 18,
//           ),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             const Text(
//               'Purchase Order Details',
//               style: TextStyle(
//                 fontSize: 17,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textPrimary,
//               ),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: const [
//                 Text(
//                   'Account',
//                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//                 ),
//                 Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
//                 Text(
//                   'Purchase Orders',
//                   style: TextStyle(color: AppColors.textMuted, fontSize: 11),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       );

//   Widget _buildHeaderBanner(Map<String, dynamic> order, ResponsiveHelper r) {
//     final amount =
//         double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;
//     final status = order['status']?.toString() ?? 'Pending';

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
//                 Icons.inventory_2_outlined,
//                 color: Colors.white,
//                 size: 18,
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   order['vendorName']?.toString() ?? 'Unknown Vendor',
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 16,
//                     fontWeight: FontWeight.w800,
//                   ),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//               _statusChip(status),
//             ],
//           ),
//           const SizedBox(height: 14),
//           Row(
//             children: [
//               _bannerChip(
//                 Icons.calendar_today_outlined,
//                 'Purchase Date',
//                 _formatDate(order['purchaseDate']),
//               ),
//               const SizedBox(width: 16),
//               _bannerChip(
//                 Icons.local_shipping_outlined,
//                 'Delivery Date',
//                 _formatDate(order['deliveryDate']),
//               ),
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
//                   'Total Amount',
//                   style: TextStyle(
//                     color: Colors.white70,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 Text(
//                   '₹${amount.toStringAsFixed(2)}',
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

//   Widget _statusChip(String status) {
//     Color color;
//     switch (status.toLowerCase()) {
//       case 'received':
//         color = Colors.green;
//         break;
//       case 'cancelled':
//         color = Colors.red;
//         break;
//       default:
//         color = Colors.orange;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           fontSize: 11,
//           color: color == Colors.orange ? Colors.orangeAccent : Colors.white,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailsCard(Map<String, dynamic> order, ResponsiveHelper r) {
//     return _card(
//       r: r,
//       icon: Icons.description_outlined,
//       title: 'Purchase Details',
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Vendor', r),
//                     const SizedBox(height: 6),
//                     _readonlyField(order['vendorName']?.toString() ?? '—', r),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Order ID', r),
//                     const SizedBox(height: 6),
//                     _readonlyField(order['_id']?.toString() ?? '—', r),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Purchase Date', r),
//                     const SizedBox(height: 6),
//                     _dateTile(_formatDate(order['purchaseDate']), r),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _fieldLabel('Delivery Date', r),
//                     const SizedBox(height: 6),
//                     _dateTile(_formatDate(order['deliveryDate']), r),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildItemsCard(
//     List<Map<String, dynamic>> items,
//     Map<String, dynamic> order,
//     ResponsiveHelper r,
//   ) {
//     final total =
//         double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;

//     return _card(
//       r: r,
//       icon: Icons.list_alt_rounded,
//       title: 'Items',
//       trailing: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//         decoration: BoxDecoration(
//           color: AppColors.accentBlue.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Text(
//           '${items.length} item${items.length == 1 ? '' : 's'}',
//           style: const TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w600,
//             color: AppColors.accentBlue,
//           ),
//         ),
//       ),
//       child: items.isEmpty
//           ? Container(
//               padding: const EdgeInsets.symmetric(vertical: 28),
//               decoration: BoxDecoration(
//                 color: AppColors.bgCard,
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(
//                   color: AppColors.borderColor.withOpacity(0.2),
//                 ),
//               ),
//               child: const Center(
//                 child: Column(
//                   children: [
//                     Icon(
//                       Icons.inbox_outlined,
//                       size: 36,
//                       color: AppColors.textMuted,
//                     ),
//                     SizedBox(height: 8),
//                     Text(
//                       'No items',
//                       style: TextStyle(color: AppColors.textMuted),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: AppColors.bgItem,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       SizedBox(width: 24, child: _hdrText('#', r)),
//                       Expanded(flex: 3, child: _hdrText('Item Name', r)),
//                       SizedBox(
//                         width: 40,
//                         child: _hdrText('Qty', r, align: TextAlign.center),
//                       ),
//                       SizedBox(
//                         width: 60,
//                         child: _hdrText('Rate', r, align: TextAlign.right),
//                       ),
//                       SizedBox(
//                         width: 70,
//                         child: _hdrText('Total', r, align: TextAlign.right),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 ...List.generate(items.length, (i) {
//                   final item = items[i];
//                   final qty = (item['quantity'] ?? 0) as num;
//                   final rate = (item['rate'] ?? 0) as num;
//                   final itemTotal = qty * rate;
//                   return Container(
//                     margin: const EdgeInsets.only(bottom: 6),
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 10,
//                     ),
//                     decoration: BoxDecoration(
//                       color: AppColors.bgCard,
//                       borderRadius: BorderRadius.circular(10),
//                       border: Border.all(
//                         color: AppColors.borderColor.withOpacity(0.15),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         SizedBox(
//                           width: 24,
//                           child: Text(
//                             '${i + 1}',
//                             style: TextStyle(
//                               fontSize: r.getFontSize(12),
//                               color: AppColors.textMuted,
//                             ),
//                           ),
//                         ),
//                         Expanded(
//                           flex: 3,
//                           child: Text(
//                             item['itemName']?.toString() ?? '—',
//                             style: TextStyle(
//                               fontSize: r.getFontSize(12),
//                               color: AppColors.textPrimary,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           width: 40,
//                           child: Text(
//                             '$qty',
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               fontSize: r.getFontSize(12),
//                               color: AppColors.textSecond,
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           width: 60,
//                           child: Text(
//                             '₹$rate',
//                             textAlign: TextAlign.right,
//                             style: TextStyle(
//                               fontSize: r.getFontSize(12),
//                               color: AppColors.textSecond,
//                             ),
//                           ),
//                         ),
//                         SizedBox(
//                           width: 70,
//                           child: Text(
//                             '₹${itemTotal.toStringAsFixed(2)}',
//                             textAlign: TextAlign.right,
//                             style: TextStyle(
//                               fontSize: r.getFontSize(12),
//                               fontWeight: FontWeight.w700,
//                               color: AppColors.textPrimary,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }),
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
//                         'Total Amount',
//                         style: TextStyle(
//                           fontSize: r.getFontSize(13),
//                           fontWeight: FontWeight.w600,
//                           color: Colors.white.withOpacity(0.85),
//                         ),
//                       ),
//                       Text(
//                         '₹${total.toStringAsFixed(2)}',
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

//   Widget _buildNotesCard(Map<String, dynamic> order, ResponsiveHelper r) {
//     return _card(
//       r: r,
//       icon: Icons.sticky_note_2_outlined,
//       title: 'Additional Information',
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.bgCard,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//         ),
//         child: Text(
//           order['notes']?.toString() ?? '—',
//           style: TextStyle(
//             fontSize: r.getFontSize(13),
//             color: AppColors.textPrimary,
//             height: 1.5,
//           ),
//         ),
//       ),
//     );
//   }

//   Text _hdrText(String t, ResponsiveHelper r, {TextAlign? align}) => Text(
//     t,
//     textAlign: align,
//     style: TextStyle(
//       fontSize: r.getFontSize(11),
//       fontWeight: FontWeight.w700,
//       color: AppColors.textSecond,
//     ),
//   );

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

//   Widget _dateTile(String value, ResponsiveHelper r) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
//     decoration: BoxDecoration(
//       color: AppColors.bgCard,
//       borderRadius: BorderRadius.circular(10),
//       border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//     ),
//     child: Row(
//       children: [
//         const Icon(Icons.event_rounded, size: 14, color: AppColors.accentBlue),
//         const SizedBox(width: 6),
//         Flexible(
//           child: Text(
//             value,
//             style: TextStyle(
//               fontSize: r.getFontSize(12),
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//             overflow: TextOverflow.ellipsis,
//           ),
//         ),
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
// }
//cat > /mnt/user-data/outputs/purchase_order_details.dart << 'DARTEOF'
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/procurement/purchase_order_service.dart';

class PurchaseOrderDetailsPage extends StatefulWidget {
  final String orderId;
  const PurchaseOrderDetailsPage({super.key, required this.orderId});

  @override
  State<PurchaseOrderDetailsPage> createState() =>
      _PurchaseOrderDetailsPageState();
}

class _PurchaseOrderDetailsPageState extends State<PurchaseOrderDetailsPage> {
  Map<String, dynamic>? _orderData;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    try {
      final response = await PurchaseOrderService.getSinglePurchase(
        id: widget.orderId,
      );
      if (response.success) {
        setState(() {
          _orderData = response.data;
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        _snack('Failed to load: ${response.message}', isError: true);
      }
    } catch (e) {
      setState(() => _loading = false);
      _snack('Error: $e', isError: true);
    }
  }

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

  String _formatDate(dynamic date) {
    if (date == null) return '—';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(date.toString()));
    } catch (_) {
      return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.bgItem,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }
    if (_orderData == null) {
      return Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: _buildAppBar(r),
        body: const Center(
          child: Text(
            'Order not found',
            style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
          ),
        ),
      );
    }

    final order = _orderData!;
    final items = List<Map<String, dynamic>>.from(order['items'] ?? []);

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderBanner(order, r),
              const SizedBox(height: 14),
              _buildDetailsCard(order, r),
              const SizedBox(height: 14),
              _buildItemsCard(items, order, r),
              if ((order['notes'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 14),
                _buildNotesCard(order, r),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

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
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Purchase Order Details',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
                'Account › Purchase Orders',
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

  // ── Header Banner ──────────────────────────────────────────────────────────

  Widget _buildHeaderBanner(Map<String, dynamic> order, ResponsiveHelper r) {
    final amount =
        double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;
    // ── status: only show chip if value is non-empty and not 'pending'
    final rawStatus = order['status']?.toString() ?? '';
    final showStatus =
        rawStatus.isNotEmpty && rawStatus.toLowerCase() != 'pending';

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
                Icons.inventory_2_outlined,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  order['vendorName']?.toString() ?? 'Unknown Vendor',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Only show status chip if not empty and not 'pending'
              if (showStatus) _statusChipBanner(rawStatus),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _bannerChip(
                Icons.calendar_today_outlined,
                'Purchase Date',
                _formatDate(order['purchaseDate']),
              ),
              const SizedBox(width: 16),
              _bannerChip(
                Icons.local_shipping_outlined,
                'Delivery Date',
                _formatDate(order['deliveryDate']),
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
                  'Total Amount',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '₹${amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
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
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: Colors.white60,
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );

  // Status chip shown only in banner (on gradient bg) — no orange/pending
  Widget _statusChipBanner(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'received':
        color = const Color(0xFF10B981);
        break;
      case 'cancelled':
        color = Colors.redAccent;
        break;
      case 'ordered':
      case 'processing':
        color = Colors.lightBlueAccent;
        break;
      default:
        color = Colors.white70;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // ── Details Card ───────────────────────────────────────────────────────────

  Widget _buildDetailsCard(Map<String, dynamic> order, ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.description_outlined,
      title: 'Purchase Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Vendor', r),
                    const SizedBox(height: 6),
                    _readonlyField(order['vendorName']?.toString() ?? '—', r),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Order ID', r),
                    const SizedBox(height: 6),
                    _readonlyField(order['_id']?.toString() ?? '—', r),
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
                    _fieldLabel('Purchase Date', r),
                    const SizedBox(height: 6),
                    _dateTile(_formatDate(order['purchaseDate']), r),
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
                    _dateTile(_formatDate(order['deliveryDate']), r),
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

  Widget _buildItemsCard(
    List<Map<String, dynamic>> items,
    Map<String, dynamic> order,
    ResponsiveHelper r,
  ) {
    final total =
        double.tryParse(order['totalAmount']?.toString() ?? '0') ?? 0.0;

    return _card(
      r: r,
      icon: Icons.list_alt_rounded,
      title: 'Items',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.accentBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${items.length} item${items.length == 1 ? '' : 's'}',
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.accentBlue,
          ),
        ),
      ),
      child: items.isEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.inbox_outlined,
                      size: 36,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'No items',
                      style: TextStyle(
                        fontFamily: 'Poppins',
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
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 24, child: _hdrText('#', r)),
                      Expanded(flex: 3, child: _hdrText('Item Name', r)),
                      SizedBox(
                        width: 40,
                        child: _hdrText('Qty', r, align: TextAlign.center),
                      ),
                      SizedBox(
                        width: 60,
                        child: _hdrText('Rate', r, align: TextAlign.right),
                      ),
                      SizedBox(
                        width: 70,
                        child: _hdrText('Total', r, align: TextAlign.right),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                ...List.generate(items.length, (i) {
                  final item = items[i];
                  final qty = (item['quantity'] ?? 0) as num;
                  final rate = (item['rate'] ?? 0) as num;
                  final itemTotal = qty * rate;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            item['itemName']?.toString() ?? '—',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 40,
                          child: Text(
                            '$qty',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              color: AppColors.textSecond,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 60,
                          child: Text(
                            '₹$rate',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              color: AppColors.textSecond,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 70,
                          child: Text(
                            '₹${itemTotal.toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                // Total row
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
                        'Total Amount',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.getFontSize(13),
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.85),
                        ),
                      ),
                      Text(
                        '₹${total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontFamily: 'Poppins',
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

  // ── Notes Card ─────────────────────────────────────────────────────────────

  Widget _buildNotesCard(Map<String, dynamic> order, ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.sticky_note_2_outlined,
      title: 'Additional Information',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Text(
          order['notes']?.toString() ?? '—',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.getFontSize(13),
            color: AppColors.textPrimary,
            height: 1.5,
          ),
        ),
      ),
    );
  }

  // ── Shared helpers ─────────────────────────────────────────────────────────

  Text _hdrText(String t, ResponsiveHelper r, {TextAlign? align}) => Text(
    t,
    textAlign: align,
    style: TextStyle(
      fontFamily: 'Poppins',
      fontSize: r.getFontSize(11),
      fontWeight: FontWeight.w700,
      color: AppColors.textSecond,
    ),
  );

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
        fontFamily: 'Poppins',
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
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
              fontFamily: 'Poppins',
              fontSize: r.getFontSize(12),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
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
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                blendMode: BlendMode.srcIn,
                child: Icon(icon, color: Colors.white, size: 17),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(14), child: child),
      ],
    ),
  );
}
