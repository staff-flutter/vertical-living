import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/pincode%20module/execution_partner_service.dart';
import 'package:vertical_living/services/pincode%20module/pincode_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

/// Initialize Pincode — mobile version of the web "Initialize Pincode" /
/// Create screen. Reached via the "Add Pincode" FAB on Pincode Master.
/// On successful save, pops with `true` so the caller can refresh its list.
class InitializePincodeScreen extends StatefulWidget {
  final String organizationId;

  const InitializePincodeScreen({super.key, required this.organizationId});

  @override
  State<InitializePincodeScreen> createState() =>
      _InitializePincodeScreenState();
}

class _InitializePincodeScreenState extends State<InitializePincodeScreen> {
  bool _isSaving = false;

  // Regional identity
  final _pincodeCtrl = TextEditingController();
  final _areaNameCtrl = TextEditingController();
  final _localityCtrl = TextEditingController();
  final _talukCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _stateCtrl = TextEditingController(text: 'Tamil Nadu');

  // Margin engine — default to '0' like the web form
  final _movCtrl = TextEditingController(text: '0');
  final _directPercentCtrl = TextEditingController(text: '0');
  final _partnerPercentCtrl = TextEditingController(text: '0');
  final _transportCtrl = TextEditingController(text: '1');
  final _installCtrl = TextEditingController(text: '1');
  final _serviceCtrl = TextEditingController(text: '1');
  final _complexityCtrl = TextEditingController(text: '1');

  final _notesCtrl = TextEditingController();

  // NOTE: exact enum values inferred from the web Availability dropdown.
  // Confirm against backend and adjust.
  String? _availability = 'Active';
  final List<String> _availabilityOptions = [
    'Active',
    'Serviceable',
    'Restricted',
    'Unserviceable',
  ];

  // Assigned partners for this new pincode
  final List<Map<String, dynamic>> _partners = [];

  // Full directory of execution partners for this org — used as the
  // initial (pre-search) list in the partner picker sheet.
  List<Map<String, dynamic>> _partnerDirectory = [];
  bool _isLoadingDirectory = true;

  static const int _partnerFetchLimit = 1000;

  @override
  void initState() {
    super.initState();
    _loadPartnerDirectory();
  }

