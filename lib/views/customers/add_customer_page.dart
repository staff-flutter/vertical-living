// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:dio/dio.dart';
// import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';

// class AddCustomerPage extends StatefulWidget {
//   final String organizationId;

//   const AddCustomerPage({Key? key, required this.organizationId}) : super(key: key);

//   @override
//   _AddCustomerPageState createState() => _AddCustomerPageState();
// }

// class _AddCustomerPageState extends State<AddCustomerPage> {
//   final _formKey = GlobalKey<FormState>();

//   // Form fields
//   final _firstNameController = TextEditingController();
//   final _companyNameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _mobileController = TextEditingController();
//   final _workPhoneController = TextEditingController();
//   final _panController = TextEditingController();
//   final _tanController = TextEditingController();
//   final _gstinController = TextEditingController();
//   final _bankNameController = TextEditingController();
//   final _bankBranchController = TextEditingController();
//   final _bankAccNoController = TextEditingController();
//   final _ifscCodeController = TextEditingController();
//   final _accHolderNameController = TextEditingController();

//   String _language = 'English';
//   String _currency = 'INR - Indian Rupee';
//   List<File> _pickedFiles = [];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Create Customer'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.save),
//             onPressed: _saveCustomer,
//           )
//         ],
//       ),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildSectionHeader('Basic Information'),
//               _buildTextFormField(_firstNameController, 'Full Name', required: true),
//               _buildTextFormField(_companyNameController, 'Company Name'),
//               _buildTextFormField(_emailController, 'Email Address'),
//               _buildTextFormField(_mobileController, 'Mobile Number'),
//               _buildTextFormField(_workPhoneController, 'Work Phone'),
//               const SizedBox(height: 20),
//               _buildSectionHeader('Statutory & Settings'),
//               _buildTextFormField(_panController, 'PAN Number'),
//               _buildTextFormField(_tanController, 'TAN Number'),
//               _buildTextFormField(_gstinController, 'GSTIN'),
//               _buildDropdown('Language', _language, [
//                 'English',
//               ], (val) => setState(() => _language = val!)),
//               _buildDropdown('Currency', _currency, [
//                 'INR - Indian Rupee',
//               ], (val) => setState(() => _currency = val!)),
//               const SizedBox(height: 20),
//               _buildSectionHeader('Banking Details'),
//               _buildTextFormField(_bankNameController, 'Bank Name'),
//               _buildTextFormField(_bankBranchController, 'Branch'),
//               _buildTextFormField(_bankAccNoController, 'Account Number'),
//               _buildTextFormField(_ifscCodeController, 'IFSC Code'),
//               _buildTextFormField(_accHolderNameController, 'Account Holder'),
//               const SizedBox(height: 20),
//               _buildSectionHeader('Upload Documents'),
//               _buildFileUpload(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10.0),
//       child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//     );
//   }

//   Widget _buildTextFormField(TextEditingController controller, String label, {bool required = false}) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
//         validator: required ? (value) {
//           if (value == null || value.isEmpty) {
//             return '$label is required';
//           }
//           return null;
//         } : null,
//       ),
//     );
//   }

//   Widget _buildDropdown(
//       String label, String value, List<String> items, ValueChanged<String?> onChanged) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: DropdownButtonFormField<String>(
//         value: value,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
//         items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
//         onChanged: onChanged,
//       ),
//     );
//   }

//   Widget _buildFileUpload() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         ElevatedButton.icon(
//           onPressed: _pickFiles,
//           icon: const Icon(Icons.upload_file),
//           label: const Text('Click to upload files'),
//         ),
//         if (_pickedFiles.isNotEmpty)
//           Wrap(
//             spacing: 8.0,
//             children: _pickedFiles.map((file) => Chip(label: Text(file.path.split('/').last))).toList(),
//           )
//       ],
//     );
//   }

//   void _pickFiles() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
//     if (result != null) {
//       setState(() {
//         _pickedFiles = result.paths.map((path) => File(path!)).toList();
//       });
//     }
//   }

//   void _saveCustomer() async {
//     if (_formKey.currentState!.validate()) {
//       // Show loading indicator
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => const Center(child: CircularProgressIndicator()),
//       );

//       try {
//         final formData = FormData();

//         // Add form fields
//         formData.fields.addAll([
//           MapEntry('organizationId', widget.organizationId),
//           MapEntry('firstName', _firstNameController.text.trim()),
//           MapEntry('companyName', _companyNameController.text.trim()),
//           MapEntry('email', _emailController.text.trim()),
//           MapEntry('phone', '{"work":"${_workPhoneController.text.trim()}","mobile":"${_mobileController.text.trim()}"}'),
//           MapEntry('language', _language),
//           MapEntry('currency', _currency),
//           MapEntry('pan', _panController.text.trim()),
//           MapEntry('tan', _tanController.text.trim()),
//           MapEntry('gstin', _gstinController.text.trim()),
//           MapEntry('bankAccNo', _bankAccNoController.text.trim()),
//           MapEntry('accHolderName', _accHolderNameController.text.trim()),
//           MapEntry('bankName', _bankNameController.text.trim()),
//           MapEntry('bankBranch', _bankBranchController.text.trim()),
//           MapEntry('ifscCode', _ifscCodeController.text.trim()),
//         ]);

