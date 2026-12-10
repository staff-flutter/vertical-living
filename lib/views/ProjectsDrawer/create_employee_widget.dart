// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:vertical_living/services/staff/employee_service.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// class CreateEmployeePage extends StatefulWidget {
//   final String organizationId;
//   final String? empId; // For view/edit mode
//   final List<String> allowedRoles;

//   const CreateEmployeePage({
//     Key? key,
//     required this.organizationId,
//     this.empId,
//     this.allowedRoles = const ['owner', 'staff', 'cto'],
//   }) : super(key: key);

//   @override
//   State<CreateEmployeePage> createState() => _CreateEmployeePageState();
// }

// class _CreateEmployeePageState extends State<CreateEmployeePage> with SingleTickerProviderStateMixin {
//   late final TabController _tab;

//   // Personal info controllers
//   final _fullName = TextEditingController();
//   final _email = TextEditingController();
//   final _phone = TextEditingController();
//   final _gender = ValueNotifier<String>('Male');
//   final _dob = TextEditingController();
//   final _marital = ValueNotifier<String>('UnMarried');

//   // Address & emergency
//   final _street = TextEditingController();
//   final _city = TextEditingController();
//   final _state = TextEditingController();
//   final _pincode = TextEditingController();
//   final _country = TextEditingController(text: 'India');
//   final _emgName = TextEditingController();
//   final _emgRel = ValueNotifier<String>('Father');
//   final _emgPhone = TextEditingController();

//   // Employment
//   final _designation = TextEditingController();
//   final _department = ValueNotifier<String>('Select Department');
//   final _empType = ValueNotifier<String>('Full Time');
//   final _joinDate = TextEditingController();
//   final _workLocation = TextEditingController();
//   final _empStatus = ValueNotifier<String>('Active');

//   // Salary
//   final _basic = TextEditingController(text: '0');
//   final _hra = TextEditingController(text: '0');
//   final _allow = TextEditingController(text: '0');
//   final _role = ValueNotifier<String>('Organization Staff'); // two options

//   // Documents
//   List<File> _resumeFiles = [];
//   List<File> _aadharFiles = [];
//   List<File> _panFiles = [];
//   List<File> _passportFiles = [];
//   List<File> _educationFiles = [];
//   List<File> _experienceFiles = [];

//   // View/Edit mode
//   Map<String, dynamic>? _employeeData;
//   bool _isViewMode = false;
//   bool _isEditing = false;
//   bool _isLoading = false;

//   // Forms
//   final _personalKey = GlobalKey<FormState>();
//   final _employmentKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _tab = TabController(length: 3, vsync: this);
//     _isViewMode = widget.empId != null;
//     if (_isViewMode) {
//       _loadEmployeeData();
//     }
//   }

//   Future<void> _loadEmployeeData() async {
//     setState(() => _isLoading = true);
//     try {
//       final response = await EmployeeService.getSingleEmployee(widget.empId!);
//       if (response.success && response.data != null) {
//         setState(() {
//           _employeeData = response.data;
//           _populateFields();
//           _isLoading = false;
//         });
//       } else {
//         ToastHelper.showError(response.message);
//         Navigator.pop(context);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to load employee data');
//       Navigator.pop(context);
//     }
//   }

//   void _populateFields() {
//     if (_employeeData == null) return;

//     final personalInfo = _employeeData!['personalInfo'] ?? {};
//     final employment = _employeeData!['employment'] ?? {};
//     final address = personalInfo['address'] ?? {};
//     final emergency = personalInfo['emergencyContact'] ?? {};
//     final salary = employment['salary'] ?? {};

//     _fullName.text = personalInfo['empName'] ?? '';
//     _email.text = personalInfo['email'] ?? '';
//     _phone.text = personalInfo['phoneNo'] ?? '';
//     _gender.value = (personalInfo['gender'] ?? 'male').toString().toLowerCase() == 'male' ? 'Male' : 'Female';
//     _marital.value = (personalInfo['maritalStatus'] ?? 'unmarried').toString().toLowerCase() == 'married' ? 'Married' : 'UnMarried';

//     _street.text = address['street'] ?? '';
//     _city.text = address['city'] ?? '';
//     _state.text = address['state'] ?? '';
//     _pincode.text = address['pincode'] ?? '';
//     _country.text = address['country'] ?? 'India';

//     _emgName.text = emergency['name'] ?? '';
//     _emgPhone.text = emergency['phone'] ?? '';
//     _emgRel.value = emergency['relationship'] ?? 'Father';

//     _designation.text = employment['designation'] ?? '';
//     final dept = employment['department'] ?? 'Select Department';
//     // Handle both spellings of HR & Administration
//     if (dept == 'HR & Adminstration') {
//       _department.value = 'HR & Adminstration';
//     } else {
//       _department.value = dept;
//     }
//     _empType.value = (employment['employmentType'] ?? 'full_time').toString().replaceAll('_', ' ').split(' ').map((word) => word[0].toUpperCase() + word.substring(1)).join(' ');
//     _workLocation.text = employment['workLocation'] ?? '';

//     _basic.text = (salary['basic'] ?? 0).toString();
//     _hra.text = (salary['hra'] ?? 0).toString();
//     _allow.text = (salary['allowances'] ?? 0).toString();

//     // Parse dates
//     if (personalInfo['dateOfBirth'] != null) {
//       final dob = DateTime.parse(personalInfo['dateOfBirth']);
//       _dob.text = '${dob.day.toString().padLeft(2, '0')}-${dob.month.toString().padLeft(2, '0')}-${dob.year}';
//     }
//     if (employment['joinDate'] != null) {
//       final joinDate = DateTime.parse(employment['joinDate']);
//       _joinDate.text = '${joinDate.day.toString().padLeft(2, '0')}-${joinDate.month.toString().padLeft(2, '0')}-${joinDate.year}';
//     }
//   }

//   @override
//   void dispose() {
//     _tab.dispose();
//     for (final c in [
//       _fullName, _email, _phone, _dob, _street, _city, _state, _pincode, _country, _emgName, _emgPhone,
//       _designation, _joinDate, _workLocation, _basic, _hra, _allow
//     ]) { c.dispose(); }
//     super.dispose();
//   }

//   void _createEmployeeBypass() async {

//     // Use form data with defaults for empty fields
//     final name = _fullName.text.trim().isEmpty ? 'Default Name' : _fullName.text.trim();
//     final email = _email.text.trim().isEmpty ? 'default@example.com' : _email.text.trim();
//     final phone = _phone.text.trim().isEmpty ? '1234567890' : _phone.text.trim();
//     final designation = _designation.text.trim().isEmpty ? 'Default Position' : _designation.text.trim();
//     final department = _department.value == 'Select Department' ? 'HR & Administration' : _department.value;

//     try {
//       // Parse dates with defaults
//       DateTime? dateOfBirth;
//       if (_dob.text.isNotEmpty) {
//         final parts = _dob.text.split('-');
//         if (parts.length == 3) {
//           dateOfBirth = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
//         }
//       }

//       DateTime? joinDate;
//       if (_joinDate.text.isNotEmpty) {
//         final parts = _joinDate.text.split('-');
//         if (parts.length == 3) {
//           joinDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
//         }
//       }

//       final response = await EmployeeService.createEmployee(
//         organizationId: widget.organizationId,
//         empName: name,
//         email: email,
//         phoneNo: phone,
//         gender: _gender.value.toLowerCase(),
//         maritalStatus: _marital.value.toLowerCase(),
//         pincode: _pincode.text.trim().isEmpty ? '000000' : _pincode.text.trim(),
//         designation: designation,
//         department: department,
//         employmentType: _empType.value.toLowerCase().replaceAll(' ', '_'),
//         basicSalary: double.tryParse(_basic.text) ?? 0,
//         hra: double.tryParse(_hra.text) ?? 0,
//         allowances: double.tryParse(_allow.text) ?? 0,
//         workLocation: _workLocation.text.trim().isEmpty ? 'Default Location' : _workLocation.text.trim(),
//         dateOfBirth: dateOfBirth,
//         joinDate: joinDate,
//       );

