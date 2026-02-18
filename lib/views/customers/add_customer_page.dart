import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'package:vertical_living/services/accounting/customers/customer_section_apis.dart';

class AddCustomerPage extends StatefulWidget {
  final String organizationId;

  const AddCustomerPage({Key? key, required this.organizationId}) : super(key: key);

  @override
  _AddCustomerPageState createState() => _AddCustomerPageState();
}

class _AddCustomerPageState extends State<AddCustomerPage> {
  final _formKey = GlobalKey<FormState>();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Customer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveCustomer,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('Basic Information'),
              _buildTextFormField(_firstNameController, 'Full Name', required: true),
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
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: required ? (value) {
          if (value == null || value.isEmpty) {
            return '$label is required';
          }
          return null;
        } : null,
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
        ElevatedButton.icon(
          onPressed: _pickFiles,
          icon: const Icon(Icons.upload_file),
          label: const Text('Click to upload files'),
        ),
        if (_pickedFiles.isNotEmpty)
          Wrap(
            spacing: 8.0,
            children: _pickedFiles.map((file) => Chip(label: Text(file.path.split('/').last))).toList(),
          )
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

  void _saveCustomer() async {
    if (_formKey.currentState!.validate()) {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      
      try {
        final formData = FormData();
        
        // Add form fields
        formData.fields.addAll([
          MapEntry('organizationId', widget.organizationId),
          MapEntry('firstName', _firstNameController.text.trim()),
          MapEntry('companyName', _companyNameController.text.trim()),
          MapEntry('email', _emailController.text.trim()),
          MapEntry('phone', '{"work":"${_workPhoneController.text.trim()}","mobile":"${_mobileController.text.trim()}"}'),
          MapEntry('language', _language),
          MapEntry('currency', _currency),
          MapEntry('pan', _panController.text.trim()),
          MapEntry('tan', _tanController.text.trim()),
          MapEntry('gstin', _gstinController.text.trim()),
          MapEntry('bankAccNo', _bankAccNoController.text.trim()),
          MapEntry('accHolderName', _accHolderNameController.text.trim()),
          MapEntry('bankName', _bankNameController.text.trim()),
          MapEntry('bankBranch', _bankBranchController.text.trim()),
          MapEntry('ifscCode', _ifscCodeController.text.trim()),
        ]);

        // Add files to FormData
        for (File file in _pickedFiles) {
          formData.files.add(MapEntry(
            'files',
            await MultipartFile.fromFile(file.path, filename: file.path.split('/').last),
          ));
        }

        final response = await CustomerSectionApiService.createCustomer(formData);
        Navigator.pop(context); // Close loading dialog
        
        if (response.success) {
          Navigator.pop(context, true); // Close page
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Customer created successfully')),
          );
        } else {
          throw Exception(response.message);
        }
      } catch (e) {
        Navigator.pop(context); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create customer: $e')),
        );
      }
    }
  }
}