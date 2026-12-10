// import 'dart:convert';
// import 'dart:io';

// import 'package:dio/dio.dart';
// import 'package:file_picker/file_picker.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';

// class AssignTasksScreen extends StatefulWidget {
//   final List<String> projects;
//   final List<String> assignees;
//   final List<String> workLibraries;
//   final String organizationId;

//   const AssignTasksScreen({
//     super.key,
//     required this.projects,
//     required this.assignees,
//     required this.workLibraries,
//     required this.organizationId,
//   });

//   @override
//   State<AssignTasksScreen> createState() => _AssignTasksScreenState();
// }

// class _AssignTasksScreenState extends State<AssignTasksScreen> {
//   final _formKey = GlobalKey<FormState>();
//   String? _selectedWorkLibrary;
//   List<_TaskModel> _tasks = [];

//   @override
//   void initState() {
//     super.initState();
//     _tasks.add(_TaskModel(1));
//   }

//   void _addTask() {
//     setState(() {
//       _tasks.add(_TaskModel(_tasks.length + 1));
//     });
//   }

//   void _removeTask(int taskId) {
//     setState(() {
//       _tasks.removeWhere((task) => task.id == taskId);
//     });
//   }

//   void _submitAllTasks() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         final formData = FormData();

//         // Prepare tasks data
//         final tasksData = _tasks.map((task) => {
//           'images': [],
//           'previewUrls': [],
//           'title': task.titleController.text,
//           'description': task.descriptionController.text,
//           'due': task.dueDateController.text,
//           'priority': task.selectedPriority ?? 'medium',
//           'department': task.selectedDepartment ?? 'site',
//           'assigneeId': '',
//           'assigneeName': task.selectedAssignee ?? '',
//           'projectId': '',
//           'projectName': task.selectedProject ?? '',
//           'organizationId': widget.organizationId,
//           'status': 'queued',
//           'tasks': task.subtaskControllers.map((controller) => controller.text).where((text) => text.isNotEmpty).map((taskName) => {'taskName': taskName}).toList(),
//           'dependentTaskId': task.dependenciesEnabled ? task.selectedDependentTasks : [],
//         }).toList();

//         formData.fields.add(MapEntry('tasks', jsonEncode(tasksData)));
//         formData.fields.add(MapEntry('assigneRole', 'staff'));

//         // Add files
//         for (int i = 0; i < _tasks.length; i++) {
//           for (int j = 0; j < _tasks[i].files.length; j++) {
//             formData.files.add(MapEntry(
//               'files',
//               await MultipartFile.fromFile(_tasks[i].files[j].path),
//             ));
//           }
//         }
//         final response = await StaffTaskApiService.createStaffTasksBulk(formData);

//         if (response.success) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(response.message ?? 'Tasks created successfully')),
//           );
//           Navigator.pop(context, true); // Return true to indicate success
//         } else {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(response.message ?? 'Failed to create tasks')),
//           );
//         }
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: $e')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black87,
//         title: const Text(
//           'Assign Staff Tasks',
//           style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
//         ),
//       ),
//       body: SafeArea(
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               _buildHeaderSection(),
//               Expanded(
//                 child: ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: _tasks.length,
//                   itemBuilder: (context, index) {
//                     return _TaskCard(
//                       task: _tasks[index],
//                       onRemove: () => _removeTask(_tasks[index].id),
//                       projects: widget.projects,
//                       assignees: widget.assignees,
//                       organizationId: widget.organizationId,
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeaderSection() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.white, Colors.grey[50]!],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildWorkLibraryDropdown(),
//           const SizedBox(height: 16),
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: _addTask,
//                   icon: const Icon(Icons.add_rounded, size: 18),
//                   label: const Text('Add More Task'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2196F3),
//                     foregroundColor: Colors.white,
//                     elevation: 2,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: ElevatedButton.icon(
//                   onPressed: _submitAllTasks,
//                   icon: const Icon(Icons.send_rounded, size: 18),
//                   label: const Text('Submit All Tasks'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF4CAF50),
//                     foregroundColor: Colors.white,
//                     elevation: 2,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildWorkLibraryDropdown() {
//     final validLibraries = widget.workLibraries.where((lib) => lib.isNotEmpty && !lib.startsWith('Select')).toList();
//     final validValue = _selectedWorkLibrary != null && validLibraries.contains(_selectedWorkLibrary) ? _selectedWorkLibrary : null;

