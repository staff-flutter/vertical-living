import 'dart:async';
import 'package:flutter/material.dart';
import 'package:vertical_living/services/pincode%20module/execution_partner_service.dart';
import 'package:vertical_living/services/pincode%20module/pincode_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class RegionalAuditScreen extends StatefulWidget {
  final String organizationId;
  final String pincodeId;

  const RegionalAuditScreen({
    super.key,
    required this.organizationId,
    required this.pincodeId,
  });

  @override
  State<RegionalAuditScreen> createState() => _RegionalAuditScreenState();
}

class _RegionalAuditScreenState extends State<RegionalAuditScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  String? _error;

  // Regional identity
  final _pincodeCtrl = TextEditingController();
  final _areaNameCtrl = TextEditingController();
  final _localityCtrl = TextEditingController();
  final _talukCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();

  // Margin engine
  final _movCtrl = TextEditingController();
  final _directPercentCtrl = TextEditingController();
  final _partnerPercentCtrl = TextEditingController();
  final _transportCtrl = TextEditingController();
  final _installCtrl = TextEditingController();
  final _serviceCtrl = TextEditingController();
  final _complexityCtrl = TextEditingController();

  final _notesCtrl = TextEditingController();

  // CONFIRMED from backend 500 error: 'Serviceable' is NOT a valid enum
  // value for serviceStatus. Valid values are Active/Restricted/Unserviceable.
  String? _availability;
  final List<String> _availabilityOptions = [
    'Active',
    'Restricted',
    'Unserviceable',
  ];

  List<Map<String, dynamic>> _partners = [];
  List<Map<String, dynamic>> _partnerDirectory = [];

  static const int _partnerFetchLimit = 1000;

  @override
  void initState() {
    super.initState();
    _fetchPincode();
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

  // Extracts a usable execution-partner id from a raw partners[] entry.
  // CONFIRMED from live API response: the backend nests the populated
  // partner object under the key 'partnerId' — NOT 'executionPartnerId'.
  // e.g. partners: [{ partnerId: { _id, firstName, phone: {...}, ... }, _id }]
  String? _extractPartnerId(dynamic raw) {
    if (raw is String) return raw;
    if (raw is Map) {
      final pId = raw['partnerId'];
      if (pId is String) return pId;
      if (pId is Map) return (pId['_id'] ?? pId['id'])?.toString();
      return (raw['_id'] ?? raw['id'])?.toString();
    }
    return null;
  }

  // The backend's phone field is a nested object, not a plain string:
  // { whatsappNumber, work, mobile }. Pick the best available number.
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

  // Pulls display fields out of the already-populated partner object
  // embedded under 'partnerId' in each partners[] entry. This is now the
  // primary source of truth — the directory cross-match is only a fallback.
  Map<String, dynamic> _extractEmbeddedDisplay(dynamic raw) {
    if (raw is! Map) return <String, dynamic>{};
    final nested = raw['partnerId'];
    final nestedMap = nested is Map ? nested : null;
    return <String, dynamic>{
      'partnerName':
          (raw['partnerName'] ??
                  nestedMap?['firstName'] ??
                  nestedMap?['partnerName'] ??
                  nestedMap?['name'])
              ?.toString(),
      'companyName': (raw['companyName'] ?? nestedMap?['companyName'])
          ?.toString(),
      'phone': _extractPhone(raw['phone'] ?? nestedMap?['phone']),
    };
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

  Future<void> _fetchPincode() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // Fetch the pincode and the org's execution-partner directory in
    // parallel. The directory is used only as a fallback / as the initial
    // list for the "Add Partner" picker — the pincode's own partners[]
    // entries are already fully populated under 'partnerId' and are the
    // primary display source.
    final results = await Future.wait([
      PincodeService.getSinglePincode(widget.pincodeId),
      ExecutionPartnerService.getAllExecutionPartnerNames(
        widget.organizationId,
      ),
    ]);

    final response = results[0];
    final directoryResponse = results[1];
    debugPrint('results: $results');

    if (!mounted) return;

    if (directoryResponse['ok'] == true) {
      final List<dynamic> dirData = directoryResponse['data'] ?? [];
      _partnerDirectory = dirData
          .map((e) => _normalizeDirectoryEntry(Map<String, dynamic>.from(e)))
          .toList();
    } else {
      // NOTE: worth checking with Prabhu if this ever fails — display isn't
      // affected since partners[] on the pincode itself is self-contained,
      // but the "Add Execution Partner" picker will show empty until fixed.
      _partnerDirectory = [];
    }

    if (response['ok'] == true) {
      final data = Map<String, dynamic>.from(response['data'] ?? {});
      _pincodeCtrl.text = data['pincode']?.toString() ?? '';
      _areaNameCtrl.text = data['areaName']?.toString() ?? '';
      _localityCtrl.text = data['localityName']?.toString() ?? '';
      _talukCtrl.text = data['taluk']?.toString() ?? '';
      _districtCtrl.text = data['district']?.toString() ?? '';
      _stateCtrl.text = data['state']?.toString() ?? '';

      _movCtrl.text = (data['minOrderValue'] ?? '').toString();
      _directPercentCtrl.text = (data['directMarginPercent'] ?? '').toString();
      _partnerPercentCtrl.text = (data['partnerMarginPercent'] ?? '')
          .toString();
      _transportCtrl.text = (data['transportFactor'] ?? '').toString();
      _installCtrl.text = (data['installFactor'] ?? '').toString();
      _serviceCtrl.text = (data['serviceFactor'] ?? '').toString();
      _complexityCtrl.text = (data['complexityFactor'] ?? '').toString();

      _notesCtrl.text = data['notes']?.toString() ?? '';
      _availability = (data['serviceStatus'] ?? data['availability'])
          ?.toString();

      final rawPartners = data['partners'];
      if (rawPartners is List) {
        _partners = rawPartners.map<Map<String, dynamic>>((raw) {
          final id = _extractPartnerId(raw);
          final directoryMatch = id == null
              ? null
              : _partnerDirectory.firstWhere(
                  (p) => (p['_id'] ?? p['id'])?.toString() == id,
                  orElse: () => <String, dynamic>{},
                );

          final embedded = _extractEmbeddedDisplay(raw);

          final name =
              (directoryMatch?['partnerName'] ?? directoryMatch?['firstName'])
                  ?.toString() ??
              embedded['partnerName'];
          final company =
              directoryMatch?['companyName']?.toString() ??
              embedded['companyName'];
          final phone =
              directoryMatch?['phone']?.toString() ?? embedded['phone'];

          return <String, dynamic>{
            'executionPartnerId': id,
            'partnerName': (name != null && (name as String).isNotEmpty)
                ? name
                : 'Unnamed Partner',
            'companyName': company,
            'phone': phone,
          };
        }).toList();
      }
      setState(() => _isLoading = false);
    } else {
      setState(() {
        _isLoading = false;
        _error =
            response['message']?.toString() ?? 'Failed to load pincode details';
      });
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);

    final response = await PincodeService.updatePincode(
      widget.pincodeId,
      pincode: _pincodeCtrl.text.trim(),
      areaName: _areaNameCtrl.text.trim(),
      localityName: _localityCtrl.text.trim(),
      taluk: _talukCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      serviceStatus: _availability,
      minOrderValue: double.tryParse(_movCtrl.text.trim()),
      directMarginPercent: double.tryParse(_directPercentCtrl.text.trim()),
      partnerMarginPercent: double.tryParse(_partnerPercentCtrl.text.trim()),
      transportFactor: double.tryParse(_transportCtrl.text.trim()),
      installFactor: double.tryParse(_installCtrl.text.trim()),
      serviceFactor: double.tryParse(_serviceCtrl.text.trim()),
      complexityFactor: double.tryParse(_complexityCtrl.text.trim()),
      notes: _notesCtrl.text.trim(),
      partners: _partners.map((p) => p['executionPartnerId']).toList(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (response['ok'] == true) {
      setState(() => _isEditing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Regional audit updated',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['message']?.toString() ?? 'Update failed',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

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
                  'Regional Audit',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.fs(17),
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
                  child: Text(
                    _isEditing ? 'EDIT' : 'VIEW',
                    style: const TextStyle(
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
              if (!_isLoading && _error == null)
                Padding(
                  padding: EdgeInsets.only(right: r.space(12)),
                  child: TextButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () {
                            if (_isEditing) {
                              _save();
                            } else {
                              setState(() => _isEditing = true);
                            }
                          },
                    icon: _isSaving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            _isEditing ? Icons.check : Icons.edit_outlined,
                            color: Colors.white,
                            size: 18,
                          ),
                    label: Text(
                      _isEditing ? 'Save' : 'Edit Details',
                      style: const TextStyle(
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
      body: SafeArea(child: _buildBody(r)),
    );
  }

  Widget _buildBody(ResponsiveHelper r) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accentBlue),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.textMuted,
              size: 40,
            ),
            SizedBox(height: r.space(12)),
            Text(
              _error!,
              style: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
            SizedBox(height: r.space(12)),
            TextButton(
              onPressed: _fetchPincode,
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.accentBlue,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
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
                _field(r, label: 'Pincode', controller: _pincodeCtrl),
                _field(r, label: 'Area Name', controller: _areaNameCtrl),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(r, label: 'Locality', controller: _localityCtrl),
                _field(r, label: 'Taluk', controller: _talukCtrl),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(r, label: 'District', controller: _districtCtrl),
                _field(r, label: 'State', controller: _stateCtrl),
              ]),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.info_outline,
          accentColor: _availabilityColor(_availability),
          title: 'Availability',
          trailing: _availability != null
              ? _pillBadge(
                  r,
                  label: _availability!,
                  color: _availabilityColor(_availability),
                )
              : null,
          child: _dropdownField(
            r,
            value: _availability,
            items: _availabilityOptions,
            onChanged: _isEditing
                ? (v) => setState(() => _availability = v)
                : null,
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
              if (_isEditing) ...[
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
              ],
              if (_partners.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: r.space(8)),
                  child: const Text(
                    'No execution partners connected',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: AppColors.textSecond,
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
                        bottom: index == _partners.length - 1 ? 0 : r.space(10),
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
                            backgroundColor: AppColors.accentBlue.withOpacity(
                              0.15,
                            ),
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
                                Wrap(
                                  spacing: 10,
                                  children: [
                                    if ((p['companyName']?.toString() ?? '')
                                        .isNotEmpty)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.business_outlined,
                                            size: 11,
                                            color: AppColors.textMuted,
                                          ),
                                          const SizedBox(width: 3),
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
                                    if ((p['phone']?.toString() ?? '')
                                        .isNotEmpty)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.call_outlined,
                                            size: 11,
                                            color: AppColors.textMuted,
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            p['phone'].toString(),
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (_isEditing)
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
            enabled: _isEditing,
            maxLines: 4,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Add internal notes...',
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: 13,
              ),
              filled: true,
              fillColor: _isEditing ? AppColors.bgItem : AppColors.bgMain,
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
      ],
    );
  }

  // ── Blue-only palette: every non-critical status uses accentBlue.
  // Red is reserved strictly for "Unserviceable". ──────────────────────────
  Color _availabilityColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'unserviceable':
        return const Color(0xFFEF4444);
      default:
        return AppColors.accentBlue;
    }
  }

  // ── Section card — restyled with a colored left accent strip (matching
  // the Procurement page's card language) instead of a flat icon header. ──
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
          enabled: _isEditing,
          keyboardType: keyboardType,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: r.fs(13),
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            prefixText: prefix,
            prefixStyle: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textSecond,
            ),
            filled: true,
            fillColor: _isEditing ? AppColors.bgItem : AppColors.bgMain,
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
        color: onChanged != null ? AppColors.bgItem : AppColors.bgMain,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value != null && items.contains(value) ? value : null,
          hint: Text(
            value ?? 'Select',
            style: const TextStyle(
              fontFamily: 'Poppins',
              color: AppColors.textMuted,
            ),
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
