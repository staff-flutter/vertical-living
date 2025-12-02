import 'package:flutter/material.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class CreateEmployeePage extends StatefulWidget {
  final String organizationId;
  const CreateEmployeePage({Key? key, required this.organizationId}) : super(key: key);

  @override
  State<CreateEmployeePage> createState() => _CreateEmployeePageState();
}

class _CreateEmployeePageState extends State<CreateEmployeePage> with SingleTickerProviderStateMixin {
  late final TabController _tab;

  // Personal info controllers
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _gender = ValueNotifier<String>('Male');
  final _dob = TextEditingController();
  final _marital = ValueNotifier<String>('UnMarried');

  // Address & emergency
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _country = ValueNotifier<String>('India');
  final _emgName = TextEditingController();
  final _emgRel = ValueNotifier<String>('Father');
  final _emgPhone = TextEditingController();

  // Employment
  final _designation = TextEditingController();
  final _department = ValueNotifier<String>('Select Department');
  final _empType = ValueNotifier<String>('Full Time');
  final _joinDate = TextEditingController();
  final _workLocation = TextEditingController();
  final _empStatus = ValueNotifier<String>('Active');

  // Salary
  final _basic = TextEditingController(text: '0');
  final _hra = TextEditingController(text: '0');
  final _allow = TextEditingController(text: '0');
  final _role = ValueNotifier<String>('Organization Staff'); // two options

