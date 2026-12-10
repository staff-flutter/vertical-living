import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../services/accounting/bills_service.dart';
import '../../../services/core/api_service_auth.dart';
import '../../../services/work/work_schedule_apis.dart';
import '../../../theme/app_colors.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/toast_helper.dart';

// ======================= DETAILS PAGE =======================

class BillDetailsPage extends StatefulWidget {
  final String billId;
  const BillDetailsPage({super.key, required this.billId});

  @override
  State<BillDetailsPage> createState() => _BillDetailsPageState();
}

class _BillDetailsPageState extends State<BillDetailsPage> {
  // ── State ──────────────────────────────────────────────────────────────────
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  bool _loadingProjects = false;

  Map<String, dynamic>? _billData;

  // ── Controllers ────────────────────────────────────────────────────────────
  final _vendorCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();

  // ── Edit state ─────────────────────────────────────────────────────────────
  DateTime? _billDate;
  DateTime? _dueDate;
  String? _paymentType;
  double _discountPercent = 0;
  double _taxPercent = 0;
  List<Map<String, dynamic>> _items = [];
  List<File> _selectedFiles = [];
  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;

  // ── Computed ───────────────────────────────────────────────────────────────
  double _subTotal = 0;
  double _grandTotal = 0;
  double _discountAmt = 0;
  double _taxAmt = 0;

  // ── Constants ──────────────────────────────────────────────────────────────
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

  static const List<String> _paymentTypes = [
    'cash on carry',
    'credit based',
    'pay advanced, balance later',
    'post-inspection payment',
  ];

