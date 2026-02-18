import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/orders/common_order_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class ExportOrderMaterialPage extends StatefulWidget {
  final String projectId;
  final String orderItemId;
  final String organizationId;

  const ExportOrderMaterialPage({
    Key? key,
    required this.projectId,
    required this.orderItemId,
    required this.organizationId,
  }) : super(key: key);

  @override
  State<ExportOrderMaterialPage> createState() => _ExportOrderMaterialPageState();
}

class _ExportOrderMaterialPageState extends State<ExportOrderMaterialPage> {
  Map<String, dynamic>? _orderData;
  bool _isLoading = true;
  bool _isSendingToProcurement = false;
  bool _isGeneratingPdf = false;
  String? _pdfUrl;

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  Future<void> _fetchOrderDetails() async {
    print('DEBUG: Starting to fetch order details');
    print('DEBUG: Project ID: ${widget.projectId}');
    print('DEBUG: Order Item ID: ${widget.orderItemId}');
    
    setState(() => _isLoading = true);
    try {
      final response = await CommonOrderService.getSingleOrderedItem(
        widget.projectId,
        widget.orderItemId,
      );
      
      print('DEBUG: API Response: $response');
      
      if (response['ok'] == true) {
        if (response['data'] != null) {
          print('DEBUG: Order data received successfully');
          setState(() {
            _orderData = response['data'];
            _pdfUrl = _orderData?['pdfLink']?['url'];
          });
          print('DEBUG: PDF URL: $_pdfUrl');
        } else {
          print('DEBUG: No data field in response, but API call was successful');
          ToastHelper.showError('No order data available');
        }
      } else {
        print('DEBUG: API Error: ${response['message']}');
        ToastHelper.showError(response['message'] ?? 'Failed to fetch order details');
      }
    } catch (e) {
      print('DEBUG: Exception in _fetchOrderDetails: $e');
      ToastHelper.showError('Failed to fetch order details');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendToProcurement() async {
    // Check if already sent to procurement
    final isSyncWithProcurement = _orderData?['isSyncWithProcurement'] ?? false;
    
    if (isSyncWithProcurement) {
      ToastHelper.showInfo('Order already sent to procurement');
      return;
    }
    
    print('DEBUG: Starting send to procurement');
    print('DEBUG: Project ID: ${widget.projectId}');
    print('DEBUG: Order Item ID: ${widget.orderItemId}');
    print('DEBUG: Organization ID: ${widget.organizationId}');
    
    setState(() => _isSendingToProcurement = true);
    try {
      final response = await CommonOrderService.sendToProcurement(
        widget.projectId,
        widget.orderItemId,
        widget.organizationId,
      );
      
      print('DEBUG: Send to procurement response: $response');
      
      if (response['ok'] == true) {
        print('DEBUG: Successfully sent to procurement');
        ToastHelper.showSuccess('Order sent to procurement successfully');
        _fetchOrderDetails(); // Refresh data
      } else {
        print('DEBUG: Send to procurement failed: ${response['message']}');
        ToastHelper.showError(response['message'] ?? 'Failed to send to procurement');
      }
    } catch (e) {
      print('DEBUG: Exception in _sendToProcurement: $e');
      ToastHelper.showError('Failed to send to procurement');
    } finally {
      setState(() => _isSendingToProcurement = false);
    }
  }

  Future<void> _generateAndSavePdf() async {
    print('DEBUG: Starting PDF generation');
    print('DEBUG: Organization ID: ${widget.organizationId}');
    print('DEBUG: Project ID: ${widget.projectId}');
    print('DEBUG: Order Item ID: ${widget.orderItemId}');
    
    setState(() => _isGeneratingPdf = true);
    try {
      final response = await CommonOrderService.generateOrderItemPdf(
        widget.organizationId,
        widget.projectId,
        widget.orderItemId,
      );
      
      print('DEBUG: PDF generation response: $response');
      print('DEBUG: Response type: ${response.runtimeType}');
      
      if (response['ok'] == true) {
        print('DEBUG: PDF generated successfully');
        final pdfUrl = response['pdfUrl'] ?? response['data']?['pdfUrl'];
        setState(() {
          _pdfUrl = pdfUrl;
        });
        print('DEBUG: New PDF URL: $_pdfUrl');
        ToastHelper.showSuccess('PDF generated successfully');
        _fetchOrderDetails();
      } else {
        print('DEBUG: PDF generation failed: ${response['message']}');
        ToastHelper.showError(response['message'] ?? 'Failed to generate PDF');
      }
    } catch (e) {
      print('DEBUG: Exception in _generateAndSavePdf: $e');
      print('DEBUG: Exception type: ${e.runtimeType}');
      ToastHelper.showError('Failed to generate PDF');
    } finally {
      setState(() => _isGeneratingPdf = false);
    }
  }

  Future<void> _viewPdf() async {
    if (_pdfUrl == null || _pdfUrl!.isEmpty) {
      ToastHelper.showError('PDF URL not available');
      return;
    }
    
    try {
      await launchUrl(Uri.parse(_pdfUrl!), mode: LaunchMode.externalApplication);
    } catch (e) {
      ToastHelper.showError('Failed to open PDF');
    }
  }

  Future<void> _downloadPdf() async {
    if (_pdfUrl == null || _pdfUrl!.isEmpty) {
      ToastHelper.showError('PDF URL not available');
      return;
    }
    
    try {
      await launchUrl(Uri.parse(_pdfUrl!), mode: LaunchMode.externalApplication);
      ToastHelper.showInfo('PDF download started');
    } catch (e) {
      ToastHelper.showError('Failed to download PDF');
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          'Export Order Material',
          style: TextStyle(
            fontSize: r.getFontSize(18),
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF3B82F6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _orderData == null
              ? const Center(child: Text('No data available'))
              : _buildContent(r),
    );
  }

  Widget _buildContent(ResponsiveHelper r) {
    return SingleChildScrollView(
      padding: r.getPagePadding(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOrderHeader(r),
          SizedBox(height: r.getSpacing(20)),
          _buildSubItems(r),
          SizedBox(height: r.getSpacing(20)),
          _buildShopDetails(r),
          SizedBox(height: r.getSpacing(20)),
          _buildDeliveryDetails(r),
          SizedBox(height: r.getSpacing(20)),
          _buildImages(r),
          SizedBox(height: r.getSpacing(30)),
          _buildActionButtons(r),
        ],
      ),
    );
  }

  Widget _buildOrderHeader(ResponsiveHelper r) {
    return Container(
      width: double.infinity,
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, const Color(0xFFF8FAFC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long,
                  color: Colors.white,
                  size: r.getIconSize(24),
                ),
              ),
              SizedBox(width: r.getSpacing(16)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Details',
                      style: TextStyle(
                        fontSize: r.getFontSize(20),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      'Export Order Material Information',
                      style: TextStyle(
                        fontSize: r.getFontSize(14),
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(20)),
          _buildDetailRow(r, 'Order ID', _orderData!['_id'] ?? 'N/A'),
          _buildDetailRow(r, 'Order Number', _orderData!['orderMaterialNumber']),
          _buildDetailRow(r, 'Created At', _formatDate(_orderData!['createdAt'])),
          _buildDetailRow(r, 'Sync with Procurement', _orderData!['isSyncWithProcurement'] ? 'Yes' : 'No'),
          _buildDetailRow(r, 'Public Order', _orderData!['isPublicOrder'] ? 'Yes' : 'No'),
        ],
      ),
    );
  }

  Widget _buildSubItems(ResponsiveHelper r) {
    final subItems = _orderData!['subItems'] as List<dynamic>? ?? [];
    
    return Container(
      width: double.infinity,
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.inventory_2,
                color: const Color(0xFF10B981),
                size: r.getIconSize(24),
              ),
              SizedBox(width: r.getSpacing(12)),
              Text(
                'Sub Items (${subItems.length})',
                style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          ...subItems.map((item) => _buildSubItemCard(r, item)).toList(),
        ],
      ),
    );
  }

  Widget _buildSubItemCard(ResponsiveHelper r, Map<String, dynamic> item) {
    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      padding: EdgeInsets.all(r.getSpacing(16)),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['subItemName'] ?? '',
            style: TextStyle(
              fontSize: r.getFontSize(16),
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
            ),
          ),
          SizedBox(height: r.getSpacing(8)),
          Row(
            children: [
              Expanded(
                child: _buildDetailRow(r, 'Ref ID', item['refId'] ?? ''),
              ),
              Expanded(
                child: _buildDetailRow(r, 'Quantity', '${item['quantity']} ${item['unit']}'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShopDetails(ResponsiveHelper r) {
    final shopDetails = _orderData!['shopDetails'] as Map<String, dynamic>? ?? {};
    
    return Container(
      width: double.infinity,
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.store,
                color: const Color(0xFFF59E0B),
                size: r.getIconSize(24),
              ),
              SizedBox(width: r.getSpacing(12)),
              Text(
                'Shop Details',
                style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDetailRow(r, 'Shop Name', shopDetails['shopName'] ?? ''),
          _buildDetailRow(r, 'Contact Person', shopDetails['contactPerson'] ?? ''),
          _buildDetailRow(r, 'Phone Number', shopDetails['phoneNumber'] ?? ''),
          _buildDetailRow(r, 'Address', shopDetails['address'] ?? ''),
        ],
      ),
    );
  }

  Widget _buildDeliveryDetails(ResponsiveHelper r) {
    final deliveryDetails = _orderData!['deliveryLocationDetails'] as Map<String, dynamic>? ?? {};
    
    return Container(
      width: double.infinity,
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on,
                color: const Color(0xFFEF4444),
                size: r.getIconSize(24),
              ),
              SizedBox(width: r.getSpacing(12)),
              Text(
                'Delivery Location',
                style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          _buildDetailRow(r, 'Site Name', deliveryDetails['siteName'] ?? ''),
          _buildDetailRow(r, 'Site Supervisor', deliveryDetails['siteSupervisor'] ?? ''),
          _buildDetailRow(r, 'Phone Number', deliveryDetails['phoneNumber'] ?? ''),
          _buildDetailRow(r, 'Address', deliveryDetails['address'] ?? ''),
        ],
      ),
    );
  }

  Widget _buildImages(ResponsiveHelper r) {
    final images = _orderData!['images'] as List<dynamic>? ?? [];
    
    if (images.isEmpty) return const SizedBox.shrink();
    
    return Container(
      width: double.infinity,
      padding: r.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.image,
                color: const Color(0xFF8B5CF6),
                size: r.getIconSize(24),
              ),
              SizedBox(width: r.getSpacing(12)),
              Text(
                'Images (${images.length})',
                style: TextStyle(
                  fontSize: r.getFontSize(18),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: r.getSpacing(16)),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: r.getAdaptiveColumns(mobileColumns: 2, tabletColumns: 3),
              crossAxisSpacing: r.getSpacing(12),
              mainAxisSpacing: r.getSpacing(12),
              childAspectRatio: 1,
            ),
            itemCount: images.length,
            itemBuilder: (context, index) {
              final image = images[index];
              return GestureTap(
                onTap: () => _viewImage(image['url']),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      image['url'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: const Color(0xFFF3F4F6),
                        child: const Icon(Icons.error, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ResponsiveHelper r) {
    final isSyncWithProcurement = _orderData?['isSyncWithProcurement'] ?? false;
    
    return Column(
      children: [
        // Send to Procurement Button
        Container(
          width: double.infinity,
          height: r.getButtonHeight(),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isSyncWithProcurement 
                  ? [Colors.grey, Colors.grey.shade600]
                  : [const Color(0xFF10B981), const Color(0xFF059669)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: (isSyncWithProcurement ? Colors.grey : const Color(0xFF10B981)).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: (_isSendingToProcurement || isSyncWithProcurement) ? null : _sendToProcurement,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSendingToProcurement
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSyncWithProcurement ? Icons.check_circle : Icons.send, 
                        color: Colors.white
                      ),
                      SizedBox(width: r.getSpacing(8)),
                      Text(
                        isSyncWithProcurement ? 'Already Sent to Procurement' : 'Send to Procurement',
                        style: TextStyle(
                          fontSize: r.getFontSize(16),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: r.getSpacing(16)),
        // Generate and Save PDF Button
        Container(
          width: double.infinity,
          height: r.getButtonHeight(),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF3B82F6), const Color(0xFF1D4ED8)],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3B82F6).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: _isGeneratingPdf ? null : _generateAndSavePdf,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isGeneratingPdf
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.white),
                      SizedBox(width: r.getSpacing(8)),
                      Text(
                        'Generate and Save PDF',
                        style: TextStyle(
                          fontSize: r.getFontSize(16),
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        // PDF Action Buttons (only show if PDF is available)
        if (_pdfUrl != null && _pdfUrl!.isNotEmpty) ...[
          SizedBox(height: r.getSpacing(16)),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: r.getButtonHeight(),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF3B82F6), width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: OutlinedButton.icon(
                    onPressed: _viewPdf,
                    icon: const Icon(Icons.visibility),
                    label: Text(
                      'View PDF',
                      style: TextStyle(fontSize: r.getFontSize(14)),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF3B82F6),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: r.getSpacing(12)),
              Expanded(
                child: Container(
                  height: r.getButtonHeight(),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF059669), width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: OutlinedButton.icon(
                    onPressed: _downloadPdf,
                    icon: const Icon(Icons.download),
                    label: Text(
                      'Download',
                      style: TextStyle(fontSize: r.getFontSize(14)),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF059669),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow(ResponsiveHelper r, String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.getSpacing(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: r.isMobile ? 100 : 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w500,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : 'N/A',
              style: TextStyle(
                fontSize: r.getFontSize(14),
                fontWeight: FontWeight.w400,
                color: const Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  Future<void> _viewImage(String? url) async {
    if (url == null || url.isEmpty) return;
    
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      ToastHelper.showError('Failed to open image');
    }
  }
}

class GestureDetector extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const GestureDetector({Key? key, required this.child, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: child,
    );
  }
}

// Fix for GestureDetector naming conflict
class GestureTap extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const GestureTap({Key? key, required this.child, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: child,
    );
  }
}