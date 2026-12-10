// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/project_service.dart';
// import 'package:vertical_living/services/sub_contract_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/widgets/sub_contract_image_upload.dart';

// import '../../models/user_role.dart';

// const allowedRoles = {UserRole.owner, UserRole.staff, UserRole.cto};

// class CreateSubContractPage extends StatefulWidget {
//   final String organizationId;
//   final String userRole;
//   const CreateSubContractPage({Key? key, required this.userRole, required this.organizationId}) : super(key: key);

//   @override
//   _CreateSubContractPageState createState() => _CreateSubContractPageState();
// }

// class _CreateSubContractPageState extends State<CreateSubContractPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _workNameController = TextEditingController();
//   final _workerNameController = TextEditingController();
//   final _labourCostController = TextEditingController();
//   final _materialCostController = TextEditingController();

//   String? _selectedProjectId;
//   List<Map<String, dynamic>> projects = [];
//   bool _loading = true;

//   DateTime? _dateOfCommencement;
//   DateTime? _dateOfCompletion;
//   List<File> _beforeWorkFiles = [];

//   bool get _canAccess => allowedRoles.contains(_getUserRole());

//   UserRole _getUserRole() {
//     switch (widget.userRole.toLowerCase()) {
//       case 'owner':
//         return UserRole.owner;
//       case 'staff':
//         return UserRole.staff;
//       case 'cto':
//         return UserRole.cto;
//       default:
//         return UserRole.staff;
//     }
//   }
//   ApiService apiService = ApiService();
//   @override
//   void initState() {
//     super.initState();
//     _fetchProjects();
//   }

//   Future<void> _fetchProjects() async {
//     setState(() => _loading = true);
//     final res = await ProjectService.getProjects(organizationId: widget.organizationId);

//     if (res['ok'] == true && res['data'] != null) {
//       // Handle both possible data structures
//       if (res['data'] is List) {
//         projects = List<Map<String, dynamic>>.from(res['data']);
//       } else if (res['data'] is Map && res['data']['projects'] != null) {
//         projects = List<Map<String, dynamic>>.from(res['data']['projects']);
//       } else {
//         projects = [];
//       }
//     } else {
//       projects = [];
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(res['message'] ?? "Failed to load projects")),
//       );
//     }
//     setState(() => _loading = false);
//   }

//   @override
//   Widget build(BuildContext context) {