  @override
  void dispose() {
    _pincodeCtrl.dispose();
    _areaNameCtrl.dispose();
    _localityCtrl.dispose();
    _talukCtrl.dispose();
    _districtCtrl.dispose();
    _stateCtrl.dispose();
    _movCtrl.dispose();
    _directPercentCtrl.dispose();
    _partnerPercentCtrl.dispose();
    _transportCtrl.dispose();
    _installCtrl.dispose();
    _serviceCtrl.dispose();
    _complexityCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  // The backend's phone field on a directory entry may be a nested object
  // ({ whatsappNumber, work, mobile }) rather than a plain string.
  String? _extractPhone(dynamic phoneField) {
    if (phoneField == null) return null;
    if (phoneField is String) return phoneField.isNotEmpty ? phoneField : null;
    if (phoneField is Map) {
      final mobile = phoneField['mobile']?.toString();
      final work = phoneField['work']?.toString();
      final whatsapp = phoneField['whatsappNumber']?.toString();
      if (mobile != null && mobile.isNotEmpty) return mobile;
      if (work != null && work.isNotEmpty) return work;
      if (whatsapp != null && whatsapp.isNotEmpty) return whatsapp;
    }
    return null;
  }

  // Normalizes a raw execution-partner record (from getAllExecutionPartners)
  // into the shape used across the directory / picker / assigned list.
  Map<String, dynamic> _normalizeDirectoryEntry(Map<String, dynamic> p) {
    return <String, dynamic>{
      '_id': (p['_id'] ?? p['id'])?.toString(),
      'partnerName': (p['partnerName'] ?? p['firstName'])?.toString(),
      'companyName': p['companyName']?.toString(),
      'phone': _extractFlatPhone(p), // see below
    };
  }

  // This endpoint's phone data is flat (mobile / work / phoneNo),
  // not nested under a 'phone' key like getAllExecutionPartners was.
  String? _extractFlatPhone(Map<String, dynamic> p) {
    final mobile = p['mobile']?.toString();
    final work = p['work']?.toString();
    final phoneNo = p['phoneNo']?.toString();
    if (mobile != null && mobile.isNotEmpty) return mobile;
    if (work != null && work.isNotEmpty) return work;
    if (phoneNo != null && phoneNo.isNotEmpty) return phoneNo;
    return _extractPhone(p['phone']); // fallback for other endpoints
  }

  Future<void> _loadPartnerDirectory() async {
    setState(() => _isLoadingDirectory = true);
    final response = await ExecutionPartnerService.getAllExecutionPartnerNames(
      widget.organizationId,
    );
    if (!mounted) return;

    if (response['ok'] == true) {
      final List<dynamic> data = response['data'] ?? [];
      setState(() {
        _partnerDirectory = data
            .map((e) => _normalizeDirectoryEntry(Map<String, dynamic>.from(e)))
            .toList();
        _isLoadingDirectory = false;
      });
    } else {
      setState(() {
        _partnerDirectory = [];
        _isLoadingDirectory = false;
      });
    }
  }

  // getAllExecutionPartnerNames has no server-side `search` param — it
  // returns the full name list once, so we filter it locally instead.
  Future<List<Map<String, dynamic>>> _searchPartners(String query) async {
    final assignedIds = _partners
        .map((p) => p['executionPartnerId'])
        .whereType<String>()
        .toSet();

    final q = query.trim().toLowerCase();

    return _partnerDirectory.where((p) {
      if (assignedIds.contains(p['_id']?.toString())) return false;
      if (q.isEmpty) return true;
      final name = (p['partnerName'] ?? '').toString().toLowerCase();
      final company = (p['companyName'] ?? '').toString().toLowerCase();
      return name.contains(q) || company.contains(q);
    }).toList();
  }

  Future<void> _save() async {
    if (_pincodeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pincode is required',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final response = await PincodeService.createPincode(
      organizationId: widget.organizationId,
      pincode: _pincodeCtrl.text.trim(),
      areaName: _areaNameCtrl.text.trim().isEmpty
          ? null
          : _areaNameCtrl.text.trim(),
      localityName: _localityCtrl.text.trim().isEmpty
          ? null
          : _localityCtrl.text.trim(),
      taluk: _talukCtrl.text.trim().isEmpty ? null : _talukCtrl.text.trim(),
      district: _districtCtrl.text.trim().isEmpty
          ? null
          : _districtCtrl.text.trim(),
      state: _stateCtrl.text.trim().isEmpty ? null : _stateCtrl.text.trim(),
      serviceStatus: _availability,
      minOrderValue: double.tryParse(_movCtrl.text.trim()),
      directMarginPercent: double.tryParse(_directPercentCtrl.text.trim()),
      partnerMarginPercent: double.tryParse(_partnerPercentCtrl.text.trim()),
      transportFactor: double.tryParse(_transportCtrl.text.trim()),
      installFactor: double.tryParse(_installCtrl.text.trim()),
      serviceFactor: double.tryParse(_serviceCtrl.text.trim()),
      complexityFactor: double.tryParse(_complexityCtrl.text.trim()),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      partners: _partners.map((p) => p['executionPartnerId']).toList(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (response['ok'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pincode created',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Failed to create pincode',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  void _addPartner(Map<String, dynamic> p) {
    setState(() {
      _partners.add(<String, dynamic>{
        'executionPartnerId': p['_id']?.toString(),
        'partnerName': p['partnerName']?.toString() ?? 'Unnamed Partner',
        'companyName': p['companyName']?.toString(),
        'phone': p['phone']?.toString(),
      });
    });
  }

  Set<String> _assignedPartnerIds() =>
      _partners.map((p) => p['executionPartnerId']).whereType<String>().toSet();

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Container(
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            titleSpacing: 0,
            title: Row(
              children: [
                Text(
                  'Initialize Pincode',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.fs(16),
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                SizedBox(width: r.space(8)),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'CREATE',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: r.space(12)),
                child: TextButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.save_outlined,
                          color: Colors.white,
                          size: 18,
                        ),
                  label: const Text(
                    'Save Pincode',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(r.space(16)),
          children: [
            _sectionCard(
              r,
              icon: Icons.map_outlined,
              accentColor: AppColors.accentBlue,
              title: 'Regional Identity',
              child: Column(
                children: [
                  _fieldRow(r, [
                    _field(
                      r,
                      label: 'Pincode',
                      controller: _pincodeCtrl,
                      hint: '600xxx',
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      r,
                      label: 'Area Name',
                      controller: _areaNameCtrl,
                      hint: 'Area Name',
                    ),
                  ]),
                  SizedBox(height: r.space(12)),
                  _fieldRow(r, [
                    _field(
                      r,
                      label: 'Locality',
                      controller: _localityCtrl,
                      hint: 'Locality',
                    ),
                    _field(
                      r,
                      label: 'Taluk',
                      controller: _talukCtrl,
                      hint: 'taluk',
                    ),
                  ]),
                  SizedBox(height: r.space(12)),
                  _fieldRow(r, [
                    _field(
                      r,
                      label: 'District',
                      controller: _districtCtrl,
                      hint: 'district',
                    ),
                    _field(
                      r,
                      label: 'State',
                      controller: _stateCtrl,
                      hint: 'Tamil Nadu',
                    ),
                  ]),
                ],
              ),
            ),
            SizedBox(height: r.space(14)),
            _sectionCard(
              r,
              icon: Icons.info_outline,
              accentColor: AppColors.accentBlue,
              title: 'Availability',
              child: _dropdownField(
                r,
                value: _availability,
                items: _availabilityOptions,
                onChanged: (v) => setState(() => _availability = v),
              ),
            ),
            SizedBox(height: r.space(14)),
            _sectionCard(
              r,
              icon: Icons.savings_outlined,
              accentColor: AppColors.accentBlue,
              title: 'Margin Engine',
              child: Column(
                children: [
                  _field(
                    r,
                    label: 'Min Order Value (MOV)',
                    controller: _movCtrl,
                    prefix: '₹ ',
                    keyboardType: TextInputType.number,
                  ),
                  SizedBox(height: r.space(12)),
                  _fieldRow(r, [
                    _field(
                      r,
                      label: 'Direct %',
                      controller: _directPercentCtrl,
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      r,
                      label: 'Partner %',
                      controller: _partnerPercentCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ]),
                  SizedBox(height: r.space(14)),
                  Text(
                    'COST MULTIPLIERS',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(11),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: r.space(10)),
                  _fieldRow(r, [
                    _field(
                      r,
                      label: 'Transport',
                      controller: _transportCtrl,
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      r,
                      label: 'Install',
                      controller: _installCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ]),
                  SizedBox(height: r.space(12)),
                  _fieldRow(r, [
                    _field(
                      r,
                      label: 'Service',
                      controller: _serviceCtrl,
                      keyboardType: TextInputType.number,
                    ),
                    _field(
                      r,
                      label: 'Complexity',
                      controller: _complexityCtrl,
                      keyboardType: TextInputType.number,
                    ),
                  ]),
                ],
              ),
            ),
            SizedBox(height: r.space(14)),
            _sectionCard(
              r,
              icon: Icons.storefront_outlined,
              accentColor: AppColors.accentBlue,
              title: 'Execution Partners Connectivity',
              trailing: _partners.isNotEmpty
                  ? _pillBadge(
                      r,
                      label: '${_partners.length}',
                      color: AppColors.accentBlue,
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.search,
                        size: 13,
                        color: AppColors.accentBlue,
                      ),
                      SizedBox(width: r.space(6)),
                      Text(
                        'ASSIGN PARTNER TO THIS PINCODE',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: r.fs(11),
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentBlue,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.space(8)),
                  _PartnerSearchDropdown(
                    initialDirectory: _partnerDirectory,
                    assignedIdsProvider: _assignedPartnerIds,
                    onSearch: _searchPartners,
                    onSelect: _addPartner,
                  ),
                  SizedBox(height: r.space(14)),
                  if (_partners.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: r.space(16)),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.person_off_outlined,
                              color: AppColors.textMuted,
                              size: 32,
                            ),
                            SizedBox(height: r.space(8)),
                            const Text(
                              'No service partners mapped to this area',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: AppColors.textSecond,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      children: _partners.asMap().entries.map((entry) {
                        final index = entry.key;
                        final p = entry.value;
                        final name =
                            p['partnerName']?.toString() ?? 'Unnamed Partner';
                        return Container(
                          margin: EdgeInsets.only(
                            bottom: index == _partners.length - 1
                                ? 0
                                : r.space(10),
                          ),
                          padding: EdgeInsets.all(r.space(12)),
                          decoration: BoxDecoration(
                            color: AppColors.bgItem,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.borderColor.withOpacity(0.12),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.accentBlue
                                    .withOpacity(0.15),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    color: AppColors.accentBlue,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              SizedBox(width: r.space(10)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    if ((p['companyName']?.toString() ?? '')
                                        .isNotEmpty)
                                      Text(
                                        p['companyName'].toString(),
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 11,
                                          color: AppColors.textSecond,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.redAccent,
                                  size: 18,
                                ),
                                onPressed: () =>
                                    setState(() => _partners.removeAt(index)),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            SizedBox(height: r.space(14)),
            _sectionCard(
              r,
              icon: Icons.notes_outlined,
              accentColor: AppColors.textMuted,
              title: 'Notes',
              child: TextField(
                controller: _notesCtrl,
                maxLines: 4,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration(
                  hintText: 'Site access hours, apartment association rules...',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.15),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppColors.borderColor.withOpacity(0.15),
                    ),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ),
            SizedBox(height: r.space(24)),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving
                        ? null
                        : () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.borderColor),
                      padding: EdgeInsets.symmetric(vertical: r.space(14)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecond,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: r.space(12)),
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.symmetric(vertical: r.space(14)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Save Pincode',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.space(16)),
          ],
        ),
      ),
    );
  }

  // ── Section card — colored left accent strip, matching Regional Audit /
  // Procurement card language across the app. ─────────────────────────────
  Widget _sectionCard(
    ResponsiveHelper r, {
    required IconData icon,
    required String title,
    required Widget child,
    Color accentColor = AppColors.accentBlue,
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(r.space(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: accentColor, size: 16),
                ),
                SizedBox(width: r.space(8)),
                Expanded(
                  child: Text(
                    title.toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: r.fs(12),
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
            SizedBox(height: r.space(14)),
            child,
          ],
        ),
      ),
    );
  }

  Widget _pillBadge(
    ResponsiveHelper r, {
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: r.fs(10.5),
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _fieldRow(ResponsiveHelper r, List<Widget> children) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: children[0]),
        SizedBox(width: r.space(12)),
        Expanded(child: children[1]),
      ],
    );
  }

  Widget _field(
    ResponsiveHelper r, {
    required String label,
    required TextEditingController controller,
    String? hint,
    String? prefix,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.fs(9.5),
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
            letterSpacing: 0.3,
          ),
        ),
        SizedBox(height: r.space(6)),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.fs(13),
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
            ),
            prefixText: prefix,
            prefixStyle: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
            ),
            filled: true,
            fillColor: AppColors.bgItem,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.borderColor.withOpacity(0.15),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: AppColors.borderColor.withOpacity(0.15),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: AppColors.accentBlue,
                width: 1.2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _dropdownField(
    ResponsiveHelper r, {
    required String? value,
    required List<String> items,
    required void Function(String?)? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value != null && items.contains(value) ? value : null,
          hint: const Text(
            'Select',
            style: TextStyle(fontFamily: 'Poppins', color: AppColors.textMuted),
          ),
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecond,
          ),
          style: const TextStyle(
            fontFamily: 'Poppins',
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Inline searchable dropdown for assigning an execution partner — mirrors
/// the web "Assign Partner to This Pincode" combobox: a closed field that
/// expands in place into a search box + live results list, instead of
/// opening a separate bottom sheet.
class _PartnerSearchDropdown extends StatefulWidget {
  final List<Map<String, dynamic>> initialDirectory;
  final Set<String> Function() assignedIdsProvider;
  final Future<List<Map<String, dynamic>>> Function(String query) onSearch;
  final void Function(Map<String, dynamic> partner) onSelect;

  const _PartnerSearchDropdown({
    required this.initialDirectory,
    required this.assignedIdsProvider,
    required this.onSearch,
    required this.onSelect,
  });

  @override
  State<_PartnerSearchDropdown> createState() => _PartnerSearchDropdownState();
}

class _PartnerSearchDropdownState extends State<_PartnerSearchDropdown> {
  bool _isOpen = false;
  bool _isSearching = false;
  Timer? _debounce;
  String _query = '';
  List<Map<String, dynamic>> _results = [];
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredInitial {
    final assigned = widget.assignedIdsProvider();
    return widget.initialDirectory
        .where((p) => !assigned.contains(p['_id']?.toString()))
        .toList();
  }

  void _open() {
    setState(() {
      _isOpen = true;
      _query = '';
      _searchCtrl.clear();
      _results = _filteredInitial;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _close() {
    _debounce?.cancel();
    if (!mounted) return;
    setState(() {
      _isOpen = false;
      _isSearching = false;
    });
  }

  void _onQueryChanged(String v) {
    _query = v;
    _debounce?.cancel();

    if (v.trim().isEmpty) {
      setState(() {
        _results = _filteredInitial;
        _isSearching = false;
      });
      return;
    }

    setState(() => _isSearching = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final res = await widget.onSearch(v);
      if (!mounted) return;
      setState(() {
        _results = res;
        _isSearching = false;
      });
    });
  }

  void _select(Map<String, dynamic> p) {
    widget.onSelect(p);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);

    if (!_isOpen) {
      return InkWell(
        onTap: _open,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Search by Partner or company name...',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.fs(13),
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecond,
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accentBlue.withOpacity(0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(r.space(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  onChanged: _onQueryChanged,
                  style: const TextStyle(fontFamily: 'Poppins', fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textMuted,
                    ),
                    filled: true,
                    fillColor: AppColors.bgItem,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: AppColors.accentBlue.withOpacity(0.6),
                        width: 1.2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: AppColors.accentBlue.withOpacity(0.6),
                        width: 1.2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: AppColors.accentBlue,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close,
                  color: AppColors.textMuted,
                  size: 20,
                ),
                onPressed: _close,
              ),
            ],
          ),
          SizedBox(height: r.space(6)),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: _isSearching
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: r.space(20)),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentBlue,
                        strokeWidth: 2,
                      ),
                    ),
                  )
                : _results.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: r.space(20)),
                    child: Center(
                      child: Text(
                        _query.trim().isEmpty
                            ? 'No partners available'
                            : 'No matches found for "$_query"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textSecond,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: _results.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      color: AppColors.borderColor.withOpacity(0.1),
                    ),
                    itemBuilder: (ctx, i) {
                      final p = _results[i];
                      final name = p['partnerName']?.toString() ?? '-';
                      final company = p['companyName']?.toString() ?? '';
                      return ListTile(
                        dense: true,
                        onTap: () => _select(p),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: r.space(8),
                        ),
                        title: Text(
                          name,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: company.isNotEmpty
                            ? Text(
                                company,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 11,
                                  color: AppColors.textSecond,
                                ),
                              )
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
