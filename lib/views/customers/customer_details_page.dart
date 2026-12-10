// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:dio/dio.dart';
// import 'package:vertical_living/models/accounting/customer.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';

// class CustomerDetailsPage extends StatefulWidget {
//   final String customerId;

//   const CustomerDetailsPage({Key? key, required this.customerId}) : super(key: key);

//   @override
//   _CustomerDetailsPageState createState() => _CustomerDetailsPageState();
// }

// class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
//   final _formKey = GlobalKey<FormState>();
//   late Future<Customer> _customerFuture;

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
//   late Customer _customer;

//  @override
//   void initState() {
//     super.initState();
//     _customerFuture = _loadCustomer();

//   }

//   Future<Customer> _loadCustomer() async {
//     final response = await CustomerSectionApiService.getSingleCustomer(widget.customerId);
//     if (response.success && response.data != null) {
//       _customer = Customer.fromJson(response.data);
//       // Initialize form fields with customer data
//       _firstNameController.text = _customer.firstName;
//       _companyNameController.text = _customer.companyName;
//       _emailController.text = _customer.email;
//       _mobileController.text = _customer.phone.mobile;
//       _workPhoneController.text = _customer.phone.work;
//       _panController.text = _customer.pan;
//       _tanController.text = _customer.tan;
//       _gstinController.text = _customer.gstin;
//       _bankNameController.text = _customer.bankName;
//       _bankBranchController.text = _customer.bankBranch;
//       _bankAccNoController.text = _customer.bankAccNo;
//       _ifscCodeController.text = _customer.ifscCode;
//       _accHolderNameController.text = _customer.accHolderName;
//       _language = _customer.language;
//       _currency = _customer.currency;
//       return _customer;
//     } else {
//       throw Exception(response.message);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Edit Customer'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.save),
//             onPressed: _updateCustomer,
//           )
//         ],
//       ),
//       body: FutureBuilder<Customer>(
//         future: _customerFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else {
//             return SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildSectionHeader('Basic Information'),
//                     _buildTextFormField(_firstNameController, 'Full Name'),
//                     _buildTextFormField(_companyNameController, 'Company Name'),
//                     _buildTextFormField(_emailController, 'Email Address'),
//                     _buildTextFormField(_mobileController, 'Mobile Number'),
//                     _buildTextFormField(_workPhoneController, 'Work Phone'),
//                     const SizedBox(height: 20),
//                     _buildSectionHeader('Statutory & Settings'),
//                     _buildTextFormField(_panController, 'PAN Number'),
//                     _buildTextFormField(_tanController, 'TAN Number'),
//                     _buildTextFormField(_gstinController, 'GSTIN'),
//                     _buildDropdown('Language', _language, [
//                       'English',
//                     ], (val) => setState(() => _language = val!)),
//                     _buildDropdown('Currency', _currency, [
//                       'INR - Indian Rupee',
//                     ], (val) => setState(() => _currency = val!)),
//                     const SizedBox(height: 20),
//                     _buildSectionHeader('Banking Details'),
//                     _buildTextFormField(_bankNameController, 'Bank Name'),
//                     _buildTextFormField(_bankBranchController, 'Branch'),
//                     _buildTextFormField(_bankAccNoController, 'Account Number'),
//                     _buildTextFormField(_ifscCodeController, 'IFSC Code'),
//                     _buildTextFormField(_accHolderNameController, 'Account Holder'),
//                     const SizedBox(height: 20),
//                     _buildSectionHeader('Upload Documents'),
//                     _buildFileUpload(),
//                   ],
//                 ),
//               ),
//             );
//           }
//         },
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 10.0),
//       child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//     );
//   }

