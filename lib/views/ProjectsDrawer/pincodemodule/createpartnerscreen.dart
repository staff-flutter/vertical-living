import 'dart:convert';
import 'dart:io' as io;
import 'package:dio/dio.dart' show MultipartFile;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vertical_living/services/pincode%20module/execution_partner_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class CreatePartnerScreen extends StatefulWidget {
  final String organizationId;
  final String? executionPartnerId;

  const CreatePartnerScreen({
    super.key,
    required this.organizationId,
    this.executionPartnerId,
  });

  bool get isEdit => executionPartnerId != null;

  @override
  State<CreatePartnerScreen> createState() => _CreatePartnerScreenState();
}

class _CreatePartnerScreenState extends State<CreatePartnerScreen> {
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;

  // Basic Information
  final _firstNameCtrl = TextEditingController();
  final _companyNameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  // Contact & Location
  final _addressCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mapUrlCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _landlineCtrl = TextEditingController();

  // Service Specialization
  final _worksInputCtrl = TextEditingController();
  final List<String> _works = [];

  // Capacity & Performance Tracker
  DateTime? _nextAvailable;
  final _maxSitesCtrl = TextEditingController();
  final _avgDelayCtrl = TextEditingController();
  final _crewSizeCtrl = TextEditingController();
  final _escalationLoadCtrl = TextEditingController();
  final _defectRateCtrl = TextEditingController();

  // Tax & Statutory Details
  final _gstinCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _tanCtrl = TextEditingController();
  final _msmeCtrl = TextEditingController();
  final _cinCtrl = TextEditingController();
  // NOTE: business structure options inferred from the web "Select..." dropdown.
  String? _businessStructure;
  final List<String> _businessStructureOptions = [
    'Proprietorship',
    'Partnership',
    'LLP',
    'Pvt Ltd',
    'Public Ltd',
  ];

  // Banking & Financials
  final _bankNameCtrl = TextEditingController();
  final _accountHolderCtrl = TextEditingController();
  final _accountNumberCtrl = TextEditingController();
  final _ifscCtrl = TextEditingController();
  final _branchCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _paymentTermsCtrl = TextEditingController(text: 'Due on Receipt');
  final _openingBalanceCtrl = TextEditingController(text: '0');

  // Images & Documents (new uploads only — existing ones aren't individually
  // deletable per the documented API, only appendable)
  final List<XFile> _newShopImages = [];
  final List<PlatformFile> _newDocuments = [];
  List<dynamic> _existingShopImages = [];
  List<dynamic> _existingDocuments = [];