//       if (response.success) {
//         ToastHelper.showSuccess('Employee created successfully!');
//         Navigator.pop(context, true);
//       } else {
//         ToastHelper.showError('Failed: ${response.message}');
//       }
//     } catch (e) {

//       ToastHelper.showError('Exception: $e');
//     }
//   }

//   Future<void> _saveChanges() async {
//     if (!_isEditing || widget.empId == null) return;

//     // Validate only personal info form (employment has no required fields)
//     bool isPersonalValid = _personalKey.currentState?.validate() ?? false;

//     if (!isPersonalValid) {
//       _tab.animateTo(0);
//       ToastHelper.showError('Please fill all required personal information fields');
//       return;
//     }

//     try {
//       // Parse dates
//       DateTime? dateOfBirth;
//       if (_dob.text.isNotEmpty) {
//         final parts = _dob.text.split('-');
//         if (parts.length == 3) {
//           dateOfBirth = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
//         }
//       }

//       DateTime? joinDate;
//       if (_joinDate.text.isNotEmpty) {
//         final parts = _joinDate.text.split('-');
//         if (parts.length == 3) {
//           joinDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
//         }
//       }

//       final updateData = {
//         'personalInfo': {
//           'empName': _fullName.text.trim(),
//           'email': _email.text.trim(),
//           'phoneNo': _phone.text.trim(),
//           'gender': _gender.value.toLowerCase(),
//           'maritalStatus': _marital.value.toLowerCase(),
//           'dateOfBirth': dateOfBirth?.toIso8601String(),
//           'address': {
//             'street': _street.text.trim(),
//             'city': _city.text.trim(),
//             'state': _state.text.trim(),
//             'pincode': _pincode.text.trim(),
//             'country': _country.text.trim(),
//           },
//           'emergencyContact': {
//             'name': _emgName.text.trim(),
//             'relationship': _emgRel.value,
//             'phone': _emgPhone.text.trim(),
//           },
//         },
//         'employment': {
//           'designation': _designation.text.trim(),
//           'department': _department.value == 'Select Department' ? '' : _department.value,
//           'employmentType': _empType.value.toLowerCase().replaceAll(' ', '_'),
//           'joinDate': joinDate?.toIso8601String(),
//           'workLocation': _workLocation.text.trim(),
//           'salary': {
//             'basic': double.tryParse(_basic.text) ?? 0,
//             'hra': double.tryParse(_hra.text) ?? 0,
//             'allowances': double.tryParse(_allow.text) ?? 0,
//             'total': (double.tryParse(_basic.text) ?? 0) +
//                      (double.tryParse(_hra.text) ?? 0) +
//                      (double.tryParse(_allow.text) ?? 0),
//           },
//         },
//         'status': _empStatus.value.toLowerCase(),
//       };

//       final response = await EmployeeService.updateEmployee(widget.empId!, updateData);
//       if (response.success) {
//         ToastHelper.showSuccess('Employee updated successfully');
//         setState(() => _isEditing = false);
//         _loadEmployeeData();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to update employee: $e');
//     }
//   }

//   Future<void> _deleteEmployee() async {
//     if (widget.empId == null) return;

//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Employee'),
//         content: const Text('Are you sure you want to delete this employee? This action cannot be undone.'),
//         actions: [
//           TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );

//     if (confirmed == true) {
//       try {
//         final response = await EmployeeService.deleteEmployee(widget.empId!);
//         if (response.success) {
//           ToastHelper.showSuccess('Employee deleted successfully');
//           Navigator.pop(context, true);
//         } else {
//           ToastHelper.showError(response.message);
//         }
//       } catch (e) {
//         ToastHelper.showError('Failed to delete employee: $e');
//       }
//     }
//   }

//   Future<void> _uploadDocument(String type) async {
//     if (widget.empId == null) return;

//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
//       );

//       if (result != null) {
//         final file = File(result.files.single.path!);
//         final response = await EmployeeService.uploadDocument(widget.empId!, file, type);

//         if (response.success) {
//           ToastHelper.showSuccess('Document uploaded successfully');
//           _loadEmployeeData();
//         } else {
//           ToastHelper.showError(response.message);
//         }
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to upload document: $e');
//     }
//   }

//   Future<void> _deleteDocument(String docId) async {
//     if (widget.empId == null) return;

//     try {
//       final response = await EmployeeService.deleteDocument(widget.empId!, docId);
//       if (response.success) {
//         ToastHelper.showSuccess('Document deleted successfully');
//         _loadEmployeeData();
//       } else {
//         ToastHelper.showError(response.message);
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to delete document: $e');
//     }
//   }

//   void _createEmployee() async {
//     // Validate only personal info fields (which are actually required)
//     bool isPersonalValid = _personalKey.currentState?.validate() ?? false;

//     if (!isPersonalValid) {
//       _tab.animateTo(0); // Switch to personal info tab
//       ToastHelper.showError('Please fill all required personal information fields');
//       return;
//     }

//     // Validate email format
//     final email = _email.text.trim();
//     if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
//       _tab.animateTo(0);
//       ToastHelper.showError('Please enter a valid email address');
//       return;
//     }

//     // Validate phone number
//     final phone = _phone.text.trim();
//     if (phone.length < 10) {
//       _tab.animateTo(0);
//       ToastHelper.showError('Please enter a valid phone number');
//       return;
//     }

//     try {
//       // Parse dates with better error handling
//       DateTime? dateOfBirth;
//       if (_dob.text.isNotEmpty) {
//         try {
//           final parts = _dob.text.split('-');
//           if (parts.length == 3) {
//             dateOfBirth = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
//           }
//         } catch (e) {
//           ToastHelper.showError('Invalid date of birth format');
//           return;
//         }
//       }

//       DateTime? joinDate;
//       if (_joinDate.text.isNotEmpty) {
//         try {
//           final parts = _joinDate.text.split('-');
//           if (parts.length == 3) {
//             joinDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
//           }
//         } catch (e) {
//           ToastHelper.showError('Invalid join date format');
//           return;
//         }
//       }

//       final response = await EmployeeService.createEmployee(
//         organizationId: widget.organizationId,
//         empName: _fullName.text.trim(),
//         email: email,
//         phoneNo: phone,
//         gender: _gender.value,
//         maritalStatus: _marital.value,
//         pincode: _pincode.text.trim(),
//         designation: _designation.text.trim().isEmpty ? '' : _designation.text.trim(),
//         department: _department.value == 'Select Department' ? '' : _department.value,
//         employmentType: _empType.value,
//         basicSalary: double.tryParse(_basic.text) ?? 0,
//         hra: double.tryParse(_hra.text) ?? 0,
//         allowances: double.tryParse(_allow.text) ?? 0,
//         workLocation: _workLocation.text.trim(),
//         dateOfBirth: dateOfBirth,
//         joinDate: joinDate,
//         resumeFile: _resumeFiles.isNotEmpty ? _resumeFiles.first : null,
//         aadharFile: _aadharFiles.isNotEmpty ? _aadharFiles.first : null,
//         panFile: _panFiles.isNotEmpty ? _panFiles.first : null,
//         passportFile: _passportFiles.isNotEmpty ? _passportFiles.first : null,
//         educationFiles: _educationFiles,
//         experienceFiles: _experienceFiles,
//       );

//       if (response.success) {
//         ToastHelper.showSuccess('Employee created successfully!');
//         Navigator.pop(context, true);
//       } else {
//         // Show more specific error message
//         String errorMessage = response.message;
//         if (response.statusCode == 400) {
//           errorMessage = 'Invalid data provided. Please check all fields and try again.';
//         } else if (response.statusCode == 500) {
//           errorMessage = 'Server error occurred. Please try again later.';
//         } else if (response.statusCode == 409) {
//           errorMessage = 'Employee with this email already exists.';
//         }
//         ToastHelper.showError(errorMessage);
//       }
//     } catch (e) {
//       ToastHelper.showError('An unexpected error occurred. Please try again.');
//     }
//   }

//   InputDecoration _dec(String label) => InputDecoration(
//     labelText: label,
//     border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//     isDense: true,
//   );

//   Widget _pair(Widget a, Widget b) => Row(children: [Expanded(child: a), const SizedBox(width: 12), Expanded(child: b)]);

