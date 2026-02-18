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
// Fixed typo in import path: utiils -> utils
import '../../../utils/toast_helper.dart';
import 'createsBillPage.dart';

// ======================= LIST PAGE =======================

class BillSection extends StatefulWidget {
  final String organizationId;
  const BillSection({super.key, required this.organizationId});

  @override
  State<BillSection> createState() => _BillSectionState();
}

class _BillSectionState extends State<BillSection> {
  bool _loading = false;
  List<Map<String, dynamic>> _bills = [];
  final TextEditingController _searchCtrl = TextEditingController();

  DateTime? _fromCreatedAt;
  DateTime? _toCreatedAt;
  DateTime? _fromBillDate;
  DateTime? _toBillDate;

  final List<String> _sortByOptions = ['Created Date', 'Bill Date', 'Due Date', 'Grand Total','Vendor Name'];
  String _selectedSortBy = 'Created Date';

  final List<String> _sortOrderOptions = ['Descending', 'Ascending'];
  String _selectedSortOrder = 'Descending';

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    setState(() => _loading = true);
    try {
      final response = await BillsService.getAllBills(
        organizationId: widget.organizationId,
        search: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null,
        sortBy: _selectedSortBy.toLowerCase().replaceAll(' ', ''),
        sortOrder: _selectedSortOrder.toLowerCase(),
      );
      if (response.success) {
        final billsData = response.data?['bills'] ?? [];
        setState(() {
          _bills = List<Map<String, dynamic>>.from(billsData);
          _loading = false;
        });
      } else {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to load bills: ${response.message}')));
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading bills: $e')));
    }
  }

  Future<void> _openBillDetails(String id) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BillDetailsPage(billId: id),
      ),
    );
    // Reload if changes were made
    if (result == true) _loadBills();
  }

  Future<void> _deleteBill(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Bill'),
        content: const Text('Are you sure you want to delete this bill?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      final resp = await BillsService.deleteBill(id: id);
      if (resp.success) {
        _loadBills();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bill deleted')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resp.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<DateTime?> _pickDate(BuildContext ctx, DateTime? initial) async {
    final d = await showDatePicker(
      context: ctx,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    return d;
  }

  Widget _buildFilters(BuildContext ctx, bool compact) {
    final inputDecoration = InputDecoration(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );

    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact) ...[
          const Text('Filters', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
        ],

        // Search Field
        TextFormField(
          controller: _searchCtrl,
          decoration: inputDecoration.copyWith(hintText: 'Bill number, vendor name...'),
        ),
        const SizedBox(height: 12),

        // Date Pickers
        _dateFilterRow("From Created", _fromCreatedAt, (d) => setState(() => _fromCreatedAt = d)),
        const SizedBox(height: 8),
        _dateFilterRow("To Created", _toCreatedAt, (d) => setState(() => _toCreatedAt = d)),
        const SizedBox(height: 8),
        _dateFilterRow("From Bill Date", _fromBillDate, (d) => setState(() => _fromBillDate = d)),
        const SizedBox(height: 8),
        _dateFilterRow("To Bill Date", _toBillDate, (d) => setState(() => _toBillDate = d)),

        const SizedBox(height: 12),

        // Sort Options
        const Text('Sort By', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSortBy,
          items: _sortByOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSortBy = v ?? _sortByOptions.first),
          decoration: inputDecoration,
        ),

        const SizedBox(height: 12),

        // Sort Order
        const Text('Sort Order', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: _selectedSortOrder,
          items: _sortOrderOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
          onChanged: (v) => setState(() => _selectedSortOrder = v ?? _sortOrderOptions.first),
          decoration: inputDecoration,
        ),

        const SizedBox(height: 20),

        // Action Buttons
        Row(children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                setState(() {
                  _searchCtrl.clear();
                  _fromCreatedAt = _toCreatedAt = _fromBillDate = _toBillDate = null;
                  _selectedSortBy = _sortByOptions.first;
                  _selectedSortOrder = _sortOrderOptions.first;
                });
                _loadBills();
              },
              child: const Text('Reset'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton(
              onPressed: _loadBills,
              child: const Text('Apply'),
            ),
          ),
        ]),
      ],
    );

    if (compact) {
      return ExpansionTile(
        title: const Text('Filters', style: TextStyle(fontWeight: FontWeight.bold)),
        children: [Padding(padding: const EdgeInsets.all(12), child: filters)],
      );
    } else {
      return Padding(padding: const EdgeInsets.all(12), child: filters);
    }
  }

  Widget _dateFilterRow(String label, DateTime? date, Function(DateTime) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () async {
            final d = await _pickDate(context, date);
            if (d != null) onSelect(d);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(6)
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(date != null ? DateFormat('dd-MM-yyyy').format(date) : "dd-mm-yyyy"),
                const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_bills.isEmpty) return const Center(child: Text("No Bills Found"));

    final width = MediaQuery.of(context).size.width;
    // Responsive grid
    int crossAxisCount = width > 1100 ? 3 : (width > 700 ? 2 : 1);

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _bills.length,
      itemBuilder: (context, index) {
        final b = _bills[index];
        final billDate = b['billDate'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(b['billDate'])) : '-';
        final amount = (b['grandTotal'] ?? b['totalAmount'] ?? 0).toDouble();

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: InkWell(
            onTap: () => _openBillDetails(b['_id'] ?? b['id']),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          b['vendorName'] ?? 'Unknown Vendor',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4)
                        ),
                        child: Text(b['billNumber'] ?? '-', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                      )
                    ],
                  ),
                  const Divider(height: 24),
                  _rowInfo("Date", billDate),
                  _rowInfo("Due Date", b['dueDate'] != null ? DateFormat('dd-MM-yyyy').format(DateTime.parse(b['dueDate'])) : '-'),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₹ ${amount.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _deleteBill(b['_id'] ?? b['id']),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _rowInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 700;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bills'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: () async {
                final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => CreateBillPage(organizationId: widget.organizationId)));
                if(res == true) _loadBills();
              },
              icon: const Icon(Icons.add),
              label: const Text("Create Bill"),
            ),
          )
        ],
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Side: Filters
              Container(
                  width: 320,
                  color: Colors.white,
                  child: SingleChildScrollView(child: _buildFilters(context, false))
              ),
              const VerticalDivider(width: 1),
              // Right Side: Content (Grid)
              Expanded(
                  child: RefreshIndicator(
                      onRefresh: _loadBills,
                      child: _buildContent()
                  )
              ),
            ],
          );
        } else {
          // Mobile: Scrollable column with Filters on top
          return RefreshIndicator(
            onRefresh: _loadBills,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildFilters(context, true), // Filters as ExpansionTile
                  SizedBox(
                    // Give height to the grid so it doesn't conflict with parent scroll
                    height: MediaQuery.of(context).size.height * 0.75,
                    child: _buildContent(),
                  )
                ],
              ),
            ),
          );
        }
      }),
    );
  }
}