//   Widget _buildTextFormField(TextEditingController controller, String label) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: TextFormField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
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
//         // Existing documents
//         if (_customer.documents.isNotEmpty) ...[
//           const Text('Existing Documents:', style: TextStyle(fontWeight: FontWeight.w600)),
//           const SizedBox(height: 8),
//           GridView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 3,
//               crossAxisSpacing: 8,
//               mainAxisSpacing: 8,
//               childAspectRatio: 1,
//             ),
//             itemCount: _customer.documents.length,
//             itemBuilder: (context, index) {
//               final doc = _customer.documents[index];
//               final isImage = doc.type == 'image';

//               return GestureDetector(
//                 onTap: isImage ? () => _viewImage(doc.url, index) : null,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey.shade300),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Stack(
//                     children: [
//                       if (isImage)
//                         ClipRRect(
//                           borderRadius: BorderRadius.circular(8),
//                           child: Image.network(
//                             doc.url,
//                             fit: BoxFit.cover,
//                             width: double.infinity,
//                             height: double.infinity,
//                             errorBuilder: (context, error, stackTrace) =>
//                               const Icon(Icons.broken_image, size: 40),
//                           ),
//                         )
//                       else
//                         const Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.description, size: 40),
//                               SizedBox(height: 4),
//                               Text('Document', style: TextStyle(fontSize: 12)),
//                             ],
//                           ),
//                         ),
//                       Positioned(
//                         top: 4,
//                         right: 4,
//                         child: GestureDetector(
//                           onTap: () => _deleteDocument(doc.id),
//                           child: Container(
//                             padding: const EdgeInsets.all(2),
//                             decoration: const BoxDecoration(
//                               color: Colors.red,
//                               shape: BoxShape.circle,
//                             ),
//                             child: const Icon(Icons.close, color: Colors.white, size: 16),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//           const SizedBox(height: 16),
//         ],
//         // Upload new files
//         ElevatedButton.icon(
//           onPressed: _pickFiles,
//           icon: const Icon(Icons.upload_file),
//           label: const Text('Click to upload files'),
//         ),
//         if (_pickedFiles.isNotEmpty) ...[
//           const SizedBox(height: 8),
//           const Text('New Files:', style: TextStyle(fontWeight: FontWeight.w600)),
//           const SizedBox(height: 4),
//           Wrap(
//             spacing: 8.0,
//             children: _pickedFiles.map((file) => Chip(label: Text(file.path.split('/').last))).toList(),
//           ),
//         ]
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

//   void _viewImage(String imageUrl, int index) {
//     final imageUrls = _customer.documents
//         .where((doc) => doc.type == 'image')
//         .map((doc) => doc.url)
//         .toList();

//     showDialog(
//       context: context,
//       builder: (context) => Dialog(
//         backgroundColor: Colors.black,
//         child: Stack(
//           children: [
//             PageView.builder(
//               itemCount: imageUrls.length,
//               controller: PageController(initialPage: imageUrls.indexOf(imageUrl)),
//               itemBuilder: (context, index) => InteractiveViewer(
//                 child: Image.network(
//                   imageUrls[index],
//                   fit: BoxFit.contain,
//                   errorBuilder: (context, error, stackTrace) =>
//                     const Center(child: Icon(Icons.broken_image, color: Colors.white, size: 64)),
//                 ),
//               ),
//             ),
//             Positioned(
//               top: 40,
//               right: 20,
//               child: IconButton(
//                 onPressed: () => Navigator.pop(context),
//                 icon: const Icon(Icons.close, color: Colors.white, size: 30),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _deleteDocument(String docId) async {
//     // TODO: Implement document deletion API call
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Document deletion not implemented yet')),
//     );
//   }