//   List<Widget> _buildViewModeActions() {
//     if (_isEditing) {
//       return [
//         TextButton.icon(
//           onPressed: () => setState(() => _isEditing = false),
//           icon: const Icon(Icons.cancel, color: Colors.white),
//           label: const Text('Cancel', style: TextStyle(color: Colors.white)),
//           style: TextButton.styleFrom(backgroundColor: Colors.grey),
//         ),
//         const SizedBox(width: 8),
//         TextButton.icon(
//           onPressed: _saveChanges,
//           icon: const Icon(Icons.save, color: Colors.white),
//           label: const Text('Save', style: TextStyle(color: Colors.white)),
//           style: TextButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
//         ),
//         const SizedBox(width: 12),
//       ];
//     } else {
//       return [
//         if (widget.allowedRoles.any((role) => ['owner', 'cto', 'staff'].contains(role)))
//           TextButton.icon(
//             onPressed: () => setState(() => _isEditing = true),
//             icon: const Icon(Icons.edit, color: Colors.white),
//             label: const Text('Edit', style: TextStyle(color: Colors.white)),
//             style: TextButton.styleFrom(backgroundColor: const Color(0xFF2563EB)),
//           ),
//         const SizedBox(width: 8),
//         if (widget.allowedRoles.any((role) => ['owner', 'cto'].contains(role)))
//           TextButton.icon(
//             onPressed: _deleteEmployee,
//             icon: const Icon(Icons.delete, color: Colors.white),
//             label: const Text('Delete', style: TextStyle(color: Colors.white)),
//             style: TextButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
//           ),
//         const SizedBox(width: 12),
//       ];
//     }
//   }

//   List<Widget> _buildCreateModeActions() {
//     return [
//       TextButton.icon(
//         onPressed: _createEmployee,
//         icon: const Icon(Icons.save, color: Colors.white),
//         label: const Text('Create', style: TextStyle(color: Colors.white)),
//         style: TextButton.styleFrom(backgroundColor: const Color(0xFF16A34A)),
//       ),
//       const SizedBox(width: 12),
//     ];
//   }

//   @override
//   Widget build(BuildContext context) {
//     const blue = Color(0xFF2563EB);

//     if (_isLoading) {
//       return Scaffold(
//         appBar: AppBar(title: const Text('Loading...')),
//         body: const Center(child: CircularProgressIndicator()),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0.5,
//         leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.black)),
//         title: Text(
//           _isViewMode
//             ? (_isEditing ? 'Edit Employee' : 'Employee Details')
//             : 'Create New Employee',
//           style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
//         ),
//         actions: _isViewMode ? _buildViewModeActions() : _buildCreateModeActions(),
//         bottom: TabBar(
//           controller: _tab,
//           labelColor: blue,
//           unselectedLabelColor: const Color(0xFF6B7280),
//           indicatorColor: blue,
//           tabs: const [
//             Tab(icon: Icon(Icons.person), text: 'Personal Info'),
//             Tab(icon: Icon(Icons.work), text: 'Employment'),
//             Tab(icon: Icon(Icons.file_present), text: 'Documents'),
//           ],
//         ),
//       ),
//       body: TabBarView(
//         controller: _tab,
//         children: [
//           _buildPersonalInfo(),
//           _buildEmployment(),
//           _buildDocuments(),
//         ],
//       ),
//     );
//   }

//   // Tab 1: Personal Info
//   Widget _buildPersonalInfo() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Form(
//         key: _personalKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Basic Information', style: TextStyle(fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             _buildFormField('Full Name *', _fullName, required: true),
//             const SizedBox(height: 10),
//             _buildFormField('Email *', _email, required: true),
//             const SizedBox(height: 10),
//             _buildFormField('Phone Number *', _phone, required: true),
//             const SizedBox(height: 10),
//             _pair(
//               ValueListenableBuilder<String>(
//                 valueListenable: _gender,
//                 builder: (_, val, __) => DropdownButtonFormField<String>(
//                   value: val,
//                   items: const [
//                     DropdownMenuItem(value: '', child: Text('Select Gender')),
//                     DropdownMenuItem(value: 'Male', child: Text('Male')),
//                     DropdownMenuItem(value: 'Female', child: Text('Female')),
//                     DropdownMenuItem(value: 'Other', child: Text('Other')),
//                   ],
//                   onChanged: _isViewMode && !_isEditing ? null : (v) => _gender.value = v ?? 'Male',
//                   decoration: _dec('Gender'),
//                 ),
//               ),
//               TextFormField(
//                 controller: _dob,
//                 decoration: _dec('Date of Birth'),
//                 readOnly: true,
//                 onTap: _isViewMode && !_isEditing ? null : () async {
//                   final now = DateTime.now();
//                   final picked = await showDatePicker(
//                     context: context,
//                     initialDate: now,
//                     firstDate: DateTime(1950),
//                     lastDate: now
//                   );
//                   if (picked != null) {
//                     _dob.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
//                   }
//                 }
//               )
//             ),
//             const SizedBox(height: 10),
//             ValueListenableBuilder<String>(
//               valueListenable: _marital,
//               builder: (_, val, __) => DropdownButtonFormField<String>(
//                 value: val,
//                 items: const [
//                   DropdownMenuItem(value: 'Select Status', child: Text('Select Status')),
//                   DropdownMenuItem(value: 'UnMarried', child: Text('UnMarried')),
//                   DropdownMenuItem(value: 'Married', child: Text('Married')),
//                   DropdownMenuItem(value: 'Divorced', child: Text('Divorced')),
//                   DropdownMenuItem(value: 'Widowed', child: Text('Widowed')),

