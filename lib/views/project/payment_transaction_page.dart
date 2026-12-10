import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/core/user_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/services/payment/payment_apis.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

class PaymentTransactionPage extends StatefulWidget {
  final Project? project;
  final UserRole? userRole;

  const PaymentTransactionPage({Key? key, this.project, this.userRole})
    : super(key: key);

  @override
  State<PaymentTransactionPage> createState() => _PaymentTransactionPageState();
}

class _PaymentTransactionPageState extends State<PaymentTransactionPage> {
  Map<String, dynamic>? _transactionData;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoadData();
  }

  void _checkAuthAndLoadData() {
    if (!_isAuthenticated()) {
      ToastHelper.showError('Access denied. Please login.');
      Navigator.pop(context);
      return;
    }
    _loadTransactionData();
  }

  bool _isAuthenticated() {
    return widget.userRole != null && widget.project != null;
  }

  bool _canAccessTransaction() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff ||
        widget.userRole == UserRole.client;
  }

  bool _canCreateOrder() {
    if (widget.userRole == null) return false;
    return widget.userRole == UserRole.owner ||
        widget.userRole == UserRole.cto ||
        widget.userRole == UserRole.staff ||
        widget.userRole == UserRole.client;
  }

  Future<void> _loadTransactionData() async {
    if (!_canAccessTransaction()) {
      ToastHelper.showError('You do not have permission to view this page');
      return;
    }

    setState(() => _loading = true);
    try {
      final data = await PaymentConfirmationService.getTransaction(
        widget.project!.id,
      );
      setState(() {
        _transactionData = data;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ToastHelper.showError('Failed to load transaction data');
    }
  }

  Future<void> _createOrder() async {
    if (!_canCreateOrder()) {
      ToastHelper.showError('You do not have permission to create order');
      return;
    }

    // For now, using a placeholder client ID - this should come from user data
    final clientId = UserService.getCurrentUserId();

    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.createOrder(
        widget.project!.id,
        clientId as String,
      );
      ToastHelper.showSuccess('Payment order created successfully');
      await _loadTransactionData();
    } catch (e) {
      setState(() => _loading = false);
      String errorMessage = 'Failed to create payment order';
      if (e.toString().contains('already exists')) {
        errorMessage = 'Payment order already exists';
      }
      ToastHelper.showError(errorMessage);
    }
  }

  Future<void> _markCompleted() async {
    setState(() => _loading = true);
    try {
      await PaymentConfirmationService.markCompleted(
        projectId: widget.project!.id,
      );
      ToastHelper.showSuccess('Payment marked as completed');
      await _loadTransactionData();
    } catch (e) {
      setState(() => _loading = false);
      String errorMessage = 'Failed to mark as completed';
      if (e.toString().contains('already completed')) {
        errorMessage = 'Payment is already completed';
      }
      ToastHelper.showError(errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          'Payment Transaction',
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _loadTransactionData,
            icon: Icon(Icons.refresh, color: const Color(0xFF2563EB)),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(r.getSpacing(16)),
              child: Column(
                children: [
                  _buildTransactionDetails(r),
                  SizedBox(height: r.getSpacing(16)),
                  _buildActionButtons(r),
                ],
              ),
            ),
    );
  }

  Widget _buildTransactionDetails(ResponsiveHelper r) {
    final transaction = _transactionData?['paymentTransaction'];
    final totalAmount = _transactionData?['totalAmount'] ?? 0;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaction Details',
              style: TextStyle(
                fontSize: r.getFontSize(18),
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: r.getSpacing(16)),
            _buildDetailRow(r, 'Total Amount', '₹${totalAmount.toString()}'),
            _buildDetailRow(r, 'Currency', transaction?['currency'] ?? 'INR'),
            _buildDetailRow(
              r,
              'Status',
              transaction?['status'] ?? 'Not Started',
            ),
            _buildDetailRow(
              r,
              'Payment Gateway',
              transaction?['paymentGateway'] ?? 'Not Set',
            ),
            _buildDetailRow(
              r,
              'Gateway Order ID',
              transaction?['gatewayOrderId'] ?? 'Not Generated',
            ),
            _buildDetailRow(
              r,
              'Gateway Payment ID',
              transaction?['gatewayPaymentId'] ?? 'Not Available',
            ),
            if (transaction?['paidAt'] != null)
              _buildDetailRow(
                r,
                'Paid At',
                DateFormat(
                  'dd MMM yyyy, hh:mm a',
                ).format(DateTime.parse(transaction['paidAt'])),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(ResponsiveHelper r, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: r.getFontSize(14))),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ResponsiveHelper r) {
    final transaction = _transactionData?['paymentTransaction'];
    final hasOrder = transaction?['gatewayOrderId'] != null;
    final isPaid = transaction?['status'] == 'completed';

    return Column(
      children: [
        if (!hasOrder && _canCreateOrder())
          SizedBox(
            width: double.infinity,
            height: r.getButtonHeight(),
            child: ElevatedButton.icon(
              onPressed: _createOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(Icons.payment, size: r.getIconSize(20)),
              label: Text(
                'Pay Now',
                style: TextStyle(
                  fontSize: r.getFontSize(16),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        if (hasOrder && !isPaid) ...[
          SizedBox(height: r.getSpacing(12)),
          SizedBox(
            width: double.infinity,
            height: r.getButtonHeight(),
            child: ElevatedButton.icon(
              onPressed: _markCompleted,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(Icons.check_circle, size: r.getIconSize(20)),
              label: Text(
                'Mark as Complete',
                style: TextStyle(
                  fontSize: r.getFontSize(16),
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
        if (isPaid)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(r.getSpacing(16)),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF10B981)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: const Color(0xFF10B981),
                  size: r.getIconSize(24),
                ),
                SizedBox(width: r.getSpacing(12)),
                Text(
                  'Payment Completed Successfully',
                  style: TextStyle(
                    fontSize: r.getFontSize(16),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF065F46),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
