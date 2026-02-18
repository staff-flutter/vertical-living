import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';

class AssignTasksScreen extends StatefulWidget {
  final List<String> projects;
  final List<String> assignees;
  final List<String> workLibraries;
  final String organizationId;

  const AssignTasksScreen({
    super.key,
    required this.projects,
    required this.assignees,
    required this.workLibraries,
    required this.organizationId,
  });

  @override
  State<AssignTasksScreen> createState() => _AssignTasksScreenState();
}

class _AssignTasksScreenState extends State<AssignTasksScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedWorkLibrary;
  List<_TaskModel> _tasks = [];

  @override
  void initState() {
    super.initState();
    _tasks.add(_TaskModel(1));
  }

  void _addTask() {
    setState(() {
      _tasks.add(_TaskModel(_tasks.length + 1));
    });
  }

  void _removeTask(int taskId) {
    setState(() {
      _tasks.removeWhere((task) => task.id == taskId);
    });
  }

  void _submitAllTasks() async {
    if (_formKey.currentState!.validate()) {
      try {
        final formData = FormData();
        
        // Prepare tasks data
        final tasksData = _tasks.map((task) => {
          'images': [],
          'previewUrls': [],
          'title': task.titleController.text,
          'description': task.descriptionController.text,
          'due': task.dueDateController.text,
          'priority': task.selectedPriority ?? 'medium',
          'department': task.selectedDepartment ?? 'site',
          'assigneeId': '',
          'assigneeName': task.selectedAssignee ?? '',
          'projectId': '',
          'projectName': task.selectedProject ?? '',
          'organizationId': widget.organizationId,
          'status': 'queued',
          'tasks': task.subtaskControllers.map((controller) => controller.text).where((text) => text.isNotEmpty).map((taskName) => {'taskName': taskName}).toList(),
          'dependentTaskId': task.dependenciesEnabled ? task.selectedDependentTasks : [],
        }).toList();
        
        formData.fields.add(MapEntry('tasks', jsonEncode(tasksData)));
        formData.fields.add(MapEntry('assigneRole', 'staff'));
        
        // Add files
        for (int i = 0; i < _tasks.length; i++) {
          for (int j = 0; j < _tasks[i].files.length; j++) {
            formData.files.add(MapEntry(
              'files',
              await MultipartFile.fromFile(_tasks[i].files[j].path),
            ));
          }
        }
        final response = await StaffTaskApiService.createStaffTasksBulk(formData);
        
        if (response.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message ?? 'Tasks created successfully')),
          );
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response.message ?? 'Failed to create tasks')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          'Assign Staff Tasks',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeaderSection(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    return _TaskCard(
                      task: _tasks[index],
                      onRemove: () => _removeTask(_tasks[index].id),
                      projects: widget.projects,
                      assignees: widget.assignees,
                      organizationId: widget.organizationId,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey[50]!],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWorkLibraryDropdown(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _addTask,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add More Task'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2196F3),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _submitAllTasks,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Submit All Tasks'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkLibraryDropdown() {
    final validLibraries = widget.workLibraries.where((lib) => lib.isNotEmpty && !lib.startsWith('Select')).toList();
    final validValue = _selectedWorkLibrary != null && validLibraries.contains(_selectedWorkLibrary) ? _selectedWorkLibrary : null;
    
    return DropdownButtonFormField<String>(
      value: validValue,
      decoration: InputDecoration(
        labelText: 'Select Work from Library (Optional)',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[100],
      ),
      items: validLibraries.map((lib) => DropdownMenuItem(value: lib, child: Text(lib))).toList(),
      onChanged: (value) => setState(() => _selectedWorkLibrary = value),
    );
  }
}

class _TaskModel {
  final int id;
  final titleController = TextEditingController();
  final dueDateController = TextEditingController();
  final descriptionController = TextEditingController();
  String? selectedAssignee;
  String? selectedProject;
  String? selectedPriority;
  String? selectedDepartment;
  List<File> files = [];
  List<TextEditingController> subtaskControllers = [TextEditingController()];
  bool dependenciesEnabled = false;
  List<String> selectedDependentTasks = [];

  _TaskModel(this.id);
}

class _TaskCard extends StatefulWidget {
  final _TaskModel task;
  final VoidCallback onRemove;
  final List<String> projects;
  final List<String> assignees;
  final String organizationId;

  const _TaskCard({
    required this.task,
    required this.onRemove,
    required this.projects,
    required this.assignees,
    required this.organizationId,
  });

  @override
  State<_TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<_TaskCard> {
  List<Map<String, dynamic>> availableTasks = [];
  bool isLoadingTasks = false;

  @override
  void initState() {
    super.initState();
    if (widget.task.dependenciesEnabled) {
      _loadAvailableTasks();
    }
  }

  Future<void> _loadAvailableTasks() async {
    setState(() => isLoadingTasks = true);
    try {
      final response = await StaffTaskApiService.getAllTasks(organizationId: widget.organizationId);
      if (response.success && response.data != null) {
        final data = response.data!;
        if (data['data'] is List) {
          setState(() {
            availableTasks = (data['data'] as List).cast<Map<String, dynamic>>();
          });
        }
      }
    } catch (e) {
      } finally {
      setState(() => isLoadingTasks = false);
    }
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        widget.task.files = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  void _addSubtask() {
    setState(() {
      widget.task.subtaskControllers.add(TextEditingController());
    });
  }

  void _removeSubtask(int index) {
    setState(() {
      widget.task.subtaskControllers.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Task #${widget.task.id}', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: const Text('Remove Task', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _pickFiles,
              icon: const Icon(Icons.attach_file),
              label: Text(widget.task.files.isEmpty ? 'Choose Files' : '${widget.task.files.length} files chosen'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildTextField(label: 'Task Title', controller: widget.task.titleController)),
                const SizedBox(width: 16),
                Expanded(child: _buildDateField(label: 'Due Date', controller: widget.task.dueDateController)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildDropdown(label: 'Select Assignee', value: widget.task.selectedAssignee, items: widget.assignees, onChanged: (val) => setState(() => widget.task.selectedAssignee = val))),
                const SizedBox(width: 16),
                Expanded(child: _buildDropdown(label: 'Select Project', value: widget.task.selectedProject, items: widget.projects, onChanged: (val) => setState(() => widget.task.selectedProject = val))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildDropdown(label: 'Priority', value: widget.task.selectedPriority, items: ['High', 'Medium', 'Low'], onChanged: (val) => setState(() => widget.task.selectedPriority = val))),
                const SizedBox(width: 16),
                Expanded(child: _buildDropdown(label: 'Department', value: widget.task.selectedDepartment, items: ['Site', 'Procurement'], onChanged: (val) => setState(() => widget.task.selectedDepartment = val))),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(label: 'Description', controller: widget.task.descriptionController, maxLines: 3),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Enable Task Dependencies'),
              value: widget.task.dependenciesEnabled,
              onChanged: (val) {
                setState(() {
                  widget.task.dependenciesEnabled = val ?? false;
                  if (widget.task.dependenciesEnabled) {
                    _loadAvailableTasks();
                  } else {
                    widget.task.selectedDependentTasks.clear();
                  }
                });
              },
            ),
            if (widget.task.dependenciesEnabled) ...[
              const SizedBox(height: 16),
              const Text('Select Dependent Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (isLoadingTasks)
                const Center(child: CircularProgressIndicator())
              else if (availableTasks.isEmpty)
                const Text('No tasks available')
              else
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView.builder(
                    itemCount: availableTasks.length,
                    itemBuilder: (context, index) {
                      final task = availableTasks[index];
                      final taskId = task['_id']?.toString() ?? '';
                      final taskTitle = task['title']?.toString() ?? 'Untitled';
                      final taskStatus = task['status']?.toString() ?? '';
                      final taskDue = task['due']?.toString() ?? '';
                      final taskAssigned = (task['assigneeId'] != null && task['assigneeId'] is Map) 
                          ? task['assigneeId']['staffName']?.toString() ?? 'UnAssigned'
                          : 'UnAssigned';
                      
                      return CheckboxListTile(
                        title: Text(taskTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (taskStatus.isNotEmpty)
                              Text('Status: $taskStatus', style: const TextStyle(fontSize: 12)),
                            if (taskDue.isNotEmpty)
                              Text('Due: $taskDue', style: const TextStyle(fontSize: 12)),
                            if (taskAssigned.isNotEmpty)
                              Text('Assigned: $taskAssigned', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        value: widget.task.selectedDependentTasks.contains(taskId),
                        onChanged: (selected) {
                          setState(() {
                            if (selected == true) {
                              widget.task.selectedDependentTasks.add(taskId);
                            } else {
                              widget.task.selectedDependentTasks.remove(taskId);
                            }
                          });
                        },
                      );
                    },
                  ),
                ),
            ],
            const SizedBox(height: 16),
            const Text('Subtasks'),
            ...widget.task.subtaskControllers.asMap().entries.map((entry) {
              int idx = entry.key;
              TextEditingController controller = entry.value;
              return Row(
                children: [
                  Expanded(child: _buildTextField(label: 'Subtask #${idx + 1}', controller: controller)),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _removeSubtask(idx)),
                ],
              );
            }),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _addSubtask,
              icon: const Icon(Icons.add),
              label: const Text('Add Subtask'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required String label, required TextEditingController controller, int maxLines = 1}) {
    return TextFormField(controller: controller, maxLines: maxLines, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()));
  }

  Widget _buildDateField({required String label, required TextEditingController controller}) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), suffixIcon: const Icon(Icons.calendar_today)),
      onTap: () async {
        final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2101));
        if (date != null) {
          final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(DateTime.now()));
          if (time != null) {
            final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
            controller.text = dateTime.toIso8601String();
          }
        }
      },
    );
  }

  Widget _buildDropdown({required String label, String? value, required List<String> items, required ValueChanged<String?> onChanged}) {
    final validItems = items.where((item) => item.isNotEmpty && !item.startsWith('All') && !item.startsWith('Select')).toList();
    final validValue = value != null && validItems.contains(value) ? value : null;
    
    return DropdownButtonFormField<String>(
      value: validValue,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: validItems.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Please select $label' : null,
    );
  }
}