  @override
  void initState() {
    super.initState();
    if (widget.isEdit) {
      _fetchPartner();
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _companyNameCtrl.dispose();
    _categoryCtrl.dispose();
    _addressCtrl.dispose();
    _emailCtrl.dispose();
    _mapUrlCtrl.dispose();
    _mobileCtrl.dispose();
    _landlineCtrl.dispose();
    _worksInputCtrl.dispose();
    _maxSitesCtrl.dispose();
    _avgDelayCtrl.dispose();
    _crewSizeCtrl.dispose();
    _escalationLoadCtrl.dispose();
    _defectRateCtrl.dispose();
    _gstinCtrl.dispose();
    _panCtrl.dispose();
    _tanCtrl.dispose();
    _msmeCtrl.dispose();
    _cinCtrl.dispose();
    _bankNameCtrl.dispose();
    _accountHolderCtrl.dispose();
    _accountNumberCtrl.dispose();
    _ifscCtrl.dispose();
    _branchCtrl.dispose();
    _upiCtrl.dispose();
    _paymentTermsCtrl.dispose();
    _openingBalanceCtrl.dispose();
    super.dispose();
  }

  // The backend's phone field is a nested object, not a plain string:
  // { whatsappNumber, work, mobile }. Same shape used across the pincode
  // module's execution-partner handling.
  String? _extractMobile(Map<String, dynamic> data) {
    final phone = data['phone'];
    if (phone is Map) {
      final m = phone['mobile']?.toString();
      if (m != null && m.isNotEmpty) return m;
    }
    return null;
  }

  String? _extractLandline(Map<String, dynamic> data) {
    final phone = data['phone'];
    if (phone is Map) {
      final w = phone['work']?.toString();
      if (w != null && w.isNotEmpty) return w;
    }
    return null;
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open file',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
  }

  Future<void> _fetchPartner() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await ExecutionPartnerService.getSingleExecutionPartner(
      widget.executionPartnerId!,
    );

    if (!mounted) return;

    if (response['ok'] == true) {
      final data = Map<String, dynamic>.from(response['data'] ?? {});
      debugPrint('Fetched partner data: ${jsonEncode(data)}');
      _firstNameCtrl.text = data['firstName']?.toString() ?? '';
      _companyNameCtrl.text = data['companyName']?.toString() ?? '';
      _categoryCtrl.text = data['category']?.toString() ?? '';
      _addressCtrl.text = data['address']?.toString() ?? '';
      _emailCtrl.text = data['email']?.toString() ?? '';
      _mapUrlCtrl.text = data['mapUrl']?.toString() ?? '';
      _mobileCtrl.text = _extractMobile(data) ?? '';
      _landlineCtrl.text = _extractLandline(data) ?? '';

      final rawWorks = data['works'];
      if (rawWorks is List) {
        _works.addAll(rawWorks.map((e) => e.toString()));
      }

      // Real backend keys confirmed 2026-07-08:
      //   nextAvailableDate, maxSimultaneousSites, averageDelayDays,
      //   repeatDefectRate (crewSize / escalationLoad already matched).
      if (data['nextAvailableDate'] != null) {
        _nextAvailable = DateTime.tryParse(
          data['nextAvailableDate'].toString(),
        );
      }
      _maxSitesCtrl.text = (data['maxSimultaneousSites'] ?? '').toString();
      _avgDelayCtrl.text = (data['averageDelayDays'] ?? '').toString();
      _crewSizeCtrl.text = (data['crewSize'] ?? '').toString();
      _escalationLoadCtrl.text = (data['escalationLoad'] ?? '').toString();
      _defectRateCtrl.text = (data['repeatDefectRate'] ?? '').toString();

      _gstinCtrl.text = data['gstin']?.toString() ?? '';
      _panCtrl.text = data['pan']?.toString() ?? '';
      _tanCtrl.text = data['tan']?.toString() ?? '';
      _msmeCtrl.text = data['msmeNo']?.toString() ?? '';
      _cinCtrl.text = data['cin']?.toString() ?? '';

      // Guard against '' from the backend — an empty string isn't a valid
      // dropdown value and would otherwise crash the DropdownButton.
      final rawBusinessStructure = data['businessStructure']?.toString();
      _businessStructure =
          (rawBusinessStructure != null &&
              rawBusinessStructure.isNotEmpty &&
              _businessStructureOptions.contains(rawBusinessStructure))
          ? rawBusinessStructure
          : null;

      _bankNameCtrl.text = data['bankName']?.toString() ?? '';
      _accountHolderCtrl.text = data['accHolderName']?.toString() ?? '';
      _accountNumberCtrl.text = data['bankAccNo']?.toString() ?? '';
      _ifscCtrl.text = data['ifscCode']?.toString() ?? '';
      _branchCtrl.text = data['bankBranch']?.toString() ?? '';
      _upiCtrl.text = data['upiId']?.toString() ?? '';
      _paymentTermsCtrl.text =
          data['paymentTerms']?.toString() ?? 'Due on Receipt';
      _openingBalanceCtrl.text = (data['openingBalance'] ?? 0).toString();

      _existingShopImages = data['shopImages'] is List
          ? data['shopImages']
          : [];
      _existingDocuments = data['documents'] is List ? data['documents'] : [];

      setState(() => _isLoading = false);
    } else {
      setState(() {
        _isLoading = false;
        _error =
            response['message']?.toString() ?? 'Failed to load partner details';
      });
    }
  }

  void _addWork(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;
    if (!_works.contains(trimmed)) {
      setState(() => _works.add(trimmed));
    }
    _worksInputCtrl.clear();
  }

