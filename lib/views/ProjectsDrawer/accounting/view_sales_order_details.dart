// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../../../services/accounting/sales_order_service.dart';

// class SalesOrderDetailPage extends StatefulWidget {
//   final String orderId;
//   const SalesOrderDetailPage({super.key, required this.orderId});

//   @override
//   State<SalesOrderDetailPage> createState() => _SalesOrderDetailPageState();
// }

// class _SalesOrderDetailPageState extends State<SalesOrderDetailPage> {
//   bool _isLoading = true;
//   Map<String, dynamic>? _order;

//   @override
//   void initState() {
//     super.initState();
//     _fetchDetails();
//   }

//   Future<void> _fetchDetails() async {
//     final res = await SalesOrderService.getSingleOrder(id: widget.orderId);
//     if (mounted) {
//       setState(() {
//         _isLoading = false;
//         if (res.success) {
//           _order = res.data;
//         }
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     if (_order == null) return const Scaffold(body: Center(child: Text("Order Not Found")));

//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F7FA),
//       appBar: AppBar(title: const Text("View Sales Order"), backgroundColor: Colors.white, foregroundColor: Colors.black, elevation: 1),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             _buildInfoCard(),
//             const SizedBox(height: 16),
//             _buildItemsCard(),
//             const SizedBox(height: 16),
//             _buildSummaryCard(),
//             const SizedBox(height: 16),
//             _buildAdditionalCard(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Sales Order Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 16),
//             _readOnlyField("Customer", _order!['customerName'] ?? '-'),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(child: _readOnlyField("Sales Person", _order!['salesPerson'] ?? '-')),
//                 const SizedBox(width: 16),
//                 Expanded(child: _readOnlyField("Remarks", _order!['subject'] ?? '-')),
//               ],
//             ),
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(child: _readOnlyField("Sales Order Date", _formatDate(_order!['salesOrderDate']))),
//                 const SizedBox(width: 16),
//                 Expanded(child: _readOnlyField("Expected Shipment Date", _formatDate(_order!['expectedShipmentDate']))),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildItemsCard() {
//     final items = _order!['items'] as List? ?? [];
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Order Items", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 16),
//             if (items.isEmpty)
//               const Center(child: Padding(padding: EdgeInsets.all(20), child: Text("No items")))
//             else
//               SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: DataTable(
//                   headingRowColor: MaterialStateProperty.all(Colors.grey.shade50),
//                   columns: const [
//                     DataColumn(label: Text("#")),
//                     DataColumn(label: Text("Item Name")),
//                     DataColumn(label: Text("Qty")),
//                     DataColumn(label: Text("Rate")),
//                     DataColumn(label: Text("Total")),
//                   ],
//                   rows: List.generate(items.length, (index) {
//                     final item = items[index];
//                     return DataRow(cells: [
//                       DataCell(Text("${index + 1}")),
//                       DataCell(Text(item['itemName'] ?? '-')),
//                       DataCell(Text("${item['quantity'] ?? 0}")),
//                       DataCell(Text("₹${item['rate'] ?? 0}")),
//                       DataCell(Text("₹${(item['totalCost'] ?? 0).toStringAsFixed(2)}")),
//                     ]);
//                   }),
//                 ),
//               ),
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
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Order Summary", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 12),
//             _summaryRow("Total Amount", "₹${(_order!['totalAmount'] ?? 0).toStringAsFixed(2)}"),
//             _summaryRow("Discount (${_order!['discountPercentage'] ?? 0}%)", "-₹${(_order!['discountAmount'] ?? 0).toStringAsFixed(2)}"),
//             _summaryRow("Tax (${_order!['taxPercentage'] ?? 0}%)", "₹${(_order!['taxAmount'] ?? 0).toStringAsFixed(2)}"),
//             const Divider(),
//             _summaryRow("Grand Total", "₹${(_order!['grandTotal'] ?? 0).toStringAsFixed(2)}", isBold: true),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildAdditionalCard() {
//     return Card(
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Additional Information", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
//             const SizedBox(height: 8),
//             _readOnlyField("Notes", _order!['customerNotes'] ?? 'No notes available', isMultiLine: true),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _readOnlyField(String label, String value, {bool isMultiLine = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey)),
//         const SizedBox(height: 4),
//         Container(
//           width: double.infinity,
//           padding: const EdgeInsets.all(12),
//           decoration: BoxDecoration(
//             color: Colors.grey.shade100,
//             border: Border.all(color: Colors.grey.shade300),
//             borderRadius: BorderRadius.circular(4),
//           ),
//           child: Text(value, style: const TextStyle(fontSize: 14)),
//         ),
//       ],
//     );
//   }

//   Widget _summaryRow(String label, String value, {bool isBold = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
//           Text(value, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
//         ],
//       ),
//     );
//   }

//   String _formatDate(String? dateStr) {
//     if (dateStr == null) return '-';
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
import '../../../services/accounting/sales_order_service.dart';

class SalesOrderDetailPage extends StatefulWidget {
  final String orderId;
  const SalesOrderDetailPage({super.key, required this.orderId});

  @override
  State<SalesOrderDetailPage> createState() => _SalesOrderDetailPageState();
}

