// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/sub_contract_service.dart';
// import 'package:vertical_living/widgets/sub_contract_image_upload.dart';

// class SubContractDetailsPage extends StatefulWidget {
//   final String subContractId;

//   const SubContractDetailsPage({Key? key, required this.subContractId})
//       : super(key: key);

//   @override
//   _SubContractDetailsPageState createState() => _SubContractDetailsPageState();
// }
// class _SubContractDetailsPageState extends State<SubContractDetailsPage> {
//   late Future<Map<String, dynamic>> _subContractDetailsFuture;
//   bool _isEditing = false;
//   final _formKey = GlobalKey<FormState>();

//   // Controllers for editing
//   final _workNameController = TextEditingController();
//   final _workerNameController = TextEditingController();
//   final _labourCostController = TextEditingController();
//   final _materialCostController = TextEditingController();
//   final _totalCostController = TextEditingController();
//   String? _selectedProjectId;
//   DateTime? _dateOfCommencement;
//   DateTime? _dateOfCompletion;
//   String? _selectedStatus;

//   Map<String, dynamic>? _subContractData;

//   @override
//   void initState() {
//     super.initState();
//     _fetchDetails();
//   }

//   void _fetchDetails() {
//     _subContractDetailsFuture =
//         SubContractService.getSingleSubContract(widget.subContractId);
//     _subContractDetailsFuture.then((data) {
//       if (data['ok'] == true) {
//         setState(() {
//           _subContractData = data['data'];
//           _initializeControllers();
//         });
//       }
//     });
//   }

//   void _initializeControllers() {
//     if (_subContractData == null) return;

//     _workNameController.text = _subContractData!['workName'] ?? '';
//     _workerNameController.text = _subContractData!['workerName'] ?? '';
//     _labourCostController.text =
//         _subContractData!['labourCost']?.toString() ?? '';
//     _materialCostController.text =
//         _subContractData!['materialCost']?.toString() ?? '';
//     _totalCostController.text = _subContractData!['totalCost']?.toString() ?? '';
//     _selectedProjectId = _subContractData!['projectId']?['_id'];
//     _selectedStatus = _subContractData!['status'];

//     try {
//       _dateOfCommencement =
//           DateTime.parse(_subContractData!['dateOfCommencement']);
//     } catch (e) {
//       _dateOfCommencement = null;
//     }
//     try {
//       _dateOfCompletion = DateTime.parse(_subContractData!['dateOfCompletion']);
//     } catch (e) {
//       _dateOfCompletion = null;
//     }
//   }

//   void _toggleEditing() {
//     setState(() {
//       _isEditing = !_isEditing;
//       if (_isEditing) {
//         _initializeControllers();
//       }
//     });
//   }

//   void _saveChanges() async {
//     if (_formKey.currentState!.validate()) {
//       final result = await SubContractService.updateSubContract(
//         widget.subContractId,
//         projectId: _selectedProjectId!,
//         dateOfCommencement: _dateOfCommencement!.toIso8601String(),
//         dateOfCompletion: _dateOfCompletion!.toIso8601String(),
//         workerName: _workerNameController.text,
//         workName: _workNameController.text,
//         labourCost: double.parse(_labourCostController.text),
//         materialCost: double.parse(_materialCostController.text),
//         totalCost: double.parse(_totalCostController.text),
//       );

//       if (result['ok'] == true) {
//         setState(() {
//           _isEditing = false;
//         });
//         _fetchDetails();
//         Navigator.pop(context, true); // Go back and indicate success
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to save: ${result['message']}')),
//         );
//       }
//     }
//   }

//   void _updateStatus(String status) async {
//     final result = await SubContractService.updateSubContractStatus(
//         widget.subContractId, status);

//     if (result['ok'] == true) {
//       _fetchDetails();
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Failed to update status: ${result['message']}')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Sub Contract Details'),
//         actions: [
//           if (!_isEditing)
//             IconButton(
//               icon: const Icon(Icons.edit),
//               onPressed: _toggleEditing,
//             )
//         ],
//       ),
//       body: FutureBuilder<Map<String, dynamic>>(
//         future: _subContractDetailsFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting &&
//               _subContractData == null) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (_subContractData == null) {
//             return const Center(child: Text('No details found.'));
//           }