//   void _updateCustomer() async {
//     if (_formKey.currentState!.validate()) {
//       // Show loading dialog
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => const AlertDialog(
//           content: Row(
//             children: [
//               CircularProgressIndicator(),
//               SizedBox(width: 16),
//               Text('Updating customer...'),
//             ],
//           ),
//         ),
//       );

//       try {
//         // First update customer data
//         final response = await CustomerSectionApiService.updateCustomer(
//           widget.customerId,
//           {
//             'organizationId': _customer.organizationId,
//             'firstName': _firstNameController.text,
//             'companyName': _companyNameController.text,
//             'email': _emailController.text,
//             'phone': {
//               'work': _workPhoneController.text,
//               'mobile': _mobileController.text,
//             },
//             'language': _language,
//             'currency': _currency,
//             'pan': _panController.text,
//             'tan': _tanController.text,
//             'gstin': _gstinController.text,
//             'bankAccNo': _bankAccNoController.text,
//             'accHolderName': _accHolderNameController.text,
//             'bankName': _bankNameController.text,
//             'bankBranch': _bankBranchController.text,
//             'ifscCode': _ifscCodeController.text,
//           },
//         );

//         if (response.success) {
//           // If there are new files, upload them
//           if (_pickedFiles.isNotEmpty) {
//             await _uploadDocuments();
//             }
//           Navigator.pop(context); // Close loading dialog
//           Navigator.pop(context, true);
//         } else {
//           Navigator.pop(context); // Close loading dialog
//           throw Exception(response.message);
//         }
//       } catch (e) {
//         Navigator.pop(context); // Close loading dialog
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to update customer: $e')),
//         );
//       }
//     }
//   }

//   Future<void> _uploadDocuments() async {
//     final formData = FormData();

//     for (File file in _pickedFiles) {
//       formData.files.add(MapEntry(
//         'files',
//         await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
//       ));
//     }

//     final response = await CustomerSectionApiService.updateCustomerDocument(widget.customerId, formData);
//     if (!response.success) {
//       throw Exception('Failed to upload documents: ${response.message}');
//     }
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/models/accounting/customer.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';

class CustomerDetailsPage extends StatefulWidget {
  final String customerId;
  const CustomerDetailsPage({Key? key, required this.customerId})
    : super(key: key);

  @override
  _CustomerDetailsPageState createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  late Future<Customer> _customerFuture;
  bool _isEditing = false;
  bool _saving = false;
  late Customer _customer;

  final _firstNameController = TextEditingController();
  final _companyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _workPhoneController = TextEditingController();
  final _panController = TextEditingController();
  final _tanController = TextEditingController();
  final _gstinController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankBranchController = TextEditingController();
  final _bankAccNoController = TextEditingController();
  final _ifscCodeController = TextEditingController();
  final _accHolderNameController = TextEditingController();

  String _language = 'English';
  String _currency = 'INR - Indian Rupee';
  List<File> _pickedFiles = [];

  @override
  void initState() {
    super.initState();
    _customerFuture = _loadCustomer();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _companyNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _workPhoneController.dispose();
    _panController.dispose();
    _tanController.dispose();
    _gstinController.dispose();
    _bankNameController.dispose();
    _bankBranchController.dispose();
    _bankAccNoController.dispose();
    _ifscCodeController.dispose();
    _accHolderNameController.dispose();
    super.dispose();
  }

  Future<Customer> _loadCustomer() async {
    final response = await CustomerSectionApiService.getSingleCustomer(
      widget.customerId,
    );
    if (response.success && response.data != null) {
      _customer = Customer.fromJson(response.data);
      _populateFields();
      return _customer;
    }
    throw Exception(response.message);
  }

  void _populateFields() {
    _firstNameController.text = _customer.firstName;
    _companyNameController.text = _customer.companyName;
    _emailController.text = _customer.email;
    _mobileController.text = _customer.phone.mobile;
    _workPhoneController.text = _customer.phone.work;
    _panController.text = _customer.pan;
    _tanController.text = _customer.tan;
    _gstinController.text = _customer.gstin;
    _bankNameController.text = _customer.bankName;
    _bankBranchController.text = _customer.bankBranch;
    _bankAccNoController.text = _customer.bankAccNo;
    _ifscCodeController.text = _customer.ifscCode;
    _accHolderNameController.text = _customer.accHolderName;
    _language = _customer.language.isNotEmpty ? _customer.language : 'English';
    _currency = _customer.currency.isNotEmpty
        ? _customer.currency
        : 'INR - Indian Rupee';
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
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
      body: FutureBuilder<Customer>(
        future: _customerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Failed to load customer',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }
          return SafeArea(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(r.getSpacing(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderBanner(r),
                    const SizedBox(height: 14),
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
          );
        },
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar(ResponsiveHelper r) => AppBar(
    backgroundColor: AppColors.bgSurface,
    elevation: 0,
    surfaceTintColor: Colors.transparent,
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
        Text(
          _isEditing ? 'Edit Customer' : 'Customer Details',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (!_isEditing)
          const Text(
            'Account › Customer › Details',
            style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    ),
    actions: [
      if (_isEditing)
        IconButton(
          icon: const Icon(Icons.close, color: AppColors.textSecond, size: 20),
          tooltip: 'Cancel',
          onPressed: () {
            setState(() {
              _isEditing = false;
              _pickedFiles = [];
              _populateFields();
            });
          },
        ),
      Padding(
        padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
        child: _isEditing
            ? DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _updateCustomer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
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
                      : const Icon(
                          Icons.save_outlined,
                          color: Colors.white,
                          size: 15,
                        ),
                  label: const Text(
                    'Save',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _isEditing = true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.white,
                    size: 15,
                  ),
                  label: const Text(
                    'Edit',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
      ),
    ],
  );

  // ── Header Banner ──────────────────────────────────────────────────────────

  Widget _buildHeaderBanner(ResponsiveHelper r) {
    final initials = _firstNameController.text.isNotEmpty
        ? _firstNameController.text[0].toUpperCase()
        : 'C';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentBlue.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _firstNameController.text.isNotEmpty
                      ? _firstNameController.text
                      : '—',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (_companyNameController.text.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _companyNameController.text,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (_emailController.text.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _emailController.text,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Basic Info Card ────────────────────────────────────────────────────────

  Widget _buildBasicInfoCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.person_outline,
    title: 'Basic Information',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel('Full Name', r),
        const SizedBox(height: 6),
        _isEditing
            ? _inputField(
                _firstNameController,
                'Enter full name',
                r,
                required: true,
              )
            : _readonlyField(
                _firstNameController.text.isNotEmpty
                    ? _firstNameController.text
                    : '—',
                r,
              ),
        const SizedBox(height: 12),
        _fieldLabel('Company Name', r),
        const SizedBox(height: 6),
        _isEditing
            ? _inputField(_companyNameController, 'Enter company name', r)
            : _readonlyField(
                _companyNameController.text.isNotEmpty
                    ? _companyNameController.text
                    : '—',
                r,
              ),
        const SizedBox(height: 12),
        _fieldLabel('Email Address', r),
        const SizedBox(height: 6),
        _isEditing
            ? _inputField(_emailController, 'Enter email', r)
            : _readonlyField(
                _emailController.text.isNotEmpty ? _emailController.text : '—',
                r,
              ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fieldLabel('Mobile', r),
                  const SizedBox(height: 6),
                  _isEditing
                      ? _inputField(_mobileController, 'Mobile number', r)
                      : _readonlyField(
                          _mobileController.text.isNotEmpty
                              ? _mobileController.text
                              : '—',
                          r,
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
                  _isEditing
                      ? _inputField(_workPhoneController, 'Work phone', r)
                      : _readonlyField(
                          _workPhoneController.text.isNotEmpty
                              ? _workPhoneController.text
                              : '—',
                          r,
                        ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Statutory Card ─────────────────────────────────────────────────────────

  Widget _buildStatutoryCard(ResponsiveHelper r) => _card(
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
                  _isEditing
                      ? _inputField(_panController, 'Enter PAN', r)
                      : _readonlyField(
                          _panController.text.isNotEmpty
                              ? _panController.text
                              : '—',
                          r,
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
                  _isEditing
                      ? _inputField(_tanController, 'Enter TAN', r)
                      : _readonlyField(
                          _tanController.text.isNotEmpty
                              ? _tanController.text
                              : '—',
                          r,
                        ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _fieldLabel('GSTIN', r),
        const SizedBox(height: 6),
        _isEditing
            ? _inputField(_gstinController, 'Enter GSTIN', r)
            : _readonlyField(
                _gstinController.text.isNotEmpty ? _gstinController.text : '—',
                r,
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
                  _isEditing
                      ? _styledDropdownField(
                          value: _language,
                          items: const ['English'],
                          onChanged: (v) => setState(() => _language = v!),
                        )
                      : _readonlyField(_language, r),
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
                  _isEditing
                      ? _styledDropdownField(
                          value: _currency,
                          items: const ['INR - Indian Rupee'],
                          onChanged: (v) => setState(() => _currency = v!),
                        )
                      : _readonlyField(_currency, r),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Banking Card ───────────────────────────────────────────────────────────

  Widget _buildBankingCard(ResponsiveHelper r) => _card(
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
                  _isEditing
                      ? _inputField(_bankNameController, 'Enter bank name', r)
                      : _readonlyField(
                          _bankNameController.text.isNotEmpty
                              ? _bankNameController.text
                              : '—',
                          r,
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
                  _isEditing
                      ? _inputField(_bankBranchController, 'Enter branch', r)
                      : _readonlyField(
                          _bankBranchController.text.isNotEmpty
                              ? _bankBranchController.text
                              : '—',
                          r,
                        ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _fieldLabel('Account Number', r),
        const SizedBox(height: 6),
        _isEditing
            ? _inputField(_bankAccNoController, 'Enter account number', r)
            : _readonlyField(
                _bankAccNoController.text.isNotEmpty
                    ? _bankAccNoController.text
                    : '—',
                r,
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
                  _isEditing
                      ? _inputField(_ifscCodeController, 'Enter IFSC code', r)
                      : _readonlyField(
                          _ifscCodeController.text.isNotEmpty
                              ? _ifscCodeController.text
                              : '—',
                          r,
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
                  _isEditing
                      ? _inputField(
                          _accHolderNameController,
                          'Enter holder name',
                          r,
                        )
                      : _readonlyField(
                          _accHolderNameController.text.isNotEmpty
                              ? _accHolderNameController.text
                              : '—',
                          r,
                        ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );

  // ── Documents Card ─────────────────────────────────────────────────────────

  Widget _buildDocumentsCard(ResponsiveHelper r) => _card(
    r: r,
    icon: Icons.attach_file_outlined,
    title: 'Documents',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Existing docs
        if (_customer.documents.isNotEmpty) ...[
          Text(
            'Existing Documents',
            style: TextStyle(
              fontSize: r.getFontSize(12),
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: _customer.documents.length,
            itemBuilder: (context, index) {
              final doc = _customer.documents[index];
              final isImage = doc.type == 'image';
              return Container(
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
                child: Stack(
                  children: [
                    if (isImage)
                      GestureDetector(
                        onTap: () => _viewImage(doc.url, index),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            doc.url,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.broken_image,
                              size: 32,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.description_outlined,
                              size: 32,
                              color: AppColors.accentBlue,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Doc',
                              style: TextStyle(
                                fontSize: r.getFontSize(10),
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_isEditing)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _deleteDocument(doc.id),
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: const BoxDecoration(
                              color: Colors.red,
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
              );
            },
          ),
          const SizedBox(height: 14),
        ],

        // Upload new
        if (_isEditing) ...[
          GestureDetector(
            onTap: _pickFiles,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.3),
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.upload_file_outlined,
                    color: AppColors.accentBlue,
                    size: 28,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap to upload files',
                    style: TextStyle(
                      fontSize: r.getFontSize(13),
                      color: AppColors.accentBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_pickedFiles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '${_pickedFiles.length} file(s) selected',
              style: TextStyle(
                fontSize: r.getFontSize(12),
                color: AppColors.textSecond,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _pickedFiles
                  .map(
                    (f) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.bgItem,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        f.path.split('/').last,
                        style: TextStyle(
                          fontSize: r.getFontSize(11),
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ] else if (_customer.documents.isEmpty)
          Text(
            'No documents uploaded.',
            style: TextStyle(
              fontSize: r.getFontSize(13),
              color: AppColors.textMuted,
            ),
          ),
      ],
    ),
  );

  // ── Actions ────────────────────────────────────────────────────────────────

  void _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        _pickedFiles = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  void _viewImage(String imageUrl, int index) {
    final imageUrls = _customer.documents
        .where((d) => d.type == 'image')
        .map((d) => d.url)
        .toList();
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: imageUrls.length,
              controller: PageController(
                initialPage: imageUrls.indexOf(imageUrl),
              ),
              itemBuilder: (_, i) => InteractiveViewer(
                child: Image.network(
                  imageUrls[i],
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteDocument(String docId) {
    _showSnack('Document deletion not implemented yet');
  }

  void _updateCustomer() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final response = await CustomerSectionApiService.updateCustomer(
        widget.customerId,
        {
          'organizationId': _customer.organizationId,
          'firstName': _firstNameController.text,
          'companyName': _companyNameController.text,
          'email': _emailController.text,
          'phone': {
            'work': _workPhoneController.text,
            'mobile': _mobileController.text,
          },
          'language': _language,
          'currency': _currency,
          'pan': _panController.text,
          'tan': _tanController.text,
          'gstin': _gstinController.text,
          'bankAccNo': _bankAccNoController.text,
          'accHolderName': _accHolderNameController.text,
          'bankName': _bankNameController.text,
          'bankBranch': _bankBranchController.text,
          'ifscCode': _ifscCodeController.text,
        },
      );
      if (response.success) {
        if (_pickedFiles.isNotEmpty) await _uploadDocuments();
        setState(() {
          _isEditing = false;
          _pickedFiles = [];
          _customerFuture = _loadCustomer();
        });
        _showSnack('Customer updated successfully');
      } else {
        throw Exception(response.message);
      }
    } catch (e) {
      _showSnack('Failed to update: $e', isError: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _uploadDocuments() async {
    final formData = FormData();
    for (final file in _pickedFiles) {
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
    final response = await CustomerSectionApiService.updateCustomerDocument(
      widget.customerId,
      formData,
    );
    if (!response.success) {
      throw Exception('Failed to upload documents: ${response.message}');
    }
  }

  // ── Shared Helpers ─────────────────────────────────────────────────────────

  Widget _readonlyField(String value, ResponsiveHelper r) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Text(
      value,
      style: TextStyle(
        fontSize: r.getFontSize(13),
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _inputField(
    TextEditingController ctrl,
    String hint,
    ResponsiveHelper r, {
    bool required = false,
  }) => TextFormField(
    controller: ctrl,
    style: TextStyle(fontSize: r.getFontSize(13), color: AppColors.textPrimary),
    decoration: InputDecoration(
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
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 10),
    ),
    validator: required
        ? (v) => (v == null || v.trim().isEmpty) ? 'Required' : null
        : null,
  );

  Widget _styledDropdownField({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        dropdownColor: AppColors.bgSurface,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.accentBlue,
          size: 20,
        ),
        style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
        items: items
            .map(
              (i) => DropdownMenuItem(
                value: i,
                child: Text(
                  i,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    ),
  );

  Widget _fieldLabel(String label, ResponsiveHelper r) => Text(
    label,
    style: TextStyle(
      fontSize: r.getFontSize(12),
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  Widget _card({
    required ResponsiveHelper r,
    required IconData icon,
    required String title,
    required Widget child,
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
            ],
          ),
        ),
        Padding(padding: const EdgeInsets.all(14), child: child),
      ],
    ),
  );
}