//     return DropdownButtonFormField<String>(
//       value: validValue,
//       decoration: InputDecoration(
//         labelText: 'Select Work from Library (Optional)',
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//         filled: true,
//         fillColor: Colors.grey[100],
//       ),
//       items: validLibraries.map((lib) => DropdownMenuItem(value: lib, child: Text(lib))).toList(),
//       onChanged: (value) => setState(() => _selectedWorkLibrary = value),
//     );
//   }
// }

// class _TaskModel {
//   final int id;
//   final titleController = TextEditingController();
//   final dueDateController = TextEditingController();
//   final descriptionController = TextEditingController();
//   String? selectedAssignee;
//   String? selectedProject;
//   String? selectedPriority;
//   String? selectedDepartment;
//   List<File> files = [];
//   List<TextEditingController> subtaskControllers = [TextEditingController()];
//   bool dependenciesEnabled = false;
//   List<String> selectedDependentTasks = [];

//   _TaskModel(this.id);
// }

// class _TaskCard extends StatefulWidget {
//   final _TaskModel task;
//   final VoidCallback onRemove;
//   final List<String> projects;
//   final List<String> assignees;
//   final String organizationId;

//   const _TaskCard({
//     required this.task,
//     required this.onRemove,
//     required this.projects,
//     required this.assignees,
//     required this.organizationId,
//   });

//   @override
//   State<_TaskCard> createState() => _TaskCardState();
// }

// class _TaskCardState extends State<_TaskCard> {
//   List<Map<String, dynamic>> availableTasks = [];
//   bool isLoadingTasks = false;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.task.dependenciesEnabled) {
//       _loadAvailableTasks();
//     }
//   }

//   Future<void> _loadAvailableTasks() async {
//     setState(() => isLoadingTasks = true);
//     try {
//       final response = await StaffTaskApiService.getAllTasks(organizationId: widget.organizationId);
//       if (response.success && response.data != null) {
//         final data = response.data!;
//         if (data['data'] is List) {
//           setState(() {
//             availableTasks = (data['data'] as List).cast<Map<String, dynamic>>();
//           });
//         }
//       }
//     } catch (e) {
//       } finally {
//       setState(() => isLoadingTasks = false);
//     }
//   }

//   Future<void> _pickFiles() async {
//     FilePickerResult? result = await FilePicker.platform.pickFiles(allowMultiple: true);
//     if (result != null) {
//       setState(() {
//         widget.task.files = result.paths.map((path) => File(path!)).toList();
//       });
//     }
//   }

//   void _addSubtask() {
//     setState(() {
//       widget.task.subtaskControllers.add(TextEditingController());
//     });
//   }

