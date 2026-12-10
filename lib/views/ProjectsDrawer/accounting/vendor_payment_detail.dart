// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';

// import '../../../services/payment/vendor_payment_service.dart';

// class VendorPaymentDetail extends StatefulWidget {
//   final String paymentId;
//   final String organizationId;
//   const VendorPaymentDetail({super.key, required this.paymentId, required this.organizationId});

//   @override
//   State<VendorPaymentDetail> createState() => _VendorPaymentDetailState();
// }

// class _VendorPaymentDetailState extends State<VendorPaymentDetail> {
//   bool _loading = true;
//   Map<String, dynamic> _payment = {};

//   @override
//   void initState() {
//     super.initState();
//     _loadPayment();
//   }

//   Future<void> _loadPayment() async {
//     setState(() => _loading = true);
//     try {
//       final resp = await VendorPaymentService.getSingleVendorPayment(id: widget.paymentId);
//       if (resp.success) {
//         final d = resp.data;
//         print('Payment Detail Data: $d');
//         if (d is Map) {
//           _payment = (d?['payment'] is Map) ? Map<String, dynamic>.from(d?['payment']) : Map<String, dynamic>.from(d!);
//         } else {
//           _payment = {};
//         }
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message ?? 'Failed to load payment')));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
//     } finally {
//       setState(() => _loading = false);
//     }
//   }