//                 ],
//                 onChanged: _isViewMode && !_isEditing ? null : (v) => _marital.value = v ?? 'UnMarried',
//                 decoration: _dec('Marital Status'),
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text('Address', style: TextStyle(fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             _buildFormField('Street', _street),
//             const SizedBox(height: 10),
//             _pair(
//               _buildFormField('City', _city),
//               _buildFormField('State', _state)
//             ),
//             const SizedBox(height: 10),
//             _pair(
//               _buildFormField('Pincode *', _pincode, required: true),
//               _buildFormField('Country', _country),
//             ),
//             const SizedBox(height: 16),
//             const Text('Emergency Contact', style: TextStyle(fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             _buildFormField('Contact Name', _emgName),
//             const SizedBox(height: 10),
//             _pair(
//               ValueListenableBuilder<String>(
//                 valueListenable: _emgRel,
//                 builder: (_, val, __) => DropdownButtonFormField<String>(
//                   value: val,
//                   items: const [
//                     DropdownMenuItem(value: 'Father', child: Text('Father')),
//                     DropdownMenuItem(value: 'Mother', child: Text('Mother')),
//                     DropdownMenuItem(value: 'Spouse', child: Text('Spouse')),
//                     DropdownMenuItem(value: 'Sibling', child: Text('Sibling')),
//                     DropdownMenuItem(value: 'Other', child: Text('Other')),
//                   ],
//                   onChanged: _isViewMode && !_isEditing ? null : (v) => _emgRel.value = v ?? 'Father',
//                   decoration: _dec('Relationship'),
//                 ),
//               ),
//               _buildFormField('Phone Number', _emgPhone),
//             ),
//           ]
//         ),
//       ),
//     );
//   }

//   // Tab 2: Employment
//   Widget _buildEmployment() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Form(
//         key: _employmentKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Job Information', style: TextStyle(fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             _buildFormField('Designation', _designation),
//             const SizedBox(height: 10),
//             ValueListenableBuilder<String>(
//               valueListenable: _department,
//               builder: (_, val, __) => DropdownButtonFormField<String>(
//                 value: val,
//                 items: const [
//                   DropdownMenuItem(value: 'Select Department', child: Text('Select Department')),
//                   DropdownMenuItem(value: 'Accounting', child: Text('Accounting')),
//                   DropdownMenuItem(value: 'Logistics', child: Text('Logistics')),
//                   DropdownMenuItem(value: 'Factory Production', child: Text('Factory Production')),
//                   DropdownMenuItem(value: 'HR & Adminstration', child: Text('HR & Administration')),
//                   DropdownMenuItem(value: 'Legal', child: Text('Legal')),
//                   DropdownMenuItem(value: 'Procurement', child: Text('Procurement')),
//                 ],
//                 onChanged: _isViewMode && !_isEditing ? null : (v) => _department.value = v ?? 'Select Department',
//                 decoration: _dec('Department'),
//               ),
//             ),
//             const SizedBox(height: 10),
//             ValueListenableBuilder<String>(
//               valueListenable: _empType,
//               builder: (_, val, __) => DropdownButtonFormField<String>(
//                 value: val,
//                 items: const [
//                   DropdownMenuItem(value: 'Full Time', child: Text('Full Time')),
//                   DropdownMenuItem(value: 'Part Time', child: Text('Part Time')),
//                   DropdownMenuItem(value: 'Contract', child: Text('Contract')),
//                   DropdownMenuItem(value: 'Intern', child: Text('Intern')),
//                 ],
//                 onChanged: _isViewMode && !_isEditing ? null : (v) => _empType.value = v ?? 'Full Time',
//                 decoration: _dec('Employment Type'),
//               ),
//             ),
//             const SizedBox(height: 10),
//             TextFormField(
//               controller: _joinDate,
//               decoration: _dec('Join Date'),
//               readOnly: true,
//               onTap: _isViewMode && !_isEditing ? null : () async {
//                 final now = DateTime.now();
//                 final picked = await showDatePicker(
//                   context: context,
//                   initialDate: now,
//                   firstDate: DateTime(2000),
//                   lastDate: now.add(const Duration(days: 3650))
//                 );
//                 if (picked != null) {
//                   _joinDate.text = '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
//                 }
//               },
//             ),
//             const SizedBox(height: 10),
//             _buildFormField('Work Location', _workLocation),
//             const SizedBox(height: 10),
//             ValueListenableBuilder<String>(
//               valueListenable: _empStatus,
//               builder: (_, val, __) => DropdownButtonFormField<String>(
//                 value: val,
//                 items: const [
//                   DropdownMenuItem(value: 'Select Status', child: Text('Select Status')),
//                   DropdownMenuItem(value: 'Terminated', child: Text('Terminated')),
//                   DropdownMenuItem(value: 'Active', child: Text('Active')),
//                   DropdownMenuItem(value: 'Inactive', child: Text('Inactive')),
//                   DropdownMenuItem(value: 'On Leave', child: Text('On Leave')),
//                 ],
//                 onChanged: _isViewMode && !_isEditing ? null : (v) => _empStatus.value = v ?? 'Active',
//                 decoration: _dec('Employee Status'),
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text('Salary Information', style: TextStyle(fontWeight: FontWeight.w700)),
//             const SizedBox(height: 10),
//             _pair(
//               _buildFormField('Basic Salary', _basic, keyboardType: TextInputType.number),
//               _buildFormField('HRA', _hra, keyboardType: TextInputType.number)
//             ),
//             const SizedBox(height: 10),
//             _buildFormField('Allowances', _allow, keyboardType: TextInputType.number),
//             const SizedBox(height: 10),
//             ValueListenableBuilder<String>(
//               valueListenable: _role,
//               builder: (_, val, __) => DropdownButtonFormField<String>(
//                 value: val,
//                 items: const [
//                   DropdownMenuItem(value: 'Organization Staff', child: Text('Organization Staff')),
//                   DropdownMenuItem(value: 'Non-Organization Staff', child: Text('Non-Org Staff')),
//                 ],
//                 onChanged: _isViewMode && !_isEditing ? null : (v) => _role.value = v ?? 'Organization Staff',
//                 decoration: _dec('Employee Role'),
//               ),
//             ),
//             if (_isViewMode) ...[
//               const SizedBox(height: 10),
//               _buildReadOnlyField('Total Salary',
//                 ((double.tryParse(_basic.text) ?? 0) +
//                  (double.tryParse(_hra.text) ?? 0) +
//                  (double.tryParse(_allow.text) ?? 0)).toString()
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   // Tab 3: Documents
//   Widget _buildDocuments() {
//     if (_isViewMode && _employeeData != null) {
//       final documents = _employeeData!['documents'] as List? ?? [];

//       return SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text('Documents', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
//             const SizedBox(height: 16),

//             ...['resume', 'aadhar', 'pan', 'passport', 'education', 'experience'].map((type) {
//               final doc = documents.firstWhere((d) => d['type'] == type, orElse: () => null);
//               return _buildViewDocumentCard(type, doc);
//             }).toList(),
//           ],
//         ),
//       );
//     }

//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Document Upload', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
//           const SizedBox(height: 16),
//           _buildDocumentCard('Resume', _resumeFiles, (files) => setState(() => _resumeFiles = files)),
//           _buildDocumentCard('Aadhar Card', _aadharFiles, (files) => setState(() => _aadharFiles = files)),
//           _buildDocumentCard('PAN Card', _panFiles, (files) => setState(() => _panFiles = files)),
//           _buildDocumentCard('Passport', _passportFiles, (files) => setState(() => _passportFiles = files)),
//           _buildMultiDocumentCard('Education Certificates', _educationFiles, (files) => setState(() => _educationFiles = files)),
//           _buildMultiDocumentCard('Experience Letters', _experienceFiles, (files) => setState(() => _experienceFiles = files)),
//         ],
//       ),
//     );
//   }

//   Widget _buildDocumentCard(String title, List<File> files, Function(List<File>) onFilesSelected) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.description, color: Colors.blue, size: 20),
//                 const SizedBox(width: 8),
//                 Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
//                 const Spacer(),
//                 Text('${files.length} files', style: const TextStyle(color: Colors.grey)),
//               ],
//             ),
//             const SizedBox(height: 8),
//             ElevatedButton.icon(
//               onPressed: () => _pickMultipleFiles((pickedFiles) => onFilesSelected([...files, ...pickedFiles])),
//               icon: const Icon(Icons.add, size: 18),
//               label: Text('Add $title'),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//             ),
//             if (files.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               ...files.asMap().entries.map((entry) {
//                 int index = entry.key;
//                 File file = entry.value;
//                 return Container(
//                   margin: const EdgeInsets.only(top: 4),
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.blue),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.insert_drive_file, color: Colors.blue, size: 16),
//                       const SizedBox(width: 8),
//                       Expanded(child: Text(file.path.split('/').last, style: const TextStyle(fontSize: 12))),
//                       IconButton(
//                         icon: const Icon(Icons.delete, color: Colors.red, size: 16),
//                         onPressed: () {
//                           final newFiles = List<File>.from(files);
//                           newFiles.removeAt(index);
//                           onFilesSelected(newFiles);
//                         },
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMultiDocumentCard(String title, List<File> files, Function(List<File>) onFilesSelected) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.folder, color: Colors.orange, size: 20),
//                 const SizedBox(width: 8),
//                 Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
//                 const Spacer(),
//                 Text('${files.length} files', style: const TextStyle(color: Colors.grey)),
//               ],
//             ),
//             const SizedBox(height: 8),
//             ElevatedButton.icon(
//               onPressed: () => _pickMultipleFiles((pickedFiles) => onFilesSelected([...files, ...pickedFiles])),
//               icon: const Icon(Icons.add, size: 18),
//               label: Text('Add ${title}'),
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
//             ),
//             if (files.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               ...files.asMap().entries.map((entry) {
//                 int index = entry.key;
//                 File file = entry.value;
//                 return Container(
//                   margin: const EdgeInsets.only(top: 4),
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.orange.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.orange),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.insert_drive_file, color: Colors.orange, size: 16),
//                       const SizedBox(width: 8),
//                       Expanded(child: Text(file.path.split('/').last, style: const TextStyle(fontSize: 12))),
//                       IconButton(
//                         icon: const Icon(Icons.delete, color: Colors.red, size: 16),
//                         onPressed: () {
//                           final newFiles = List<File>.from(files);
//                           newFiles.removeAt(index);
//                           onFilesSelected(newFiles);
//                         },
//                       ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _pickFile(Function(File?) onFileSelected) async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
//         allowMultiple: false,
//       );
//       if (result != null && result.files.isNotEmpty) {
//         onFileSelected(File(result.files.single.path!));
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to pick file: $e');
//     }
//   }