class _SalesOrderDetailPageState extends State<SalesOrderDetailPage> {
  bool _isLoading = true;
  Map<String, dynamic>? _order;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    final res = await SalesOrderService.getSingleOrder(id: widget.orderId);
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (res.success) _order = res.data;
      });
    }
  }

  String _fmtDate(String? d) {
    if (d == null) return '—';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(d));
    } catch (_) {
      return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.bgMain,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }
    if (_order == null) {
      return Scaffold(
        backgroundColor: AppColors.bgMain,
        appBar: _buildAppBar(r),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 52,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                'Order not found',
                style: TextStyle(
                  fontSize: r.getFontSize(15),
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(r.getSpacing(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderBanner(r),
              const SizedBox(height: 14),
              _buildInfoCard(r),
              const SizedBox(height: 14),
              _buildItemsCard(r),
              const SizedBox(height: 14),
              _buildSummaryCard(r),
              const SizedBox(height: 14),
              _buildAdditionalCard(r),
              const SizedBox(height: 24),
            ],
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
      onPressed: () => Navigator.pop(context),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Sales Order Details',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'Account',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted, size: 14),
            Text(
              'Sales Order',
              style: TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Header Banner ──────────────────────────────────────────────────────────

  Widget _buildHeaderBanner(ResponsiveHelper r) {
    final grandTotal = ((_order!['grandTotal'] ?? 0) as num).toDouble();
    final orderDate = _fmtDate(_order!['salesOrderDate']);
    final shipDate = _fmtDate(_order!['expectedShipmentDate']);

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
                Icons.shopping_cart_outlined,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _order!['customerName'] ?? '—',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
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
                  'Sales Order',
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
                Icons.calendar_today_outlined,
                'Order Date',
                orderDate,
              ),
              const SizedBox(width: 16),
              _bannerChip(
                Icons.local_shipping_outlined,
                'Shipment Date',
                shipDate,
              ),
            ],
          ),
          if ((_order!['salesPerson'] ?? '').toString().isNotEmpty) ...[
            const SizedBox(height: 10),
            _bannerChip(
              Icons.badge_outlined,
              'Sales Person',
              _order!['salesPerson'],
            ),
          ],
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

  // ── Info Card ──────────────────────────────────────────────────────────────

  Widget _buildInfoCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.description_outlined,
      title: 'Order Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Customer', r),
          const SizedBox(height: 6),
          _readonlyField(_order!['customerName'] ?? '—', r),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Sales Person', r),
                    const SizedBox(height: 6),
                    _readonlyField(_order!['salesPerson'] ?? '—', r),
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
                    _readonlyField(_order!['subject'] ?? '—', r),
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
                    _dateTile(_fmtDate(_order!['salesOrderDate']), r),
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
                    _dateTile(_fmtDate(_order!['expectedShipmentDate']), r),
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
    final items = (_order!['items'] as List?) ?? [];

    return _card(
      r: r,
      icon: Icons.list_alt_rounded,
      title: 'Order Items',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.accentBlue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${items.length} item${items.length == 1 ? '' : 's'}',
          style: const TextStyle(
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
                      'No items',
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
                // Header row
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
                        width: 24,
                        child: Text(
                          '#',
                          style: TextStyle(
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Item',
                          style: TextStyle(
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          'Qty',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 56,
                        child: Text(
                          'Rate',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 66,
                        child: Text(
                          'Total',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: r.getFontSize(11),
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecond,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                ...List.generate(items.length, (i) {
                  final item = items[i] as Map<String, dynamic>;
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
                              fontSize: r.getFontSize(12),
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            item['itemName'] ?? '—',
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 40,
                          child: Text(
                            '${item['quantity'] ?? 0}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              color: AppColors.textSecond,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 56,
                          child: Text(
                            '₹${item['rate'] ?? 0}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              color: AppColors.textSecond,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 66,
                          child: Text(
                            '₹${((item['totalCost'] ?? 0) as num).toStringAsFixed(2)}',
                            textAlign: TextAlign.right,
                            style: TextStyle(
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
                        '₹${((_order!['totalAmount'] ?? 0) as num).toStringAsFixed(2)}',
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

  // ── Summary Card ───────────────────────────────────────────────────────────

  Widget _buildSummaryCard(ResponsiveHelper r) {
    final subtotal = ((_order!['totalAmount'] ?? 0) as num).toDouble();
    final discountPct = ((_order!['discountPercentage'] ?? 0) as num)
        .toDouble();
    final discountAmt = ((_order!['discountAmount'] ?? 0) as num).toDouble();
    final taxPct = ((_order!['taxPercentage'] ?? 0) as num).toDouble();
    final taxAmt = ((_order!['taxAmount'] ?? 0) as num).toDouble();
    final grandTotal = ((_order!['grandTotal'] ?? 0) as num).toDouble();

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
                _sumRow('Subtotal:', '₹${subtotal.toStringAsFixed(2)}', r),
                if (discountPct > 0)
                  _sumRow(
                    'Discount (${discountPct.toStringAsFixed(1)}%):',
                    '-₹${discountAmt.toStringAsFixed(2)}',
                    r,
                    valueColor: Colors.green,
                  ),
                if (taxPct > 0)
                  _sumRow(
                    'Tax (${taxPct.toStringAsFixed(1)}%):',
                    '₹${taxAmt.toStringAsFixed(2)}',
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
                        '₹${grandTotal.toStringAsFixed(2)}',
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
  }

  // ── Additional Info Card ───────────────────────────────────────────────────

  Widget _buildAdditionalCard(ResponsiveHelper r) {
    final notes = (_order!['customerNotes'] ?? '').toString();
    return _card(
      r: r,
      icon: Icons.sticky_note_2_outlined,
      title: 'Additional Information',
      child: notes.isNotEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Text(
                notes,
                style: TextStyle(
                  fontSize: r.getFontSize(13),
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            )
          : Text(
              'No notes available.',
              style: TextStyle(
                fontSize: r.getFontSize(13),
                color: AppColors.textMuted,
              ),
            ),
    );
  }

  // ── Shared Helpers ─────────────────────────────────────────────────────────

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
          ),
        ),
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
}