  Future<void> _pickShopImages() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isNotEmpty) {
      setState(() => _newShopImages.addAll(picked));
    }
  }

  Future<void> _pickDocuments() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
    );
    if (result != null) {
      setState(() => _newDocuments.addAll(result.files));
    }
  }

  Future<List<MultipartFile>> _shopImagesToMultipart() async {
    return Future.wait(
      _newShopImages.map(
        (f) => MultipartFile.fromFile(f.path, filename: f.name),
      ),
    );
  }

  Future<List<MultipartFile>> _documentsToMultipart() async {
    final files = _newDocuments.where((f) => f.path != null).toList();
    return Future.wait(
      files.map((f) => MultipartFile.fromFile(f.path!, filename: f.name)),
    );
  }

  Future<void> _save() async {
    if (_firstNameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Partner name is required',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    if (widget.isEdit) {
      final response = await ExecutionPartnerService.updateExecutionPartner(
        widget.executionPartnerId!,
        firstName: _firstNameCtrl.text.trim(),
        companyName: _companyNameCtrl.text.trim(),
        category: _categoryCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _mobileCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        mapUrl: _mapUrlCtrl.text.trim(),
        openingBalance: double.tryParse(_openingBalanceCtrl.text.trim()),
        works: _works,
        nextAvailable: _nextAvailable,
        maxSimultaneousSites: int.tryParse(_maxSitesCtrl.text.trim()),
        averageDelayDays: int.tryParse(_avgDelayCtrl.text.trim()),
        crewSize: int.tryParse(_crewSizeCtrl.text.trim()),
        escalationLoad: int.tryParse(_escalationLoadCtrl.text.trim()),
        defectRate: double.tryParse(_defectRateCtrl.text.trim()),
        gstin: _gstinCtrl.text.trim(),
        panNumber: _panCtrl.text.trim(),
        tanNumber: _tanCtrl.text.trim(),
        msmeNo: _msmeCtrl.text.trim(),
        cin: _cinCtrl.text.trim(),
        businessStructure: _businessStructure,
        bankName: _bankNameCtrl.text.trim(),
        accountHolder: _accountHolderCtrl.text.trim(),
        accountNumber: _accountNumberCtrl.text.trim(),
        ifscCode: _ifscCtrl.text.trim(),
        branch: _branchCtrl.text.trim(),
        upiId: _upiCtrl.text.trim(),
        paymentTerms: _paymentTermsCtrl.text.trim(),
      );

      if (!mounted) return;

      if (response['ok'] != true) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response['message']?.toString() ?? 'Update failed',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
        return;
      }

      // Append any newly picked images/documents (edit mode only supports
      // appending, per the documented API — no per-file delete endpoint given)
      if (_newDocuments.isNotEmpty) {
        final docs = await _documentsToMultipart();
        await ExecutionPartnerService.updateDocuments(
          widget.executionPartnerId!,
          docs,
        );
      }
      if (_newShopImages.isNotEmpty) {
        final imgs = await _shopImagesToMultipart();
        await ExecutionPartnerService.updateShopImages(
          widget.executionPartnerId!,
          imgs,
        );
      }

      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Partner updated',
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      Navigator.pop(context, true);
      return;
    }

    // Create flow
    final docs = await _documentsToMultipart();
    final imgs = await _shopImagesToMultipart();

    final createResponse = await ExecutionPartnerService.createExecutionPartner(
      organizationId: widget.organizationId,
      firstName: _firstNameCtrl.text.trim(),
      companyName: _companyNameCtrl.text.trim().isEmpty
          ? null
          : _companyNameCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      phone: _mobileCtrl.text.trim().isEmpty ? null : _mobileCtrl.text.trim(),
      location: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      openingBalance: double.tryParse(_openingBalanceCtrl.text.trim()),
      works: _works.isEmpty ? null : _works,
      mapUrl: _mapUrlCtrl.text.trim().isEmpty ? null : _mapUrlCtrl.text.trim(),
      files: docs.isEmpty ? null : docs,
      shopImages: imgs.isEmpty ? null : imgs,
    );

    if (!mounted) return;

    if (createResponse['ok'] != true) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            createResponse['message']?.toString() ?? 'Failed to create partner',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
      return;
    }

    final newId =
        (createResponse['data']?['_id'] ?? createResponse['data']?['id'])
            ?.toString();

    final hasExtraFields =
        _categoryCtrl.text.trim().isNotEmpty ||
        _gstinCtrl.text.trim().isNotEmpty ||
        _panCtrl.text.trim().isNotEmpty ||
        _tanCtrl.text.trim().isNotEmpty ||
        _msmeCtrl.text.trim().isNotEmpty ||
        _cinCtrl.text.trim().isNotEmpty ||
        _businessStructure != null ||
        _bankNameCtrl.text.trim().isNotEmpty ||
        _accountHolderCtrl.text.trim().isNotEmpty ||
        _accountNumberCtrl.text.trim().isNotEmpty ||
        _ifscCtrl.text.trim().isNotEmpty ||
        _branchCtrl.text.trim().isNotEmpty ||
        _upiCtrl.text.trim().isNotEmpty ||
        _nextAvailable != null ||
        _maxSitesCtrl.text.trim().isNotEmpty ||
        _avgDelayCtrl.text.trim().isNotEmpty ||
        _crewSizeCtrl.text.trim().isNotEmpty ||
        _escalationLoadCtrl.text.trim().isNotEmpty ||
        _defectRateCtrl.text.trim().isNotEmpty;

    if (newId != null && hasExtraFields) {
      final updateResponse =
          await ExecutionPartnerService.updateExecutionPartner(
            newId,
            category: _categoryCtrl.text.trim(),
            nextAvailable: _nextAvailable,
            maxSimultaneousSites: int.tryParse(_maxSitesCtrl.text.trim()),
            averageDelayDays: int.tryParse(_avgDelayCtrl.text.trim()),
            crewSize: int.tryParse(_crewSizeCtrl.text.trim()),
            escalationLoad: int.tryParse(_escalationLoadCtrl.text.trim()),
            defectRate: double.tryParse(_defectRateCtrl.text.trim()),
            gstin: _gstinCtrl.text.trim(),
            panNumber: _panCtrl.text.trim(),
            tanNumber: _tanCtrl.text.trim(),
            msmeNo: _msmeCtrl.text.trim(),
            cin: _cinCtrl.text.trim(),
            businessStructure: _businessStructure,
            bankName: _bankNameCtrl.text.trim(),
            accountHolder: _accountHolderCtrl.text.trim(),
            accountNumber: _accountNumberCtrl.text.trim(),
            ifscCode: _ifscCtrl.text.trim(),
            branch: _branchCtrl.text.trim(),
            upiId: _upiCtrl.text.trim(),
            paymentTerms: _paymentTermsCtrl.text.trim(),
          );
      if (updateResponse['ok'] != true && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Partner created, but some additional details failed to save',
              style: TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
      }
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Partner created',
          style: TextStyle(fontFamily: 'Poppins'),
        ),
      ),
    );
    Navigator.pop(context, true);
  }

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
            title: Text(
              widget.isEdit ? 'Edit Partner' : 'Create Partner',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: r.fs(17),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            actions: [
              if (!_isLoading && _error == null)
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
                      'Save',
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
              onPressed: _fetchPartner,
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
          icon: Icons.info_outline,
          title: 'Basic Information',
          child: Column(
            children: [
              _field(
                r,
                label: 'Partner Name *',
                controller: _firstNameCtrl,
                hint: 'E.g. John Doe',
              ),
              SizedBox(height: r.space(12)),
              _field(
                r,
                label: 'Company Name',
                controller: _companyNameCtrl,
                hint: 'Legal Company Name',
              ),
              SizedBox(height: r.space(12)),
              _field(
                r,
                label: 'Category',
                controller: _categoryCtrl,
                hint: 'E.g. Modular Kitchen, Electrical',
              ),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.image_outlined,
          title: 'Shop Images',
          trailing: TextButton.icon(
            onPressed: _pickShopImages,
            icon: const Icon(
              Icons.add_photo_alternate_outlined,
              color: AppColors.accentBlue,
              size: 18,
            ),
            label: const Text(
              'Add Image',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          child: _buildImagesGrid(r),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.location_on_outlined,
          title: 'Contact & Location',
          child: Column(
            children: [
              _field(
                r,
                label: 'Address',
                controller: _addressCtrl,
                hint: 'Enter full address including pincode',
                maxLines: 2,
              ),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'Email Address',
                  controller: _emailCtrl,
                  hint: 'email@example.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                _field(
                  r,
                  label: 'Google Map Link',
                  controller: _mapUrlCtrl,
                  hint: 'https://maps.app.goo.gl...',
                ),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'Mobile Number',
                  controller: _mobileCtrl,
                  hint: '10 Digit Mobile',
                  keyboardType: TextInputType.phone,
                ),
                _field(
                  r,
                  label: 'Work / Landline',
                  controller: _landlineCtrl,
                  hint: 'STD + Number',
                  keyboardType: TextInputType.phone,
                ),
              ]),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.build_outlined,
          title: 'Service Specialization',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _worksInputCtrl,
                onSubmitted: _addWork,
                style: const TextStyle(fontFamily: 'Poppins', fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Type and press Enter',
                  hintStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                  filled: true,
                  fillColor: AppColors.bgItem,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              SizedBox(height: r.space(6)),
              Text(
                'Press enter to add multiple specializations (e.g. Electrical, Carpentry)',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: r.fs(10.5),
                  color: AppColors.textMuted,
                ),
              ),
              if (_works.isNotEmpty) ...[
                SizedBox(height: r.space(10)),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _works
                      .map(
                        (w) => Chip(
                          label: Text(
                            w,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: AppColors.bgItem,
                          deleteIcon: const Icon(Icons.close, size: 16),
                          onDeleted: () => setState(() => _works.remove(w)),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.speed_outlined,
          title: 'Capacity & Performance Tracker',
          child: Column(
            children: [
              _dateField(
                r,
                label: 'Next Available',
                value: _nextAvailable,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => _nextAvailable = picked);
                },
              ),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'Max Sites (Simultaneously)',
                  controller: _maxSitesCtrl,
                  keyboardType: TextInputType.number,
                ),
                _field(
                  r,
                  label: 'Avg. Delay (Days)',
                  controller: _avgDelayCtrl,
                  keyboardType: TextInputType.number,
                ),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'Crew Size',
                  controller: _crewSizeCtrl,
                  keyboardType: TextInputType.number,
                ),
                _field(
                  r,
                  label: 'Escalation Load',
                  controller: _escalationLoadCtrl,
                  keyboardType: TextInputType.number,
                ),
              ]),
              SizedBox(height: r.space(12)),
              _field(
                r,
                label: 'Defect Rate (%)',
                controller: _defectRateCtrl,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.description_outlined,
          title: 'Tax & Statutory Details',
          child: Column(
            children: [
              _fieldRow(r, [
                _field(
                  r,
                  label: 'GSTIN',
                  controller: _gstinCtrl,
                  hint: 'GSTIN',
                ),
                _field(
                  r,
                  label: 'PAN Number',
                  controller: _panCtrl,
                  hint: 'PAN',
                ),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'TAN Number',
                  controller: _tanCtrl,
                  hint: 'TAN',
                ),
                _field(
                  r,
                  label: 'MSME No',
                  controller: _msmeCtrl,
                  hint: 'Udyam',
                ),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'CIN (Pvt Ltd)',
                  controller: _cinCtrl,
                  hint: 'CIN',
                ),
                _dropdownField(
                  r,
                  label: 'Business Structure',
                  value: _businessStructure,
                  items: _businessStructureOptions,
                  onChanged: (v) => setState(() => _businessStructure = v),
                ),
              ]),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.account_balance_outlined,
          title: 'Banking & Financials',
          child: Column(
            children: [
              _fieldRow(r, [
                _field(r, label: 'Bank Name', controller: _bankNameCtrl),
                _field(
                  r,
                  label: 'Account Holder',
                  controller: _accountHolderCtrl,
                ),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'Account Number',
                  controller: _accountNumberCtrl,
                  keyboardType: TextInputType.number,
                ),
                _field(r, label: 'IFSC Code', controller: _ifscCtrl),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(r, label: 'Branch', controller: _branchCtrl),
                _field(r, label: 'UPI ID', controller: _upiCtrl),
              ]),
              SizedBox(height: r.space(12)),
              _fieldRow(r, [
                _field(
                  r,
                  label: 'Payment Terms',
                  controller: _paymentTermsCtrl,
                ),
                _field(
                  r,
                  label: 'Opening Balance',
                  controller: _openingBalanceCtrl,
                  keyboardType: TextInputType.number,
                ),
              ]),
            ],
          ),
        ),
        SizedBox(height: r.space(14)),
        _sectionCard(
          r,
          icon: Icons.upload_file_outlined,
          title: 'Upload Documents',
          trailing: TextButton.icon(
            onPressed: _pickDocuments,
            icon: const Icon(
              Icons.attach_file,
              color: AppColors.accentBlue,
              size: 18,
            ),
            label: const Text(
              'Add File',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.accentBlue,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          child: _buildDocumentsList(r),
        ),
        SizedBox(height: r.space(24)),
      ],
    );
  }

  Widget _buildImagesGrid(ResponsiveHelper r) {
    final totalCount = _existingShopImages.length + _newShopImages.length;
    if (totalCount == 0) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: r.space(24)),
        decoration: BoxDecoration(
          color: AppColors.bgMain,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.storefront_outlined,
              color: AppColors.textMuted,
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              'No images uploaded',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // Existing (already-uploaded) shop images — tapping opens the full
        // image via the device's default viewer/browser.
        ..._existingShopImages.map((img) {
          final url = img is Map
              ? (img['url']?.toString() ?? '')
              : img.toString();
          return GestureDetector(
            onTap: () => _openUrl(url),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                url,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 72,
                  height: 72,
                  color: AppColors.bgMain,
                  child: const Icon(
                    Icons.broken_image,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
          );
        }),
        // Newly picked local images (not yet uploaded) — tapping opens a
        // local file preview.
        ..._newShopImages.map(
          (f) => Stack(
            children: [
              GestureDetector(
                onTap: () => _openUrl(Uri.file(f.path).toString()),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    io.File(f.path),
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: GestureDetector(
                  onTap: () => setState(() => _newShopImages.remove(f)),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentsList(ResponsiveHelper r) {
    final totalCount = _existingDocuments.length + _newDocuments.length;
    if (totalCount == 0) {
      return GestureDetector(
        onTap: _pickDocuments,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: r.space(24)),
          decoration: BoxDecoration(
            color: AppColors.bgMain,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.borderColor.withOpacity(0.2),
              style: BorderStyle.solid,
            ),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_upload_outlined,
                color: AppColors.textMuted,
                size: 32,
              ),
              SizedBox(height: 8),
              Text(
                'Click to upload files',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: 12.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'PDF, PNG, JPG',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Existing (already-uploaded) documents — tapping opens the file via
        // the device's default viewer/browser (PDF viewer, image gallery, etc).
        ..._existingDocuments.map((doc) {
          final name = doc is Map
              ? (doc['originalName']?.toString() ?? 'Document')
              : doc.toString();
          final url = doc is Map ? (doc['url']?.toString() ?? '') : '';
          return _fileRow(
            r,
            name,
            onRemove: null,
            onTap: url.isNotEmpty ? () => _openUrl(url) : null,
          );
        }),
        // Newly picked local documents (not yet uploaded) — tapping opens a
        // local file preview.
        ..._newDocuments.map(
          (f) => _fileRow(
            r,
            f.name,
            onRemove: () => setState(() => _newDocuments.remove(f)),
            onTap: f.path != null
                ? () => _openUrl(Uri.file(f.path!).toString())
                : null,
          ),
        ),
      ],
    );
  }

  Widget _fileRow(
    ResponsiveHelper r,
    String name, {
    VoidCallback? onRemove,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: EdgeInsets.only(bottom: r.space(8)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.insert_drive_file_outlined,
              color: AppColors.accentBlue,
              size: 18,
            ),
            SizedBox(width: r.space(8)),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12.5,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onRemove != null)
              IconButton(
                icon: const Icon(
                  Icons.close,
                  size: 16,
                  color: Colors.redAccent,
                ),
                onPressed: onRemove,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ),
    );
  }

  // ── Section card — colored left accent strip, matching the pincode
  // module's card language (Regional Audit / Initialize Pincode) instead of
  // a flat shadowed white card. ─────────────────────────────────────────────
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
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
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
                      fontSize: r.fs(11.5),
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
    TextInputType? keyboardType,
    int maxLines = 1,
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
          maxLines: maxLines,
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
              fontSize: 12.5,
            ),
            filled: true,
            fillColor: AppColors.bgItem,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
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

  Widget _dateField(
    ResponsiveHelper r, {
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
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
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 15,
                  color: AppColors.textSecond,
                ),
                SizedBox(width: r.space(8)),
                Text(
                  value != null
                      ? '${value.day.toString().padLeft(2, '0')}-${value.month.toString().padLeft(2, '0')}-${value.year}'
                      : 'dd-mm-yyyy',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: r.fs(13),
                    color: value != null
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Fixed: guard `value` against the items list before passing it to
  // DropdownButton, matching the pincode module's dropdowns. Without this,
  // any businessStructure value not present in items (including '') throws
  // "There should be exactly one item with [DropdownButton]'s value". ─────
  Widget _dropdownField(
    ResponsiveHelper r, {
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: (value != null && items.contains(value)) ? value : null,
              hint: const Text(
                'Select...',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textMuted,
                  fontSize: 13,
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
                fontSize: 13,
              ),
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}
