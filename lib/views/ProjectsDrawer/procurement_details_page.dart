import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import '../../services/procurement/procurement_apis.dart';

class ProcurementDetailPage extends StatefulWidget {
  final String procurementId;
  final Organization organization;
  final UserRole userRole;

  const ProcurementDetailPage({
    Key? key,
    required this.procurementId,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  State<ProcurementDetailPage> createState() => _ProcurementDetailPageState();
}

class _ProcurementDetailPageState extends State<ProcurementDetailPage> {
  Map<String, dynamic>? _data;
  bool _loading = true;
  bool _saving = false;

  bool get _canManage =>
      widget.userRole == UserRole.owner ||
          widget.userRole == UserRole.staff ||
          widget.userRole == UserRole.cto;

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  Future<void> _fetchDetail() async {
    setState(() => _loading = true);
    final res =
    await ProcurementApiService.getSingleProcurement(widget.procurementId);
    if (!mounted) return;
    if (res.success && res.data != null) {
      setState(() {
        _data = Map<String, dynamic>.from(res.data!['data'] ?? res.data!);
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
      ToastHelper.showError(res.message ?? 'Failed to load procurement');
    }
  }

  num get _totalCost => (_data?['totalCost'] ?? 0) as num;

  List get _pdfs => (_data?['procurementPdfs'] as List?) ?? [];

  Future<void> _syncToAccounts() async {
    if (!_canManage || _data == null) return;
    setState(() => _saving = true);
    final res = await ProcurementApiService.syncToAccounting(
      organizationId: widget.organization.id,
      projectId: _data!['projectId']?.toString() ?? '',
      totalCost: _totalCost,
      upiId: null,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      final txn = res.data?['transactionNumber'] ?? '';
      ToastHelper.showSuccess('Sent to Accounts: $txn');
      await _fetchDetail();
      Navigator.pop(context, true);
    } else {
      ToastHelper.showError(res.message ?? 'Failed to sync to accounts');
    }
  }

  Future<void> _syncToLogistics() async {
    if (!_canManage) return;
    setState(() => _saving = true);
    final res =
    await ProcurementApiService.syncToLogistics(widget.procurementId);
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      ToastHelper.showSuccess('Details sent to Logistics Dept successfully');
      await _fetchDetail();
      Navigator.pop(context, true);
    } else {
      ToastHelper.showError(res.message ?? 'Failed to sync to logistics');
    }
  }

  Future<void> _editShopDetails() async {
    if (!_canManage || _data == null) return;
    final r = ResponsiveHelper(context);

    final shopNameCtrl = TextEditingController();
    final contactCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final upiCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Shop Details'),
        content: SizedBox(
          width: r.getDialogWidth(),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: shopNameCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Shop Name'),
                ),
                TextField(
                  controller: contactCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Contact Person'),
                ),
                TextField(
                  controller: phoneCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                ),
                TextField(
                  controller: upiCtrl,
                  decoration:
                  const InputDecoration(labelText: 'UPI Id'),
                ),
                TextField(
                  controller: addressCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Address'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() => _saving = true);
      final body = <String, dynamic>{};
      if (shopNameCtrl.text.isNotEmpty) body['shopName'] = shopNameCtrl.text;
      if (contactCtrl.text.isNotEmpty) {
        body['contactPerson'] = contactCtrl.text;
      }
      if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
      if (upiCtrl.text.isNotEmpty) body['upiId'] = upiCtrl.text;
      if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;

      final res = await ProcurementApiService.updateShop(
        procurementId: widget.procurementId,
        body: body,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ToastHelper.showSuccess('Shop details updated');
        _fetchDetail();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to update shop');
      }
    }
  }

  Future<void> _editDeliveryDetails() async {
    if (!_canManage || _data == null) return;
    final r = ResponsiveHelper(context);

    final siteNameCtrl = TextEditingController();
    final supervisorCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Delivery Location'),
        content: SizedBox(
          width: r.getDialogWidth(),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: siteNameCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Site Name'),
                ),
                TextField(
                  controller: supervisorCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Supervisor'),
                ),
                TextField(
                  controller: phoneCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                ),
                TextField(
                  controller: addressCtrl,
                  decoration:
                  const InputDecoration(labelText: 'Address'),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() => _saving = true);
      final body = <String, dynamic>{};
      if (siteNameCtrl.text.isNotEmpty) body['siteName'] = siteNameCtrl.text;
      if (supervisorCtrl.text.isNotEmpty) {
        body['siteSupervisor'] = supervisorCtrl.text;
      }
      if (phoneCtrl.text.isNotEmpty) body['phoneNumber'] = phoneCtrl.text;
      if (addressCtrl.text.isNotEmpty) body['address'] = addressCtrl.text;

      final res = await ProcurementApiService.updateDelivery(
        procurementId: widget.procurementId,
        body: body,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ToastHelper.showSuccess('Delivery location updated');
        _fetchDetail();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to update delivery');
      }
    }
  }

  Future<void> _editTotalCost() async {
    if (!_canManage || _data == null) return;
    final r = ResponsiveHelper(context);

    final costCtrl =
    TextEditingController(text: _totalCost.toString());

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Total Cost'),
        content: SizedBox(
          width: r.getDialogWidth(),
          child: TextField(
            controller: costCtrl,
            keyboardType:
            const TextInputType.numberWithOptions(decimal: true),
            decoration:
            const InputDecoration(labelText: 'Total Cost (₹)'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true) {
      final value = num.tryParse(costCtrl.text.trim()) ?? 0;
      setState(() => _saving = true);
      final res = await ProcurementApiService.updateTotalCost(
        procurementId: widget.procurementId,
        totalCost: value,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (res.success) {
        ToastHelper.showSuccess('Total cost updated');
        _fetchDetail();
      } else {
        ToastHelper.showError(res.message ?? 'Failed to update total cost');
      }
    }
  }

  Future<void> _generatePdf() async {
    if (!_canManage) return;
    setState(() => _saving = true);
    final res = await ProcurementApiService.generatePdf(widget.procurementId);
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      ToastHelper.showSuccess('PDF generated');
      _fetchDetail();
      print(res);
    } else {
      ToastHelper.showError(res.message ?? 'Failed to generate PDF');
    }
  }

  Future<void> _deletePdf(String pdfId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete PDF'),
        content: const Text('Are you sure you want to delete this PDF?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),

            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _saving = true);
    final res = await ProcurementApiService.deletePdf(
      procurementId: widget.procurementId,
      pdfId: pdfId,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) {
      ToastHelper.showSuccess('PDF deleted');
      _fetchDetail();
    } else {
      ToastHelper.showError(res.message ?? 'Failed to delete PDF');
      _fetchDetail();
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF3F4F6),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0.5,
          toolbarHeight: r.getAppBarHeight(),
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: const Color(0xFF111827),
                size: r.getIconSize(22)),
            onPressed: () => Navigator.pop(context, false),
          ),
          titleSpacing: 0,
          title: Text(
            _data != null
                ? 'Ref Id: ${_data!['refPdfId']?.toString().split('-pdf').first ?? ''}'
                : 'Procurement',
            style: TextStyle(
              fontSize: r.getFontSize(16),
              fontWeight: FontWeight.w800,
              color: const Color(0xFF111827),
            ),
          ),
          actions: [
            if (_canManage)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.only(right: r.getSpacing(8)),
                child: Row(
                  children: [
                    ElevatedButton(
                      onPressed: _saving ? null : _syncToAccounts,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: r.getSpacing(10),
                          vertical: r.getSpacing(6),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Send To Accounts Dept',
                        style: TextStyle(
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(width: r.getSpacing(6)),
                    ElevatedButton(
                      onPressed: _saving ? null : _syncToLogistics,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: r.getSpacing(10),
                          vertical: r.getSpacing(6),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Send To Logistics Dept',
                        style: TextStyle(
                          fontSize: r.getFontSize(11),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _data == null
            ? const Center(child: Text('No data'))
            : SingleChildScrollView(
          padding: r.getPagePadding(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildShopCard(r),
              SizedBox(height: r.getSpacing(10)),
              _buildDeliveryCard(r),
              SizedBox(height: r.getSpacing(10)),
              _buildItemsCard(r),
              SizedBox(height: r.getSpacing(16)),
              _buildPdfSection(r),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionShell(
      ResponsiveHelper r, {
        required IconData icon,
        required String title,
        required List<Widget> children,
        VoidCallback? onEdit,
      }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1.5,
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon,
                    color: const Color(0xFF2563EB),
                    size: r.getIconSize(18)),
                SizedBox(width: r.getSpacing(6)),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: r.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF111827),
                  ),
                ),
                const Spacer(),
                if (onEdit != null && _canManage)
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: Icon(Icons.edit,
                        size: r.getIconSize(14),
                        color: const Color(0xFF2563EB)),
                    label: Text(
                      'Edit',
                      style: TextStyle(
                        fontSize: r.getFontSize(11),
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: r.getSpacing(6)),
            const Divider(height: 1),
            SizedBox(height: r.getSpacing(6)),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildShopCard(ResponsiveHelper r) {
    final shop = _data?['shopDetails'] ?? {};
    return _buildSectionShell(
      r,
      icon: Icons.storefront_outlined,
      title: 'Shop Details',
      onEdit: _editShopDetails,
      children: [
        _infoRow(r, 'Shop Name', shop['shopName'] ?? '-'),
        _infoRow(r, 'Contact Person', shop['contactPerson'] ?? '-'),
        _infoRow(r, 'Phone', shop['phoneNumber'] ?? '-'),
        _infoRow(r, 'UPI Id', shop['upiId'] ?? '-'),
        _infoRow(r, 'Address', shop['address'] ?? '-'),
      ],
    );
  }

  Widget _buildDeliveryCard(ResponsiveHelper r) {
    final dl = _data?['deliveryLocationDetails'] ?? {};
    return _buildSectionShell(
      r,
      icon: Icons.local_shipping_outlined,
      title: 'Delivery Location',
      onEdit: _editDeliveryDetails,
      children: [
        _infoRow(r, 'Site Name', dl['siteName'] ?? '-'),
        _infoRow(r, 'Supervisor', dl['siteSupervisor'] ?? '-'),
        _infoRow(r, 'Phone', dl['phoneNumber'] ?? '-'),
        _infoRow(r, 'Address', dl['address'] ?? '-'),
      ],
    );
  }

  Widget _buildItemsCard(ResponsiveHelper r) {
    final items = (_data?['selectedUnits'] as List?) ?? [];
    return _buildSectionShell(
      r,
      icon: Icons.list_alt,
      title: 'Items List',
      onEdit: _editTotalCost,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    'Items',
                    style: TextStyle(
                      fontSize: r.getFontSize(12),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      'Total Cost ₹ $_totalCost',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: r.getFontSize(12),
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF16A34A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: r.getSpacing(4)),
            if (_canManage)
              Icon(Icons.edit,
                  size: r.getIconSize(14),
                  color: const Color(0xFF2563EB)),
          ],
        ),
        SizedBox(height: r.getSpacing(8)),
        if (items.isEmpty)
          Text(
            'No items added',
            style: TextStyle(
                fontSize: r.getFontSize(12), color: Colors.grey),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor:
              MaterialStateProperty.all(const Color(0xFFF9FAFB)),
              columnSpacing: r.getSpacing(24),
              columns: [
                DataColumn(
                    label: Text(
                      'Item Name',
                      style: TextStyle(
                          fontSize: r.getFontSize(12),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6B7280)),
                    )),
                DataColumn(
                    label: Text(
                      'Quantity',
                      style: TextStyle(
                          fontSize: r.getFontSize(12),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6B7280)),
                    )),
                DataColumn(
                    label: Text(
                      'Unit',
                      style: TextStyle(
                          fontSize: r.getFontSize(12),
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF6B7280)),
                    )),
              ],
              rows: items.map((i) {
                return DataRow(
                  cells: [
                    DataCell(Text(
                      i['subItemName']?.toString() ?? '',
                      style: TextStyle(fontSize: r.getFontSize(12)),
                    )),
                    DataCell(Text(
                      '${i['quantity'] ?? 0}',
                      style: TextStyle(fontSize: r.getFontSize(12)),
                    )),
                    DataCell(Text(
                      i['unit']?.toString() ?? '',
                      style: TextStyle(fontSize: r.getFontSize(12)),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildPdfSection(ResponsiveHelper r) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1.5,
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row only
            Row(
              children: [
                Icon(Icons.picture_as_pdf,
                    color: const Color(0xFF2563EB),
                    size: r.getIconSize(18)),
                SizedBox(width: r.getSpacing(6)),
                Expanded(
                  child: Text(
                    'Export Procurement Material',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(8)),
            // Button below title, left aligned
            if (_canManage)
              Align(
                alignment: Alignment.centerLeft,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _generatePdf,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: r.getSpacing(12),
                      vertical: r.getSpacing(6),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: Icon(Icons.picture_as_pdf,
                      size: r.getIconSize(16)),
                  label: Text(
                    'Generate PDF',
                    style: TextStyle(
                      fontSize: r.getFontSize(11),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            SizedBox(height: r.getSpacing(8)),
            // ... keep the rest of the PDF list / empty state as you already have
            if (_pdfs.isEmpty)
              SizedBox(
                height: r.safeHeight * 0.2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.insert_drive_file_outlined,
                        size: r.getIconSize(40),
                        color: const Color(0xFF9CA3AF)),
                    SizedBox(height: r.getSpacing(6)),
                    Text(
                      'No PDF Found',
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF4B5563),
                      ),
                    ),
                    SizedBox(height: r.getSpacing(2)),
                    Text(
                      'No PDF generated',
                      style: TextStyle(
                        fontSize: r.getFontSize(11),
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              )
            else
              Column(

                children: _pdfs.map<Widget>((pdf) {
                  final name =
                      pdf['fileName']?.toString() ?? 'Procurement PDF';
                  final url = pdf['url']?.toString() ?? '';
                  final id = pdf['_id']?.toString() ?? '';

                  return Card(
                    margin: EdgeInsets.only(bottom: r.getSpacing(8)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.getSpacing(10),
                        vertical: r.getSpacing(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.picture_as_pdf,
                              color: Colors.red,
                              size: r.getIconSize(20)),
                          SizedBox(width: r.getSpacing(8)),
                          Expanded(
                            child: Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: r.getFontSize(12),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Open',
                            icon: Icon(Icons.open_in_new,
                                size: r.getIconSize(18),
                                color: const Color(0xFF2563EB)),
                            onPressed: url.isEmpty
                                ? null
                                : () async {
                              _openPdf(url);
                            },
                          ),
                          IconButton(
                            tooltip: 'Download',
                            icon: Icon(Icons.download,
                                size: r.getIconSize(18),
                                color: const Color(0xFF16A34A)),
                            onPressed: url.isEmpty
                                ? null
                                : () async {
                              _downloadPdf(url);
                            },
                          ),
                          if (_canManage)
                            IconButton(
                              tooltip: 'Delete',
                              icon: Icon(Icons.delete_outline,
                                  size: r.getIconSize(18),
                                  color: const Color(0xFFDC2626)),
                              onPressed: () => _deletePdf(id),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPdf(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ToastHelper.showError('Cannot open PDF');
    }
  }

  Future<void> _downloadPdf(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      ToastHelper.showSuccess('Opening PDF for download');
    } else {
      ToastHelper.showError('Cannot download PDF');
    }
  }

  Widget _infoRow(ResponsiveHelper r, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: r.getSpacing(2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: r.isMobile ? 110 : 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: r.getFontSize(11),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: const Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