//           return Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   if (_isEditing)
//                     ..._buildEditingView()
//                   else
//                     ..._buildReadOnlyView(),
//                   const SizedBox(height: 24),
//                   SubContractImageUpload(
//                     title: 'Before-Work Pictures',
//                     localFiles: const [],
//                     serverFiles: List<Map<String, dynamic>>.from(
//                       (_subContractData!['filesBeforeWork'] as List? ?? []).map((f) => Map<String, dynamic>.from(f))
//                     ),
//                     onLocalFilesChanged: (_) => _fetchDetails(),
//                     subContractId: widget.subContractId,
//                     isBeforeWork: true,
//                     isEditing: true,
//                   ),
//                   const SizedBox(height: 24),
//                   SubContractImageUpload(
//                     title: 'After-Work Pictures',
//                     localFiles: const [],
//                     serverFiles: List<Map<String, dynamic>>.from(
//                       (_subContractData!['filesAfterWork'] as List? ?? []).map((f) => Map<String, dynamic>.from(f))
//                     ),
//                     onLocalFilesChanged: (_) => _fetchDetails(),
//                     subContractId: widget.subContractId,
//                     isBeforeWork: false,
//                     isEditing: true,
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   List<Widget> _buildReadOnlyView() {
//     return [
//       Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
//           Text(_subContractData!['status'] ?? 'N/A'),
//         ],
//       ),
//       const Divider(height: 32),
//       _buildDetailItem(
//           'Project', _subContractData!['projectId']?['projectName'] ?? 'N/A'),
//       _buildDetailItem('Worker Name', _subContractData!['workerName'] ?? 'N/A'),
//       _buildDetailItem('Work Name', _subContractData!['workName'] ?? 'N/A'),
//       _buildDetailItem('Date of Commencement',
//           _formatDate(_subContractData!['dateOfCommencement'])),
//       _buildDetailItem('Date of Completion',
//           _formatDate(_subContractData!['dateOfCompletion'])),
//       _buildDetailItem(
//           'Labour Cost', '₹${_subContractData!['labourCost'] ?? 'N/A'}'),
//       _buildDetailItem(
//           'Material Cost', '₹${_subContractData!['materialCost'] ?? 'N/A'}'),
//       _buildDetailItem('Total Cost', '₹${_subContractData!['totalCost'] ?? 'N/A'}'),
//     ];
//   }

//   List<Widget> _buildEditingView() {
//     return [
//       DropdownButtonFormField<String>(
//         value: _selectedStatus,
//         decoration: const InputDecoration(labelText: 'Status'),
//         items: ['pending', 'accepted', 'rejected']
//             .map((s) => DropdownMenuItem(value: s, child: Text(s)))
//             .toList(),
//         onChanged: (value) => setState(() => _selectedStatus = value),
//       ),
//       const SizedBox(height: 16),
//       TextFormField(
//         controller: _workNameController,
//         decoration: const InputDecoration(labelText: 'Work Name'),
//         validator: (v) => v!.isEmpty ? 'Required' : null,
//       ),
//       TextFormField(
//         controller: _workerNameController,
//         decoration: const InputDecoration(labelText: 'Worker Name'),
//         validator: (v) => v!.isEmpty ? 'Required' : null,
//       ),
//       // ... Add other editing fields here, e.g., project dropdown
//       _buildDatePicker('Date of Commencement', _dateOfCommencement,
//           (date) => setState(() => _dateOfCommencement = date)),
//       _buildDatePicker('Date of Completion', _dateOfCompletion,
//           (date) => setState(() => _dateOfCompletion = date)),
//       TextFormField(
//         controller: _labourCostController,
//         decoration: const InputDecoration(labelText: 'Labour Cost'),
//         keyboardType: TextInputType.number,
//       ),
//       TextFormField(
//         controller: _materialCostController,
//         decoration: const InputDecoration(labelText: 'Material Cost'),
//         keyboardType: TextInputType.number,
//       ),
//       TextFormField(
//         controller: _totalCostController,
//         decoration: const InputDecoration(labelText: 'Total Cost'),
//         keyboardType: TextInputType.number,
//       ),

//       const SizedBox(height: 24),
//       Row(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           TextButton(
//             onPressed: _toggleEditing,
//             child: const Text('Cancel'),
//           ),
//           const SizedBox(width: 8),
//           ElevatedButton(
//             onPressed: () {
//               _saveChanges();
//               if (_selectedStatus != _subContractData!['status']) {
//                 _updateStatus(_selectedStatus!);
//               }
//             },
//             child: const Text('Save Changes'),
//           ),
//         ],
//       )
//     ];
//   }

//   Widget _buildDetailItem(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//           Text(value),
//         ],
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
//         child: Text(date != null
//             ? DateFormat('dd-MM-yyyy').format(date)
//             : 'Select Date'),
//       ),
//     );
//   }

//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'N/A';
//     try {
//       return DateFormat('dd MMM yyyy').format(DateTime.parse(dateString));
//     } catch (e) {
//       return dateString;
//     }
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/sub_contract_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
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
  bool _saving = false;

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

  @override
  void dispose() {
    _workNameController.dispose();
    _workerNameController.dispose();
    _labourCostController.dispose();
    _materialCostController.dispose();
    _totalCostController.dispose();
    super.dispose();
  }

  void _fetchDetails() {
    _subContractDetailsFuture = SubContractService.getSingleSubContract(
      widget.subContractId,
    );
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
    _totalCostController.text =
        _subContractData!['totalCost']?.toString() ?? '';
    _selectedProjectId = _subContractData!['projectId']?['_id'];
    _selectedStatus = _subContractData!['status'];
    try {
      _dateOfCommencement = DateTime.parse(
        _subContractData!['dateOfCommencement'],
      );
    } catch (_) {
      _dateOfCommencement = null;
    }
    try {
      _dateOfCompletion = DateTime.parse(_subContractData!['dateOfCompletion']);
    } catch (_) {
      _dateOfCompletion = null;
    }
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
      if (_isEditing) _initializeControllers();
    });
  }

  void _saveChanges() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _saving = true);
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
        if (_selectedStatus != _subContractData!['status']) {
          await SubContractService.updateSubContractStatus(
            widget.subContractId,
            _selectedStatus!,
          );
        }
        setState(() {
          _isEditing = false;
          _saving = false;
        });
        _fetchDetails();
        Navigator.pop(context, true);
      } else {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Failed to save: ${result['message']}',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
      }
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return const Color(0xFF10B981);
      case 'rejected':
        return Colors.red;
      case 'pending':
      default:
        return const Color(0xFFF59E0B);
    }
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'accepted':
        return Icons.check_circle_outline;
      case 'rejected':
        return Icons.cancel_outlined;
      default:
        return Icons.hourglass_empty_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _subContractDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              _subContractData == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error: ${snapshot.error}',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                ),
              ),
            );
          } else if (_subContractData == null) {
            return const Center(
              child: Text(
                'No details found.',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                ),
              ),
            );
          }

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isEditing) ..._buildEditingView(),
                  if (!_isEditing) ..._buildReadOnlyView(),
                  const SizedBox(height: 16),
                  SubContractImageUpload(
                    title: 'Before-Work Pictures',
                    localFiles: const [],
                    serverFiles: List<Map<String, dynamic>>.from(
                      (_subContractData!['filesBeforeWork'] as List? ?? []).map(
                        (f) => Map<String, dynamic>.from(f),
                      ),
                    ),
                    onLocalFilesChanged: (_) => _fetchDetails(),
                    subContractId: widget.subContractId,
                    isBeforeWork: true,
                    isEditing: true,
                  ),
                  const SizedBox(height: 12),
                  SubContractImageUpload(
                    title: 'After-Work Pictures',
                    localFiles: const [],
                    serverFiles: List<Map<String, dynamic>>.from(
                      (_subContractData!['filesAfterWork'] as List? ?? []).map(
                        (f) => Map<String, dynamic>.from(f),
                      ),
                    ),
                    onLocalFilesChanged: (_) => _fetchDetails(),
                    subContractId: widget.subContractId,
                    isBeforeWork: false,
                    isEditing: true,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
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
            'Sub Contract Details',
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
                  'View and manage contract',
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
      actions: [
        if (!_isEditing)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: _toggleEditing,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_outlined, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Edit',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildReadOnlyView() {
    final status = _subContractData!['status'] ?? 'pending';
    final statusColor = _getStatusColor(status);

    return [
      // Status banner
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: statusColor.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(_getStatusIcon(status), color: statusColor, size: 18),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Contract Status',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  status[0].toUpperCase() + status.substring(1),
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),

      // Main details card
      _buildInfoCard(
        title: 'Contract Details',
        icon: Icons.assignment_outlined,
        children: [
          _buildDetailRow(
            'Project',
            _subContractData!['projectId']?['projectName'] ?? 'N/A',
            Icons.folder_outlined,
          ),
          _buildDetailRow(
            'Worker Name',
            _subContractData!['workerName'] ?? 'N/A',
            Icons.person_outline,
          ),
          _buildDetailRow(
            'Work Name',
            _subContractData!['workName'] ?? 'N/A',
            Icons.work_outline,
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Timeline card
      _buildInfoCard(
        title: 'Timeline',
        icon: Icons.calendar_month_outlined,
        children: [
          _buildDetailRow(
            'Commencement',
            _formatDate(_subContractData!['dateOfCommencement']),
            Icons.play_circle_outline,
            valueColor: const Color(0xFF10B981),
          ),
          _buildDetailRow(
            'Completion',
            _formatDate(_subContractData!['dateOfCompletion']),
            Icons.stop_circle_outlined,
            valueColor: Colors.red,
          ),
        ],
      ),
      const SizedBox(height: 12),

      // Cost card
      _buildInfoCard(
        title: 'Cost Breakdown',
        icon: Icons.currency_rupee_outlined,
        children: [
          _buildDetailRow(
            'Labour Cost',
            '₹${_subContractData!['labourCost'] ?? '0'}',
            Icons.engineering_outlined,
          ),
          _buildDetailRow(
            'Material Cost',
            '₹${_subContractData!['materialCost'] ?? '0'}',
            Icons.inventory_2_outlined,
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accentBlue.withOpacity(0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Cost',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                ShaderMask(
                  shaderCallback: (b) => AppColors.gradient.createShader(b),
                  child: Text(
                    '₹${_subContractData!['totalCost'] ?? '0'}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _buildEditingView() {
    return [
      // Status
      _buildSectionCard(
        title: 'Status',
        icon: Icons.flag_outlined,
        child: _styledDropdown<String>(
          value: _selectedStatus,
          hint: 'Select status',
          items: ['pending', 'accepted', 'rejected']
              .map(
                (s) => DropdownMenuItem(
                  value: s,
                  child: Text(
                    s[0].toUpperCase() + s.substring(1),
                    style: const TextStyle(fontFamily: 'Poppins'),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) => setState(() => _selectedStatus = value),
        ),
      ),
      const SizedBox(height: 12),

      // Contract details
      _buildSectionCard(
        title: 'Contract Details',
        icon: Icons.assignment_outlined,
        child: Column(
          children: [
            _styledFormField(
              controller: _workNameController,
              label: 'Work Name',
              hint: 'Enter work name',
              icon: Icons.work_outline,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            _styledFormField(
              controller: _workerNameController,
              label: 'Worker Name',
              hint: 'Enter worker name',
              icon: Icons.person_outline,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),

      // Timeline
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
                        initialDate: _dateOfCommencement ?? DateTime.now(),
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
                        initialDate: _dateOfCompletion ?? DateTime.now(),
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
            const SizedBox(height: 12),
            _styledFormField(
              controller: _totalCostController,
              label: 'Total Cost',
              hint: '0.00',
              icon: Icons.calculate_outlined,
              keyboardType: TextInputType.number,
              prefix: '₹',
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),

      // Action buttons
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _saving ? null : _toggleEditing,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _saving ? null : _saveChanges,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: _saving ? null : AppColors.gradient,
                  color: _saving ? AppColors.borderColor : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _saving
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Center(
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.save_outlined,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Save Changes',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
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
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: children),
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

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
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
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textMuted,
            ),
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
        ),
      ),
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

  String _formatDate(String? dateString) {
    if (dateString == null) return 'N/A';
    try {
      return DateFormat('dd MMM yyyy').format(DateTime.parse(dateString));
    } catch (e) {
      return dateString;
    }
  }
}