//   Future<void> _pickMultipleFiles(Function(List<File>) onFilesSelected) async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
//         allowMultiple: true,
//       );
//       if (result != null) {
//         onFilesSelected(result.paths.map((path) => File(path!)).toList());
//       }
//     } catch (e) {
//       ToastHelper.showError('Failed to pick files: $e');
//     }
//   }

//   Widget _buildViewDocumentCard(String type, Map<String, dynamic>? document) {
//     final documents = _employeeData!['documents'] as List? ?? [];
//     final typeDocuments = documents.where((d) => d['type'] == type).toList();

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.description, color: Colors.blue, size: 20),
//                 const SizedBox(width: 8),
//                 Text(type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w600)),
//                 const Spacer(),
//                 Text('${typeDocuments.length} files', style: const TextStyle(color: Colors.grey)),
//               ],
//             ),
//             const SizedBox(height: 8),
//             if (_isEditing)
//               ElevatedButton.icon(
//                 onPressed: () => _uploadDocument(type),
//                 icon: const Icon(Icons.add, size: 18),
//                 label: Text('Add $type'),
//                 style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//               )
//             else if (typeDocuments.isEmpty)
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.grey),
//                 ),
//                 child: const Row(
//                   children: [
//                     Icon(Icons.info, color: Colors.grey, size: 20),
//                     SizedBox(width: 8),
//                     Text('No document uploaded', style: TextStyle(color: Colors.grey)),
//                   ],
//                 ),
//               ),
//             if (typeDocuments.isNotEmpty) ...[
//               const SizedBox(height: 8),
//               ...typeDocuments.map((doc) {
//                 return Container(
//                   margin: const EdgeInsets.only(top: 4),
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.blue),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.insert_drive_file, color: Colors.blue, size: 16),
//                       const SizedBox(width: 8),
//                       Expanded(child: Text(doc['fileName'] ?? 'Document', style: const TextStyle(fontSize: 12))),
//                       if (_isEditing)
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red, size: 16),
//                           onPressed: () => _deleteDocument(doc['_id']),
//                         ),
//                     ],
//                   ),
//                 );
//               }).toList(),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFormField(String label, TextEditingController controller, {
//     bool required = false,
//     TextInputType? keyboardType,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       readOnly: _isViewMode && !_isEditing,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         filled: _isViewMode && !_isEditing,
//         fillColor: _isViewMode && !_isEditing ? Colors.grey[100] : null,
//         isDense: true,
//       ),
//       validator: required && (!_isViewMode || _isEditing) ? (v) => v!.isEmpty ? 'Required' : null : null,
//     );
//   }

//   Widget _buildReadOnlyField(String label, String? value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16),
//       child: TextFormField(
//         initialValue: value ?? 'Not provided',
//         readOnly: true,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//           filled: true,
//           fillColor: Colors.grey[100],
//           isDense: true,
//         ),
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

class CreateEmployeePage extends StatefulWidget {
  final String organizationId;
  final String? empId;
  final List<String> allowedRoles;

  const CreateEmployeePage({
    Key? key,
    required this.organizationId,
    this.empId,
    this.allowedRoles = const ['owner', 'staff', 'cto'],
  }) : super(key: key);

  @override
  State<CreateEmployeePage> createState() => _CreateEmployeePageState();
}