//   void _removeSubtask(int index) {
//     setState(() {
//       widget.task.subtaskControllers.removeAt(index);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Task #${widget.task.id}', style: Theme.of(context).textTheme.titleLarge),
//                 TextButton.icon(
//                   onPressed: widget.onRemove,
//                   icon: const Icon(Icons.delete, color: Colors.red),
//                   label: const Text('Remove Task', style: TextStyle(color: Colors.red)),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             OutlinedButton.icon(
//               onPressed: _pickFiles,
//               icon: const Icon(Icons.attach_file),
//               label: Text(widget.task.files.isEmpty ? 'Choose Files' : '${widget.task.files.length} files chosen'),
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(child: _buildTextField(label: 'Task Title', controller: widget.task.titleController)),
//                 const SizedBox(width: 16),
//                 Expanded(child: _buildDateField(label: 'Due Date', controller: widget.task.dueDateController)),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(child: _buildDropdown(label: 'Select Assignee', value: widget.task.selectedAssignee, items: widget.assignees, onChanged: (val) => setState(() => widget.task.selectedAssignee = val))),
//                 const SizedBox(width: 16),
//                 Expanded(child: _buildDropdown(label: 'Select Project', value: widget.task.selectedProject, items: widget.projects, onChanged: (val) => setState(() => widget.task.selectedProject = val))),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(child: _buildDropdown(label: 'Priority', value: widget.task.selectedPriority, items: ['High', 'Medium', 'Low'], onChanged: (val) => setState(() => widget.task.selectedPriority = val))),
//                 const SizedBox(width: 16),
//                 Expanded(child: _buildDropdown(label: 'Department', value: widget.task.selectedDepartment, items: ['Site', 'Procurement'], onChanged: (val) => setState(() => widget.task.selectedDepartment = val))),
//               ],
//             ),
//             const SizedBox(height: 16),
//             _buildTextField(label: 'Description', controller: widget.task.descriptionController, maxLines: 3),
//             const SizedBox(height: 16),
//             CheckboxListTile(
//               title: const Text('Enable Task Dependencies'),
//               value: widget.task.dependenciesEnabled,
//               onChanged: (val) {
//                 setState(() {
//                   widget.task.dependenciesEnabled = val ?? false;
//                   if (widget.task.dependenciesEnabled) {
//                     _loadAvailableTasks();
//                   } else {
//                     widget.task.selectedDependentTasks.clear();
//                   }
//                 });
//               },
//             ),
//             if (widget.task.dependenciesEnabled) ...[
//               const SizedBox(height: 16),
//               const Text('Select Dependent Tasks', style: TextStyle(fontWeight: FontWeight.bold)),
//               const SizedBox(height: 8),
//               if (isLoadingTasks)
//                 const Center(child: CircularProgressIndicator())
//               else if (availableTasks.isEmpty)
//                 const Text('No tasks available')
//               else
//                 Container(
//                   height: 200,
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.grey),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: ListView.builder(
//                     itemCount: availableTasks.length,
//                     itemBuilder: (context, index) {
//                       final task = availableTasks[index];
//                       final taskId = task['_id']?.toString() ?? '';
//                       final taskTitle = task['title']?.toString() ?? 'Untitled';
//                       final taskStatus = task['status']?.toString() ?? '';
//                       final taskDue = task['due']?.toString() ?? '';
//                       final taskAssigned = (task['assigneeId'] != null && task['assigneeId'] is Map)
//                           ? task['assigneeId']['staffName']?.toString() ?? 'UnAssigned'
//                           : 'UnAssigned';

//                       return CheckboxListTile(
//                         title: Text(taskTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
//                         subtitle: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             if (taskStatus.isNotEmpty)
//                               Text('Status: $taskStatus', style: const TextStyle(fontSize: 12)),
//                             if (taskDue.isNotEmpty)
//                               Text('Due: $taskDue', style: const TextStyle(fontSize: 12)),
//                             if (taskAssigned.isNotEmpty)
//                               Text('Assigned: $taskAssigned', style: const TextStyle(fontSize: 12)),
//                           ],
//                         ),
//                         value: widget.task.selectedDependentTasks.contains(taskId),
//                         onChanged: (selected) {
//                           setState(() {
//                             if (selected == true) {
//                               widget.task.selectedDependentTasks.add(taskId);
//                             } else {
//                               widget.task.selectedDependentTasks.remove(taskId);
//                             }
//                           });
//                         },
//                       );
//                     },
//                   ),
//                 ),
//             ],
//             const SizedBox(height: 16),
//             const Text('Subtasks'),
//             ...widget.task.subtaskControllers.asMap().entries.map((entry) {
//               int idx = entry.key;
//               TextEditingController controller = entry.value;
//               return Row(
//                 children: [
//                   Expanded(child: _buildTextField(label: 'Subtask #${idx + 1}', controller: controller)),
//                   IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _removeSubtask(idx)),
//                 ],
//               );
//             }),
//             const SizedBox(height: 8),
//             ElevatedButton.icon(
//               onPressed: _addSubtask,
//               icon: const Icon(Icons.add),
//               label: const Text('Add Subtask'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({required String label, required TextEditingController controller, int maxLines = 1}) {
//     return TextFormField(controller: controller, maxLines: maxLines, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()));
//   }

//   Widget _buildDateField({required String label, required TextEditingController controller}) {
//     return TextFormField(
//       controller: controller,
//       readOnly: true,
//       decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), suffixIcon: const Icon(Icons.calendar_today)),
//       onTap: () async {
//         final date = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2101));
//         if (date != null) {
//           final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(DateTime.now()));
//           if (time != null) {
//             final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
//             controller.text = dateTime.toIso8601String();
//           }
//         }
//       },
//     );
//   }

//   Widget _buildDropdown({required String label, String? value, required List<String> items, required ValueChanged<String?> onChanged}) {
//     final validItems = items.where((item) => item.isNotEmpty && !item.startsWith('All') && !item.startsWith('Select')).toList();
//     final validValue = value != null && validItems.contains(value) ? value : null;

//     return DropdownButtonFormField<String>(
//       value: validValue,
//       decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
//       items: validItems.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
//       onChanged: onChanged,
//       validator: (value) => value == null ? 'Please select $label' : null,
//     );
//   }
// }
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
import 'package:vertical_living/theme/app_colors.dart';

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
  bool _submitting = false;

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
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    try {
      final formData = FormData();
      final tasksData = _tasks
          .map(
            (task) => {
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
              'tasks': task.subtaskControllers
                  .map((c) => c.text)
                  .where((t) => t.isNotEmpty)
                  .map((taskName) => {'taskName': taskName})
                  .toList(),
              'dependentTaskId': task.dependenciesEnabled
                  ? task.selectedDependentTasks
                  : [],
            },
          )
          .toList();

      formData.fields.add(MapEntry('tasks', jsonEncode(tasksData)));
      formData.fields.add(const MapEntry('assigneRole', 'staff'));

      for (int i = 0; i < _tasks.length; i++) {
        for (int j = 0; j < _tasks[i].files.length; j++) {
          formData.files.add(
            MapEntry(
              'files',
              await MultipartFile.fromFile(_tasks[i].files[j].path),
            ),
          );
        }
      }

      final response = await StaffTaskApiService.createStaffTasksBulk(formData);
      if (!mounted) return;

      if (response.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'Tasks created successfully'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message ?? 'Failed to create tasks'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildHeaderSection(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) => _TaskCard(
                    task: _tasks[index],
                    onRemove: _tasks.length > 1
                        ? () => _removeTask(_tasks[index].id)
                        : null,
                    projects: widget.projects,
                    assignees: widget.assignees,
                    organizationId: widget.organizationId,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildSubmitBar(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.bgItem,
      elevation: 0,
      titleSpacing: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: AppColors.textSecond,
          size: 20,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Assign Staff Tasks',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 15,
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
                child: Text(
                  '${_tasks.length} task${_tasks.length == 1 ? '' : 's'} queued',
                  style: const TextStyle(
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

  Widget _buildHeaderSection() {
    final validLibraries = widget.workLibraries
        .where((lib) => lib.isNotEmpty && !lib.startsWith('Select'))
        .toList();
    final validValue =
        _selectedWorkLibrary != null &&
            validLibraries.contains(_selectedWorkLibrary)
        ? _selectedWorkLibrary
        : null;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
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
          // Section header
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.library_books_outlined,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Work Library',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Optional',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 9,
                    color: AppColors.accentBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: validValue,
                isExpanded: true,
                hint: const Text(
                  'Select from library...',
                  style: TextStyle(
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
                items: validLibraries
                    .map(
                      (lib) => DropdownMenuItem(
                        value: lib,
                        child: Text(lib, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _selectedWorkLibrary = value),
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _addTask,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.accentBlue.withOpacity(0.2),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, color: AppColors.accentBlue, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Add Another Task',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBar() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: _submitting ? null : _submitAllTasks,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 52,
            decoration: BoxDecoration(
              gradient: _submitting ? null : AppColors.gradient,
              color: _submitting ? AppColors.bgItem : null,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.accentBlue,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                const SizedBox(width: 8),
                Text(
                  _submitting
                      ? 'Submitting...'
                      : 'Submit ${_tasks.length} Task${_tasks.length == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _submitting ? AppColors.textSecond : Colors.white,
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

// ─── Task Model ───────────────────────────────────────────────────────────────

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

// ─── Task Card ────────────────────────────────────────────────────────────────

class _TaskCard extends StatefulWidget {
  final _TaskModel task;
  final VoidCallback? onRemove;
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

  Future<void> _loadAvailableTasks() async {
    setState(() => isLoadingTasks = true);
    try {
      final response = await StaffTaskApiService.getAllTasks(
        organizationId: widget.organizationId,
      );
      if (response.success && response.data != null) {
        final data = response.data!;
        if (data['data'] is List) {
          setState(() {
            availableTasks = (data['data'] as List)
                .cast<Map<String, dynamic>>();
          });
        }
      }
    } catch (_) {
    } finally {
      setState(() => isLoadingTasks = false);
    }
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result != null) {
      setState(() {
        widget.task.files = result.paths.map((path) => File(path!)).toList();
      });
    }
  }

  void _addSubtask() => setState(
    () => widget.task.subtaskControllers.add(TextEditingController()),
  );
  void _removeSubtask(int index) =>
      setState(() => widget.task.subtaskControllers.removeAt(index));

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
          // Card header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 10),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Center(
                    child: Text(
                      '#${widget.task.id}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Task Details',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (widget.onRemove != null)
                  GestureDetector(
                    onTap: widget.onRemove,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // File picker
                GestureDetector(
                  onTap: _pickFiles,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.attach_file_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.task.files.isEmpty
                                ? 'Attach files (optional)'
                                : '${widget.task.files.length} file${widget.task.files.length == 1 ? '' : 's'} attached',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: widget.task.files.isEmpty
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (widget.task.files.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Attached',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                color: Color(0xFF10B981),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                _field(
                  widget.task.titleController,
                  'Task Title',
                  icon: Icons.title_rounded,
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 10),
                _dateField(widget.task.dueDateController, 'Due Date'),
                const SizedBox(height: 10),

                // Row: Assignee + Project
                Row(
                  children: [
                    Expanded(
                      child: _searchableField(
                        'Assignee',
                        widget.task.selectedAssignee,
                        widget.assignees,
                        (v) => setState(() => widget.task.selectedAssignee = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _searchableField(
                        'Project',
                        widget.task.selectedProject,
                        widget.projects,
                        (v) => setState(() => widget.task.selectedProject = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Row: Priority + Department
                Row(
                  children: [
                    Expanded(
                      child: _dropdownField(
                        'Priority',
                        widget.task.selectedPriority,
                        ['high', 'medium', 'low'],
                        (v) => setState(() => widget.task.selectedPriority = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dropdownField(
                        'Department',
                        widget.task.selectedDepartment,
                        ['site', 'procurement', 'design', 'accounting'],
                        (v) =>
                            setState(() => widget.task.selectedDepartment = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _field(
                  widget.task.descriptionController,
                  'Description',
                  icon: Icons.notes_outlined,
                  minLines: 3,
                  maxLines: 5,
                ),

                // Dependencies
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      widget.task.dependenciesEnabled =
                          !widget.task.dependenciesEnabled;
                      if (widget.task.dependenciesEnabled) {
                        _loadAvailableTasks();
                      } else {
                        widget.task.selectedDependentTasks.clear();
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: widget.task.dependenciesEnabled
                          ? const Color(0xFF8B5CF6).withOpacity(0.08)
                          : AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.task.dependenciesEnabled
                            ? const Color(0xFF8B5CF6).withOpacity(0.3)
                            : AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.task.dependenciesEnabled
                              ? Icons.check_circle_rounded
                              : Icons.account_tree_outlined,
                          size: 18,
                          color: widget.task.dependenciesEnabled
                              ? const Color(0xFF8B5CF6)
                              : AppColors.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Task Dependencies',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: widget.task.dependenciesEnabled
                                ? const Color(0xFF8B5CF6)
                                : AppColors.textSecond,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          widget.task.dependenciesEnabled
                              ? 'Enabled'
                              : 'Tap to enable',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 11,
                            color: widget.task.dependenciesEnabled
                                ? const Color(0xFF8B5CF6)
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (widget.task.dependenciesEnabled) ...[
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.borderColor.withOpacity(0.2),
                      ),
                    ),
                    child: isLoadingTasks
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.accentBlue,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : availableTasks.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                'No tasks available',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          )
                        : Column(
                            children: availableTasks.asMap().entries.map((e) {
                              final i = e.key;
                              final task = e.value;
                              final taskId = task['_id']?.toString() ?? '';
                              final taskTitle =
                                  task['title']?.toString() ?? 'Untitled';
                              final status = task['status']?.toString() ?? '';
                              final assigned = (task['assigneeId'] is Map)
                                  ? task['assigneeId']['staffName']
                                            ?.toString() ??
                                        'Unassigned'
                                  : 'Unassigned';
                              final isSelected = widget
                                  .task
                                  .selectedDependentTasks
                                  .contains(taskId);

                              return Column(
                                children: [
                                  if (i > 0)
                                    const Divider(
                                      height: 1,
                                      color: Color(0xFFEEEEEE),
                                    ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        if (isSelected) {
                                          widget.task.selectedDependentTasks
                                              .remove(taskId);
                                        } else {
                                          widget.task.selectedDependentTasks
                                              .add(taskId);
                                        }
                                      });
                                    },
                                    child: Container(
                                      color: Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? const Color(0xFF8B5CF6)
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(0xFF8B5CF6)
                                                    : AppColors.borderColor,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: isSelected
                                                ? const Icon(
                                                    Icons.check_rounded,
                                                    size: 13,
                                                    color: Colors.white,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  taskTitle,
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                Text(
                                                  '$assigned · $status',
                                                  style: const TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontSize: 10,
                                                    color: AppColors.textMuted,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                  ),
                  if (widget.task.selectedDependentTasks.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        children: [
                          ShaderMask(
                            shaderCallback: (b) =>
                                AppColors.gradient.createShader(b),
                            child: const Icon(
                              Icons.link_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${widget.task.selectedDependentTasks.length} task${widget.task.selectedDependentTasks.length == 1 ? '' : 's'} selected as dependencies',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              color: AppColors.accentBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],

                // Subtasks
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: const Icon(
                        Icons.checklist,
                        color: Colors.white,
                        size: 14,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Subtasks',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: _addSubtask,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accentBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.accentBlue.withOpacity(0.2),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add,
                              size: 13,
                              color: AppColors.accentBlue,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Add',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...widget.task.subtaskControllers.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final ctrl = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Center(
                            child: Text(
                              '${idx + 1}',
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 10,
                                color: AppColors.accentBlue,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: ctrl,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Subtask ${idx + 1} name...',
                              hintStyle: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                              filled: true,
                              fillColor: AppColors.bgItem,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(
                                  color: AppColors.accentBlue.withOpacity(0.5),
                                  width: 1.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (widget.task.subtaskControllers.length > 1) ...[
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => _removeSubtask(idx),
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: Colors.red,
                                size: 15,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  Widget _field(
    TextEditingController ctrl,
    String label, {
    IconData? icon,
    int minLines = 1,
    int? maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      minLines: minLines,
      maxLines: maxLines,
      validator: validator,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textSecond,
        ),
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 12,
          color: AppColors.textMuted,
        ),
        prefixIcon: icon != null
            ? Icon(icon, size: 17, color: AppColors.textSecond)
            : null,
        filled: true,
        fillColor: AppColors.bgItem,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.accentBlue.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
      ),
    );
  }

  Widget _dateField(TextEditingController ctrl, String label) {
    return GestureDetector(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (date != null) {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(DateTime.now()),
          );
          if (time != null) {
            final dt = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
            ctrl.text = dt.toIso8601String();
            setState(() {});
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.bgItem,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            ShaderMask(
              shaderCallback: (b) => AppColors.gradient.createShader(b),
              child: const Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: Colors.white,
              ),
            ),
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
                      color: AppColors.textSecond,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ctrl.text.isEmpty
                        ? 'Tap to select'
                        : DateFormat('dd MMM yyyy – HH:mm').format(
                            DateTime.tryParse(ctrl.text) ?? DateTime.now(),
                          ),
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      fontWeight: ctrl.text.isEmpty
                          ? FontWeight.w400
                          : FontWeight.w500,
                      color: ctrl.text.isEmpty
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdownField(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              hint: Text(
                'Select',
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              dropdownColor: AppColors.bgCard,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textSecond,
                size: 18,
              ),
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
              items: items
                  .map(
                    (i) => DropdownMenuItem(
                      value: i,
                      child: Text(i, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _searchableField(
    String label,
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => _showSearchDialog(label, items, value, onChanged),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? 'Select $label',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: value == null
                          ? AppColors.textMuted
                          : AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.search, color: AppColors.textMuted, size: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showSearchDialog(
    String label,
    List<String> items,
    String? current,
    ValueChanged<String?> onChanged,
  ) {
    final searchCtrl = TextEditingController();
    List<String> filtered = List.from(items);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDs) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 40,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.search,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Select $label',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textSecond,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: searchCtrl,
                      autofocus: true,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Search...',
                        hintStyle: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: AppColors.textMuted,
                          size: 16,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                      onChanged: (q) => setDs(() {
                        filtered = items
                            .where(
                              (i) => i.toLowerCase().contains(q.toLowerCase()),
                            )
                            .toList();
                      }),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.4,
                  ),
                  child: filtered.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'No results',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: Color(0xFFEEEEEE),
                          ),
                          itemBuilder: (_, i) {
                            final item = filtered[i];
                            final isSelected = item == current;
                            return ListTile(
                              dense: true,
                              title: Text(
                                item,
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: isSelected
                                      ? AppColors.accentBlue
                                      : AppColors.textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              trailing: isSelected
                                  ? ShaderMask(
                                      shaderCallback: (b) =>
                                          AppColors.gradient.createShader(b),
                                      child: const Icon(
                                        Icons.check,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    )
                                  : null,
                              onTap: () {
                                onChanged(item);
                                Navigator.pop(ctx);
                              },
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