  final ApiService _apiService = ApiService();

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _fetchBill();
  }

  @override
  void dispose() {
    _vendorCtrl.dispose();
    _amountCtrl.dispose();
    _notesCtrl.dispose();
    _subjectCtrl.dispose();
    super.dispose();
  }

  // ── Data ───────────────────────────────────────────────────────────────────

  Future<void> _fetchBill() async {
    setState(() => _loading = true);
    try {
      final res = await BillsService.getSingleBill(id: widget.billId);
      if (res.success && res.data != null) {
        _billData = res.data;
        _populateFields();
      } else {
        _showSnack(res.message, isError: true);
      }
    } catch (e) {
      _showSnack(e.toString(), isError: true);
    } finally {
      setState(() => _loading = false);
    }
  }

  void _populateFields() {
    if (_billData == null) return;
    _vendorCtrl.text = _billData!['vendorName'] ?? '';
    _amountCtrl.text = (_billData!['advancedAmount'] ?? 0).toString();
    _notesCtrl.text = _billData!['notes'] ?? '';
    _subjectCtrl.text = _billData!['subject'] ?? '';

    _billDate = DateTime.tryParse(_billData!['billDate'] ?? '');
    _dueDate = DateTime.tryParse(_billData!['dueDate'] ?? '');
    _paymentType = _billData!['paymentType'];
    _selectedProjectId = _billData!['projectId']?.toString();

    _discountPercent =
        double.tryParse(_billData!['discountPercentage'].toString()) ?? 0;
    _taxPercent = double.tryParse(_billData!['taxPercentage'].toString()) ?? 0;
    _items = List<Map<String, dynamic>>.from(_billData!['items'] ?? []);
    _calculateSummary();
  }

  Future<void> _loadProjects() async {
    if (_billData == null) return;
    setState(() => _loadingProjects = true);
    try {
      final res = await _apiService.getAllProjects(
        orgId: _billData!['organizationId'],
      );
      if (res.success && res.data != null) {
        setState(() => _projects = List<Map<String, dynamic>>.from(res.data!));
      }
    } catch (_) {
    } finally {
      setState(() => _loadingProjects = false);
    }
  }

  void _calculateSummary() {
    _subTotal = 0;
    for (var item in _items) {
      final q = double.tryParse(item['quantity'].toString()) ?? 0;
      final r = double.tryParse(item['rate'].toString()) ?? 0;
      item['totalCost'] = q * r;
      _subTotal += item['totalCost'];
    }
    _discountAmt = (_subTotal * _discountPercent) / 100;
    final afterDisc = _subTotal - _discountAmt;
    _taxAmt = (afterDisc * _taxPercent) / 100;
    _grandTotal = afterDisc + _taxAmt;
    setState(() {});
  }

  // ── Actions ────────────────────────────────────────────────────────────────

  Future<void> _saveBill() async {
    setState(() => _saving = true);
    try {
      final payload = {
        'vendorId': _billData!['vendorId'],
        'vendorName': _vendorCtrl.text,
        'billNumber': _billData!['billNumber'],
        'billDate': _billDate?.toIso8601String().split('T')[0],
        'dueDate': _dueDate?.toIso8601String().split('T')[0],
        'advancedAmount': double.tryParse(_amountCtrl.text) ?? 0,
        'notes': _notesCtrl.text,
        'paymentType': _paymentType,
        'subject': _subjectCtrl.text,
        'projectId': _selectedProjectId,
        'items': _items.map((i) {
          final item = <String, dynamic>{
            'itemName': i['itemName'],
            'quantity': double.tryParse(i['quantity'].toString()) ?? 0,
            'rate': double.tryParse(i['rate'].toString()) ?? 0,
            'unit': i['unit'] ?? 'nos',
            'totalCost': double.tryParse(i['totalCost'].toString()) ?? 0,
          };
          if (i['_id'] != null) item['_id'] = i['_id'];
          return item;
        }).toList(),
        'totalAmount': _subTotal,
        'discountPercentage': _discountPercent,
        'discountAmount': _discountAmt,
        'taxPercentage': _taxPercent,
        'taxAmount': _taxAmt,
        'grandTotal': _grandTotal,
        'organizationId': _billData!['organizationId'],
      };

      final res = await BillsService.updateBill(
        id: widget.billId,
        updateData: payload,
      );
      if (res.success) {
        setState(() {
          _editing = false;
          _billData = res.data;
          _populateFields();
        });
        _showSnack('Bill updated successfully');
      } else {
        _showSnack(res.message, isError: true);
      }
    } catch (e) {
      _showSnack('Update failed: $e', isError: true);
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _syncToPayments() async {
    setState(() => _saving = true);
    try {
      final res = await BillsService.syncToPayments(billId: widget.billId);
      if (res.success) {
        _showSnack('Synced to Payments');
        await _fetchBill();
      } else {
        _showSnack(res.message, isError: true);
      }
    } catch (e) {
      _showSnack('Sync failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _uploadFile() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null) {
      setState(() {
        _selectedFiles = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  Future<void> _confirmUpload() async {
    if (_selectedFiles.isEmpty) return;
    setState(() => _saving = true);
    try {
      await BillsService.uploadImages(id: widget.billId, files: _selectedFiles);
      setState(() => _selectedFiles.clear());
      await _fetchBill();
      _showSnack('Images uploaded successfully');
    } catch (e) {
      _showSnack('Upload failed: $e', isError: true);
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _deleteImage(String imageId) async {
    try {
      final res = await BillsService.deleteImage(
        id: widget.billId,
        imageId: imageId,
      );
      if (res.success) _fetchBill();
    } catch (_) {}
  }

  Future<void> _viewPdf(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showSnack('Cannot open PDF', isError: true);
      }
    } catch (e) {
      _showSnack('Failed to open PDF: $e', isError: true);
    }
  }

  void _downloadPdf(String? url, String? filename) async {
    try {
      _showSnack('Getting download URL...');
      final uri = Uri.parse(url!);
      final key = uri.pathSegments.last;
      final downloadResponse = await WorkScheduleService.getDownloadUrl(key);
      if (!downloadResponse.success) {
        _showSnack('Failed to get download URL', isError: true);
        return;
      }
      final downloadUrl = downloadResponse.data?['url'] ?? url;
      final dio = ApiService.externalDio;
      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
        // if (!await dir.exists()) dir = await getExternalStorageDirectory();
        if (!await dir.exists()) dir = await getApplicationDocumentsDirectory();
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
      final filePath = '${dir!.path}/$filename';
      await dio.download(downloadUrl, filePath);
      _showSnack('PDF downloaded successfully');
      await OpenFilex.open(filePath);
    } catch (e) {
      _showSnack('Failed to download PDF', isError: true);
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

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

  Future<void> _pickDate(bool isBillDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isBillDate ? _billDate : _dueDate) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isBillDate ? _billDate = picked : _dueDate = picked);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(responsive),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Created-from-order badge
                  if (_billData?['createdFromOrder'] == true) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.purple.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.purple.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.link_rounded,
                            color: Colors.purple.shade600,
                            size: 14,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Created From Ordered Material',
                            style: TextStyle(
                              color: Colors.purple.shade700,
                              fontSize: responsive.getFontSize(12),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  _buildVendorSection(responsive),
                  const SizedBox(height: 14),
                  _buildDatesAndPaymentSection(responsive),
                  const SizedBox(height: 14),
                  _buildRemarksSection(responsive),
                  const SizedBox(height: 14),
                  _buildItemsSection(responsive),
                  const SizedBox(height: 14),
                  _buildDiscountTaxSection(responsive),
                  const SizedBox(height: 14),
                  _buildSummarySection(responsive),
                  const SizedBox(height: 14),
                  _buildImagesSection(responsive),
                  const SizedBox(height: 14),
                  _buildPdfSection(responsive),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper responsive) => AppBar(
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
        Icons.arrow_back_ios_new,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.pop(context, true),
    ),
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'View Bill',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          _billData?['billNumber'] != null
              ? 'Bill #${_billData!['billNumber']}'
              : 'Bill details',
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    ),
    actions: [
      if (!_loading && _billData != null) ...[
        // Sync button
        Padding(
          padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _billData!['isSyncWithPaymentsSection'] == true
                  ? null
                  : AppColors.gradient,
              color: _billData!['isSyncWithPaymentsSection'] == true
                  ? AppColors.bgItem
                  : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton(
              onPressed:
                  (_billData!['isSyncWithPaymentsSection'] == true || _saving)
                  ? null
                  : _syncToPayments,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                _billData!['isSyncWithPaymentsSection'] == true
                    ? 'Synced'
                    : 'Send To Payments',
                style: TextStyle(
                  color: _billData!['isSyncWithPaymentsSection'] == true
                      ? AppColors.textMuted
                      : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
        // Edit / Save button
        Padding(
          padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _saving ? null : AppColors.gradient,
              color: _saving ? AppColors.bgItem : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ElevatedButton.icon(
              onPressed: _saving
                  ? null
                  : () {
                      if (_editing) {
                        _saveBill();
                      } else {
                        setState(() => _editing = true);
                        _loadProjects();
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: _saving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Icon(
                      _editing ? Icons.save_rounded : Icons.edit_rounded,
                      size: 14,
                      color: _saving ? AppColors.textMuted : Colors.white,
                    ),
              label: Text(
                _editing ? 'Save' : 'Edit',
                style: TextStyle(
                  color: _saving ? AppColors.textMuted : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );

  // ── Section: Vendor ───────────────────────────────────────────────────────

  Widget _buildVendorSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.store_outlined,
      title: 'Vendor Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  label: 'Vendor Name',
                  responsive: responsive,
                  child: TextFormField(
                    controller: _vendorCtrl,
                    enabled: false, // vendor not editable on details
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    decoration: _inputDecoration(
                      'Vendor Name',
                      responsive,
                      enabled: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _labeledField(
                  label: 'Bill Number',
                  responsive: responsive,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          blendMode: BlendMode.srcIn,
                          child: const Icon(
                            Icons.tag_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _billData?['billNumber'] ?? '-',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(13),
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Section: Dates + Project + Payment ────────────────────────────────────

  Widget _buildDatesAndPaymentSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.calendar_today_outlined,
      title: 'Bill Details',
      child: Column(
        children: [
          // Dates row
          Row(
            children: [
              Expanded(
                child: _datePicker(
                  label: 'Bill Date',
                  date: _billDate,
                  onTap: _editing ? () => _pickDate(true) : null,
                  responsive: responsive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _datePicker(
                  label: 'Due Date',
                  date: _dueDate,
                  onTap: _editing ? () => _pickDate(false) : null,
                  responsive: responsive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Project + Payment row
          Row(
            children: [
              // Project
              Expanded(
                child: _labeledField(
                  label: 'Project',
                  responsive: responsive,
                  child: _editing
                      ? (_loadingProjects
                            ? const LinearProgressIndicator(
                                color: AppColors.accentBlue,
                                backgroundColor: AppColors.bgItem,
                              )
                            : _dropdownContainer(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String?>(
                                    value:
                                        _projects.any(
                                          (p) => p['_id'] == _selectedProjectId,
                                        )
                                        ? _selectedProjectId
                                        : null,
                                    isExpanded: true,
                                    dropdownColor: AppColors.bgSurface,
                                    hint: Text(
                                      'Select Project',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: responsive.getFontSize(13),
                                      ),
                                    ),
                                    style: TextStyle(
                                      fontSize: responsive.getFontSize(13),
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
                                          'Select Project',
                                          style: TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: responsive.getFontSize(
                                              13,
                                            ),
                                          ),
                                        ),
                                      ),
                                      ..._projects.map(
                                        (p) => DropdownMenuItem<String?>(
                                          value: p['_id']?.toString(),
                                          child: Text(
                                            p['projectName'] ??
                                                p['name'] ??
                                                'Unknown',
                                            style: TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: responsive.getFontSize(
                                                13,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _selectedProjectId = v),
                                  ),
                                ),
                              ))
                      : _readonlyChip(
                          _billData?['projectName'] is Map
                              ? (_billData!['projectName']['projectName'] ??
                                    'No Project')
                              : (_billData?['projectName'] ?? 'No Project'),
                          responsive,
                          icon: Icons.folder_outlined,
                        ),
                ),
              ),
              const SizedBox(width: 12),

              // Payment type
              Expanded(
                child: _labeledField(
                  label: 'Payment Type',
                  responsive: responsive,
                  child: _editing
                      ? _dropdownContainer(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value:
                                  (_paymentType != null &&
                                      _paymentTypes.contains(_paymentType))
                                  ? _paymentType
                                  : null,
                              isExpanded: true,
                              dropdownColor: AppColors.bgSurface,
                              hint: Text(
                                'Select Payment Type',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: responsive.getFontSize(13),
                                ),
                              ),
                              style: TextStyle(
                                fontSize: responsive.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.accentBlue,
                                size: 20,
                              ),
                              items: _paymentTypes
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _paymentType = v),
                            ),
                          ),
                        )
                      : _readonlyChip(
                          _paymentType ?? 'Not set',
                          responsive,
                          icon: Icons.payment_outlined,
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Advanced amount
          _labeledField(
            label: 'Advanced Amount',
            responsive: responsive,
            child: TextFormField(
              controller: _amountCtrl,
              enabled: _editing,
              keyboardType: TextInputType.number,
              style: TextStyle(
                fontSize: responsive.getFontSize(13),
                color: AppColors.textPrimary,
              ),
              decoration: _inputDecoration('0', responsive, enabled: _editing),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Remarks / Subject ────────────────────────────────────────────

  Widget _buildRemarksSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.notes_rounded,
      title: 'Remarks & Subject',
      child: Column(
        children: [
          _labeledField(
            label: 'Subject / Remarks',
            responsive: responsive,
            child: TextFormField(
              controller: _subjectCtrl,
              enabled: _editing,
              maxLines: 2,
              minLines: 1,
              style: TextStyle(
                fontSize: responsive.getFontSize(13),
                color: AppColors.textPrimary,
              ),
              decoration: _inputDecoration(
                'Add subject / remarks...',
                responsive,
                enabled: _editing,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: 'Notes for Vendor',
            responsive: responsive,
            child: TextFormField(
              controller: _notesCtrl,
              enabled: _editing,
              maxLines: 3,
              minLines: 1,
              style: TextStyle(
                fontSize: responsive.getFontSize(13),
                color: AppColors.textPrimary,
              ),
              decoration: _inputDecoration(
                'Add notes for vendor...',
                responsive,
                enabled: _editing,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Items ────────────────────────────────────────────────────────

  Widget _buildItemsSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.list_alt_rounded,
      title: 'Items',
      trailing: _editing
          ? GestureDetector(
              onTap: () {
                setState(() {
                  _items.add({
                    'itemName': '',
                    'quantity': 1.0,
                    'rate': 0.0,
                    'totalCost': 0.0,
                    'unit': 'nos',
                  });
                });
              },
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
                        fontSize: responsive.getFontSize(12),
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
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
                      'No items found.',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(13),
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                // Table header — view mode only
                if (!_editing) ...[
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
                          width: 22,
                          child: Text('#', style: _headerStyle(responsive)),
                        ),
                        Expanded(
                          flex: 3,
                          child: Text(
                            'Item Name',
                            style: _headerStyle(responsive),
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 40,
                          child: Text('Unit', style: _headerStyle(responsive)),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 36,
                          child: Text(
                            'Qty',
                            style: _headerStyle(responsive),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 52,
                          child: Text(
                            'Rate',
                            style: _headerStyle(responsive),
                            textAlign: TextAlign.right,
                          ),
                        ),
                        const SizedBox(width: 6),
                        SizedBox(
                          width: 64,
                          child: Text(
                            'Total',
                            style: _headerStyle(responsive),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ] else ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 13,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${_items.length} item${_items.length == 1 ? '' : 's'} — tap fields to edit',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                ...List.generate(_items.length, (i) => _itemRow(i, responsive)),
                // Subtotal row
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.bgItem,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Subtotal:',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(13),
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecond,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ShaderMask(
                        shaderCallback: (b) =>
                            AppColors.gradient.createShader(b),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          '₹${_subTotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(14),
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _itemRow(int index, ResponsiveHelper responsive) {
    final item = _items[index];

    // ── EDIT MODE: spacious card layout ──────────────────────────────────────
    if (_editing) {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentBlue.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Header: item number + delete ──────────────────────────────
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
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsive.getFontSize(11),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    item['itemName']?.toString().isNotEmpty == true
                        ? item['itemName']
                        : 'New Item',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecond,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() {
                      _items.removeAt(index);
                      _calculateSummary();
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.delete_outline_rounded,
                            size: 14,
                            color: Colors.red.shade500,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Remove',
                            style: TextStyle(
                              fontSize: responsive.getFontSize(11),
                              color: Colors.red.shade500,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Body: fields ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Item Name (full width)
                  _editFieldLabel('Item Name', responsive),
                  const SizedBox(height: 5),
                  TextFormField(
                    initialValue: item['itemName'],
                    onChanged: (v) => setState(() => item['itemName'] = v),
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      color: AppColors.textPrimary,
                    ),
                    decoration: _inputDecoration('Enter item name', responsive),
                  ),
                  const SizedBox(height: 10),

                  // Unit + Quantity row
                  Row(
                    children: [
                      // Unit
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _editFieldLabel('Unit', responsive),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.bgCard,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.borderColor.withOpacity(0.2),
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: item['unit'] ?? 'nos',
                                  isExpanded: true,
                                  dropdownColor: AppColors.bgSurface,
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(13),
                                    color: AppColors.textPrimary,
                                  ),
                                  icon: const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: AppColors.accentBlue,
                                    size: 18,
                                  ),
                                  items: _unitOptions
                                      .map(
                                        (u) => DropdownMenuItem(
                                          value: u,
                                          child: Text(
                                            u,
                                            style: TextStyle(
                                              fontSize: responsive.getFontSize(
                                                13,
                                              ),
                                            ),
                                          ),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) =>
                                      setState(() => item['unit'] = v),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Quantity
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _editFieldLabel('Quantity', responsive),
                            const SizedBox(height: 5),
                            TextFormField(
                              initialValue: item['quantity'].toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) {
                                item['quantity'] = double.tryParse(v) ?? 0;
                                _calculateSummary();
                              },
                              style: TextStyle(
                                fontSize: responsive.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDecoration('0', responsive),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Rate + Total row
                  Row(
                    children: [
                      // Rate
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _editFieldLabel('Rate (₹)', responsive),
                            const SizedBox(height: 5),
                            TextFormField(
                              initialValue: item['rate'].toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) {
                                item['rate'] = double.tryParse(v) ?? 0;
                                _calculateSummary();
                              },
                              style: TextStyle(
                                fontSize: responsive.getFontSize(13),
                                color: AppColors.textPrimary,
                              ),
                              decoration: _inputDecoration('0.00', responsive),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Total (read-only calculated)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _editFieldLabel('Total (₹)', responsive),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentBlue.withOpacity(0.07),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.accentBlue.withOpacity(0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  ShaderMask(
                                    shaderCallback: (b) =>
                                        AppColors.gradient.createShader(b),
                                    blendMode: BlendMode.srcIn,
                                    child: Text(
                                      '₹${(item['totalCost'] ?? 0).toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: responsive.getFontSize(13),
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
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
                ],
              ),
            ),
          ],
        ),
      );
    }

    // ── VIEW MODE: compact table row ──────────────────────────────────────
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 22,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              item['itemName'] ?? '',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 40,
            child: Text(
              item['unit'] ?? 'nos',
              style: TextStyle(
                fontSize: responsive.getFontSize(11),
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 36,
            child: Text(
              item['quantity'].toString(),
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 52,
            child: Text(
              '₹${item['rate']}',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textSecond,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 64,
            child: Text(
              '₹${(item['totalCost'] ?? 0).toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                fontWeight: FontWeight.w700,
                color: AppColors.accentBlue,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _editFieldLabel(String label, ResponsiveHelper responsive) {
    return Text(
      label,
      style: TextStyle(
        fontSize: responsive.getFontSize(11),
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
      ),
    );
  }

  // ── Section: Discount & Tax ───────────────────────────────────────────────

  Widget _buildDiscountTaxSection(ResponsiveHelper responsive) {
    return _card(
      responsive: responsive,
      icon: Icons.percent_rounded,
      title: 'Discount & Tax',
      child: Row(
        children: [
          Expanded(
            child: _labeledField(
              label: 'Discount (%)',
              responsive: responsive,
              child: TextFormField(
                initialValue: _discountPercent.toString(),
                enabled: _editing,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDecoration(
                  '0',
                  responsive,
                  enabled: _editing,
                ),
                onChanged: (v) {
                  _discountPercent = double.tryParse(v) ?? 0;
                  _calculateSummary();
                },
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _labeledField(
              label: 'Tax (%)',
              responsive: responsive,
              child: TextFormField(
                initialValue: _taxPercent.toString(),
                enabled: _editing,
                keyboardType: TextInputType.number,
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  color: AppColors.textPrimary,
                ),
                decoration: _inputDecoration(
                  '0',
                  responsive,
                  enabled: _editing,
                ),
                onChanged: (v) {
                  _taxPercent = double.tryParse(v) ?? 0;
                  _calculateSummary();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Summary ──────────────────────────────────────────────────────

  Widget _buildSummarySection(ResponsiveHelper responsive) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
            child: Row(
              children: [
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  blendMode: BlendMode.srcIn,
                  child: const Icon(
                    Icons.summarize_outlined,
                    color: Colors.white,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Bill Summary',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                _summaryRow(
                  'Subtotal:',
                  '₹${_subTotal.toStringAsFixed(2)}',
                  responsive,
                ),
                if (_discountPercent > 0)
                  _summaryRow(
                    'Discount (${_discountPercent.toStringAsFixed(1)}%):',
                    '-₹${_discountAmt.toStringAsFixed(2)}',
                    responsive,
                    valueColor: Colors.green,
                  ),
                if (_taxPercent > 0)
                  _summaryRow(
                    'Tax (${_taxPercent.toStringAsFixed(1)}%):',
                    '₹${_taxAmt.toStringAsFixed(2)}',
                    responsive,
                  ),
                _summaryRow(
                  'Advanced Amount (Paid):',
                  '₹${_amountCtrl.text}',
                  responsive,
                  valueColor: Colors.green,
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
                          fontSize: responsive.getFontSize(15),
                        ),
                      ),
                      Text(
                        '₹${_grandTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: responsive.getFontSize(18),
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

  Widget _summaryRow(
    String label,
    String value,
    ResponsiveHelper responsive, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: responsive.getFontSize(13),
              color: AppColors.textSecond,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: responsive.getFontSize(13),
              fontWeight: FontWeight.w600,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ── Section: Images ───────────────────────────────────────────────────────

  Widget _buildImagesSection(ResponsiveHelper responsive) {
    final images = (_billData!['images'] as List?) ?? [];
    return _card(
      responsive: responsive,
      icon: Icons.cloud_upload_outlined,
      title: 'Hot Copy of Bill',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Upload controls
          if (_editing) ...[
            Row(
              children: [
                GestureDetector(
                  onTap: _uploadFile,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.accentBlue),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: AppColors.accentBlue,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Select Images',
                          style: TextStyle(
                            color: AppColors.accentBlue,
                            fontSize: responsive.getFontSize(12),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_selectedFiles.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _confirmUpload,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Upload',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsive.getFontSize(12),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
          ],

          // Upload zone
          if (_editing && _selectedFiles.isEmpty)
            GestureDetector(
              onTap: _uploadFile,
              child: Container(
                height: 90,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.accentBlue.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.cloud_upload_outlined,
                      color: AppColors.textMuted,
                      size: 28,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Click to select images',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: responsive.getFontSize(12),
                      ),
                    ),
                    Text(
                      'JPG, PNG, PDF',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: responsive.getFontSize(10),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Selected files preview
          if (_selectedFiles.isNotEmpty) ...[
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedFiles.length,
                itemBuilder: (_, idx) => Stack(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _selectedFiles[idx],
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 12,
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedFiles.removeAt(idx)),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Uploaded images
          if (images.isNotEmpty) ...[
            Text(
              'Uploaded Images:',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: AppColors.textSecond,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                itemBuilder: (_, idx) {
                  final img = images[idx];
                  return Stack(
                    children: [
                      GestureDetector(
                        onTap: () => _viewImageGallery(images, idx),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              img['url'] ?? '',
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 100,
                                height: 100,
                                color: AppColors.bgItem,
                                child: const Icon(
                                  Icons.broken_image,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_editing)
                        Positioned(
                          top: 4,
                          right: 12,
                          child: GestureDetector(
                            onTap: () => _deleteImage(img['_id']),
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 12,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ] else if (!_editing)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No images uploaded',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _viewImageGallery(List images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text(
              '${initialIndex + 1} of ${images.length}',
              style: const TextStyle(color: Colors.white),
            ),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: images.length,
            itemBuilder: (_, idx) => InteractiveViewer(
              child: Center(
                child: Image.network(
                  images[idx]['url'] ?? '',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.error, color: Colors.white, size: 64),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Section: PDF ──────────────────────────────────────────────────────────

  Widget _buildPdfSection(ResponsiveHelper responsive) {
    final pdfData = _billData!['pdfData'] as Map<String, dynamic>?;
    return _card(
      responsive: responsive,
      icon: Icons.picture_as_pdf_outlined,
      title: 'Invoice PDF',
      child: pdfData != null
          ? Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf,
                      color: Colors.red.shade500,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pdfData['originalName'] ?? 'Bill PDF',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: responsive.getFontSize(13),
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pdfData['uploadedAt'] != null
                              ? 'Uploaded: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(pdfData['uploadedAt']))}'
                              : 'Invoice PDF is ready',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: responsive.getFontSize(11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _viewPdf(pdfData['url']),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.accentBlue),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'View',
                        style: TextStyle(
                          color: AppColors.accentBlue,
                          fontSize: responsive.getFontSize(11),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () =>
                        _downloadPdf(pdfData['url'], pdfData['originalName']),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Download',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: responsive.getFontSize(11),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No PDF document available',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: responsive.getFontSize(13),
                  ),
                ),
              ),
            ),
    );
  }

  // ── Shared helpers ────────────────────────────────────────────────────────

  TextStyle _headerStyle(ResponsiveHelper responsive) => TextStyle(
    fontSize: responsive.getFontSize(11),
    fontWeight: FontWeight.w700,
    color: AppColors.textSecond,
  );

  Widget _card({
    required ResponsiveHelper responsive,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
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
                    fontSize: responsive.getFontSize(14),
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

  Widget _labeledField({
    required String label,
    required ResponsiveHelper responsive,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: responsive.getFontSize(12),
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }

  Widget _datePicker({
    required String label,
    required DateTime? date,
    required VoidCallback? onTap,
    required ResponsiveHelper responsive,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: onTap != null ? AppColors.bgCard : AppColors.bgItem,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.event_rounded,
              size: 16,
              color: onTap != null ? AppColors.accentBlue : AppColors.textMuted,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(10),
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  date != null
                      ? DateFormat('dd-MM-yyyy').format(date)
                      : 'Not set',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(13),
                    fontWeight: FontWeight.w600,
                    color: date != null
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: child,
    );
  }

  Widget _readonlyChip(
    String value,
    ResponsiveHelper responsive, {
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.textMuted),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: responsive.getFontSize(13),
                color: AppColors.textSecond,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(
    String hint,
    ResponsiveHelper responsive, {
    bool enabled = true,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: responsive.getFontSize(13),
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
    );
  }

  InputDecoration _compactInputDec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 11, color: AppColors.textMuted),
      isDense: true,
      filled: true,
      fillColor: AppColors.bgSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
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
  }
}