class _CreateEmployeePageState extends State<CreateEmployeePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;

  // ── Controllers (exact same as original) ────────────────────────
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _gender = ValueNotifier<String>('Male');
  final _dob = TextEditingController();
  final _marital = ValueNotifier<String>('UnMarried');
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _country = TextEditingController(text: 'India');
  final _emgName = TextEditingController();
  final _emgRel = ValueNotifier<String>('Father');
  final _emgPhone = TextEditingController();
  final _designation = TextEditingController();
  final _department = ValueNotifier<String>('Select Department');
  final _empType = ValueNotifier<String>('Full Time');
  final _joinDate = TextEditingController();
  final _workLocation = TextEditingController();
  final _empStatus = ValueNotifier<String>('Active');
  final _basic = TextEditingController(text: '0');
  final _hra = TextEditingController(text: '0');
  final _allow = TextEditingController(text: '0');
  final _role = ValueNotifier<String>('Organization Staff');

  // ── Documents (exact same as original) ──────────────────────────
  List<File> _resumeFiles = [];
  List<File> _aadharFiles = [];
  List<File> _panFiles = [];
  List<File> _passportFiles = [];
  List<File> _educationFiles = [];
  List<File> _experienceFiles = [];

  // ── State (exact same as original) ──────────────────────────────
  Map<String, dynamic>? _employeeData;
  bool _isViewMode = false;
  bool _isEditing = false;
  bool _isLoading = false;

  final _personalKey = GlobalKey<FormState>();
  final _employmentKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _isViewMode = widget.empId != null;
    if (_isViewMode) _loadEmployeeData();
  }

  @override
  void dispose() {
    _tab.dispose();
    for (final c in [
      _fullName,
      _email,
      _phone,
      _dob,
      _street,
      _city,
      _state,
      _pincode,
      _country,
      _emgName,
      _emgPhone,
      _designation,
      _joinDate,
      _workLocation,
      _basic,
      _hra,
      _allow,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  // ── All logic exactly as original ───────────────────────────────

  Future<void> _loadEmployeeData() async {
    setState(() => _isLoading = true);
    try {
      final response = await EmployeeService.getSingleEmployee(widget.empId!);
      if (response.success && response.data != null) {
        setState(() {
          _employeeData = response.data;
          _populateFields();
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

  void _populateFields() {
    if (_employeeData == null) return;
    final personalInfo = _employeeData!['personalInfo'] ?? {};
    final employment = _employeeData!['employment'] ?? {};
    final address = personalInfo['address'] ?? {};
    final emergency = personalInfo['emergencyContact'] ?? {};
    final salary = employment['salary'] ?? {};

    _fullName.text = personalInfo['empName'] ?? '';
    _email.text = personalInfo['email'] ?? '';
    _phone.text = personalInfo['phoneNo'] ?? '';
    _gender.value =
        (personalInfo['gender'] ?? 'male').toString().toLowerCase() == 'male'
        ? 'Male'
        : 'Female';
    _marital.value =
        (personalInfo['maritalStatus'] ?? 'unmarried')
                .toString()
                .toLowerCase() ==
            'married'
        ? 'Married'
        : 'UnMarried';
    _street.text = address['street'] ?? '';
    _city.text = address['city'] ?? '';
    _state.text = address['state'] ?? '';
    _pincode.text = address['pincode'] ?? '';
    _country.text = address['country'] ?? 'India';
    _emgName.text = emergency['name'] ?? '';
    _emgPhone.text = emergency['phone'] ?? '';
    _emgRel.value = emergency['relationship'] ?? 'Father';
    _designation.text = employment['designation'] ?? '';
    final dept = employment['department'] ?? 'Select Department';
    _department.value = dept == 'HR & Adminstration'
        ? 'HR & Adminstration'
        : dept;
    _empType.value = (employment['employmentType'] ?? 'full_time')
        .toString()
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() + w.substring(1) : w)
        .join(' ');
    _workLocation.text = employment['workLocation'] ?? '';
    _basic.text = (salary['basic'] ?? 0).toString();
    _hra.text = (salary['hra'] ?? 0).toString();
    _allow.text = (salary['allowances'] ?? 0).toString();

    if (personalInfo['dateOfBirth'] != null) {
      final d = DateTime.parse(personalInfo['dateOfBirth']);
      _dob.text =
          '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
    }
    if (employment['joinDate'] != null) {
      final d = DateTime.parse(employment['joinDate']);
      _joinDate.text =
          '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
    }
  }

  Future<void> _saveChanges() async {
    if (!_isEditing || widget.empId == null) return;
    if (!(_personalKey.currentState?.validate() ?? false)) {
      _tab.animateTo(0);
      ToastHelper.showError(
        'Please fill all required personal information fields',
      );
      return;
    }
    try {
      DateTime? dateOfBirth;
      if (_dob.text.isNotEmpty) {
        final p = _dob.text.split('-');
        if (p.length == 3)
          dateOfBirth = DateTime(
            int.parse(p[2]),
            int.parse(p[1]),
            int.parse(p[0]),
          );
      }
      DateTime? joinDate;
      if (_joinDate.text.isNotEmpty) {
        final p = _joinDate.text.split('-');
        if (p.length == 3)
          joinDate = DateTime(
            int.parse(p[2]),
            int.parse(p[1]),
            int.parse(p[0]),
          );
      }
      final updateData = {
        'personalInfo': {
          'empName': _fullName.text.trim(),
          'email': _email.text.trim(),
          'phoneNo': _phone.text.trim(),
          'gender': _gender.value.toLowerCase(),
          'maritalStatus': _marital.value.toLowerCase(),
          'dateOfBirth': dateOfBirth?.toIso8601String(),
          'address': {
            'street': _street.text.trim(),
            'city': _city.text.trim(),
            'state': _state.text.trim(),
            'pincode': _pincode.text.trim(),
            'country': _country.text.trim(),
          },
          'emergencyContact': {
            'name': _emgName.text.trim(),
            'relationship': _emgRel.value,
            'phone': _emgPhone.text.trim(),
          },
        },
        'employment': {
          'designation': _designation.text.trim(),
          'department': _department.value == 'Select Department'
              ? ''
              : _department.value,
          'employmentType': _empType.value.toLowerCase().replaceAll(' ', '_'),
          'joinDate': joinDate?.toIso8601String(),
          'workLocation': _workLocation.text.trim(),
          'salary': {
            'basic': double.tryParse(_basic.text) ?? 0,
            'hra': double.tryParse(_hra.text) ?? 0,
            'allowances': double.tryParse(_allow.text) ?? 0,
            'total':
                (double.tryParse(_basic.text) ?? 0) +
                (double.tryParse(_hra.text) ?? 0) +
                (double.tryParse(_allow.text) ?? 0),
          },
        },
        'status': _empStatus.value.toLowerCase(),
      };
      final response = await EmployeeService.updateEmployee(
        widget.empId!,
        updateData,
      );
      if (response.success) {
        ToastHelper.showSuccess('Employee updated successfully');
        setState(() => _isEditing = false);
        _loadEmployeeData();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to update employee: $e');
    }
  }

  Future<void> _deleteEmployee() async {
    if (widget.empId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        titlePadding: EdgeInsets.zero,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            gradient: AppColors.gradient,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Delete Employee?',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context, false),
                child: const Icon(Icons.close, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
        content: const Text(
          'Are you sure you want to delete this employee? This action cannot be undone.',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 13,
            color: AppColors.textSecond,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Poppins',
                color: AppColors.textSecond,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context, true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Delete',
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
    );
    if (confirmed == true) {
      try {
        final response = await EmployeeService.deleteEmployee(widget.empId!);
        if (response.success) {
          ToastHelper.showSuccess('Employee deleted successfully');
          Navigator.pop(context, true);
        } else {
          ToastHelper.showError(response.message);
        }
      } catch (e) {
        ToastHelper.showError('Failed to delete employee: $e');
      }
    }
  }

  Future<void> _uploadDocument(String type) async {
    if (widget.empId == null) return;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null) {
        final file = File(result.files.single.path!);
        final response = await EmployeeService.uploadDocument(
          widget.empId!,
          file,
          type,
        );
        if (response.success) {
          ToastHelper.showSuccess('Document uploaded successfully');
          _loadEmployeeData();
        } else {
          ToastHelper.showError(response.message);
        }
      }
    } catch (e) {
      ToastHelper.showError('Failed to upload document: $e');
    }
  }

  Future<void> _deleteDocument(String docId) async {
    if (widget.empId == null) return;
    try {
      final response = await EmployeeService.deleteDocument(
        widget.empId!,
        docId,
      );
      if (response.success) {
        ToastHelper.showSuccess('Document deleted successfully');
        _loadEmployeeData();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to delete document: $e');
    }
  }

  void _createEmployee() async {
    bool isPersonalValid = _personalKey.currentState?.validate() ?? false;
    if (!isPersonalValid) {
      _tab.animateTo(0);
      ToastHelper.showError(
        'Please fill all required personal information fields',
      );
      return;
    }
    final email = _email.text.trim();
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      _tab.animateTo(0);
      ToastHelper.showError('Please enter a valid email address');
      return;
    }
    final phone = _phone.text.trim();
    if (phone.length < 10) {
      _tab.animateTo(0);
      ToastHelper.showError('Please enter a valid phone number');
      return;
    }
    try {
      DateTime? dateOfBirth;
      if (_dob.text.isNotEmpty) {
        final parts = _dob.text.split('-');
        if (parts.length == 3) {
          dateOfBirth = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      }
      DateTime? joinDate;
      if (_joinDate.text.isNotEmpty) {
        final parts = _joinDate.text.split('-');
        if (parts.length == 3) {
          joinDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      }
      final response = await EmployeeService.createEmployee(
        organizationId: widget.organizationId,
        empName: _fullName.text.trim(),
        email: email,
        phoneNo: phone,
        gender: _gender.value,
        maritalStatus: _marital.value,
        pincode: _pincode.text.trim(),
        designation: _designation.text.trim().isEmpty
            ? ''
            : _designation.text.trim(),
        department: _department.value == 'Select Department'
            ? ''
            : _department.value,
        employmentType: _empType.value,
        basicSalary: double.tryParse(_basic.text) ?? 0,
        hra: double.tryParse(_hra.text) ?? 0,
        allowances: double.tryParse(_allow.text) ?? 0,
        workLocation: _workLocation.text.trim(),
        dateOfBirth: dateOfBirth,
        joinDate: joinDate,
        resumeFile: _resumeFiles.isNotEmpty ? _resumeFiles.first : null,
        aadharFile: _aadharFiles.isNotEmpty ? _aadharFiles.first : null,
        panFile: _panFiles.isNotEmpty ? _panFiles.first : null,
        passportFile: _passportFiles.isNotEmpty ? _passportFiles.first : null,
        educationFiles: _educationFiles,
        experienceFiles: _experienceFiles,
      );
      if (response.success) {
        ToastHelper.showSuccess('Employee created successfully!');
        Navigator.pop(context, true);
      } else {
        String errorMessage = response.message;
        if (response.statusCode == 400)
          errorMessage =
              'Invalid data provided. Please check all fields and try again.';
        else if (response.statusCode == 500)
          errorMessage = 'Server error occurred. Please try again later.';
        else if (response.statusCode == 409)
          errorMessage = 'Employee with this email already exists.';
        ToastHelper.showError(errorMessage);
      }
    } catch (e) {
      ToastHelper.showError('An unexpected error occurred. Please try again.');
    }
  }

  Future<void> _pickMultipleFiles(Function(List<File>) onFilesSelected) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: true,
      );
      if (result != null) {
        onFilesSelected(result.paths.map((path) => File(path!)).toList());
      }
    } catch (e) {
      ToastHelper.showError('Failed to pick files: $e');
    }
  }

  // ── AppBar action builders ───────────────────────────────────────

  List<Widget> _buildViewModeActions() {
    if (_isEditing) {
      return [
        _appBarBtn(
          'Cancel',
          Icons.close,
          AppColors.textMuted,
          AppColors.bgItem,
          () => setState(() => _isEditing = false),
        ),
        const SizedBox(width: 6),
        _appBarBtn(
          'Save',
          Icons.check,
          Colors.white,
          const Color(0xFF10B981),
          _saveChanges,
        ),
        const SizedBox(width: 12),
      ];
    }
    return [
      if (widget.allowedRoles.any((r) => ['owner', 'cto', 'staff'].contains(r)))
        _appBarBtn(
          'Edit',
          Icons.edit_outlined,
          Colors.white,
          AppColors.accentBlue,
          () => setState(() => _isEditing = true),
        ),
      if (widget.allowedRoles.any((r) => ['owner', 'cto'].contains(r))) ...[
        const SizedBox(width: 6),
        _appBarBtn(
          'Delete',
          Icons.delete_outline,
          Colors.white,
          const Color(0xFFEF4444),
          _deleteEmployee,
        ),
      ],
      const SizedBox(width: 12),
    ];
  }

  List<Widget> _buildCreateModeActions() => [
    _appBarBtn(
      'Create',
      Icons.check,
      Colors.white,
      const Color(0xFF10B981),
      _createEmployee,
    ),
    const SizedBox(width: 12),
  ];

  Widget _appBarBtn(
    String label,
    IconData icon,
    Color fg,
    Color bg,
    VoidCallback onTap,
  ) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: fg, size: 13),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    ),
  );

  // ═══════════════════════════════════════════════════════════════
  //  BUILD — UI changes only, logic unchanged
  // ═══════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.bgItem,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'Loading...',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        body: const Center(
          child: CircularProgressIndicator(color: AppColors.accentBlue),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgItem,
      // ── AppBar: clean, no bottom ────────────────────────────────
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // Thin shadow line separating appbar from rest
        shadowColor: AppColors.borderColor.withOpacity(0.2),
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textSecond),
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _isViewMode
                  ? (_isEditing ? 'Edit Employee' : 'Employee Details')
                  : 'Create New Employee',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              _isViewMode
                  ? 'View & manage employee info'
                  : 'Fill in the details below',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        actions: _isViewMode
            ? _buildViewModeActions()
            : _buildCreateModeActions(),
      ),
      // ── Body: tab bar + tab views stacked cleanly ───────────────
      body: Column(
        children: [
          // Separator between appbar and tab bar
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.12)),
          // Tab bar on white background, no overflow
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tab,
              labelColor: AppColors.accentBlue,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.accentBlue,
              indicatorWeight: 2.5,
              labelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
              ),
              tabs: const [
                Tab(
                  icon: Icon(Icons.person_outline, size: 18),
                  text: 'Personal',
                ),
                Tab(
                  icon: Icon(Icons.work_outline, size: 18),
                  text: 'Employment',
                ),
                Tab(
                  icon: Icon(Icons.folder_outlined, size: 18),
                  text: 'Documents',
                ),
              ],
            ),
          ),
          // Another thin separator below tab bar
          Container(height: 1, color: AppColors.borderColor.withOpacity(0.08)),
          // Tab content fills remaining space
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _buildPersonalInfo(),
                _buildEmployment(),
                _buildDocuments(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  TAB 1: Personal Info — exact original logic, new UI styling
  // ══════════════════════════════════════════════════════════════

  Widget _buildPersonalInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Form(
        key: _personalKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionCard(
              icon: Icons.person_outline,
              title: 'Basic Information',
              children: [
                _formField('Full Name *', _fullName, required: true),
                _gap,
                _formField('Email *', _email, required: true),
                _gap,
                _formField('Phone Number *', _phone, required: true),
                _gap,
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<String>(
                        valueListenable: _gender,
                        builder: (_, val, __) => _styledDropdown<String>(
                          label: 'Gender',
                          icon: Icons.wc_outlined,
                          value: val,
                          items: const [
                            DropdownMenuItem(
                              value: '',
                              child: Text(
                                'Select Gender',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text(
                                'Male',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text(
                                'Female',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Other',
                              child: Text(
                                'Other',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                          onChanged: _isViewMode && !_isEditing
                              ? null
                              : (v) => _gender.value = v ?? 'Male',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dateField(
                        'Date of Birth',
                        _dob,
                        readOnly: _isViewMode && !_isEditing,
                        onTap: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: now,
                            firstDate: DateTime(1950),
                            lastDate: now,
                            builder: (ctx, child) =>
                                _datepickerTheme(ctx, child),
                          );
                          if (picked != null) {
                            _dob.text =
                                '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
                          }
                        },
                      ),
                    ),
                  ],
                ),
                _gap,
                ValueListenableBuilder<String>(
                  valueListenable: _marital,
                  builder: (_, val, __) => _styledDropdown<String>(
                    label: 'Marital Status',
                    icon: Icons.favorite_border,
                    value: val,
                    items: const [
                      DropdownMenuItem(
                        value: 'Select Status',
                        child: Text(
                          'Select Status',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'UnMarried',
                        child: Text(
                          'UnMarried',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Married',
                        child: Text(
                          'Married',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Divorced',
                        child: Text(
                          'Divorced',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Widowed',
                        child: Text(
                          'Widowed',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: _isViewMode && !_isEditing
                        ? null
                        : (v) => _marital.value = v ?? 'UnMarried',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _sectionCard(
              icon: Icons.location_on_outlined,
              title: 'Address',
              children: [
                _formField('Street', _street),
                _gap,
                Row(
                  children: [
                    Expanded(child: _formField('City', _city)),
                    const SizedBox(width: 10),
                    Expanded(child: _formField('State', _state)),
                  ],
                ),
                _gap,
                Row(
                  children: [
                    Expanded(
                      child: _formField('Pincode *', _pincode, required: true),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _formField('Country', _country)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            _sectionCard(
              icon: Icons.emergency_outlined,
              title: 'Emergency Contact',
              children: [
                _formField('Contact Name', _emgName),
                _gap,
                Row(
                  children: [
                    Expanded(
                      child: ValueListenableBuilder<String>(
                        valueListenable: _emgRel,
                        builder: (_, val, __) => _styledDropdown<String>(
                          label: 'Relationship',
                          icon: Icons.people_outline,
                          value: val,
                          items: const [
                            DropdownMenuItem(
                              value: 'Father',
                              child: Text(
                                'Father',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Mother',
                              child: Text(
                                'Mother',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Spouse',
                              child: Text(
                                'Spouse',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Sibling',
                              child: Text(
                                'Sibling',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'Other',
                              child: Text(
                                'Other',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                          onChanged: _isViewMode && !_isEditing
                              ? null
                              : (v) => _emgRel.value = v ?? 'Father',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _formField('Phone Number', _emgPhone)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  TAB 2: Employment — exact original logic, new UI styling
  // ══════════════════════════════════════════════════════════════

  Widget _buildEmployment() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Form(
        key: _employmentKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionCard(
              icon: Icons.work_outline,
              title: 'Job Information',
              children: [
                _formField('Designation', _designation),
                _gap,
                ValueListenableBuilder<String>(
                  valueListenable: _department,
                  builder: (_, val, __) => _styledDropdown<String>(
                    label: 'Department',
                    icon: Icons.business_outlined,
                    value: val,
                    items: const [
                      DropdownMenuItem(
                        value: 'Select Department',
                        child: Text(
                          'Select Department',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Accounting',
                        child: Text(
                          'Accounting',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Logistics',
                        child: Text(
                          'Logistics',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Factory Production',
                        child: Text(
                          'Factory Production',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'HR & Adminstration',
                        child: Text(
                          'HR & Administration',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Legal',
                        child: Text(
                          'Legal',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Procurement',
                        child: Text(
                          'Procurement',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: _isViewMode && !_isEditing
                        ? null
                        : (v) => _department.value = v ?? 'Select Department',
                  ),
                ),
                _gap,
                ValueListenableBuilder<String>(
                  valueListenable: _empType,
                  builder: (_, val, __) => _styledDropdown<String>(
                    label: 'Employment Type',
                    icon: Icons.schedule_outlined,
                    value: val,
                    items: const [
                      DropdownMenuItem(
                        value: 'Full Time',
                        child: Text(
                          'Full Time',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Part Time',
                        child: Text(
                          'Part Time',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Contract',
                        child: Text(
                          'Contract',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Intern',
                        child: Text(
                          'Intern',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: _isViewMode && !_isEditing
                        ? null
                        : (v) => _empType.value = v ?? 'Full Time',
                  ),
                ),
                _gap,
                _dateField(
                  'Join Date',
                  _joinDate,
                  readOnly: _isViewMode && !_isEditing,
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(2000),
                      lastDate: now.add(const Duration(days: 3650)),
                      builder: (ctx, child) => _datepickerTheme(ctx, child),
                    );
                    if (picked != null) {
                      _joinDate.text =
                          '${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}';
                    }
                  },
                ),
                _gap,
                _formField('Work Location', _workLocation),
                _gap,
                ValueListenableBuilder<String>(
                  valueListenable: _empStatus,
                  builder: (_, val, __) => _styledDropdown<String>(
                    label: 'Employee Status',
                    icon: Icons.info_outline,
                    value: val,
                    items: const [
                      DropdownMenuItem(
                        value: 'Select Status',
                        child: Text(
                          'Select Status',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Terminated',
                        child: Text(
                          'Terminated',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Active',
                        child: Text(
                          'Active',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Inactive',
                        child: Text(
                          'Inactive',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'On Leave',
                        child: Text(
                          'On Leave',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: _isViewMode && !_isEditing
                        ? null
                        : (v) => _empStatus.value = v ?? 'Active',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _sectionCard(
              icon: Icons.payments_outlined,
              title: 'Salary Information',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _formField(
                        'Basic Salary',
                        _basic,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _formField(
                        'HRA',
                        _hra,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                _gap,
                _formField(
                  'Allowances',
                  _allow,
                  keyboardType: TextInputType.number,
                ),
                _gap,
                ValueListenableBuilder<String>(
                  valueListenable: _role,
                  builder: (_, val, __) => _styledDropdown<String>(
                    label: 'Employee Role',
                    icon: Icons.shield_outlined,
                    value: val,
                    items: const [
                      DropdownMenuItem(
                        value: 'Organization Staff',
                        child: Text(
                          'Organization Staff',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                      DropdownMenuItem(
                        value: 'Non-Organization Staff',
                        child: Text(
                          'Non-Org Staff',
                          style: TextStyle(fontFamily: 'Poppins', fontSize: 13),
                        ),
                      ),
                    ],
                    onChanged: _isViewMode && !_isEditing
                        ? null
                        : (v) => _role.value = v ?? 'Organization Staff',
                  ),
                ),
                if (_isViewMode) ...[
                  _gap,
                  // Read-only total salary display (exact same logic as original)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.15),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calculate_outlined,
                          color: AppColors.accentBlue,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Salary',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              '₹${((double.tryParse(_basic.text) ?? 0) + (double.tryParse(_hra.text) ?? 0) + (double.tryParse(_allow.text) ?? 0)).toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accentBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  TAB 3: Documents — exact original logic, new UI styling
  // ══════════════════════════════════════════════════════════════

  Widget _buildDocuments() {
    if (_isViewMode && _employeeData != null) {
      final documents = _employeeData!['documents'] as List? ?? [];
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionCard(
              icon: Icons.folder_outlined,
              title: 'Employee Documents',
              children: [
                ...[
                  'resume',
                  'aadhar',
                  'pan',
                  'passport',
                  'education',
                  'experience',
                ].map((type) {
                  final doc = documents.firstWhere(
                    (d) => d['type'] == type,
                    orElse: () => null,
                  );
                  return _buildViewDocumentCard(type, doc, documents);
                }).toList(),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionCard(
            icon: Icons.upload_file_outlined,
            title: 'Document Upload',
            children: [
              _buildDocumentCard(
                'Resume',
                Icons.description_outlined,
                _resumeFiles,
                (f) => setState(() => _resumeFiles = f),
              ),
              _buildDocumentCard(
                'Aadhar Card',
                Icons.credit_card_outlined,
                _aadharFiles,
                (f) => setState(() => _aadharFiles = f),
              ),
              _buildDocumentCard(
                'PAN Card',
                Icons.badge_outlined,
                _panFiles,
                (f) => setState(() => _panFiles = f),
              ),
              _buildDocumentCard(
                'Passport',
                Icons.book_outlined,
                _passportFiles,
                (f) => setState(() => _passportFiles = f),
              ),
              _buildDocumentCard(
                'Education Certificates',
                Icons.school_outlined,
                _educationFiles,
                (f) => setState(() => _educationFiles = f),
              ),
              _buildDocumentCard(
                'Experience Letters',
                Icons.work_history_outlined,
                _experienceFiles,
                (f) => setState(() => _experienceFiles = f),
              ),
            ],
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildDocumentCard(
    String title,
    IconData icon,
    List<File> files,
    Function(List<File>) onFilesSelected,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(icon, color: AppColors.accentBlue, size: 14),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '${files.length} file${files.length == 1 ? '' : 's'}',
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 10,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _pickMultipleFiles(
                (picked) => onFilesSelected([...files, ...picked]),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 12),
                    SizedBox(width: 3),
                    Text(
                      'Add',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (files.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...files.asMap().entries.map(
            (entry) => Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.borderColor.withOpacity(0.12),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.insert_drive_file_outlined,
                    color: AppColors.accentBlue,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value.path.split('/').last,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      final updated = List<File>.from(files)
                        ..removeAt(entry.key);
                      onFilesSelected(updated);
                    },
                    child: const Icon(
                      Icons.close,
                      color: Color(0xFFEF4444),
                      size: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    ),
  );

  Widget _buildViewDocumentCard(
    String type,
    Map<String, dynamic>? document,
    List<dynamic> documents,
  ) {
    final typeDocuments = documents.where((d) => d['type'] == type).toList();
    final label = type[0].toUpperCase() + type.substring(1);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: const Icon(
                  Icons.description_outlined,
                  color: AppColors.accentBlue,
                  size: 14,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: typeDocuments.isNotEmpty
                      ? AppColors.accentBlue.withOpacity(0.1)
                      : AppColors.textMuted.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${typeDocuments.length} file${typeDocuments.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: typeDocuments.isNotEmpty
                        ? AppColors.accentBlue
                        : AppColors.textMuted,
                  ),
                ),
              ),
              if (_isEditing) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _uploadDocument(type),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppColors.gradient,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Upload',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 10,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ] else if (typeDocuments.isEmpty)
                const SizedBox.shrink(),
            ],
          ),
          if (typeDocuments.isEmpty && !_isEditing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.textMuted.withOpacity(0.6),
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'No document uploaded',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          if (typeDocuments.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...typeDocuments.map(
              (doc) => Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.12),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.insert_drive_file_outlined,
                      color: AppColors.accentBlue,
                      size: 14,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        doc['fileName'] ?? 'Document',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_isEditing)
                      GestureDetector(
                        onTap: () => _deleteDocument(doc['_id']),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Color(0xFFEF4444),
                          size: 16,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  //  SHARED UI HELPERS
  // ══════════════════════════════════════════════════════════════

  static const _gap = SizedBox(height: 12);

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 4),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: AppColors.borderColor.withOpacity(0.1)),
        const SizedBox(height: 14),
        ...children,
      ],
    ),
  );

  InputDecoration _dec(String label, {IconData? icon}) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(
      fontFamily: 'Poppins',
      color: AppColors.textSecond,
      fontSize: 12,
    ),
    prefixIcon: icon != null
        ? Icon(icon, color: AppColors.accentBlue, size: 16)
        : null,
    filled: true,
    fillColor: _isViewMode && !_isEditing
        ? const Color(0xFFF5F7FF)
        : AppColors.bgItem,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: AppColors.accentBlue.withOpacity(0.4)),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
    errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 10),
  );

  Widget _formField(
    String label,
    TextEditingController controller, {
    bool required = false,
    TextInputType? keyboardType,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    readOnly: _isViewMode && !_isEditing,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
    decoration: _dec(label),
    validator: required && (!_isViewMode || _isEditing)
        ? (v) => (v == null || v.isEmpty) ? 'Required' : null
        : null,
  );

  Widget _styledDropdown<T>({
    required String label,
    required IconData icon,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?>? onChanged,
  }) => DropdownButtonFormField<T>(
    value: value,
    isExpanded: true,
    dropdownColor: Colors.white,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 13,
      color: AppColors.textPrimary,
    ),
    decoration: _dec(label, icon: icon),
    items: items,
    onChanged: onChanged,
  );

  Widget _dateField(
    String label,
    TextEditingController ctrl, {
    required bool readOnly,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: readOnly ? null : onTap,
    child: AbsorbPointer(
      child: TextFormField(
        controller: ctrl,
        readOnly: true,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textPrimary,
        ),
        decoration: _dec(label, icon: Icons.calendar_today_outlined).copyWith(
          suffixIcon: readOnly
              ? null
              : const Icon(
                  Icons.arrow_drop_down,
                  color: AppColors.accentBlue,
                  size: 18,
                ),
        ),
      ),
    ),
  );

  Widget _datepickerTheme(BuildContext ctx, Widget? child) => Theme(
    data: Theme.of(ctx).copyWith(
      colorScheme: const ColorScheme.light(
        primary: AppColors.accentBlue,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: AppColors.textPrimary,
      ),
    ),
    child: child!,
  );
}