  // Forms
  final _personalKey = GlobalKey<FormState>();
  final _employmentKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    for (final c in [
      _fullName, _email, _phone, _dob, _street, _city, _state, _pincode, _emgName, _emgPhone,
      _designation, _joinDate, _workLocation, _basic, _hra, _allow
    ]) { c.dispose(); }
    super.dispose();
  }

  void _createEmployeeBypass() async {
    print('⚡ BYPASS VALIDATION - Using form data');
    
    // Use form data with defaults for empty fields
    final name = _fullName.text.trim().isEmpty ? 'Default Name' : _fullName.text.trim();
    final email = _email.text.trim().isEmpty ? 'default@example.com' : _email.text.trim();
    final phone = _phone.text.trim().isEmpty ? '1234567890' : _phone.text.trim();
    final designation = _designation.text.trim().isEmpty ? 'Default Position' : _designation.text.trim();
    final department = _department.value == 'Select Department' ? 'HR & Administration' : _department.value;
    
    print('📋 Bypass Form Data:');
    print('  - Name: "$name"');
    print('  - Email: "$email"');
    print('  - Phone: "$phone"');
    print('  - Designation: "$designation"');
    print('  - Department: "$department"');
    
    try {
      // Parse dates with defaults
      DateTime? dateOfBirth;
      if (_dob.text.isNotEmpty) {
        final parts = _dob.text.split('-');
        if (parts.length == 3) {
          dateOfBirth = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        }
      }
      
      DateTime? joinDate;
      if (_joinDate.text.isNotEmpty) {
        final parts = _joinDate.text.split('-');
        if (parts.length == 3) {
          joinDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
        }
      }

      final response = await EmployeeService.createEmployee(
        organizationId: widget.organizationId,
        empName: name,
        email: email,
        phoneNo: phone,
        gender: _gender.value.toLowerCase(),
        maritalStatus: _marital.value.toLowerCase(),
        pincode: _pincode.text.trim().isEmpty ? '000000' : _pincode.text.trim(),
        designation: designation,
        department: department,
        employmentType: _empType.value.toLowerCase().replaceAll(' ', '_'),
        basicSalary: double.tryParse(_basic.text) ?? 0,
        hra: double.tryParse(_hra.text) ?? 0,
        allowances: double.tryParse(_allow.text) ?? 0,
        workLocation: _workLocation.text.trim().isEmpty ? 'Default Location' : _workLocation.text.trim(),
        dateOfBirth: dateOfBirth,
        joinDate: joinDate,
      );

      print('📡 Bypass API Response:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Data: ${response.data}');

      if (response.success) {
        ToastHelper.showSuccess('Employee created successfully!');
        Navigator.pop(context, true);
      } else {
        ToastHelper.showError('Failed: ${response.message}');
      }
    } catch (e) {
      print('💥 Bypass API Exception: $e');
      ToastHelper.showError('Exception: $e');
    }
  }

  void _createEmployee() async {
    print('🚀 CREATE EMPLOYEE BUTTON CLICKED');
    print('📍 Current tab: ${_tab.index}');
    
    // Validate only current tab
    bool isCurrentTabValid = false;
    
    if (_tab.index == 0) {
      // Personal Info tab
      isCurrentTabValid = _personalKey.currentState?.validate() ?? false;
      print('✅ Personal tab validation: $isCurrentTabValid');
      
      if (!isCurrentTabValid) {
        print('❌ Personal tab validation failed');
        ToastHelper.showError('Please fill required personal information fields');
        return;
      }
    } else if (_tab.index == 1) {
      // Employment tab
      isCurrentTabValid = _employmentKey.currentState?.validate() ?? false;
      print('✅ Employment tab validation: $isCurrentTabValid');
      
      if (!isCurrentTabValid) {
        print('❌ Employment tab validation failed');
        ToastHelper.showError('Please fill required employment fields');
        return;
      }
    } else {
      // Documents tab - no validation needed
      isCurrentTabValid = true;
      print('✅ Documents tab - no validation required');
    }
    
    // If current tab is valid, proceed with API call
    print('✅ Current tab is valid, proceeding with employee creation');

    // Use form data with defaults for missing fields
    final name = _fullName.text.trim().isEmpty ? 'Employee' : _fullName.text.trim();
    final email = _email.text.trim().isEmpty ? 'employee@company.com' : _email.text.trim();
    final phone = _phone.text.trim().isEmpty ? '0000000000' : _phone.text.trim();
    final designation = _designation.text.trim().isEmpty ? 'Staff' : _designation.text.trim();
    final department = _department.value == 'Select Department' ? 'HR & Administration' : _department.value;
    
    print('📋 Final Form Data:');
    print('  - Name: "$name"');
    print('  - Email: "$email"');
    print('  - Phone: "$phone"');
    print('  - Designation: "$designation"');
    print('  - Department: "$department"');

    try {
      // Parse dates
      DateTime? dateOfBirth;
      if (_dob.text.isNotEmpty) {
        final parts = _dob.text.split('-');
        if (parts.length == 3) {
          dateOfBirth = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          print('📅 Parsed DOB: $dateOfBirth');
        }
      }
      
      DateTime? joinDate;
      if (_joinDate.text.isNotEmpty) {
        final parts = _joinDate.text.split('-');
        if (parts.length == 3) {
          joinDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          print('📅 Parsed Join Date: $joinDate');
        }
      }

      print('🌐 Calling API...');
      final response = await EmployeeService.createEmployee(
        organizationId: widget.organizationId,
        empName: name,
        email: email,
        phoneNo: phone,
        gender: _gender.value.toLowerCase(),
        maritalStatus: _marital.value.toLowerCase(),
        pincode: _pincode.text.trim().isEmpty ? '000000' : _pincode.text.trim(),
        designation: designation,
        department: department,
        employmentType: _empType.value.toLowerCase().replaceAll(' ', '_'),
        basicSalary: double.tryParse(_basic.text) ?? 0,
        hra: double.tryParse(_hra.text) ?? 0,
        allowances: double.tryParse(_allow.text) ?? 0,
        workLocation: _workLocation.text.trim(),
        dateOfBirth: dateOfBirth,
        joinDate: joinDate,
      );

      print('📡 API Response:');
      print('  - Success: ${response.success}');
      print('  - Message: ${response.message}');
      print('  - Status Code: ${response.statusCode}');
      print('  - Data: ${response.data}');

      if (response.success) {
        print('✅ Employee created successfully, navigating back');
        ToastHelper.showSuccess('Employee created successfully');
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        print('❌ API call failed: ${response.message}');
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      print('💥 Exception in _createEmployee: $e');
      ToastHelper.showError('Failed to create employee: $e');
    }
  }

  InputDecoration _dec(String label) => InputDecoration(
    labelText: label,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    isDense: true,
  );

  Widget _pair(Widget a, Widget b) => Row(children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]);

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF2563EB);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.black)),
        title: const Text('Create New Employee', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: _createEmployee,
            icon: const Icon(Icons.save, color: Colors.white),
            label: const Text('Create Employee', style: TextStyle(color: Colors.white)),
            style: TextButton.styleFrom(backgroundColor: const Color(0xFF16A34A), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: _createEmployeeBypass,
            icon: const Icon(Icons.flash_on, color: Colors.white),
            label: const Text('Bypass', style: TextStyle(color: Colors.white)),
            style: TextButton.styleFrom(backgroundColor: const Color(0xFFFF9800), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white),
            label: const Text('Cancel', style: TextStyle(color: Colors.white)),
            style: TextButton.styleFrom(backgroundColor: const Color(0xFF6B7280), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
          ),
          const SizedBox(width: 12),
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: blue,
          unselectedLabelColor: const Color(0xFF6B7280),
          indicatorColor: blue,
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

  // Tab 1: Personal Info (image 1)
  Widget _buildPersonalInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _personalKey,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            const Text('Basic Information', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        TextFormField(controller: _fullName, decoration: _dec('Full Name *'), validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 10),
        TextFormField(controller: _email, decoration: _dec('Email *'), validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 10),
        TextFormField(controller: _phone, decoration: _dec('Phone Number *'), validator: (v) => v!.isEmpty ? 'Required' : null),
        const SizedBox(height: 10),
        _pair(
            ValueListenableBuilder<String>(
              valueListenable: _gender,
              builder: (_, val, __) => DropdownButtonFormField<String>(
                value: val,
                items: const [DropdownMenuItem(value: 'Male', child: Text('Male')), DropdownMenuItem(value: 'Female', child: Text('Female'))],
                onChanged: (v) => _gender.value = v ?? 'Male',
                decoration: _dec('Gender'),
              ),
            ),
            TextFormField(controller: _dob, decoration: _dec('Date of Birth'), readOnly: true, onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(context: context, initialDate: now, firstDate: DateTime(1950), lastDate: now);
              if (picked != null) _dob.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
            })),

      const SizedBox(height: 10),
      ValueListenableBuilder<String>(
        valueListenable: _marital,
        builder: (_, val, __) => DropdownButtonFormField<String>(
          value: val,
          items: const [DropdownMenuItem(value: 'UnMarried', child: Text('UnMarried')), DropdownMenuItem(value: 'Married', child: Text('Married'))],
          onChanged: (v) => _marital.value = v ?? 'UnMarried',
          decoration: _dec('Marital Status'),
        ),
      ),
      const SizedBox(height: 20),
      const Text('Address & Emergency Contact', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      TextFormField(controller: _street, decoration: _dec('Street')),
      const SizedBox(height: 10),
      _pair(TextFormField(controller: _city, decoration: _dec('City')), TextFormField(controller: _state, decoration: _dec('State'))),
      const SizedBox(height: 10),
      _pair(
        TextFormField(controller: _pincode, decoration: _dec('Pincode')),
        ValueListenableBuilder<String>(
          valueListenable: _country,
          builder: (_, val, __) => DropdownButtonFormField<String>(
            value: val,
            items: const [DropdownMenuItem(value: 'India', child: Text('India')), DropdownMenuItem(value: 'Other', child: Text('Other'))],
            onChanged: (v) => _country.value = v ?? 'India',
            decoration: _dec('Country'),
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Emergency Contact', style: TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 10),
      TextFormField(controller: _emgName, decoration: _dec('Contact Name')),
      const SizedBox(height: 10),
      _pair(
        ValueListenableBuilder<String>(
          valueListenable: _emgRel,
          builder: (_, val, __) => DropdownButtonFormField<String>(
            value: val,
            items: const [
              DropdownMenuItem(value: 'Father', child: Text('Father')),
              DropdownMenuItem(value: 'Mother', child: Text('Mother')),
              DropdownMenuItem(value: 'Spouse', child: Text('Spouse')),
              DropdownMenuItem(value: 'Sibling', child: Text('Sibling')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (v) => _emgRel.value = v ?? 'Father',
            decoration: _dec('Relationship'),
          ),
        ),
        TextFormField(controller: _emgPhone, decoration: _dec('Phone Number')),
      ),
    ]),
    ),
    );

  }

  // Tab 2: Employment (image 2)
  Widget _buildEmployment() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _employmentKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Job Information', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            TextFormField(controller: _designation, decoration: _dec('Designation *'), validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 10),
            ValueListenableBuilder<String>(
              valueListenable: _department,
              builder: (_, val, __) => DropdownButtonFormField<String>(
                value: val,
                items: const [
                  DropdownMenuItem(value: 'Select Department', child: Text('Select Department')),
                  DropdownMenuItem(value: 'Accounting', child: Text('Accounting')),
                  DropdownMenuItem(value: 'Logistics', child: Text('Logistics')),
                  DropdownMenuItem(value: 'Factory Production', child: Text('Factory Production')),
                  DropdownMenuItem(value: 'HR & Administration', child: Text('HR & Administration')),
                  DropdownMenuItem(value: 'Legal', child: Text('Legal')),
                  DropdownMenuItem(value: 'Procurement', child: Text('Procurement')),
                ],
                onChanged: (v) => _department.value = v ?? 'Select Department',
                decoration: _dec('Department *'),
                validator: (v) => v == 'Select Department' ? 'Please select a department' : null,
              ),
            ),
            const SizedBox(height: 10),
            ValueListenableBuilder<String>(
              valueListenable: _empType,
              builder: (_, val, __) => DropdownButtonFormField<String>(
                value: val,
                items: const [
                  DropdownMenuItem(value: 'Full Time', child: Text('Full Time')),
                  DropdownMenuItem(value: 'Part Time', child: Text('Part Time')),
                  DropdownMenuItem(value: 'Contract', child: Text('Contract')),
                ],
                onChanged: (v) => _empType.value = v ?? 'Full Time',
                decoration: _dec('Employment Type'),
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _joinDate,
              decoration: _dec('Join Date'),
              readOnly: true,
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(context: context, initialDate: now, firstDate: DateTime(2000), lastDate: now.add(const Duration(days: 3650)));
                if (picked != null) {
                  _joinDate.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
                }
              },
            ),
            const SizedBox(height: 10),
            TextFormField(controller: _workLocation, decoration: _dec('Work Location')),
            const SizedBox(height: 10),
            ValueListenableBuilder<String>(
              valueListenable: _empStatus,
              builder: (_, val, __) => DropdownButtonFormField<String>(
                value: val,
                items: const [
                  DropdownMenuItem(value: 'Active', child: Text('Active')),
                  DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
                  DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
                ],
                onChanged: (v) => _empStatus.value = v ?? 'Active',
                decoration: _dec('Employee Status'),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Salary Information', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            _pair(TextFormField(controller: _basic, keyboardType: TextInputType.number, decoration: _dec('Basic Salary')), TextFormField(controller: _hra, keyboardType: TextInputType.number, decoration: _dec('HRA'))),
            const SizedBox(height: 10),
            _pair(TextFormField(controller: _allow, keyboardType: TextInputType.number, decoration: _dec('Allowances')), ValueListenableBuilder<String>(
              valueListenable: _role,
              builder: (_, val, __) => DropdownButtonFormField<String>(
                value: val,
                items: const [
                  DropdownMenuItem(value: 'Organization Staff', child: Text('Organization Staff')),
                  DropdownMenuItem(value: 'Non-Organization Staff', child: Text('Non-Organization Staff')),
                ],
                onChanged: (v) => _role.value = v ?? 'Organization Staff',
                decoration: _dec('Employee Role'),
              ),
            )),
          ],
        ),
      ),
    );
  }

  // Tab 3: Documents (image 3)
  Widget _buildDocuments() {
    Widget slot(String label) {
      return Expanded(
        child: Container(
          height: 88,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E7EB), style: BorderStyle.solid),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              // TODO: open file picker and upload
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload $label (demo)')));
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.upload_file, color: Color(0xFF6B7280)),
                const SizedBox(height: 6),
                Text(label, style: const TextStyle(color: Color(0xFF6B7280))),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              slot('Resume'),
              slot('Aadhar'),
              slot('Pan'),
              slot('Passport'),
              slot('Education'),
              slot('Experience'),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Expanded(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.description, size: 40, color: Color(0xFF9CA3AF)),
                SizedBox(height: 8),
                Text('No Documents Uploaded', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Upload documents using the section above.', style: TextStyle(color: Color(0xFF6B7280))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