//   String _fmtDate(dynamic d) {
//     try {
//       if (d == null) return '-';
//       final dt = d is DateTime ? d : DateTime.parse(d.toString());
//       return DateFormat('dd-MM-yyyy').format(dt);
//     } catch (_) {
//       return d.toString();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Vendor Payment Details'),backgroundColor: Colors.blue[800],),
//       body: _loading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//         padding: const EdgeInsets.all(16),
//         child: ListView(
//           children: [
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(_payment['vendorName']?.toString() ?? '-', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
//                     const SizedBox(height: 8),
//                     Wrap(spacing: 12, runSpacing: 6, children: [
//                       Chip(label: Text('Payment No: ${_payment['paymentNumber'] ?? '-'}')),
//                       Chip(label: Text('Mode: ${_payment['paymentMode'] ?? '-'}')),
//                       Chip(label: Text('Total: ₹ ${(_payment['totalAmount'] ?? 0).toStringAsFixed(2)}')),
//                       Chip(label: Text('Total Due: ₹ ${(_payment['totalDueAmount'] ?? 0).toStringAsFixed(2)}')),
//                       Chip(label: Text('Created: ${_fmtDate(_payment['createdAt'] ?? _payment['paymentDate'])}')),
//                     ]),
//                     if ((_payment['notes'] ?? '').toString().isNotEmpty) ...[
//                       const SizedBox(height: 12),
//                       Text('Notes', style: Theme.of(context).textTheme.titleMedium),
//                       const SizedBox(height: 6),
//                       Text(_payment['notes'].toString()),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text('Items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
//                     const SizedBox(height: 8),
//                     if ((_payment['items'] as List?)?.isEmpty ?? true)
//                       const Text('No items')
//                     else
//                       SingleChildScrollView(
//                         scrollDirection: Axis.horizontal,
//                         child: DataTable(
//                           columns: const [
//                             DataColumn(label: Text('S.No')),
//                             DataColumn(label: Text('Date')),
//                             DataColumn(label: Text('Bill Amount')),
//                             DataColumn(label: Text('Amount Due')),
//                             DataColumn(label: Text('Payment Made On')),
//                           ],
//                           rows: List.generate(
//                             (_payment['items'] as List).length,
//                                 (i) {
//                               final it = Map<String, dynamic>.from(_payment['items'][i]);
//                               return DataRow(cells: [
//                                 DataCell(Text('${i + 1}')),
//                                 DataCell(Text(_fmtDate(it['date'] ?? it['createdAt']))),
//                                 DataCell(Text('₹ ${((it['billAmount'] ?? 0) is num ? (it['billAmount'] as num).toDouble() : 0).toStringAsFixed(2)}')),
//                                 DataCell(Text('₹ ${((it['amountDue'] ?? 0) is num ? (it['amountDue'] as num).toDouble() : 0).toStringAsFixed(2)}')),
//                                 DataCell(Text(_fmtDate(it['paymentMadeOn'] ?? it['paidOn']))),
//                               ]);
//                             },
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import '../../../services/payment/vendor_payment_service.dart';
import 'createVendorPayment.dart';

class VendorPaymentDetail extends StatefulWidget {
  final String paymentId;
  final String organizationId;
  const VendorPaymentDetail({
    super.key,
    required this.paymentId,
    required this.organizationId,
  });

  @override
  State<VendorPaymentDetail> createState() => _VendorPaymentDetailState();
}

class _VendorPaymentDetailState extends State<VendorPaymentDetail> {
  bool _loading = true;
  bool _sendingToPayment = false;
  Map<String, dynamic> _payment = {};

  @override
  void initState() {
    super.initState();
    _loadPayment();
  }

  Future<void> _loadPayment() async {
    setState(() => _loading = true);
    try {
      final resp = await VendorPaymentService.getSingleVendorPayment(
        id: widget.paymentId,
      );
      if (resp.success) {
        final d = resp.data;
        if (d is Map) {
          _payment = (d?['payment'] is Map)
              ? Map<String, dynamic>.from(d?['payment'])
              : Map<String, dynamic>.from(d!);
        } else {
          _payment = {};
        }
      } else {
        _snack(resp.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendToPayments() async {
    setState(() => _sendingToPayment = true);
    try {
      final resp = await VendorPaymentService.sendToPayment(
        id: widget.paymentId,
      );
      if (resp.success) {
        _snack('Sent to payments section successfully');
        await _loadPayment();
      } else {
        _snack(resp.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _sendingToPayment = false);
    }
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => _EditVendorPaymentPage(
          paymentId: widget.paymentId,
          organizationId: widget.organizationId,
          payment: _payment,
        ),
      ),
    );
    if (updated == true) await _loadPayment();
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

  String _fmtDate(dynamic d) {
    try {
      if (d == null) return 'N/A';
      final dt = d is DateTime ? d : DateTime.parse(d.toString());
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return d.toString();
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
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(r.getSpacing(16)),
                child: Column(
                  children: [
                    _buildHeaderCard(r),
                    const SizedBox(height: 14),
                    _buildItemsCard(r),
                    if ((_payment['notes'] ?? '').toString().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _buildNotesCard(r),
                    ],
                    const SizedBox(height: 24),
                    _buildActionButtons(r),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  // ── AppBar — back + title only, no overflow ────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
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
          'Payment Details',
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
                'Vendor Payment Order',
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

  // ── Header Card ────────────────────────────────────────────────────────────

  Widget _buildHeaderCard(ResponsiveHelper r) => _card(
    icon: Icons.receipt_long_outlined,
    title: 'Vendor Payment Details',
    r: r,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Vendor name + payment number
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  (_payment['vendorName'] ?? '?').toString().isNotEmpty
                      ? (_payment['vendorName'] ?? '?')
                            .toString()[0]
                            .toUpperCase()
                      : '?',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (_payment['vendorName'] ?? 'Unknown Vendor').toString(),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    (_payment['paymentNumber'] ?? '-').toString(),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Divider(height: 1, color: Color(0xFFEEEEEE)),
        const SizedBox(height: 14),

        // Info grid
        Row(
          children: [
            Expanded(
              child: _detailTile(
                Icons.payment_outlined,
                'Payment Mode',
                (_payment['paymentMode'] ?? '-').toString(),
              ),
            ),
            Expanded(
              child: _detailTile(
                Icons.account_balance_wallet_outlined,
                'Paid Through',
                (_payment['paidThrough'] ?? '-').toString(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _detailTile(
                Icons.calendar_today_outlined,
                'Payment Date',
                _fmtDate(_payment['paymentDate']),
              ),
            ),
            Expanded(
              child: _detailTile(
                Icons.access_time_outlined,
                'Created At',
                _fmtDate(_payment['createdAt']),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _detailTile(
                Icons.currency_rupee,
                'Total Amount',
                '₹${((_payment['totalAmount'] ?? 0) as num).toStringAsFixed(2)}',
              ),
            ),
            Expanded(
              child: _detailTile(
                Icons.pending_actions_outlined,
                'Amount Due',
                '₹${((_payment['totalDueAmount'] ?? 0) as num).toStringAsFixed(2)}',
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _detailTile(IconData icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.accentBlue.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 14, color: AppColors.accentBlue),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ],
  );

  // ── Items Card ─────────────────────────────────────────────────────────────

  Widget _buildItemsCard(ResponsiveHelper r) {
    final items = (_payment['items'] as List?) ?? [];
    return _card(
      icon: Icons.list_alt_rounded,
      title: 'Items (${items.length})',
      r: r,
      child: items.isEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text(
                  'No items',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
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
                      _th('#', width: 28),
                      _th('Item Name', flex: 3),
                      const SizedBox(width: 8),
                      _th('Date', width: 80),
                      const SizedBox(width: 8),
                      _th('Bill Amt', width: 76),
                      const SizedBox(width: 8),
                      _th('Due', width: 70),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                ...List.generate(items.length, (i) {
                  final it = Map<String, dynamic>.from(items[i]);
                  final bill = ((it['billAmount'] ?? 0) as num).toDouble();
                  final due = ((it['amountDue'] ?? 0) as num).toDouble();
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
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
                          width: 28,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            (it['itemName'] ?? '-').toString(),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 80,
                          child: Text(
                            _fmtDate(it['date'] ?? it['createdAt']),
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.textSecond,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 76,
                          child: Text(
                            '₹${bill.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 70,
                          child: Text(
                            '₹${due.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                // Totals
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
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
                      const Text(
                        'Grand Total',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '₹${(((_payment['totalAmount'] ?? 0) as num) + ((_payment['totalDueAmount'] ?? 0) as num)).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _th(String label, {double? width, int flex = 1}) {
    final text = Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.textSecond,
      ),
    );
    if (width != null) return SizedBox(width: width, child: text);
    return Expanded(flex: flex, child: text);
  }

  // ── Notes Card ─────────────────────────────────────────────────────────────

  Widget _buildNotesCard(ResponsiveHelper r) => _card(
    icon: Icons.sticky_note_2_outlined,
    title: 'Notes',
    r: r,
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Text(
        (_payment['notes'] ?? '').toString(),
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
          height: 1.5,
        ),
      ),
    ),
  );

  // ── Action Buttons ─────────────────────────────────────────────────────────

  Widget _buildActionButtons(ResponsiveHelper r) => Column(
    children: [
      // Send to Payments Section
      GestureDetector(
        onTap: _sendingToPayment ? null : _sendToPayments,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            gradient: _sendingToPayment ? null : AppColors.gradient,
            color: _sendingToPayment ? AppColors.bgCard : null,
            borderRadius: BorderRadius.circular(14),
            boxShadow: _sendingToPayment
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
            child: _sendingToPayment
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.send_outlined, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Send To Payments Section',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
      const SizedBox(height: 10),

      // Edit button
      GestureDetector(
        onTap: _openEdit,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.accentBlue.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.edit_outlined,
                  color: AppColors.accentBlue,
                  size: 16,
                ),
                SizedBox(width: 8),
                Text(
                  'Edit Payment',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  // ── Shared card shell ──────────────────────────────────────────────────────

  Widget _card({
    required IconData icon,
    required String title,
    required Widget child,
    required ResponsiveHelper r,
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
                    letterSpacing: 0.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(14), child: child),
      ],
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// EDIT PAGE  — inline, uses updateVendorPayment service
// ══════════════════════════════════════════════════════════════════════════════

class _EditVendorPaymentPage extends StatefulWidget {
  final String paymentId;
  final String organizationId;
  final Map<String, dynamic> payment;
  const _EditVendorPaymentPage({
    required this.paymentId,
    required this.organizationId,
    required this.payment,
  });

  @override
  State<_EditVendorPaymentPage> createState() => _EditVendorPaymentPageState();
}

class _EditVendorPaymentPageState extends State<_EditVendorPaymentPage> {
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;

  static const _paymentModes = [
    'Cash',
    'Bank Transfer',
    'Cheque',
    'UPI',
    'Credit Card',
    'Debit Card',
    'Net Banking',
    'Other',
  ];
  static const _paymentTerms = [
    'Cash EOD',
    'weekly salary',
    'pay advance and balance after completion',
    'credit pay as you go',
  ];

  late String? _selectedPaymentMode;
  late String? _selectedPaymentTerm;
  late DateTime _paymentDate;
  late List<Map<String, dynamic>> _items;
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final p = widget.payment;
    final rawMode = (p['paymentMode'] ?? '').toString();
    _selectedPaymentMode =
        _paymentModes.any((m) => m.toLowerCase() == rawMode.toLowerCase())
        ? _paymentModes.firstWhere(
            (m) => m.toLowerCase() == rawMode.toLowerCase(),
          )
        : null;
    _selectedPaymentTerm = _paymentTerms.contains(p['paymentTerms'])
        ? p['paymentTerms']
        : null;

    try {
      _paymentDate = p['paymentDate'] != null
          ? DateTime.parse(p['paymentDate'].toString())
          : DateTime.now();
    } catch (_) {
      _paymentDate = DateTime.now();
    }

    final rawItems = (p['items'] as List?) ?? [];
    _items = rawItems.map((it) {
      final m = Map<String, dynamic>.from(it is Map ? it : {});
      DateTime itemDate = DateTime.now();
      DateTime paidOn = DateTime.now();
      try {
        itemDate = DateTime.parse(
          (m['date'] ?? m['createdAt'] ?? '').toString(),
        );
      } catch (_) {}
      try {
        paidOn = DateTime.parse(
          (m['paymentMadeOn'] ?? m['paidOn'] ?? '').toString(),
        );
      } catch (_) {}
      return {
        'itemName': (m['itemName'] ?? '').toString(),
        'date': itemDate,
        'billAmount': ((m['billAmount'] ?? 0) as num).toDouble(),
        'amountDue': ((m['amountDue'] ?? 0) as num).toDouble(),
        'paymentMadeOn': paidOn,
      };
    }).toList();
    if (_items.isEmpty) {
      _items.add({
        'itemName': '',
        'date': DateTime.now(),
        'billAmount': 0.0,
        'amountDue': 0.0,
        'paymentMadeOn': DateTime.now(),
      });
    }
    _notesCtrl.text = (p['notes'] ?? '').toString();
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  double get _subtotal => _items.fold(
    0,
    (s, i) => s + ((i['billAmount'] ?? 0.0) as num).toDouble(),
  );
  double get _totalDue =>
      _items.fold(0, (s, i) => s + ((i['amountDue'] ?? 0.0) as num).toDouble());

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

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;
    if (_selectedPaymentMode == null) {
      _snack('Select a payment mode', isError: true);
      return;
    }

    setState(() => _submitting = true);
    final p = widget.payment;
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
      final resp = await VendorPaymentService.updateVendorPayment(
        id: widget.paymentId,
        vendorId: (p['vendorId'] ?? p['_id'] ?? '').toString(),
        organizationId: widget.organizationId,
        vendorName: (p['vendorName'] ?? '').toString(),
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
        _snack('Payment updated successfully');
        if (mounted) Navigator.pop(context, true);
      } else {
        _snack(resp.message, isError: true);
      }
    } catch (e) {
      _snack('Error: $e', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: AppBar(
        backgroundColor: AppColors.bgItem,
        elevation: 0,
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
              'Edit Payment',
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
                    'Update vendor payment',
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
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              children: [
                // Payment details card
                _card(
                  icon: Icons.payment_outlined,
                  title: 'Payment Details',
                  r: r,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Payment Mode + Date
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
                                    onChanged: (v) => setState(
                                      () => _selectedPaymentMode = v,
                                    ),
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
                                _fieldLabel('Payment Date', r),
                                const SizedBox(height: 6),
                                GestureDetector(
                                  onTap: () async {
                                    final d = await _pickDate(_paymentDate);
                                    if (d != null)
                                      setState(() => _paymentDate = d);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.bgCard,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.borderColor
                                            .withOpacity(0.2),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.event_rounded,
                                          size: 15,
                                          color: AppColors.accentBlue,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          DateFormat(
                                            'dd MMM yyyy',
                                          ).format(_paymentDate),
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            fontSize: r.getFontSize(13),
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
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
                const SizedBox(height: 14),

                // Items card
                _card(
                  icon: Icons.list_alt_rounded,
                  title: 'Items',
                  r: r,
                  trailing: GestureDetector(
                    onTap: () => setState(
                      () => _items.add({
                        'itemName': '',
                        'date': DateTime.now(),
                        'billAmount': 0.0,
                        'amountDue': 0.0,
                        'paymentMadeOn': DateTime.now(),
                      }),
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Add',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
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
                            const SizedBox(
                              width: 24,
                              child: Text(
                                '#',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecond,
                                ),
                              ),
                            ),
                            const Expanded(
                              flex: 3,
                              child: Text(
                                'Item Name',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecond,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const SizedBox(
                              width: 90,
                              child: Text(
                                'Bill Amt',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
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
                      ...List.generate(_items.length, (i) {
                        final item = _items[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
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
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 12,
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
                                  decoration: _dec(
                                    'Item name',
                                  ).copyWith(isDense: true),
                                  onChanged: (v) => item['itemName'] = v,
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? 'Required'
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 90,
                                child: TextFormField(
                                  initialValue: (item['billAmount'] ?? 0.0)
                                      .toString(),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: r.getFontSize(13),
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: _dec(
                                    '0.00',
                                  ).copyWith(isDense: true),
                                  onChanged: (v) => setState(
                                    () => item['billAmount'] =
                                        double.tryParse(v) ?? 0.0,
                                  ),
                                  validator: (v) {
                                    final n = double.tryParse(v ?? '');
                                    return (n == null || n < 0)
                                        ? 'Invalid'
                                        : null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 30,
                                child: GestureDetector(
                                  onTap: _items.length > 1
                                      ? () => setState(() => _items.removeAt(i))
                                      : null,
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
                                      color: _items.length > 1
                                          ? Colors.red
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      // Summary
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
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
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '₹${_subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Notes
                _card(
                  icon: Icons.sticky_note_2_outlined,
                  title: 'Notes',
                  r: r,
                  child: TextFormField(
                    controller: _notesCtrl,
                    maxLines: 4,
                    minLines: 2,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    decoration: _inputDec('Add any notes...', r),
                  ),
                ),
                const SizedBox(height: 24),

                // Submit
                GestureDetector(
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
                              'Update Payment',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card({
    required IconData icon,
    required String title,
    required Widget child,
    required ResponsiveHelper r,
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

  InputDecoration _inputDec(String hint, ResponsiveHelper r) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
      fontFamily: 'Poppins',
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
      borderSide: const BorderSide(color: Colors.redAccent),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 9),
  );
}
