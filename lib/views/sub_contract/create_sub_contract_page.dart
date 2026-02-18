
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/project_service.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/widgets/sub_contract_image_upload.dart';

import '../../models/user_role.dart';

const allowedRoles = {UserRole.owner, UserRole.staff, UserRole.cto};

class CreateSubContractPage extends StatefulWidget {
  final String organizationId;
  final String userRole;
  const CreateSubContractPage({Key? key, required this.userRole, required this.organizationId}) : super(key: key);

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

  Future<void> _fetchProjects() async {
    setState(() => _loading = true);
    final res = await ProjectService.getProjects(organizationId: widget.organizationId);
    
    if (res['ok'] == true && res['data'] != null) {
      // Handle both possible data structures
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
        SnackBar(content: Text(res['message'] ?? "Failed to load projects")),
      );
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {

    ResponsiveHelper responsive = ResponsiveHelper(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Sub Contract'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        isExpanded: true,
                        value: _selectedProjectId != null &&
                                projects.any((p) =>
                                    (p['id']?.toString() ?? p['_id']?.toString()) ==
                                    _selectedProjectId)
                            ? _selectedProjectId
                            : null,
                        items: projects.map<DropdownMenuItem<String>>((project) {
                          final id = project['id']?.toString() ?? project['_id']?.toString();
                          final name =
                              project['projectName']?.toString() ?? project['name']?.toString() ?? 'Unknown Project';
                          return DropdownMenuItem<String>(
                            value: id,
                            child: Text(
                              name,
                              style: TextStyle(
                                fontSize: responsive.getFontSize(14),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedProjectId = value;
                          });
                        },
                        decoration: InputDecoration(
                          labelText: "Select Project",
                          labelStyle: TextStyle(
                            fontSize: responsive.getFontSize(14),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                        validator: (value) => value == null ? 'Please select a project' : null,
                      ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _workerNameController,
                  decoration: const InputDecoration(labelText: 'Worker Name'),
                  validator: (value) => value!.isEmpty ? 'Please enter worker name' : null,
                ),
                TextFormField(
                  controller: _workNameController,
                  decoration: const InputDecoration(labelText: 'Work Name'),
                  validator: (value) => value!.isEmpty ? 'Please enter work name' : null,
                ),
                _buildDatePicker('Date of Commencement', _dateOfCommencement, (date) => setState(() => _dateOfCommencement = date)),
                _buildDatePicker('Date of Completion', _dateOfCompletion, (date) => setState(() => _dateOfCompletion = date)),
                TextFormField(
                  controller: _labourCostController,
                  decoration: const InputDecoration(labelText: 'Labour Cost'),
                  keyboardType: TextInputType.number,
                ),
                TextFormField(
                  controller: _materialCostController,
                  decoration: const InputDecoration(labelText: 'Material Cost'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                SubContractImageUpload(
                  title: 'Files Before Work',
                  localFiles: _beforeWorkFiles,
                  serverFiles: const [],
                  onLocalFilesChanged: (files) => setState(() => _beforeWorkFiles = files),
                  isBeforeWork: true,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _canAccess ? _createSubContract : null,
                  child: const Text('Create Contract'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePicker(String label, DateTime? date, Function(DateTime) onDateChanged) {
    return InkWell(
      onTap: () async {
        final pickedDate = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null) {
          onDateChanged(pickedDate);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(date?.toLocal().toString().split(' ')[0] ?? 'Select Date'),
      ),
    );
  }

  void _createSubContract() async {
    if (_formKey.currentState!.validate()) {
      try {
        final List<MultipartFile> multipartFiles = [];
        for (var file in _beforeWorkFiles) {
          multipartFiles.add(await MultipartFile.fromFile(file.path, filename: file.path.split('/').last));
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
          Navigator.pop(context, true); // Go back and indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to create sub-contract: ${response['message']}')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create sub-contract: $e')),
        );
      }
    }
  }
}
