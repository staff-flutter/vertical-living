
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/task.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';

import '../../bloc/project_stage/project_stage_bloc.dart';
import '../../bloc/project_stage/project_stage_event.dart';

class ViewEditTaskPage extends StatefulWidget {
  final String taskId;
  final String organizationId;

  const ViewEditTaskPage({
    super.key,
    required this.taskId,
    required this.organizationId,
  });

  @override
  State<ViewEditTaskPage> createState() => _ViewEditTaskPageState();
}

class _ViewEditTaskPageState extends State<ViewEditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late Future<Map<String, dynamic>> _taskFuture;

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dueDateController = TextEditingController();

  String? _selectedProject;
  String? _selectedAssignee;
  String? _selectedPriority;
  String? _selectedDepartment;
  String? _selectedStatus;

  List<String> _projectOptions = [];
  List<String> _assigneeOptions = [];
  final List<String> _priorityOptions = ['low', 'medium', 'high'];
  final List<String> _departmentOptions = ['site', 'procurement', 'design', 'accounting'];
  final List<String> _statusOptions = ['queued', 'in progress', 'paused', 'done'];

  @override
  void initState() {
    super.initState();
    _taskFuture = _fetchTaskData();
    _loadDropdownData();
  }

  Future<Map<String, dynamic>> _fetchTaskData() async {
    try {
      final response = await StaffTaskApiService.getSingleTask(widget.taskId);
      if (response.success && response.data != null) {
        final responseData = response.data;
        // Handle different response structures
        Map<String, dynamic> taskData;
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('data')) {
            taskData = responseData['data'] as Map<String, dynamic>;
          } else {
            taskData = responseData;
          }
        } else {
          throw Exception('Unexpected response format: ${responseData.runtimeType}');
        }
        
        _titleController.text = taskData['title'] ?? '';
        _descriptionController.text = taskData['description'] ?? '';
        _dueDateController.text = taskData['due'] ?? '';
        
        // Handle nested assigneeId object
        if (taskData['assigneeId'] is Map) {
          _selectedAssignee = taskData['assigneeId']['staffName'];
        } else {
          _selectedAssignee = taskData['assigneeName'];
        }
        
        // Handle nested projectId object
        if (taskData['projectId'] is Map) {
          _selectedProject = taskData['projectId']['projectName'];
        } else {
          _selectedProject = taskData['projectName'];
        }
        
        _selectedPriority = taskData['priority'];
        _selectedDepartment = taskData['department'];
        _selectedStatus = taskData['status'];
        return taskData;
      } else {
        throw Exception(response.message ?? 'Failed to fetch task: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch task: $e');
    }
  }

  void _loadDropdownData() async {
    try {
      final projectsResponse = await ApiService().getProjects(widget.organizationId);
      if (projectsResponse.success && projectsResponse.data != null) {
        final projects = List<Map<String, dynamic>>.from(projectsResponse.data!);
        _projectOptions = projects.map((p) => p['projectName']?.toString() ?? 'Unknown Project').toList();
      }
    } catch (e) {
      }

    try {
      final staffResponse = await ApiService().getStaffsOfOrganization(orgId: widget.organizationId);
      if (staffResponse.success && staffResponse.data != null) {
        final staff = staffResponse.data!;
        _assigneeOptions = staff.map((s) => s['staffName']?.toString() ?? 'Unknown Staff').toList();
      }
    } catch (e) {
      }

    setState(() {});
  }

  void _saveMainTask() async {
    if (_formKey.currentState!.validate()) {
      final data = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'dueDate': _dueDateController.text,
        'project': _selectedProject,
        'assignedTo': _selectedAssignee,
        'priority': _selectedPriority,
        'department': _selectedDepartment,
      };

      final response = await StaffTaskApiService.updateMainTask(
        mainTaskId: widget.taskId,
        fields: data,
      );

      if (response.success) {
        ToastHelper.showSuccess('Task updated successfully');
      } else {
        ToastHelper.showError(response.message ?? 'Failed to update task');
      }
    }
  }

  void _updateSubtaskName(String subtaskId, String newName) async {
    final response = await StaffTaskApiService.updateSubTaskName(
      mainTaskId: widget.taskId,
      subTaskId: subtaskId,
      title: newName,
    );
    if (response.success) {
      ToastHelper.showSuccess('Subtask name updated');
    } else {
      ToastHelper.showError(response.message ?? 'Failed to update subtask name');
    }
  }

  void _updateSubtaskComments(String subtaskId, String comments) async {
    final response = await StaffTaskApiService.updateSubTaskComments(
      mainTaskId: widget.taskId,
      subTaskId: subtaskId,
      comments: comments,
    );
    if (response.success) {
      ToastHelper.showSuccess('Comments updated');
    } else {
      ToastHelper.showError(response.message ?? 'Failed to update comments');
    }
  }

  void _deleteSubtask(String subtaskId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subtask'),
        content: const Text('Are you sure you want to delete this subtask?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      final response = await StaffTaskApiService.deleteSubTask(
        mainTaskId: widget.taskId,
        subTaskId: subtaskId,
      );
      if (response.success) {
        ToastHelper.showSuccess('Subtask deleted');
        setState(() {
          _taskFuture = _fetchTaskData();
        });
      } else {
        ToastHelper.showError(response.message ?? 'Failed to delete subtask');
      }
    }
  }

  void _showSubtaskStatusDialog(List subtasks) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Subtask Status'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: subtasks.length,
            itemBuilder: (context, index) {
              final subtask = subtasks[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subtask['taskName'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () => _updateSubtaskHistory(subtask['_id'], subtask['taskName'], 'start'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                            child: const Text('Start'),
                          ),
                          ElevatedButton(
                            onPressed: () => _updateSubtaskHistory(subtask['_id'], subtask['taskName'], 'paused'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                            child: const Text('Pause'),
                          ),
                          ElevatedButton(
                            onPressed: () => _updateSubtaskHistory(subtask['_id'], subtask['taskName'], 'done'),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                            child: const Text('Done'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _updateSubtaskHistory(String subtaskId, String taskName, String status) async {
    final response = await StaffTaskApiService.addSubTaskHistory(
      mainTaskId: widget.taskId,
      subTaskId: subtaskId,
      statusNote: {
        'status': status,
        'task': taskName,
      },
    );
    
    if (response.success) {
      ToastHelper.showSuccess('Status updated successfully');
      Navigator.pop(context);
      setState(() {
        _taskFuture = _fetchTaskData();
      });
    } else {
      ToastHelper.showError(response.message ?? 'Failed to update status');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View and Edit Task'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _taskFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No task found'));
          }

          final taskData = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildTaskDetailsCard(taskData),
                  const SizedBox(height: 16),
                  _buildSubtasksCard(taskData),
                  const SizedBox(height: 16),
                  _buildTaskHistoryCard(taskData),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTaskDetailsCard(Map<String, dynamic> taskData) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.blue.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.edit_note, color: Colors.blue.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Task Details',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildTextField(label: 'Task Title', controller: _titleController)),
                const SizedBox(width: 16),
                Expanded(child: _buildDateField(label: 'Due', controller: _dueDateController)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildDropdownField(
                  label: 'Select Project',
                  value: _selectedProject,
                  items: _projectOptions,
                  onChanged: (value) => setState(() => _selectedProject = value),
                )),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildDropdownField(
                  label: 'Select Assignee',
                  value: _selectedAssignee,
                  items: _assigneeOptions,
                  onChanged: (value) => setState(() => _selectedAssignee = value),
                )),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: _buildDropdownField(
                  label: 'Priority',
                  value: _selectedPriority,
                  items: _priorityOptions,
                  onChanged: (value) => setState(() => _selectedPriority = value),
                )),
                const SizedBox(width: 16),
                Expanded(
                    child: _buildDropdownField(
                  label: 'Department',
                  value: _selectedDepartment,
                  items: _departmentOptions,
                  onChanged: (value) => setState(() => _selectedDepartment = value),
                )),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(label: 'Description', controller: _descriptionController, maxLines: 3),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _saveMainTask,
                icon: const Icon(Icons.save),
                label: const Text('Save Main Task'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSubtasksCard(Map<String, dynamic> taskData) {
    final subtasks = taskData['tasks'] as List? ?? [];
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.green.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.checklist, color: Colors.green.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Subtasks',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () => _showSubtaskStatusDialog(subtasks),
                  icon: const Icon(Icons.update, size: 16),
                  label: const Text('Update Status'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //   children: [
            //     const Text('Subtasks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            //     ElevatedButton.icon(
            //       onPressed: () => _showSubtaskStatusDialog(subtasks),
            //       icon: const Icon(Icons.update),
            //       label: const Text('Update Subtask Status'),
            //     ),
            //   ],
            // ),
            const SizedBox(height: 16),
            if (subtasks.isEmpty)
              const Text('No subtasks available')
            else
              ...subtasks.map((subtask) => _buildSubtaskCard(subtask)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtaskCard(Map<String, dynamic> subtask) {
    final nameController = TextEditingController(text: subtask['taskName'] ?? '');
    final commentController = TextEditingController(text: subtask['comments'] ?? '');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Subtask Name'),
                    onChanged: (value) => _updateSubtaskName(subtask['_id'], value),
                  ),
                ),
                IconButton(
                  onPressed: () => _deleteSubtask(subtask['_id']),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            if (subtask['comments'] != null) ...[
              const SizedBox(height: 8),
              TextFormField(
                controller: commentController,
                decoration: const InputDecoration(labelText: 'Comments'),
                onChanged: (value) => _updateSubtaskComments(subtask['_id'], value),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTaskHistoryCard(Map<String, dynamic> taskData) {
    final history = taskData['history'] as List? ?? [];
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.orange.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.history, color: Colors.orange.shade700, size: 20),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Task History',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (history.isEmpty)
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.history, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('No History Found', style: TextStyle(fontSize: 16, color: Colors.grey)),
                    Text('Looks like there are no changes made', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            else
              ...history.map((historyItem) => _buildHistoryItem(historyItem)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> historyItem) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: _getStatusIcon(historyItem['status']),
        title: Text('${historyItem['subTask']}'),
        subtitle: Text('Status: ${historyItem['status']}'),
        trailing: Text(
          DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(historyItem['changedAt'])),
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  Widget _getStatusIcon(String status) {
    switch (status) {
      case 'start':
        return const Icon(Icons.play_arrow, color: Colors.green);
      case 'paused':
        return const Icon(Icons.pause, color: Colors.orange);
      case 'done':
        return const Icon(Icons.check_circle, color: Colors.blue);
      default:
        return const Icon(Icons.info, color: Colors.grey);
    }
  }

  Widget _buildTextField({required String label, required TextEditingController controller, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildDateField({required String label, required TextEditingController controller}) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (date != null) {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(DateTime.now()),
          );
          if (time != null) {
            final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
            controller.text = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
          }
        }
      },
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return _buildSearchableDropdown(
      label: label,
      value: value,
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _buildSearchableDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return GestureDetector(
      onTap: () => _showSearchableDialog(label, items, value, onChanged),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300, width: 1.5),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.shade50,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                value ?? 'Select $label',
                style: TextStyle(
                  color: value == null ? Colors.grey.shade600 : Colors.black87,
                  fontSize: 16,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.search, color: Colors.grey.shade600, size: 20),
          ],
        ),
      ),
    );
  }

  void _showSearchableDialog(String label, List<String> items, String? currentValue, ValueChanged<String?> onChanged) {
    final searchController = TextEditingController();
    List<String> filteredItems = items;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.7,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.search, color: Colors.blue.shade600),
                    const SizedBox(width: 12),
                    Text(
                      'Select $label',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: searchController,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: 'Search $label...',
                      prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                    onChanged: (query) {
                      setState(() {
                        filteredItems = items.where((item) => item.toLowerCase().contains(query.toLowerCase())).toList();
                      });
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: filteredItems.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text(
                                'No results found',
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredItems.length,
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final isSelected = item == currentValue;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.blue.shade50 : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected ? Border.all(color: Colors.blue.shade200) : null,
                              ),
                              child: ListTile(
                                title: Text(
                                  item,
                                  style: TextStyle(
                                    color: isSelected ? Colors.blue.shade700 : Colors.black87,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                                trailing: isSelected ? Icon(Icons.check, color: Colors.blue.shade600) : null,
                                onTap: () {
                                  onChanged(item);
                                  Navigator.pop(context);
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
