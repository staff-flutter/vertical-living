import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/models/accounting/customer.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';

class CustomerDetailsPage extends StatefulWidget {
  final String customerId;

  const CustomerDetailsPage({Key? key, required this.customerId}) : super(key: key);

  @override
  _CustomerDetailsPageState createState() => _CustomerDetailsPageState();
}

class _CustomerDetailsPageState extends State<CustomerDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  late Future<Customer> _customerFuture;

  // Form fields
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
  late Customer _customer;

 @override
  void initState() {
    super.initState();
    _customerFuture = _loadCustomer();

  }

  Future<Customer> _loadCustomer() async {
    final response = await CustomerSectionApiService.getSingleCustomer(widget.customerId);
    if (response.success && response.data != null) {
      _customer = Customer.fromJson(response.data);
      // Initialize form fields with customer data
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
      _language = _customer.language;
      _currency = _customer.currency;
      return _customer;
    } else {
      throw Exception(response.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Customer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _updateCustomer,
          )
        ],
      ),
      body: FutureBuilder<Customer>(
        future: _customerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader('Basic Information'),
                    _buildTextFormField(_firstNameController, 'Full Name'),
                    _buildTextFormField(_companyNameController, 'Company Name'),
                    _buildTextFormField(_emailController, 'Email Address'),
                    _buildTextFormField(_mobileController, 'Mobile Number'),
                    _buildTextFormField(_workPhoneController, 'Work Phone'),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Statutory & Settings'),
                    _buildTextFormField(_panController, 'PAN Number'),
                    _buildTextFormField(_tanController, 'TAN Number'),
                    _buildTextFormField(_gstinController, 'GSTIN'),
                    _buildDropdown('Language', _language, [
                      'English',
                    ], (val) => setState(() => _language = val!)),
                    _buildDropdown('Currency', _currency, [
                      'INR - Indian Rupee',
                    ], (val) => setState(() => _currency = val!)),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Banking Details'),
                    _buildTextFormField(_bankNameController, 'Bank Name'),
                    _buildTextFormField(_bankBranchController, 'Branch'),
                    _buildTextFormField(_bankAccNoController, 'Account Number'),
                    _buildTextFormField(_ifscCodeController, 'IFSC Code'),
                    _buildTextFormField(_accHolderNameController, 'Account Holder'),
                    const SizedBox(height: 20),
                    _buildSectionHeader('Upload Documents'),
                    _buildFileUpload(),
                  ],
                ),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildDropdown(
      String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildFileUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Existing documents
        if (_customer.documents.isNotEmpty) ...[
          const Text('Existing Documents:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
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
              
              return GestureDetector(
                onTap: isImage ? () => _viewImage(doc.url, index) : null,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Stack(
                    children: [
                      if (isImage)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            doc.url,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                            errorBuilder: (context, error, stackTrace) => 
                              const Icon(Icons.broken_image, size: 40),
                          ),
                        )
                      else
                        const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.description, size: 40),
                              SizedBox(height: 4),
                              Text('Document', style: TextStyle(fontSize: 12)),
                            ],
                          ),
                        ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _deleteDocument(doc.id),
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
                ),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
        // Upload new files
        ElevatedButton.icon(
          onPressed: _pickFiles,
          icon: const Icon(Icons.upload_file),
          label: const Text('Click to upload files'),
        ),
        if (_pickedFiles.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('New Files:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8.0,
            children: _pickedFiles.map((file) => Chip(label: Text(file.path.split('/').last))).toList(),
          ),
        ]
      ],
    );
  }

  void _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        _pickedFiles = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  void _viewImage(String imageUrl, int index) {
    final imageUrls = _customer.documents
        .where((doc) => doc.type == 'image')
        .map((doc) => doc.url)
        .toList();
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: imageUrls.length,
              controller: PageController(initialPage: imageUrls.indexOf(imageUrl)),
              itemBuilder: (context, index) => InteractiveViewer(
                child: Image.network(
                  imageUrls[index],
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => 
                    const Center(child: Icon(Icons.broken_image, color: Colors.white, size: 64)),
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

  void _deleteDocument(String docId) async {
    // TODO: Implement document deletion API call
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document deletion not implemented yet')),
    );
  }

  void _updateCustomer() async {
    if (_formKey.currentState!.validate()) {
      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Updating customer...'),
            ],
          ),
        ),
      );
      
      try {
        // First update customer data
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
          // If there are new files, upload them
          if (_pickedFiles.isNotEmpty) {
            await _uploadDocuments();
            }
          Navigator.pop(context); // Close loading dialog
          Navigator.pop(context, true);
        } else {
          Navigator.pop(context); // Close loading dialog
          throw Exception(response.message);
        }
      } catch (e) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update customer: $e')),
        );
      }
    }
  }

  Future<void> _uploadDocuments() async {
    final formData = FormData();
    
    for (File file in _pickedFiles) {
      formData.files.add(MapEntry(
        'files',
        await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
      ));
    }

    final response = await CustomerSectionApiService.updateCustomerDocument(widget.customerId, formData);
    if (!response.success) {
      throw Exception('Failed to upload documents: ${response.message}');
    }
  }
}