//     ResponsiveHelper responsive = ResponsiveHelper(context);
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Create Sub Contract'),
//       ),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 _loading
//                     ? const Center(child: CircularProgressIndicator())
//                     : DropdownButtonFormField<String>(
//                         isExpanded: true,
//                         value: _selectedProjectId != null &&
//                                 projects.any((p) =>
//                                     (p['id']?.toString() ?? p['_id']?.toString()) ==
//                                     _selectedProjectId)
//                             ? _selectedProjectId
//                             : null,
//                         items: projects.map<DropdownMenuItem<String>>((project) {
//                           final id = project['id']?.toString() ?? project['_id']?.toString();
//                           final name =
//                               project['projectName']?.toString() ?? project['name']?.toString() ?? 'Unknown Project';
//                           return DropdownMenuItem<String>(
//                             value: id,
//                             child: Text(
//                               name,
//                               style: TextStyle(
//                                 fontSize: responsive.getFontSize(14),
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                         onChanged: (value) {
//                           setState(() {
//                             _selectedProjectId = value;
//                           });
//                         },
//                         decoration: InputDecoration(
//                           labelText: "Select Project",
//                           labelStyle: TextStyle(
//                             fontSize: responsive.getFontSize(14),
//                           ),
//                           border: const OutlineInputBorder(),
//                         ),
//                         validator: (value) => value == null ? 'Please select a project' : null,
//                       ),
//                 const SizedBox(height: 16),
//                 TextFormField(
//                   controller: _workerNameController,
//                   decoration: const InputDecoration(labelText: 'Worker Name'),
//                   validator: (value) => value!.isEmpty ? 'Please enter worker name' : null,
//                 ),
//                 TextFormField(
//                   controller: _workNameController,
//                   decoration: const InputDecoration(labelText: 'Work Name'),
//                   validator: (value) => value!.isEmpty ? 'Please enter work name' : null,
//                 ),
//                 _buildDatePicker('Date of Commencement', _dateOfCommencement, (date) => setState(() => _dateOfCommencement = date)),
//                 _buildDatePicker('Date of Completion', _dateOfCompletion, (date) => setState(() => _dateOfCompletion = date)),
//                 TextFormField(
//                   controller: _labourCostController,
//                   decoration: const InputDecoration(labelText: 'Labour Cost'),
//                   keyboardType: TextInputType.number,
//                 ),
//                 TextFormField(
//                   controller: _materialCostController,
//                   decoration: const InputDecoration(labelText: 'Material Cost'),
//                   keyboardType: TextInputType.number,
//                 ),
//                 const SizedBox(height: 20),
//                 SubContractImageUpload(
//                   title: 'Files Before Work',
//                   localFiles: _beforeWorkFiles,
//                   serverFiles: const [],
//                   onLocalFilesChanged: (files) => setState(() => _beforeWorkFiles = files),
//                   isBeforeWork: true,
//                 ),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: _canAccess ? _createSubContract : null,
//                   child: const Text('Create Contract'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.blue,
//                     foregroundColor: Colors.white,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildDatePicker(String label, DateTime? date, Function(DateTime) onDateChanged) {
//     return InkWell(
//       onTap: () async {
//         final pickedDate = await showDatePicker(
//           context: context,
//           initialDate: date ?? DateTime.now(),
//           firstDate: DateTime(2000),
//           lastDate: DateTime(2101),
//         );
//         if (pickedDate != null) {
//           onDateChanged(pickedDate);
//         }
//       },
//       child: InputDecorator(
//         decoration: InputDecoration(labelText: label),
//         child: Text(date?.toLocal().toString().split(' ')[0] ?? 'Select Date'),
//       ),
//     );
//   }

//   void _createSubContract() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         final List<MultipartFile> multipartFiles = [];
//         for (var file in _beforeWorkFiles) {
//           multipartFiles.add(await MultipartFile.fromFile(file.path, filename: file.path.split('/').last));
//         }

//         final response = await SubContractService.createSubContract(
//           organizationId: widget.organizationId,
//           projectId: _selectedProjectId!,
//           workName: _workNameController.text,
//           workerName: _workerNameController.text,
//           dateOfCommencement: _dateOfCommencement?.toIso8601String(),
//           dateOfCompletion: _dateOfCompletion?.toIso8601String(),
//           labourCost: double.tryParse(_labourCostController.text),
//           materialCost: double.tryParse(_materialCostController.text),
//           filesBeforeWork: multipartFiles.isNotEmpty ? multipartFiles : null,
//         );

//         if (response['ok'] == true) {
//           Navigator.pop(context, true); // Go back and indicate success
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Failed to create sub-contract: ${response['message']}')),
//           );
//         }
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to create sub-contract: $e')),
//         );
//       }
//     }
//   }
// }
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project_service.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
import 'package:vertical_living/widgets/sub_contract_image_upload.dart';

import '../../models/user_role.dart';

const allowedRoles = {UserRole.owner, UserRole.staff, UserRole.cto};

class CreateSubContractPage extends StatefulWidget {
  final String organizationId;
  final String userRole;

  const CreateSubContractPage({
    Key? key,
    required this.userRole,
    required this.organizationId,
  }) : super(key: key);

  @override
  _CreateSubContractPageState createState() => _CreateSubContractPageState();
}

class _CreateSubContractPageState extends State<CreateSubContractPage> {
  final _formKey = GlobalKey<FormState>();
  final _workNameController = TextEditingController();
  final _workerNameController = TextEditingController();
  final _labourCostController = TextEditingController();
  final _materialCostController = TextEditingController();

  String? _selectedProjectId;
  List<Map<String, dynamic>> projects = [];
  bool _loading = true;
  bool _submitting = false;

  DateTime? _dateOfCommencement;
  DateTime? _dateOfCompletion;
  List<File> _beforeWorkFiles = [];

  bool get _canAccess => allowedRoles.contains(_getUserRole());

  UserRole _getUserRole() {
    switch (widget.userRole.toLowerCase()) {
      case 'owner':
        return UserRole.owner;
      case 'staff':
        return UserRole.staff;
      case 'cto':
        return UserRole.cto;
      default:
        return UserRole.staff;
    }
  }

  ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _fetchProjects();
  }

  @override
  void dispose() {
    _workNameController.dispose();
    _workerNameController.dispose();
    _labourCostController.dispose();
    _materialCostController.dispose();
    super.dispose();
  }

  Future<void> _fetchProjects() async {
    setState(() => _loading = true);
    final res = await ProjectService.getProjects(
      organizationId: widget.organizationId,
    );

    if (res['ok'] == true && res['data'] != null) {
      if (res['data'] is List) {
        projects = List<Map<String, dynamic>>.from(res['data']);
      } else if (res['data'] is Map && res['data']['projects'] != null) {
        projects = List<Map<String, dynamic>>.from(res['data']['projects']);
      } else {
        projects = [];
      }
    } else {
      projects = [];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message'] ?? 'Failed to load projects',
            style: const TextStyle(fontFamily: 'Poppins'),
          ),
        ),
      );
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Project selector card
                _buildSectionCard(
                  title: 'Project',
                  icon: Icons.folder_outlined,
                  child: _loading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: CircularProgressIndicator(
                              color: AppColors.accentBlue,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : _styledDropdown<String>(
                          value:
                              _selectedProjectId != null &&
                                  projects.any(
                                    (p) =>
                                        (p['id']?.toString() ??
                                            p['_id']?.toString()) ==
                                        _selectedProjectId,
                                  )
                              ? _selectedProjectId
                              : null,
                          hint: 'Select a project',
                          items: projects.map<DropdownMenuItem<String>>((
                            project,
                          ) {
                            final id =
                                project['id']?.toString() ??
                                project['_id']?.toString();
                            final name =
                                project['projectName']?.toString() ??
                                project['name']?.toString() ??
                                'Unknown Project';
                            return DropdownMenuItem<String>(
                              value: id,
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: AppColors.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) =>
                              setState(() => _selectedProjectId = value),
                          validator: (value) =>
                              value == null ? 'Please select a project' : null,
                        ),
                ),

                const SizedBox(height: 12),

                // Worker & Work details
                _buildSectionCard(
                  title: 'Contract Details',
                  icon: Icons.assignment_outlined,
                  child: Column(
                    children: [
                      _styledFormField(
                        controller: _workerNameController,
                        label: 'Worker Name',
                        hint: 'Enter worker name',
                        icon: Icons.person_outline,
                        validator: (v) =>
                            v!.isEmpty ? 'Please enter worker name' : null,
                      ),
                      const SizedBox(height: 12),
                      _styledFormField(
                        controller: _workNameController,
                        label: 'Work Name',
                        hint: 'Enter work name',
                        icon: Icons.work_outline,
                        validator: (v) =>
                            v!.isEmpty ? 'Please enter work name' : null,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Dates
                _buildSectionCard(
                  title: 'Timeline',
                  icon: Icons.calendar_month_outlined,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Commencement'),
                            const SizedBox(height: 6),
                            _styledDatePicker(
                              date: _dateOfCommencement,
                              hint: 'Select date',
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      _dateOfCommencement ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2101),
                                );
                                if (picked != null) {
                                  setState(() => _dateOfCommencement = picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _fieldLabel('Completion'),
                            const SizedBox(height: 6),
                            _styledDatePicker(
                              date: _dateOfCompletion,
                              hint: 'Select date',
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      _dateOfCompletion ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2101),
                                );
                                if (picked != null) {
                                  setState(() => _dateOfCompletion = picked);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Costs
                _buildSectionCard(
                  title: 'Cost Breakdown',
                  icon: Icons.currency_rupee_outlined,
                  child: Column(
                    children: [
                      _styledFormField(
                        controller: _labourCostController,
                        label: 'Labour Cost',
                        hint: '0.00',
                        icon: Icons.engineering_outlined,
                        keyboardType: TextInputType.number,
                        prefix: '₹',
                      ),
                      const SizedBox(height: 12),
                      _styledFormField(
                        controller: _materialCostController,
                        label: 'Material Cost',
                        hint: '0.00',
                        icon: Icons.inventory_2_outlined,
                        keyboardType: TextInputType.number,
                        prefix: '₹',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Image upload
                SubContractImageUpload(
                  title: 'Files Before Work',
                  localFiles: _beforeWorkFiles,
                  serverFiles: const [],
                  onLocalFilesChanged: (files) =>
                      setState(() => _beforeWorkFiles = files),
                  isBeforeWork: true,
                ),

                const SizedBox(height: 24),

                // Submit button
                if (!_canAccess)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: Colors.orange,
                          size: 16,
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'You do not have permission to create sub contracts.',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 12,
                              color: Colors.orange,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  GestureDetector(
                    onTap: _submitting ? null : _createSubContract,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        gradient: _submitting ? null : AppColors.gradient,
                        color: _submitting ? AppColors.borderColor : null,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: _submitting
                            ? []
                            : [
                                BoxShadow(
                                  color: AppColors.accentBlue.withOpacity(0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Center(
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.add_task,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Create Contract',
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Create Sub Contract',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              ShaderMask(
                shaderCallback: (b) => AppColors.gradient.createShader(b),
                child: const Text(
                  'Fill in contract details',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 10,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 14),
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
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(
    text,
    style: const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: AppColors.textMuted,
      letterSpacing: 0.4,
    ),
  );

  Widget _styledFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    String? prefix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textMuted,
              ),
              prefixIcon: Icon(icon, size: 16, color: AppColors.textMuted),
              prefixText: prefix,
              prefixStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              isDense: true,
              errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }

  Widget _styledDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.bgItem,
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accentBlue),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        isDense: true,
        errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 11),
      ),
      dropdownColor: AppColors.bgCard,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppColors.textSecond,
      ),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      items: items,
      onChanged: onChanged,
      validator: validator,
    );
  }

  Widget _styledDatePicker({
    required DateTime? date,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null ? DateFormat('dd MMM yyyy').format(date) : hint,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: date == null
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createSubContract() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _submitting = true);
      try {
        final List<MultipartFile> multipartFiles = [];
        for (var file in _beforeWorkFiles) {
          multipartFiles.add(
            await MultipartFile.fromFile(
              file.path,
              filename: file.path.split('/').last,
            ),
          );
        }

        final response = await SubContractService.createSubContract(
          organizationId: widget.organizationId,
          projectId: _selectedProjectId!,
          workName: _workNameController.text,
          workerName: _workerNameController.text,
          dateOfCommencement: _dateOfCommencement?.toIso8601String(),
          dateOfCompletion: _dateOfCompletion?.toIso8601String(),
          labourCost: double.tryParse(_labourCostController.text),
          materialCost: double.tryParse(_materialCostController.text),
          filesBeforeWork: multipartFiles.isNotEmpty ? multipartFiles : null,
        );

        if (response['ok'] == true) {
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to create: ${response['message']}',
                style: const TextStyle(fontFamily: 'Poppins'),
              ),
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to create sub-contract: $e',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
      } finally {
        setState(() => _submitting = false);
      }
    }
  }
}
