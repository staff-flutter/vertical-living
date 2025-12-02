
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:vertical_living/bloc/project/project_bloc.dart';
import 'package:vertical_living/bloc/project/project_event.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class CreateProjectDialog extends StatefulWidget {
  final String organizationId;

  const CreateProjectDialog({
    Key? key,
    required this.organizationId,
  }) : super(key: key);

  @override
  State<CreateProjectDialog> createState() => _CreateProjectDialogState();
}

class _CreateProjectDialogState extends State<CreateProjectDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  DateTime? _dueDate;
  String _priority = 'medium';
  String _status = 'Active';

  // Flag to track if dates are being auto-calculated
  bool _autoCalculatingDates = false;

  @override
  void initState() {
    super.initState();
    // Add listener to duration controller to auto-calculate dates
    _durationController.addListener(_calculateDates);
  }

  @override
  void dispose() {
    _durationController.removeListener(_calculateDates);
    _nameController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  // Method to automatically calculate and update due date and end date
  void _calculateDates() {
    if (_autoCalculatingDates) return; // Prevent recursive calls

    if (_startDate != null && _durationController.text.isNotEmpty) {
      final duration = int.tryParse(_durationController.text);
      if (duration != null && duration > 0) {
        _autoCalculatingDates = true;

        final calculatedDate = _startDate!.add(Duration(days: duration));

        setState(() {
          _dueDate = calculatedDate;
          _endDate = calculatedDate;
        });

        _autoCalculatingDates = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              decoration: const BoxDecoration(
                color: Color(0xFF2563EB),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.add_circle_outline,
                    color: Colors.white,
                    size: responsive.getIconSize(24),
                  ),
                  SizedBox(width: responsive.getSpacing(12)),
                  Text(
                    'Create Project',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(18),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: responsive.getIconSize(24),
                    ),
                  ),
                ],
              ),
            ),

            // Form
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.getSpacing(20)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Project Name
                      Text(
                        'Project Name',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: 'Enter project name',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter project name';
                          }
                          if (value.length < 3) {
                            return 'Project name must be at least 3 characters';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Duration
                      Text(
                        'Duration (days)',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      TextFormField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: '0',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter duration';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Please enter valid number';
                          }
                          if (int.parse(value) <= 0) {
                            return 'Duration must be greater than 0';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Description
                      Text(
                        'Description',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Brief project overview',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.all(responsive.getSpacing(12)),
                        ),
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Tags
                      Text(
                        'Tags (comma separated)',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      TextFormField(
                        controller: _tagsController,
                        decoration: InputDecoration(
                          hintText: 'e.g. residential, interior, modern',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                        ),
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Start Date
                      Text(
                        'Start Date',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      InkWell(
                        onTap: () => _selectStartDate(context),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFD1D5DB)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: responsive.getIconSize(20),
                                color: const Color(0xFF6B7280),
                              ),
                              SizedBox(width: responsive.getSpacing(12)),
                              Text(
                                _startDate != null
                                    ? '${_startDate!.day.toString().padLeft(2, '0')}-${_startDate!.month.toString().padLeft(2, '0')}-${_startDate!.year}'
                                    : 'dd-mm-yyyy',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  color: _startDate != null
                                      ? const Color(0xFF1F2937)
                                      : const Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // End Date
                      Text(
                        'End Date (Auto-calculated)',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFD1D5DB)),
                            borderRadius: BorderRadius.circular(8),
                            color: const Color(0xFFF9FAFB), // Light gray background to indicate read-only
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.event,
                                size: responsive.getIconSize(20),
                                color: const Color(0xFF9CA3AF), // Grayed out icon
                              ),
                              SizedBox(width: responsive.getSpacing(12)),
                              Expanded(
                                child: Text(
                                  _endDate != null
                                      ? '${_endDate!.day.toString().padLeft(2, '0')}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.year}'
                                      : 'Will be calculated automatically',
                                  style: TextStyle(
                                    fontSize: responsive.getFontSize(14),
                                    color: _endDate != null
                                        ? const Color(0xFF1F2937)
                                        : const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Due Date
                      Text(
                        'Due Date (Auto-calculated)',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.getSpacing(12),
                          vertical: responsive.getSpacing(12),
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(8),
                          color: const Color(0xFFF9FAFB), // Light gray background to indicate read-only
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.alarm,
                              size: responsive.getIconSize(20),
                              color: const Color(0xFF9CA3AF), // Grayed out icon
                            ),
                            SizedBox(width: responsive.getSpacing(12)),
                            Expanded(
                              child: Text(
                                _dueDate != null
                                    ? '${_dueDate!.day.toString().padLeft(2, '0')}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.year}'
                                    : 'Will be calculated automatically',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(14),
                                  color: _dueDate != null
                                      ? const Color(0xFF1F2937)
                                      : const Color(0xFF9CA3AF),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Priority
                      Text(
                        'Priority',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      DropdownButtonFormField<String>(
                        value: _priority,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                        ),
                        items: [
                          DropdownMenuItem(value: 'low', child: Text('Low')),
                          DropdownMenuItem(value: 'none', child: Text('None')),
                          DropdownMenuItem(value: 'medium', child: Text('Medium')),
                          DropdownMenuItem(value: 'high', child: Text('High')),
                        ],
                        onChanged: (value) {
                          setState(() => _priority = value!);
                        },
                      ),

                      SizedBox(height: responsive.getSpacing(16)),

                      // Status
                      Text(
                        'Status',
                        style: TextStyle(
                          fontSize: responsive.getFontSize(14),
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF374151),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(8)),
                      DropdownButtonFormField<String>(
                        value: _status,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.getSpacing(12),
                            vertical: responsive.getSpacing(12),
                          ),
                        ),
                        items: [
                          DropdownMenuItem(value: 'Active', child: Text('Active')),
                          DropdownMenuItem(value: 'Delayed', child: Text('Delayed')),
                          DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                          DropdownMenuItem(value: 'In Testing', child: Text('In Testing')),
                          DropdownMenuItem(value: 'On Track', child: Text('On Track')),
                          DropdownMenuItem(value: 'On Hold', child: Text('On Hold')),
                          DropdownMenuItem(value: 'Approved', child: Text('Approved')),
                          DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                          DropdownMenuItem(value: 'Planning', child: Text('Planning')),
                          DropdownMenuItem(value: 'Invoice', child: Text('Invoice')),
                        ],
                        onChanged: (value) {
                          setState(() => _status = value!);
                        },
                      ),

                      SizedBox(height: responsive.getSpacing(24)),

                      // Create Button
                      SizedBox(
                        width: double.infinity,
                        height: responsive.getButtonHeight(),
                        child: ElevatedButton(
                          onPressed: _createProject,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Create Project',
                            style: TextStyle(
                              fontSize: responsive.getFontSize(16),
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _startDate = picked);
      // Trigger automatic date calculation after setting start date
      WidgetsBinding.instance.addPostFrameCallback((_) => _calculateDates());
    }
  }


  void _createProject() {
    if (_formKey.currentState!.validate()) {
      if (_startDate == null) {
        ToastHelper.showError('Please select start date');
        return;
      }

      // Parse tags from comma-separated string
      List<String> tags = [];
      if (_tagsController.text.isNotEmpty) {
        tags = _tagsController.text
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList();
      }

      // Log all form data before API call
      print('\n🔍 CREATE PROJECT FORM DATA:');
      print('Organization ID: ${widget.organizationId}');
      print('Project Name: ${_nameController.text}');
      print('Description: ${_descriptionController.text}');
      print('Duration: ${_durationController.text} days');
      print('Start Date: $_startDate');
      print('End Date: $_endDate');
      print('Due Date: $_dueDate');
      print('Priority: $_priority');
      print('Status: $_status');
      print('Tags: $tags');
      print('\n');

      // Call API through BLoC
      context.read<ProjectBloc>().add(
        CreateProject(
          organizationId: widget.organizationId,
          name: _nameController.text,
          description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
          tags: tags,
          durationDays: int.parse(_durationController.text),
          startDate: _startDate!,
          endDate: _endDate ?? _startDate!.add(Duration(days: int.parse(_durationController.text))),
          dueDate: _dueDate ?? _startDate!.add(Duration(days: int.parse(_durationController.text))),
          priority: _priority,
          status: _status,
        ),
      );

      Navigator.pop(context);
    }
  }
}
