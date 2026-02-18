import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class ViewEmployeePage extends StatefulWidget {
  final String empId;
  final List<String> allowedRoles;

  const ViewEmployeePage({
    Key? key,
    required this.empId,
    this.allowedRoles = const ['owner', 'staff', 'cto'],
  }) : super(key: key);

  @override
  State<ViewEmployeePage> createState() => _ViewEmployeePageState();
}

class _ViewEmployeePageState extends State<ViewEmployeePage> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  Map<String, dynamic>? _employeeData;
  bool _isLoading = true;
  bool _isEditing = false;

  // Controllers for editing
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _designation = TextEditingController();
  final _workLocation = TextEditingController();
  final _basic = TextEditingController();
  final _hra = TextEditingController();
  final _allow = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadEmployeeData();
  }

  @override
  void dispose() {
    _tab.dispose();
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _designation.dispose();
    _workLocation.dispose();
    _basic.dispose();
    _hra.dispose();
    _allow.dispose();
    super.dispose();
  }

  Future<void> _loadEmployeeData() async {
    try {
      final response = await EmployeeService.getSingleEmployee(widget.empId);
      if (response.success && response.data != null) {
        setState(() {
          _employeeData = response.data;
          _populateControllers();
          _isLoading = false;
        });
      } else {
        ToastHelper.showError(response.message);
        Navigator.pop(context);
      }
    } catch (e) {
      ToastHelper.showError('Failed to load employee data');
      Navigator.pop(context);
    }
  }

  void _populateControllers() {
    if (_employeeData == null) return;
    
    final personalInfo = _employeeData!['personalInfo'] ?? {};
    final employment = _employeeData!['employment'] ?? {};
    final salary = employment['salary'] ?? {};

    _fullName.text = personalInfo['empName'] ?? '';
    _email.text = personalInfo['email'] ?? '';
    _phone.text = personalInfo['phoneNo'] ?? '';
    _designation.text = employment['designation'] ?? '';
    _workLocation.text = employment['workLocation'] ?? '';
    _basic.text = (salary['basic'] ?? 0).toString();
    _hra.text = (salary['hra'] ?? 0).toString();
    _allow.text = (salary['allowances'] ?? 0).toString();
  }

  Future<void> _saveChanges() async {
    final updateData = {
      'personalInfo': {
        'empName': _fullName.text.trim(),
        'email': _email.text.trim(),
        'phoneNo': _phone.text.trim(),
      },
      'employment': {
        'designation': _designation.text.trim(),
        'workLocation': _workLocation.text.trim(),
        'salary': {
          'basic': double.tryParse(_basic.text) ?? 0,
          'hra': double.tryParse(_hra.text) ?? 0,
          'allowances': double.tryParse(_allow.text) ?? 0,
          'total': (double.tryParse(_basic.text) ?? 0) + 
                   (double.tryParse(_hra.text) ?? 0) + 
                   (double.tryParse(_allow.text) ?? 0),
        },
      },
    };

    try {
      final response = await EmployeeService.updateEmployee(widget.empId, updateData);
      if (response.success) {
        ToastHelper.showSuccess('Employee updated successfully');
        setState(() => _isEditing = false);
        _loadEmployeeData();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to update employee');
    }
  }

  Future<void> _deleteEmployee() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: const Text('Are you sure you want to delete this employee? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await EmployeeService.deleteEmployee(widget.empId);
        if (response.success) {
          ToastHelper.showSuccess('Employee deleted successfully');
          Navigator.pop(context, true);
        } else {
          ToastHelper.showError(response.message);
        }
      } catch (e) {
        ToastHelper.showError('Failed to delete employee');
      }
    }
  }

  Future<void> _uploadDocument(String type) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      
      if (result != null) {
        final file = File(result.files.single.path!);
        final response = await EmployeeService.uploadDocument(widget.empId, file, type);
        
        if (response.success) {
          ToastHelper.showSuccess('Document uploaded successfully');
          _loadEmployeeData();
        } else {
          ToastHelper.showError(response.message);
        }
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload document');
    }
  }

  Future<void> _deleteDocument(String docId) async {
    try {
      final response = await EmployeeService.deleteDocument(widget.empId, docId);
      if (response.success) {
        ToastHelper.showSuccess('Document deleted successfully');
        _loadEmployeeData();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete document');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.black),
        ),
        title: Text(
          _isEditing ? 'Edit Employee' : 'Employee Details',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
        ),
        actions: [
          if (_isEditing)
            TextButton.icon(
              onPressed: _saveChanges,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('Save Changes', style: TextStyle(color: Colors.white)),
              style: TextButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
            )
          else ...[
            TextButton.icon(
              onPressed: () => setState(() => _isEditing = true),
              icon: const Icon(Icons.edit, color: Colors.white),
              label: const Text('Edit', style: TextStyle(color: Colors.white)),
              style: TextButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: _deleteEmployee,
              icon: const Icon(Icons.delete, color: Colors.white),
              label: const Text('Delete', style: TextStyle(color: Colors.white)),
              style: TextButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            ),
          ],
          const SizedBox(width: 12),
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: const Color(0xFF2563EB),
          unselectedLabelColor: const Color(0xFF6B7280),
          indicatorColor: const Color(0xFF2563EB),
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Personal Info'),
            Tab(icon: Icon(Icons.work), text: 'Employment'),
            Tab(icon: Icon(Icons.file_present), text: 'Documents'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildPersonalInfo(),
          _buildEmployment(),
          _buildDocuments(),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo() {
    final personalInfo = _employeeData!['personalInfo'] ?? {};
    final address = personalInfo['address'] ?? {};
    final emergency = personalInfo['emergencyContact'] ?? {};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Basic Information', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildField('Full Name', _fullName, personalInfo['empName']),
          _buildField('Email', _email, personalInfo['email']),
          _buildField('Phone Number', _phone, personalInfo['phoneNo']),
          _buildReadOnlyField('Gender', personalInfo['gender']),
          _buildReadOnlyField('Date of Birth', personalInfo['dateOfBirth']),
          _buildReadOnlyField('Marital Status', personalInfo['maritalStatus']),
          
          const SizedBox(height: 24),
          const Text('Address', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildReadOnlyField('Street', address['street']),
          _buildReadOnlyField('City', address['city']),
          _buildReadOnlyField('State', address['state']),
          _buildReadOnlyField('Pincode', address['pincode']),
          _buildReadOnlyField('Country', address['country']),
          
          const SizedBox(height: 24),
          const Text('Emergency Contact', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildReadOnlyField('Contact Name', emergency['name']),
          _buildReadOnlyField('Relationship', emergency['relationship']),
          _buildReadOnlyField('Phone', emergency['phone']),
        ],
      ),
    );
  }

  Widget _buildEmployment() {
    final employment = _employeeData!['employment'] ?? {};
    final salary = employment['salary'] ?? {};

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Job Information', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildField('Designation', _designation, employment['designation']),
          _buildReadOnlyField('Department', employment['department']),
          _buildReadOnlyField('Employment Type', employment['employmentType']),
          _buildReadOnlyField('Join Date', employment['joinDate']),
          _buildField('Work Location', _workLocation, employment['workLocation']),
          _buildReadOnlyField('Status', _employeeData!['status']),
          
          const SizedBox(height: 24),
          const Text('Salary Information', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          _buildField('Basic Salary', _basic, salary['basic']?.toString()),
          _buildField('HRA', _hra, salary['hra']?.toString()),
          _buildField('Allowances', _allow, salary['allowances']?.toString()),
          _buildReadOnlyField('Total', salary['total']?.toString()),
        ],
      ),
    );
  }

  Widget _buildDocuments() {
    final documents = _employeeData!['documents'] as List? ?? [];
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Documents', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 16),
          
          ...['resume', 'aadhar', 'pan', 'passport', 'education', 'experience'].map((type) {
            final doc = documents.firstWhere((d) => d['type'] == type, orElse: () => null);
            return _buildDocumentCard(type, doc);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(String type, Map<String, dynamic>? document) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                Text(type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                if (document != null)
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                    onPressed: () => _deleteDocument(document['_id']),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (document == null)
              ElevatedButton.icon(
                onPressed: () => _uploadDocument(type),
                icon: const Icon(Icons.upload_file, size: 18),
                label: Text('Upload $type'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              )
            else
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(document['fileName'] ?? 'Document uploaded')),
                    TextButton(
                      onPressed: () => _uploadDocument(type),
                      child: const Text('Replace'),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(String label, TextEditingController controller, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        readOnly: !_isEditing,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: !_isEditing,
          fillColor: _isEditing ? null : Colors.grey[100],
        ),
      ),
    );
  }

  Widget _buildReadOnlyField(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        initialValue: value?.toString() ?? 'Not provided',
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.grey[100],
        ),
      ),
    );
  }
}