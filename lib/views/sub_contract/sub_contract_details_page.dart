import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/widgets/sub_contract_image_upload.dart';

class SubContractDetailsPage extends StatefulWidget {
  final String subContractId;

  const SubContractDetailsPage({Key? key, required this.subContractId})
      : super(key: key);

  @override
  _SubContractDetailsPageState createState() => _SubContractDetailsPageState();
}

class _SubContractDetailsPageState extends State<SubContractDetailsPage> {
  late Future<Map<String, dynamic>> _subContractDetailsFuture;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();

  // Controllers for editing
  final _workNameController = TextEditingController();
  final _workerNameController = TextEditingController();
  final _labourCostController = TextEditingController();
  final _materialCostController = TextEditingController();
  final _totalCostController = TextEditingController();
  String? _selectedProjectId;
  DateTime? _dateOfCommencement;
  DateTime? _dateOfCompletion;
  String? _selectedStatus;

  Map<String, dynamic>? _subContractData;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  void _fetchDetails() {
    _subContractDetailsFuture =
        SubContractService.getSingleSubContract(widget.subContractId);
    _subContractDetailsFuture.then((data) {
      if (data['ok'] == true) {
        setState(() {
          _subContractData = data['data'];
          _initializeControllers();
        });
      }
    });
  }

  void _initializeControllers() {
    if (_subContractData == null) return;

    _workNameController.text = _subContractData!['workName'] ?? '';
    _workerNameController.text = _subContractData!['workerName'] ?? '';
    _labourCostController.text =
        _subContractData!['labourCost']?.toString() ?? '';
    _materialCostController.text =
        _subContractData!['materialCost']?.toString() ?? '';
    _totalCostController.text = _subContractData!['totalCost']?.toString() ?? '';
    _selectedProjectId = _subContractData!['projectId']?['_id'];
    _selectedStatus = _subContractData!['status'];

    try {
      _dateOfCommencement =
          DateTime.parse(_subContractData!['dateOfCommencement']);
    } catch (e) {
      _dateOfCommencement = null;
    }
    try {
      _dateOfCompletion = DateTime.parse(_subContractData!['dateOfCompletion']);
    } catch (e) {
      _dateOfCompletion = null;
    }
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
      if (_isEditing) {
        _initializeControllers();
      }
    });
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      final result = await SubContractService.updateSubContract(
        widget.subContractId,
        projectId: _selectedProjectId!,
        dateOfCommencement: _dateOfCommencement!.toIso8601String(),
        dateOfCompletion: _dateOfCompletion!.toIso8601String(),
        workerName: _workerNameController.text,
        workName: _workNameController.text,
        labourCost: double.parse(_labourCostController.text),
        materialCost: double.parse(_materialCostController.text),
        totalCost: double.parse(_totalCostController.text),
      );

      if (result['ok'] == true) {
        setState(() {
          _isEditing = false;
        });
        _fetchDetails();
        Navigator.pop(context, true); // Go back and indicate success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: ${result['message']}')),
        );
      }
    }
  }

  void _updateStatus(String status) async {
    final result = await SubContractService.updateSubContractStatus(
        widget.subContractId, status);

    if (result['ok'] == true) {
      _fetchDetails();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update status: ${result['message']}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sub Contract Details'),
        actions: [
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: _toggleEditing,
            )
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _subContractDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              _subContractData == null) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (_subContractData == null) {
            return const Center(child: Text('No details found.'));
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isEditing)
                    ..._buildEditingView()
                  else
                    ..._buildReadOnlyView(),
                  const SizedBox(height: 24),
                  SubContractImageUpload(
                    title: 'Before-Work Pictures',
                    localFiles: const [],
                    serverFiles: List<Map<String, dynamic>>.from(
                      (_subContractData!['filesBeforeWork'] as List? ?? []).map((f) => Map<String, dynamic>.from(f))
                    ),
                    onLocalFilesChanged: (_) => _fetchDetails(),
                    subContractId: widget.subContractId,
                    isBeforeWork: true,
                    isEditing: true,
                  ),
                  const SizedBox(height: 24),
                  SubContractImageUpload(
                    title: 'After-Work Pictures',
                    localFiles: const [],
                    serverFiles: List<Map<String, dynamic>>.from(
                      (_subContractData!['filesAfterWork'] as List? ?? []).map((f) => Map<String, dynamic>.from(f))
                    ),
                    onLocalFilesChanged: (_) => _fetchDetails(),
                    subContractId: widget.subContractId,
                    isBeforeWork: false,
                    isEditing: true,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildReadOnlyView() {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
          Text(_subContractData!['status'] ?? 'N/A'),
        ],
      ),
      const Divider(height: 32),
      _buildDetailItem(
          'Project', _subContractData!['projectId']?['projectName'] ?? 'N/A'),
      _buildDetailItem('Worker Name', _subContractData!['workerName'] ?? 'N/A'),
      _buildDetailItem('Work Name', _subContractData!['workName'] ?? 'N/A'),
      _buildDetailItem('Date of Commencement',
          _formatDate(_subContractData!['dateOfCommencement'])),
      _buildDetailItem('Date of Completion',
          _formatDate(_subContractData!['dateOfCompletion'])),
      _buildDetailItem(
          'Labour Cost', '₹${_subContractData!['labourCost'] ?? 'N/A'}'),
      _buildDetailItem(
          'Material Cost', '₹${_subContractData!['materialCost'] ?? 'N/A'}'),
      _buildDetailItem('Total Cost', '₹${_subContractData!['totalCost'] ?? 'N/A'}'),
    ];
  }

  List<Widget> _buildEditingView() {
    return [
      DropdownButtonFormField<String>(
        value: _selectedStatus,
        decoration: const InputDecoration(labelText: 'Status'),
        items: ['pending', 'accepted', 'rejected']
            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
            .toList(),
        onChanged: (value) => setState(() => _selectedStatus = value),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _workNameController,
        decoration: const InputDecoration(labelText: 'Work Name'),
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      TextFormField(
        controller: _workerNameController,
        decoration: const InputDecoration(labelText: 'Worker Name'),
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
      // ... Add other editing fields here, e.g., project dropdown
      _buildDatePicker('Date of Commencement', _dateOfCommencement,
          (date) => setState(() => _dateOfCommencement = date)),
      _buildDatePicker('Date of Completion', _dateOfCompletion,
          (date) => setState(() => _dateOfCompletion = date)),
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
      TextFormField(
        controller: _totalCostController,
        decoration: const InputDecoration(labelText: 'Total Cost'),
        keyboardType: TextInputType.number,
      ),

      const SizedBox(height: 24),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _toggleEditing,
            child: const Text('Cancel'),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              _saveChanges();
              if (_selectedStatus != _subContractData!['status']) {
                _updateStatus(_selectedStatus!);
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      )
    ];
  }

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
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
        child: Text(date != null
            ? DateFormat('dd-MM-yyyy').format(date)
            : 'Select Date'),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }
}