//         // Add files to FormData
//         for (File file in _pickedFiles) {
//           formData.files.add(MapEntry(
//             'files',
//             await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
//           ));
//         }

//         final response = await CustomerSectionApiService.createCustomer(formData);
//         Navigator.pop(context); // Close loading dialog

//         if (response.success) {
//           Navigator.pop(context, true); // Close page
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(content: Text('Customer created successfully')),
//           );
//         } else {
//           throw Exception(response.message);
//         }
//       } catch (e) {
//         Navigator.pop(context); // Close loading dialog
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to create customer: $e')),
//         );
//       }
//     }
//   }
// }
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class AddCustomerPage extends StatefulWidget {
  final String organizationId;
  const AddCustomerPage({Key? key, required this.organizationId})
    : super(key: key);

  @override
  _AddCustomerPageState createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _firstNameCtrl = TextEditingController();
  final _companyNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _workPhoneCtrl = TextEditingController();
  final _panCtrl = TextEditingController();
  final _tanCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  final _bankNameCtrl = TextEditingController();
  final _bankBranchCtrl = TextEditingController();
  final _bankAccNoCtrl = TextEditingController();
  final _ifscCodeCtrl = TextEditingController();
  final _accHolderNameCtrl = TextEditingController();

  String _language = 'English';
  String _currency = 'INR - Indian Rupee';
  List<File> _pickedFiles = [];
  bool _submitting = false;

  static const List<String> _languageOptions = [
    'English',
    'Hindi',
    'Tamil',
    'Telugu',
    'Kannada',
  ];
  static const List<String> _currencyOptions = [
    'INR - Indian Rupee',
    'USD - US Dollar',
    'EUR - Euro',
    'GBP - British Pound',
  ];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _companyNameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _workPhoneCtrl.dispose();
    _panCtrl.dispose();
    _tanCtrl.dispose();
    _gstinCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankBranchCtrl.dispose();
    _bankAccNoCtrl.dispose();
    _ifscCodeCtrl.dispose();
    _accHolderNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          final existing = _pickedFiles.map((f) => f.path).toSet();
          final newFiles = result.files
              .where((f) => f.path != null && !existing.contains(f.path))
              .map((f) => File(f.path!))
              .toList();
          _pickedFiles.addAll(newFiles);
        });
      }
    } catch (e) {
      _showSnack('Failed to pick files: $e');
    }
  }

  Future<void> _saveCustomer() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final formData = FormData();

      formData.fields.addAll([
        MapEntry('organizationId', widget.organizationId),
        MapEntry('firstName', _firstNameCtrl.text.trim()),
        MapEntry('companyName', _companyNameCtrl.text.trim()),
        MapEntry('email', _emailCtrl.text.trim()),
        MapEntry(
          'phone',
          '{"work":"${_workPhoneCtrl.text.trim()}","mobile":"${_mobileCtrl.text.trim()}"}',
        ),
        MapEntry('language', _language),
        MapEntry('currency', _currency),
        MapEntry('pan', _panCtrl.text.trim()),
        MapEntry('tan', _tanCtrl.text.trim()),
        MapEntry('gstin', _gstinCtrl.text.trim()),
        MapEntry('bankAccNo', _bankAccNoCtrl.text.trim()),
        MapEntry('accHolderName', _accHolderNameCtrl.text.trim()),
        MapEntry('bankName', _bankNameCtrl.text.trim()),
        MapEntry('bankBranch', _bankBranchCtrl.text.trim()),
        MapEntry('ifscCode', _ifscCodeCtrl.text.trim()),
      ]);

      for (File file in _pickedFiles) {
        formData.files.add(
          MapEntry(
            'files',
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
            ),
          ),
        );
      }

      final response = await CustomerSectionApiService.createCustomer(formData);

      if (response.success) {
        if (mounted) Navigator.pop(context, true);
      } else {
        _showSnack(response.message);
      }
    } catch (e) {
      _showSnack('Failed to create customer: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.textSecond,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: _buildAppBar(r),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: EdgeInsets.all(r.getSpacing(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBasicInfoCard(r),
                const SizedBox(height: 14),
                _buildStatutoryCard(r),
                const SizedBox(height: 14),
                _buildBankingCard(r),
                const SizedBox(height: 14),
                _buildDocumentsCard(r),
                const SizedBox(height: 24),
              ],
            ),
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
    bottom: PreferredSize(
      preferredSize: const Size.fromHeight(1),
      child: Container(
        height: 1,
        color: AppColors.borderColor.withOpacity(0.2),
      ),
    ),
    leading: IconButton(
      icon: const Icon(
        Icons.arrow_back_ios_new_rounded,
        color: AppColors.textPrimary,
        size: 18,
      ),
      onPressed: () => Navigator.of(context).pop(false),
    ),
    title: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create Customer',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          'Fill in details',
          style: TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    ),
    actions: [
      Padding(
        padding: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: _submitting ? null : AppColors.gradient,
            color: _submitting ? AppColors.bgItem : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: ElevatedButton(
            onPressed: _submitting ? null : _saveCustomer,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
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
                    'Save Customer',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(false),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.bgItem,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: AppColors.textSecond,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );

  // ── Basic Info ─────────────────────────────────────────────────────────────

  Widget _buildBasicInfoCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.person_outline_rounded,
      title: 'Basic Information',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fieldLabel('Full Name *', r),
          const SizedBox(height: 6),
          TextFormField(
            controller: _firstNameCtrl,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter full name', r),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Full name is required'
                : null,
          ),
          const SizedBox(height: 12),

          _fieldLabel('Company Name', r),
          const SizedBox(height: 6),
          TextFormField(
            controller: _companyNameCtrl,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter company name', r),
          ),
          const SizedBox(height: 12),

          _fieldLabel('Email Address', r),
          const SizedBox(height: 6),
          TextFormField(
            controller: _emailCtrl,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter email address', r),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Mobile Number', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _mobileCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Mobile', r),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Work Phone', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _workPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Work phone', r),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Statutory ──────────────────────────────────────────────────────────────

  Widget _buildStatutoryCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.gavel_outlined,
      title: 'Statutory & Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('PAN Number', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _panCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter PAN', r),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('TAN Number', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _tanCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter TAN', r),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _fieldLabel('GSTIN', r),
          const SizedBox(height: 6),
          TextFormField(
            controller: _gstinCtrl,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter GSTIN', r),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Language', r),
                    const SizedBox(height: 6),
                    _styledDropdown(
                      child: DropdownButton<String>(
                        value: _language,
                        isExpanded: true,
                        dropdownColor: AppColors.bgSurface,
                        style: TextStyle(
                          fontSize: r.getFontSize(13),
                          color: AppColors.textPrimary,
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.accentBlue,
                          size: 20,
                        ),
                        items: _languageOptions
                            .map(
                              (l) => DropdownMenuItem(
                                value: l,
                                child: Text(
                                  l,
                                  style: TextStyle(
                                    fontSize: r.getFontSize(13),
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _language = v ?? _language),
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
                    _fieldLabel('Currency', r),
                    const SizedBox(height: 6),
                    _styledDropdown(
                      child: DropdownButton<String>(
                        value: _currency,
                        isExpanded: true,
                        dropdownColor: AppColors.bgSurface,
                        style: TextStyle(
                          fontSize: r.getFontSize(13),
                          color: AppColors.textPrimary,
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.accentBlue,
                          size: 20,
                        ),
                        items: _currencyOptions
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(
                                  c,
                                  style: TextStyle(
                                    fontSize: r.getFontSize(12),
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _currency = v ?? _currency),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Banking ────────────────────────────────────────────────────────────────

  Widget _buildBankingCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.account_balance_outlined,
      title: 'Banking Details',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Bank Name', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _bankNameCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter bank name', r),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Branch', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _bankBranchCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter branch', r),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          _fieldLabel('Account Number', r),
          const SizedBox(height: 6),
          TextFormField(
            controller: _bankAccNoCtrl,
            keyboardType: TextInputType.number,
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textPrimary,
            ),
            decoration: _inputDec('Enter account number', r),
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('IFSC Code', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _ifscCodeCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter IFSC', r),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fieldLabel('Account Holder', r),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _accHolderNameCtrl,
                      style: TextStyle(
                        fontSize: r.getFontSize(13),
                        color: AppColors.textPrimary,
                      ),
                      decoration: _inputDec('Enter holder name', r),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Documents ──────────────────────────────────────────────────────────────

  Widget _buildDocumentsCard(ResponsiveHelper r) {
    return _card(
      r: r,
      icon: Icons.upload_file_outlined,
      title: 'Upload Documents',
      child: Column(
        children: [
          GestureDetector(
            onTap: _pickFiles,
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
                    color: AppColors.accentBlue,
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap to upload files',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: r.getFontSize(12),
                    ),
                  ),
                  Text(
                    'JPG, PNG, PDF supported',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: r.getFontSize(10),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_pickedFiles.isNotEmpty) ...[
            const SizedBox(height: 10),
            ..._pickedFiles.asMap().entries.map((entry) {
              final i = entry.key;
              final file = entry.value;
              final name = file.path.split('/').last;
              final ext = name.split('.').last.toLowerCase();
              final isPdf = ext == 'pdf';
              final sizeKb = file.existsSync() ? file.lengthSync() / 1024 : 0.0;

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isPdf
                            ? Icons.picture_as_pdf_outlined
                            : Icons.image_outlined,
                        color: isPdf ? Colors.red : AppColors.accentBlue,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              fontSize: r.getFontSize(12),
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${sizeKb.toStringAsFixed(1)} KB',
                            style: TextStyle(
                              fontSize: r.getFontSize(10),
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _pickedFiles.removeAt(i)),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 14,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // ── Shared helpers ─────────────────────────────────────────────────────────

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
  );

  Widget _styledDropdown({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: DropdownButtonHideUnderline(child: child),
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

  InputDecoration _inputDec(String hint, ResponsiveHelper r) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(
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
      borderSide: const BorderSide(color: Colors.redAccent, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
  );
}