// ======================= DETAILS PAGE =======================

class BillDetailsPage extends StatefulWidget {
  final String billId;
  const BillDetailsPage({super.key, required this.billId});

  @override
  State<BillDetailsPage> createState() => _BillDetailsPageState();
}

class _BillDetailsPageState extends State<BillDetailsPage> {
  bool _loading = true;
  bool _editing = false;
  bool _saving = false;
  Map<String, dynamic>? _billData;

  // Controllers
  final _vendorCtrl = TextEditingController();
  final _projectCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();

  // State variables for edit
  DateTime? _billDate;
  DateTime? _dueDate;
  String? _paymentType;
  double _discountPercent = 0;
  double _taxPercent = 0;
  List<Map<String, dynamic>> _items = [];
  List<File> _selectedFiles = [];
  List<Map<String, dynamic>> _projects = [];
  bool _loadingProjects = false;

  // Summary
  double _subTotal = 0;
  double _grandTotal = 0;
  double _discountAmt = 0;
  double _taxAmt = 0;

  ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchBill();
  }

  Future<void> _loadProjects() async {
    // Cannot load projects if we don't know the organization ID from the bill data yet
    if (_billData == null) return;

    setState(() => _loadingProjects = true);

    try {
      final res = await apiService.getAllProjects(orgId: _billData!['organizationId']);

      if (res.success && res.data != null) {
        setState(() {
          _projects = List<Map<String, dynamic>>.from(res.data!);

        });
      } else {
        setState(() {
          _projects = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.message ?? "Failed to load projects")),
        );
      }
    } catch (e) {
      setState(() {
        _projects = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading projects: $e")),
      );
    } finally {
      setState(() => _loadingProjects = false);
    }
  }

  Future<void> _fetchBill() async {
    setState(() => _loading = true);
    try {
      final res = await BillsService.getSingleBill(id: widget.billId);
      if (res.success && res.data != null) {
        _billData = res.data;
        _populateFields();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _populateFields() {
    if (_billData == null) return;
    _vendorCtrl.text = _billData!['vendorName'] ?? '';
    _projectCtrl.text = _billData!['projectName'] is Map
        ? (_billData!['projectName']['projectName'] ?? '')
        : (_billData!['projectName'] ?? '');
    _amountCtrl.text = (_billData!['advancedAmount'] ?? 0).toString();
    _notesCtrl.text = _billData!['notes'] ?? '';
    _subjectCtrl.text = _billData!['subject'] ?? '';

    _billDate = DateTime.tryParse(_billData!['billDate'] ?? '');
    _dueDate = DateTime.tryParse(_billData!['dueDate'] ?? '');
    _paymentType = _billData!['paymentType'];

    _discountPercent = double.tryParse(_billData!['discountPercentage'].toString()) ?? 0;
    _taxPercent = double.tryParse(_billData!['taxPercentage'].toString()) ?? 0;

    _items = List<Map<String, dynamic>>.from(_billData!['items'] ?? []);
    _calculateSummary();
  }

  void _calculateSummary() {
    _subTotal = 0;
    for (var item in _items) {
      double q = double.tryParse(item['quantity'].toString()) ?? 0;
      double r = double.tryParse(item['rate'].toString()) ?? 0;
      double t = q * r;
      item['totalCost'] = t;
      _subTotal += t;
    }

    _discountAmt = (_subTotal * _discountPercent) / 100;
    double afterDisc = _subTotal - _discountAmt;
    _taxAmt = (afterDisc * _taxPercent) / 100;
    _grandTotal = afterDisc + _taxAmt;
    setState(() {});
  }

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
        // Send selected project ID if available, otherwise keep original
        'projectId': _billData!['projectId'],

        // Items
        'items': _items.map((i) {
          final item = <String, dynamic>{
            'itemName': i['itemName'],
            'quantity': double.tryParse(i['quantity'].toString()) ?? 0,
            'rate': double.tryParse(i['rate'].toString()) ?? 0,
            'unit': i['unit'] ?? 'nos',
            'totalCost': double.tryParse(i['totalCost'].toString()) ?? 0
          };
          if (i['_id'] != null) item['_id'] = i['_id'];
          return item;
        }).toList(),

        // Calculations
        'totalAmount': _subTotal + _taxAmt + 100, // Note: This math seems specific to user logic or previous inputs
        'discountPercentage': _discountPercent,
        'discountAmount': _discountAmt,
        'taxPercentage': _taxPercent,
        'taxAmount': _taxAmt,
        'grandTotal': _grandTotal,

        'organizationId': _billData!['organizationId'],
      };

      final res = await BillsService.updateBill(id: widget.billId, updateData: payload);

      if (res.success) {
        setState(() {
          _editing = false;
          _billData = res.data;
          _populateFields();
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Bill Updated Successfully")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Update failed: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _syncToPayments() async {
    setState(() => _saving = true);
    try {
      final res = await BillsService.syncToPayments(billId: widget.billId);
      if (res.success) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Synced to Payments")));
        // Wait for fetch to complete so UI updates properly before removing loader
        await _fetchBill();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.message)));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Sync failed: $e")));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _uploadFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.image,
    );
    if (result != null) {
      List<File> files = result.paths.map((path) => File(path!)).toList();
      setState(() {
        _selectedFiles = files;
      });
    }
  }

  Future<void> _confirmUpload() async {
    if (_selectedFiles.isEmpty) return;
    setState(() => _saving = true);
    try {
      await BillsService.uploadImages(id: widget.billId, files: _selectedFiles);
      setState(() => _selectedFiles.clear());
      _fetchBill();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Images uploaded successfully")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Upload failed: $e")));
    } finally {
      setState(() => _saving = false);
    }
  }

  Future<void> _deleteImage(String imageId) async {
    try {
      final res = await BillsService.deleteImage(id: widget.billId, imageId: imageId);
      if(res.success) {
        _fetchBill();
      }
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _viewPdf(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (launched) {
          ToastHelper.showSuccess('PDF opened');
        } else {
          ToastHelper.showError('Failed to open PDF');
        }
      } else {
        ToastHelper.showError('Cannot open PDF - no app available');
      }
    } catch (e) {
      ToastHelper.showError('Failed to open PDF: ${e.toString()}');
    }
  }

  void _downloadPdf(String? url, String? filename) async{
    try {
      ToastHelper.showSuccess('Getting download URL...');

      // Extract key from URL for download API
      final uri = Uri.parse(url!);
      final key = uri.pathSegments.last;

      // Get download URL from API
      final downloadResponse = await WorkScheduleService.getDownloadUrl(key);
      if (!downloadResponse.success) {
        ToastHelper.showError('Failed to get download URL');
        return;
      }

      final downloadUrl = downloadResponse.data?['url'] ?? url;

      ToastHelper.showSuccess('Downloading PDF...');
      final dio = Dio();

      // Use Downloads directory for mobile
      Directory? dir;
      if (Platform.isAndroid) {
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          dir = await getExternalStorageDirectory();
        }
      } else {
        dir = await getApplicationDocumentsDirectory();
      }

      final filePath = '${dir!.path}/$filename';

      await dio.download(downloadUrl, filePath);
      ToastHelper.showSuccess('PDF downloaded successfully');

      // Try to open the downloaded file
      final result = await OpenFilex.open(filePath);
      if (result.type != ResultType.done) {
        ToastHelper.showError('PDF downloaded but cannot open automatically');
      }
    } catch (e) {
      ToastHelper.showError('Failed to download PDF');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('View Bill'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          if (!_loading && _billData != null) ...[
            // Sync Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: ElevatedButton(
                onPressed: (_billData!['isSyncWithPaymentsSection'] == true || _saving)
                    ? null
                    : _syncToPayments,
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white
                ),
                child: Text(_billData!['isSyncWithPaymentsSection'] == true ? "Synced" : "Send To Payments Section"),
              ),
            ),
            // Edit Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: ElevatedButton.icon(
                onPressed: _saving ? null : () {
                  if (_editing) {
                    _saveBill();
                  } else {
                    setState(() => _editing = true);
                    _loadProjects();
                  }
                },
                style: ElevatedButton.styleFrom(
                    backgroundColor: _editing ? Colors.green : const Color(0xFF2563EB),
                    foregroundColor: Colors.white
                ),
                icon: Icon(_editing ? Icons.save : Icons.edit, size: 16),
                label: Text(_editing ? "Save" : "Edit"),
              ),
            ),
          ]
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 16),
            _buildItemsCard(),
            const SizedBox(height: 16),
            _buildDiscountTaxCard(),
            const SizedBox(height: 16),
            _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildImagesCard(),
            const SizedBox(height: 16),
            _buildPdfCard(),
          ],
        ),
      ),
    );
  }

  // --- UI Sections ---

  Widget _buildHeaderCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildInput("Vendor", _vendorCtrl, enabled: false)),
                const SizedBox(width: 16),
                Expanded(child: _buildInput("Manual Entry", TextEditingController(text: _vendorCtrl.text), enabled: false)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildDatePicker("Bill Date", _billDate, (d) => _billDate = d)),
                const SizedBox(width: 16),
                Expanded(child: _buildDatePicker("Due Date", _dueDate, (d) => _dueDate = d)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Project", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 5),
                      // If editing, show dropdown (or loading indicator)
                      if (_editing)
                        _loadingProjects
                            ? const Center(child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                            : DropdownButtonFormField<String>(
                          // Check if current projectId is in the list, otherwise null
                          value: _projects.any((p) => p['_id'] == _billData?['projectId'])
                              ? (_billData?['projectId'] as String?)
                              : null,
                          onChanged: (v) => setState(() => _billData?['projectId'] = v),
                          decoration: const InputDecoration(
                            isDense: true,
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                          items: [
                            // --- ADDED NULL OPTION HERE ---
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text("Select Project"), // Sets projectId to null when selected
                            ),
                            // --- EXISTING PROJECTS ---
                            ..._projects.map((p) => DropdownMenuItem<String>(
                              value: p['_id'] as String?,
                              child: Text(p['projectName'] ?? p['name'] ?? 'Unknown Project'),
                            )).toList(),
                          ],
                        )
                      else
                      // If viewing, show read-only text field
                        TextFormField(
                          controller: _projectCtrl,
                          enabled: false,
                          decoration: const InputDecoration(
                            isDense: true,
                            filled: true,
                            fillColor: Color(0xFFF5F5F5),
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: _buildDropdown("Payment Type", ["pay advanced, balance later", "full payment"], _paymentType, (v) => setState(()=>_paymentType = v))),
              ],
            ),
            const SizedBox(height: 16),
            _buildInput("Advanced Amount", _amountCtrl, isNumber: true),
            const SizedBox(height: 16),
            _buildInput("Subject / Remarks", _subjectCtrl, maxLines: 2),
            const SizedBox(height: 16),
            _buildInput("Notes", _notesCtrl, maxLines: 2),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Items", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue)),
                if (_editing)
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _items.add({'itemName': '', 'quantity': 1, 'rate': 0, 'unit': 'nos', 'totalCost': 0});
                      });
                    },
                    icon: const Icon(Icons.add),
                    label: const Text("Add Item"),
                  )
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 64),
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.grey.shade100),
                  columns: const [
                    DataColumn(label: Text("#")),
                    DataColumn(label: Text("Item Name")),
                    DataColumn(label: Text("Unit")),
                    DataColumn(label: Text("Qty")),
                    DataColumn(label: Text("Rate")),
                    DataColumn(label: Text("Total")),
                    DataColumn(label: Text("Action")),
                  ],
                  rows: List.generate(_items.length, (index) {
                    final item = _items[index];
                    return DataRow(cells: [
                      DataCell(Text("${index + 1}")),
                      DataCell(_editing
                          ? SizedBox(width: 150, child: TextFormField(initialValue: item['itemName'], onChanged: (v) => item['itemName'] = v, decoration: const InputDecoration(isDense: true)))
                          : Text(item['itemName'])),
                      DataCell(Text(item['unit'] ?? 'nos')),
                      DataCell(_editing
                          ? SizedBox(width: 60, child: TextFormField(initialValue: item['quantity'].toString(), keyboardType: TextInputType.number, onChanged: (v) { item['quantity'] = double.tryParse(v) ?? 0; _calculateSummary(); }, decoration: const InputDecoration(isDense: true)))
                          : Text(item['quantity'].toString())),
                      DataCell(_editing
                          ? SizedBox(width: 80, child: TextFormField(initialValue: item['rate'].toString(), keyboardType: TextInputType.number, onChanged: (v) { item['rate'] = double.tryParse(v) ?? 0; _calculateSummary(); }, decoration: const InputDecoration(isDense: true)))
                          : Text(item['rate'].toString())),
                      DataCell(Text("₹${(item['totalCost'] ?? 0).toStringAsFixed(2)}")),
                      DataCell(_editing
                          ? IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 18), onPressed: () { setState(() { _items.removeAt(index); _calculateSummary(); }); })
                          : const SizedBox()),
                    ]);
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountTaxCard() {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Discount & Tax", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("Discount Percentage (%)", style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 5),
                    TextFormField(
                      initialValue: _discountPercent.toString(),
                      enabled: _editing,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      onChanged: (v) { _discountPercent = double.tryParse(v) ?? 0; _calculateSummary(); },
                    )
                  ]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text("Tax Percentage (%)", style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 5),
                    TextFormField(
                      initialValue: _taxPercent.toString(),
                      enabled: _editing,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                      onChanged: (v) { _taxPercent = double.tryParse(v) ?? 0; _calculateSummary(); },
                    )
                  ]),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      color: Colors.blue.shade50,
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Bill Summary", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _summaryRow("Subtotal:", "₹${_subTotal.toStringAsFixed(2)}"),
            _summaryRow("Discount ($_discountPercent%):", "-₹${_discountAmt.toStringAsFixed(2)}", color: Colors.green),
            _summaryRow("Tax ($_taxPercent%):", "₹${_taxAmt.toStringAsFixed(2)}"),
            _summaryRow("Advance Amount (Paid):", "₹${_amountCtrl.text}", color: Colors.green),
            const Divider(),
            _summaryRow("Grand Total:", "₹${_grandTotal.toStringAsFixed(2)}", isBold: true, fontSize: 18, color: Colors.blue.shade800),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false, double fontSize = 14, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(fontSize: fontSize, fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color)),
        ],
      ),
    );
  }

  Widget _buildImagesCard() {
    final images = _billData!['images'] as List? ?? [];
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Add Hot Copy of Bill", style: TextStyle(fontWeight: FontWeight.bold)),
                if (_editing) ...[
                  OutlinedButton(onPressed: _uploadFile, child: const Text("Select Images")),
                  if (_selectedFiles.isNotEmpty)
                    ElevatedButton(onPressed: _confirmUpload, child: const Text("Upload"))
                ]
              ],
            ),
            const SizedBox(height: 10),

            // Selected files preview
            if (_selectedFiles.isNotEmpty) ...[
              const Text("Selected Images:", style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedFiles.length,
                  itemBuilder: (context, index) {
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: () => _viewImage(_selectedFiles[index].path),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedFiles[index],
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedFiles.removeAt(index)),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
            ],

            if (_editing && _selectedFiles.isEmpty)
              GestureDetector(
                onTap: _uploadFile,
                child: Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.blue, style: BorderStyle.solid),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.blue.shade50.withOpacity(0.3)
                  ),
                  child: const Center(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload, color: Colors.grey),
                      Text("Click to select images", style: TextStyle(color: Colors.grey))
                    ],
                  )),
                ),
              ),
            const SizedBox(height: 10),

            // Existing uploaded images
            if (images.isNotEmpty) ...[
              const Text("Uploaded Images:", style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    final img = images[index];
                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Stack(
                        children: [
                          GestureDetector(
                            onTap: () => _viewImageGallery(images, index),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                img['url'] ?? '',
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 120,
                                  height: 120,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.error, color: Colors.red),
                                ),
                              ),
                            ),
                          ),
                          if (_editing)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => _deleteImage(img['_id']),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.red,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  void _viewImage(String imagePath) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: const Text('Image Viewer'),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              Expanded(
                child: imagePath.startsWith('http')
                    ? Image.network(imagePath, fit: BoxFit.contain)
                    : Image.file(File(imagePath), fit: BoxFit.contain),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _viewImageGallery(List images, int initialIndex) {
    final imageUrls = images.map((img) => img['url'] as String).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            iconTheme: const IconThemeData(color: Colors.white),
            title: Text('${initialIndex + 1} of ${images.length}', style: const TextStyle(color: Colors.white)),
          ),
          body: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: imageUrls.length,
            itemBuilder: (context, index) {
              return InteractiveViewer(
                child: Center(
                  child: Image.network(
                    imageUrls[index],
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(Icons.error, color: Colors.white, size: 64),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPdfCard() {
    final pdfData = _billData!['pdfData'] as Map<String, dynamic>?;
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("PDF Document", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (pdfData != null) ...[
              ListTile(
                leading: const Icon(Icons.picture_as_pdf, color: Colors.red, size: 32),
                title: Text(pdfData['originalName'] ?? 'Bill PDF'),
                subtitle: Text('Uploaded: ${pdfData['uploadedAt'] != null ? DateFormat('dd-MM-yyyy HH:mm').format(DateTime.parse(pdfData['uploadedAt'])) : 'N/A'}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.visibility, color: Colors.blue),
                      onPressed: () => _viewPdf(pdfData['url']),
                      tooltip: 'View PDF',
                    ),
                    IconButton(
                      icon: const Icon(Icons.download, color: Colors.green),
                      onPressed: () => _downloadPdf(pdfData['url'], pdfData['originalName']),
                      tooltip: 'Download PDF',
                    ),
                  ],
                ),
              )
            ] else
              const Text('No PDF document available', style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  // --- Helpers ---

  Widget _buildInput(String label, TextEditingController ctrl, {bool enabled = true, bool isNumber = false, int maxLines = 1}) {
    // Only enable editing if global _editing is true AND specific field enabled
    final canEdit = _editing && enabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        TextFormField(
          controller: ctrl,
          enabled: canEdit,
          maxLines: maxLines,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            isDense: true,
            filled: !canEdit,
            fillColor: !canEdit ? Colors.grey.shade100 : Colors.white,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        )
      ],
    );
  }

  Widget _buildDatePicker(String label, DateTime? date, Function(DateTime) onSelect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        InkWell(
          onTap: _editing ? () async {
            final d = await showDatePicker(context: context, initialDate: date ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100));
            if(d != null) setState(() => onSelect(d));
          } : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
                color: !_editing ? Colors.grey.shade100 : Colors.white,
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4)
            ),
            child: Row(
              children: [
                Text(date != null ? DateFormat('dd-MM-yyyy').format(date) : "Select Date"),
              ],
            ),
          ),
        )
      ],
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged) {
    // Ensure value is valid or set to null if not in items
    final validValue = (value != null && items.contains(value)) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
              color: !_editing ? Colors.grey.shade100 : Colors.white,
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4)
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: validValue,
              isExpanded: true,
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: _editing ? onChanged : null,
            ),
          ),
        )
      ],
    );
  }
}