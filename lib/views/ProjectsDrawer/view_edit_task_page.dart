// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/models/task.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
// import 'package:vertical_living/utils/toast_helper.dart';

// import '../../bloc/project_stage/project_stage_bloc.dart';
// import '../../bloc/project_stage/project_stage_event.dart';

// class ViewEditTaskPage extends StatefulWidget {
//   final String taskId;
//   final String organizationId;

//   const ViewEditTaskPage({
//     super.key,
//     required this.taskId,
//     required this.organizationId,
//   });

//   @override
//   State<ViewEditTaskPage> createState() => _ViewEditTaskPageState();
// }

// class _ViewEditTaskPageState extends State<ViewEditTaskPage> {
//   final _formKey = GlobalKey<FormState>();
//   late Future<Map<String, dynamic>> _taskFuture;

//   final _titleController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final _dueDateController = TextEditingController();

//   String? _selectedProject;
//   String? _selectedAssignee;
//   String? _selectedPriority;
//   String? _selectedDepartment;
//   String? _selectedStatus;

//   List<String> _projectOptions = [];
//   List<String> _assigneeOptions = [];
//   final List<String> _priorityOptions = ['low', 'medium', 'high'];
//   final List<String> _departmentOptions = ['site', 'procurement', 'design', 'accounting'];
//   final List<String> _statusOptions = ['queued', 'in progress', 'paused', 'done'];

//   @override
//   void initState() {
//     super.initState();
//     _taskFuture = _fetchTaskData();
//     _loadDropdownData();
//   }

//   Future<Map<String, dynamic>> _fetchTaskData() async {
//     try {
//       final response = await StaffTaskApiService.getSingleTask(widget.taskId);
//       if (response.success && response.data != null) {
//         final responseData = response.data;
//         // Handle different response structures
//         Map<String, dynamic> taskData;
//         if (responseData is Map<String, dynamic>) {
//           if (responseData.containsKey('data')) {
//             taskData = responseData['data'] as Map<String, dynamic>;
//           } else {
//             taskData = responseData;
//           }
//         } else {
//           throw Exception('Unexpected response format: ${responseData.runtimeType}');
//         }

//         _titleController.text = taskData['title'] ?? '';
//         _descriptionController.text = taskData['description'] ?? '';
//         _dueDateController.text = taskData['due'] ?? '';

//         // Handle nested assigneeId object
//         if (taskData['assigneeId'] is Map) {
//           _selectedAssignee = taskData['assigneeId']['staffName'];
//         } else {
//           _selectedAssignee = taskData['assigneeName'];
//         }

//         // Handle nested projectId object
//         if (taskData['projectId'] is Map) {
//           _selectedProject = taskData['projectId']['projectName'];
//         } else {
//           _selectedProject = taskData['projectName'];
//         }

//         _selectedPriority = taskData['priority'];
//         _selectedDepartment = taskData['department'];
//         _selectedStatus = taskData['status'];
//         return taskData;
//       } else {
//         throw Exception(response.message ?? 'Failed to fetch task: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Failed to fetch task: $e');
//     }
//   }

//   void _loadDropdownData() async {
//     try {
//       final projectsResponse = await ApiService().getProjects(widget.organizationId);
//       if (projectsResponse.success && projectsResponse.data != null) {
//         final projects = List<Map<String, dynamic>>.from(projectsResponse.data!);
//         _projectOptions = projects.map((p) => p['projectName']?.toString() ?? 'Unknown Project').toList();
//       }
//     } catch (e) {
//       }

//     try {
//       final staffResponse = await ApiService().getStaffsOfOrganization(orgId: widget.organizationId);
//       if (staffResponse.success && staffResponse.data != null) {
//         final staff = staffResponse.data!;
//         _assigneeOptions = staff.map((s) => s['staffName']?.toString() ?? 'Unknown Staff').toList();
//       }
//     } catch (e) {
//       }

//     setState(() {});
//   }

//   void _saveMainTask() async {
//     if (_formKey.currentState!.validate()) {
//       final data = {
//         'title': _titleController.text,
//         'description': _descriptionController.text,
//         'dueDate': _dueDateController.text,
//         'project': _selectedProject,
//         'assignedTo': _selectedAssignee,
//         'priority': _selectedPriority,
//         'department': _selectedDepartment,
//       };

//       final response = await StaffTaskApiService.updateMainTask(
//         mainTaskId: widget.taskId,
//         fields: data,
//       );

//       if (response.success) {
//         ToastHelper.showSuccess('Task updated successfully');
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to update task');
//       }
//     }
//   }

//   void _updateSubtaskName(String subtaskId, String newName) async {
//     final response = await StaffTaskApiService.updateSubTaskName(
//       mainTaskId: widget.taskId,
//       subTaskId: subtaskId,
//       title: newName,
//     );
//     if (response.success) {
//       ToastHelper.showSuccess('Subtask name updated');
//     } else {
//       ToastHelper.showError(response.message ?? 'Failed to update subtask name');
//     }
//   }

//   void _updateSubtaskComments(String subtaskId, String comments) async {
//     final response = await StaffTaskApiService.updateSubTaskComments(
//       mainTaskId: widget.taskId,
//       subTaskId: subtaskId,
//       comments: comments,
//     );
//     if (response.success) {
//       ToastHelper.showSuccess('Comments updated');
//     } else {
//       ToastHelper.showError(response.message ?? 'Failed to update comments');
//     }
//   }

//   void _deleteSubtask(String subtaskId) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Subtask'),
//         content: const Text('Are you sure you want to delete this subtask?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       final response = await StaffTaskApiService.deleteSubTask(
//         mainTaskId: widget.taskId,
//         subTaskId: subtaskId,
//       );
//       if (response.success) {
//         ToastHelper.showSuccess('Subtask deleted');
//         setState(() {
//           _taskFuture = _fetchTaskData();
//         });
//       } else {
//         ToastHelper.showError(response.message ?? 'Failed to delete subtask');
//       }
//     }
//   }

//   void _showSubtaskStatusDialog(List subtasks) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Update Subtask Status'),
//         content: SizedBox(
//           width: double.maxFinite,
//           child: ListView.builder(
//             shrinkWrap: true,
//             itemCount: subtasks.length,
//             itemBuilder: (context, index) {
//               final subtask = subtasks[index];
//               return Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(8),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(subtask['taskName'], style: const TextStyle(fontWeight: FontWeight.bold)),
//                       const SizedBox(height: 8),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           ElevatedButton(
//                             onPressed: () => _updateSubtaskHistory(subtask['_id'], subtask['taskName'], 'start'),
//                             style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                             child: const Text('Start'),
//                           ),
//                           ElevatedButton(
//                             onPressed: () => _updateSubtaskHistory(subtask['_id'], subtask['taskName'], 'paused'),
//                             style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
//                             child: const Text('Pause'),
//                           ),
//                           ElevatedButton(
//                             onPressed: () => _updateSubtaskHistory(subtask['_id'], subtask['taskName'], 'done'),
//                             style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//                             child: const Text('Done'),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _updateSubtaskHistory(String subtaskId, String taskName, String status) async {
//     final response = await StaffTaskApiService.addSubTaskHistory(
//       mainTaskId: widget.taskId,
//       subTaskId: subtaskId,
//       statusNote: {
//         'status': status,
//         'task': taskName,
//       },
//     );

//     if (response.success) {
//       ToastHelper.showSuccess('Status updated successfully');
//       Navigator.pop(context);
//       setState(() {
//         _taskFuture = _fetchTaskData();
//       });
//     } else {
//       ToastHelper.showError(response.message ?? 'Failed to update status');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('View and Edit Task'),
//       ),
//       body: FutureBuilder<Map<String, dynamic>>(
//         future: _taskFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (!snapshot.hasData) {
//             return const Center(child: Text('No task found'));
//           }

//           final taskData = snapshot.data!;

//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(16),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 children: [
//                   _buildTaskDetailsCard(taskData),
//                   const SizedBox(height: 16),
//                   _buildSubtasksCard(taskData),
//                   const SizedBox(height: 16),
//                   _buildTaskHistoryCard(taskData),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildTaskDetailsCard(Map<String, dynamic> taskData) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.white, Colors.blue.shade50],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.blue.shade100,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(Icons.edit_note, color: Colors.blue.shade700, size: 20),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Task Details',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 24),
//             Row(
//               children: [
//                 Expanded(child: _buildTextField(label: 'Task Title', controller: _titleController)),
//                 const SizedBox(width: 16),
//                 Expanded(child: _buildDateField(label: 'Due', controller: _dueDateController)),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                     child: _buildDropdownField(
//                   label: 'Select Project',
//                   value: _selectedProject,
//                   items: _projectOptions,
//                   onChanged: (value) => setState(() => _selectedProject = value),
//                 )),
//                 const SizedBox(width: 16),
//                 Expanded(
//                     child: _buildDropdownField(
//                   label: 'Select Assignee',
//                   value: _selectedAssignee,
//                   items: _assigneeOptions,
//                   onChanged: (value) => setState(() => _selectedAssignee = value),
//                 )),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               children: [
//                 Expanded(
//                     child: _buildDropdownField(
//                   label: 'Priority',
//                   value: _selectedPriority,
//                   items: _priorityOptions,
//                   onChanged: (value) => setState(() => _selectedPriority = value),
//                 )),
//                 const SizedBox(width: 16),
//                 Expanded(
//                     child: _buildDropdownField(
//                   label: 'Department',
//                   value: _selectedDepartment,
//                   items: _departmentOptions,
//                   onChanged: (value) => setState(() => _selectedDepartment = value),
//                 )),
//               ],
//             ),
//             const SizedBox(height: 16),
//             _buildTextField(label: 'Description', controller: _descriptionController, maxLines: 3),
//             const SizedBox(height: 16),
//             Align(
//               alignment: Alignment.centerRight,
//               child: ElevatedButton.icon(
//                 onPressed: _saveMainTask,
//                 icon: const Icon(Icons.save),
//                 label: const Text('Save Main Task'),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSubtasksCard(Map<String, dynamic> taskData) {
//     final subtasks = taskData['tasks'] as List? ?? [];

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.white, Colors.green.shade50],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade100,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(Icons.checklist, color: Colors.green.shade700, size: 20),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Subtasks',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
//                 ),
//                 const Spacer(),
//                 ElevatedButton.icon(
//                   onPressed: () => _showSubtaskStatusDialog(subtasks),
//                   icon: const Icon(Icons.update, size: 16),
//                   label: const Text('Update Status'),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green.shade600,
//                     foregroundColor: Colors.white,
//                     elevation: 2,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             // Row(
//             //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             //   children: [
//             //     const Text('Subtasks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//             //     ElevatedButton.icon(
//             //       onPressed: () => _showSubtaskStatusDialog(subtasks),
//             //       icon: const Icon(Icons.update),
//             //       label: const Text('Update Subtask Status'),
//             //     ),
//             //   ],
//             // ),
//             const SizedBox(height: 16),
//             if (subtasks.isEmpty)
//               const Text('No subtasks available')
//             else
//               ...subtasks.map((subtask) => _buildSubtaskCard(subtask)).toList(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSubtaskCard(Map<String, dynamic> subtask) {
//     final nameController = TextEditingController(text: subtask['taskName'] ?? '');
//     final commentController = TextEditingController(text: subtask['comments'] ?? '');

//     return Card(
//       margin: const EdgeInsets.only(bottom: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: TextFormField(
//                     controller: nameController,
//                     decoration: const InputDecoration(labelText: 'Subtask Name'),
//                     onChanged: (value) => _updateSubtaskName(subtask['_id'], value),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () => _deleteSubtask(subtask['_id']),
//                   icon: const Icon(Icons.delete, color: Colors.red),
//                 ),
//               ],
//             ),
//             if (subtask['comments'] != null) ...[
//               const SizedBox(height: 8),
//               TextFormField(
//                 controller: commentController,
//                 decoration: const InputDecoration(labelText: 'Comments'),
//                 onChanged: (value) => _updateSubtaskComments(subtask['_id'], value),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTaskHistoryCard(Map<String, dynamic> taskData) {
//     final history = taskData['history'] as List? ?? [];

//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Colors.white, Colors.orange.shade50],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: Colors.orange.shade100,
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(Icons.history, color: Colors.orange.shade700, size: 20),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Task History',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black87),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             if (history.isEmpty)
//               const Center(
//                 child: Column(
//                   children: [
//                     Icon(Icons.history, size: 48, color: Colors.grey),
//                     SizedBox(height: 8),
//                     Text('No History Found', style: TextStyle(fontSize: 16, color: Colors.grey)),
//                     Text('Looks like there are no changes made', style: TextStyle(color: Colors.grey)),
//                   ],
//                 ),
//               )
//             else
//               ...history.map((historyItem) => _buildHistoryItem(historyItem)).toList(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHistoryItem(Map<String, dynamic> historyItem) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 8),
//       child: ListTile(
//         leading: _getStatusIcon(historyItem['status']),
//         title: Text('${historyItem['subTask']}'),
//         subtitle: Text('Status: ${historyItem['status']}'),
//         trailing: Text(
//           DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(historyItem['changedAt'])),
//           style: const TextStyle(fontSize: 12),
//         ),
//       ),
//     );
//   }

//   Widget _getStatusIcon(String status) {
//     switch (status) {
//       case 'start':
//         return const Icon(Icons.play_arrow, color: Colors.green);
//       case 'paused':
//         return const Icon(Icons.pause, color: Colors.orange);
//       case 'done':
//         return const Icon(Icons.check_circle, color: Colors.blue);
//       default:
//         return const Icon(Icons.info, color: Colors.grey);
//     }
//   }

//   Widget _buildTextField({required String label, required TextEditingController controller, int maxLines = 1}) {
//     return TextFormField(
//       controller: controller,
//       maxLines: maxLines,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//       ),
//     );
//   }

//   Widget _buildDateField({required String label, required TextEditingController controller}) {
//     return TextFormField(
//       controller: controller,
//       readOnly: true,
//       decoration: InputDecoration(
//         labelText: label,
//         border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         suffixIcon: const Icon(Icons.calendar_today),
//       ),
//       onTap: () async {
//         final date = await showDatePicker(
//           context: context,
//           initialDate: DateTime.now(),
//           firstDate: DateTime(2000),
//           lastDate: DateTime(2100),
//         );
//         if (date != null) {
//           final time = await showTimePicker(
//             context: context,
//             initialTime: TimeOfDay.fromDateTime(DateTime.now()),
//           );
//           if (time != null) {
//             final dateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
//             controller.text = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
//           }
//         }
//       },
//     );
//   }

//   Widget _buildDropdownField({
//     required String label,
//     required String? value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return _buildSearchableDropdown(
//       label: label,
//       value: value,
//       items: items,
//       onChanged: onChanged,
//     );
//   }

//   Widget _buildSearchableDropdown({
//     required String label,
//     required String? value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return GestureDetector(
//       onTap: () => _showSearchableDialog(label, items, value, onChanged),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.grey.shade300, width: 1.5),
//           borderRadius: BorderRadius.circular(12),
//           color: Colors.grey.shade50,
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(
//               child: Text(
//                 value ?? 'Select $label',
//                 style: TextStyle(
//                   color: value == null ? Colors.grey.shade600 : Colors.black87,
//                   fontSize: 16,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//             Icon(Icons.search, color: Colors.grey.shade600, size: 20),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showSearchableDialog(String label, List<String> items, String? currentValue, ValueChanged<String?> onChanged) {
//     final searchController = TextEditingController();
//     List<String> filteredItems = items;

//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setState) => Dialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           child: Container(
//             width: MediaQuery.of(context).size.width * 0.9,
//             height: MediaQuery.of(context).size.height * 0.7,
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               children: [
//                 Row(
//                   children: [
//                     Icon(Icons.search, color: Colors.blue.shade600),
//                     const SizedBox(width: 12),
//                     Text(
//                       'Select $label',
//                       style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
//                     ),
//                     const Spacer(),
//                     IconButton(
//                       onPressed: () => Navigator.pop(context),
//                       icon: const Icon(Icons.close),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: TextField(
//                     controller: searchController,
//                     autofocus: true,
//                     decoration: InputDecoration(
//                       hintText: 'Search $label...',
//                       prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
//                       border: InputBorder.none,
//                       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//                     ),
//                     onChanged: (query) {
//                       setState(() {
//                         filteredItems = items.where((item) => item.toLowerCase().contains(query.toLowerCase())).toList();
//                       });
//                     },
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Expanded(
//                   child: filteredItems.isEmpty
//                       ? Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
//                               const SizedBox(height: 16),
//                               Text(
//                                 'No results found',
//                                 style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
//                               ),
//                             ],
//                           ),
//                         )
//                       : ListView.builder(
//                           itemCount: filteredItems.length,
//                           itemBuilder: (context, index) {
//                             final item = filteredItems[index];
//                             final isSelected = item == currentValue;
//                             return Container(
//                               margin: const EdgeInsets.only(bottom: 4),
//                               decoration: BoxDecoration(
//                                 color: isSelected ? Colors.blue.shade50 : Colors.transparent,
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: isSelected ? Border.all(color: Colors.blue.shade200) : null,
//                               ),
//                               child: ListTile(
//                                 title: Text(
//                                   item,
//                                   style: TextStyle(
//                                     color: isSelected ? Colors.blue.shade700 : Colors.black87,
//                                     fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//                                   ),
//                                 ),
//                                 trailing: isSelected ? Icon(Icons.check, color: Colors.blue.shade600) : null,
//                                 onTap: () {
//                                   onChanged(item);
//                                   Navigator.pop(context);
//                                 },
//                               ),
//                             );
//                           },
//                         ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/models/task.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/theme/app_colors.dart';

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
  bool _saving = false;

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
  final List<String> _departmentOptions = [
    'site',
    'procurement',
    'design',
    'accounting',
  ];
  final List<String> _statusOptions = [
    'queued',
    'in progress',
    'paused',
    'done',
  ];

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
        Map<String, dynamic> taskData;
        if (responseData is Map<String, dynamic>) {
          if (responseData.containsKey('data')) {
            taskData = responseData['data'] as Map<String, dynamic>;
          } else {
            taskData = responseData;
          }
        } else {
          throw Exception(
            'Unexpected response format: ${responseData.runtimeType}',
          );
        }

        _titleController.text = taskData['title'] ?? '';
        _descriptionController.text = taskData['description'] ?? '';
        _dueDateController.text = taskData['due'] ?? '';

        if (taskData['assigneeId'] is Map) {
          _selectedAssignee = taskData['assigneeId']['staffName'];
        } else {
          _selectedAssignee = taskData['assigneeName'];
        }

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
        throw Exception(
          response.message ?? 'Failed to fetch task: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Failed to fetch task: $e');
    }
  }

  void _loadDropdownData() async {
    try {
      final projectsResponse = await ApiService().getProjects(
        widget.organizationId,
      );
      if (projectsResponse.success && projectsResponse.data != null) {
        final projects = List<Map<String, dynamic>>.from(
          projectsResponse.data!,
        );
        _projectOptions = projects
            .map((p) => p['projectName']?.toString() ?? 'Unknown Project')
            .toList();
      }
    } catch (e) {}

    try {
      final staffResponse = await ApiService().getStaffsOfOrganization(
        orgId: widget.organizationId,
      );
      if (staffResponse.success && staffResponse.data != null) {
        final staff = staffResponse.data!;
        _assigneeOptions = staff
            .map((s) => s['staffName']?.toString() ?? 'Unknown Staff')
            .toList();
      }
    } catch (e) {}

    setState(() {});
  }

  void _saveMainTask() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _saving = true);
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
      setState(() => _saving = false);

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
      ToastHelper.showError(
        response.message ?? 'Failed to update subtask name',
      );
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
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.red,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete Subtask',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this subtask?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 13,
                  color: AppColors.textSecond,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: AppColors.borderColor.withOpacity(0.3),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: AppColors.textSecond,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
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
            ],
          ),
        ),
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
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.update,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Update Subtask Status',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close,
                        color: AppColors.textSecond,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEEEEEE)),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(14),
                  itemCount: subtasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final subtask = subtasks[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.borderColor.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subtask['taskName'] ?? '',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _statusActionButton(
                                  'Start',
                                  const Color(0xFF10B981),
                                  Icons.play_arrow_rounded,
                                  () => _updateSubtaskHistory(
                                    subtask['_id'],
                                    subtask['taskName'],
                                    'start',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _statusActionButton(
                                  'Pause',
                                  const Color(0xFFF59E0B),
                                  Icons.pause_rounded,
                                  () => _updateSubtaskHistory(
                                    subtask['_id'],
                                    subtask['taskName'],
                                    'paused',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _statusActionButton(
                                  'Done',
                                  AppColors.accentBlue,
                                  Icons.check_rounded,
                                  () => _updateSubtaskHistory(
                                    subtask['_id'],
                                    subtask['taskName'],
                                    'done',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Widget _statusActionButton(
    String label,
    Color color,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateSubtaskHistory(
    String subtaskId,
    String taskName,
    String status,
  ) async {
    final response = await StaffTaskApiService.addSubTaskHistory(
      mainTaskId: widget.taskId,
      subTaskId: subtaskId,
      statusNote: {'status': status, 'task': taskName},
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
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _taskFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accentBlue),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ShaderMask(
                    shaderCallback: (b) => AppColors.gradient.createShader(b),
                    child: const Icon(
                      Icons.error_outline,
                      size: 52,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Error: ${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 13,
                      color: AppColors.textSecond,
                    ),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData) {
            return const Center(
              child: Text(
                'No task found',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                ),
              ),
            );
          }

          final taskData = snapshot.data!;
          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              child: Column(
                children: [
                  _buildTaskDetailsCard(taskData),
                  const SizedBox(height: 14),
                  _buildSubtasksCard(taskData),
                  const SizedBox(height: 14),
                  _buildTaskHistoryCard(taskData),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: _buildSaveBar(),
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
            'View & Edit Task',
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
                child: const Text(
                  'Edit task details and subtasks',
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

  Widget _buildSaveBar() {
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
          onTap: _saving ? null : _saveMainTask,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 52,
            decoration: BoxDecoration(
              gradient: _saving ? null : AppColors.gradient,
              color: _saving ? AppColors.bgItem : null,
              borderRadius: BorderRadius.circular(14),
              boxShadow: _saving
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
                _saving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.accentBlue,
                        ),
                      )
                    : const Icon(
                        Icons.save_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                const SizedBox(width: 8),
                Text(
                  _saving ? 'Saving...' : 'Save Task',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _saving ? AppColors.textSecond : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskDetailsCard(Map<String, dynamic> taskData) {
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
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.edit_note,
                    color: Colors.white,
                    size: 16,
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
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _field(
                  _titleController,
                  'Task Title',
                  icon: Icons.title_rounded,
                ),
                const SizedBox(height: 12),
                _dateField(_dueDateController, 'Due Date'),
                const SizedBox(height: 12),
                _sectionLabel('Status'),
                const SizedBox(height: 6),
                _styledDropdown<String>(
                  value: _selectedStatus,
                  hint: 'Select Status',
                  items: _statusOptions
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(
                            s,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 13,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _selectedStatus = v),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('Priority'),
                          const SizedBox(height: 6),
                          _styledDropdown<String>(
                            value: _selectedPriority,
                            hint: 'Priority',
                            items: _priorityOptions
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      p,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedPriority = v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('Department'),
                          const SizedBox(height: 6),
                          _styledDropdown<String>(
                            value: _selectedDepartment,
                            hint: 'Department',
                            items: _departmentOptions
                                .map(
                                  (d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(
                                      d,
                                      style: const TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedDepartment = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _sectionLabel('Project'),
                const SizedBox(height: 6),
                _searchableDropdownField(
                  label: 'Project',
                  value: _selectedProject,
                  items: _projectOptions,
                  onChanged: (v) => setState(() => _selectedProject = v),
                ),
                const SizedBox(height: 12),
                _sectionLabel('Assignee'),
                const SizedBox(height: 6),
                _searchableDropdownField(
                  label: 'Assignee',
                  value: _selectedAssignee,
                  items: _assigneeOptions,
                  onChanged: (v) => setState(() => _selectedAssignee = v),
                ),
                const SizedBox(height: 12),
                _field(
                  _descriptionController,
                  'Description',
                  icon: Icons.notes_outlined,
                  minLines: 3,
                  maxLines: 5,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtasksCard(Map<String, dynamic> taskData) {
    final subtasks = taskData['tasks'] as List? ?? [];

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
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.checklist,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Subtasks',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => _showSubtaskStatusDialog(subtasks),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.accentBlue.withOpacity(0.2),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Icon(
                            Icons.update,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 5),
                        ShaderMask(
                          shaderCallback: (b) =>
                              AppColors.gradient.createShader(b),
                          child: const Text(
                            'Update Status',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          if (subtasks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.checklist, size: 40, color: AppColors.textMuted),
                    SizedBox(height: 8),
                    Text(
                      'No subtasks available',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: subtasks
                    .asMap()
                    .entries
                    .map((e) => _buildSubtaskCard(e.key, e.value))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSubtaskCard(int index, Map<String, dynamic> subtask) {
    final nameController = TextEditingController(
      text: subtask['taskName'] ?? '',
    );
    final commentController = TextEditingController(
      text: subtask['comments'] ?? '',
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgItem,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: nameController,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Subtask name',
                    hintStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (value) =>
                      _updateSubtaskName(subtask['_id'], value),
                ),
              ),
              GestureDetector(
                onTap: () => _deleteSubtask(subtask['_id']),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 15,
                  ),
                ),
              ),
            ],
          ),
          if (subtask['comments'] != null) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: commentController,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                color: AppColors.textSecond,
              ),
              decoration: InputDecoration(
                hintText: 'Add comment...',
                hintStyle: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) =>
                  _updateSubtaskComments(subtask['_id'], value),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTaskHistoryCard(Map<String, dynamic> taskData) {
    final history = taskData['history'] as List? ?? [];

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
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(
                    Icons.history,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Task History',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${history.length}',
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentBlue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          if (history.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.history, size: 40, color: AppColors.textMuted),
                    SizedBox(height: 8),
                    Text(
                      'No history yet',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Changes will appear here',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(14),
              itemCount: history.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _buildHistoryItem(history[i]),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> historyItem) {
    final status = historyItem['status'] ?? '';
    Color color;
    IconData icon;
    switch (status) {
      case 'start':
        color = const Color(0xFF10B981);
        icon = Icons.play_arrow_rounded;
        break;
      case 'paused':
        color = const Color(0xFFF59E0B);
        icon = Icons.pause_rounded;
        break;
      case 'done':
        color = AppColors.accentBlue;
        icon = Icons.check_circle_outline;
        break;
      default:
        color = AppColors.textSecond;
        icon = Icons.info_outline;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${historyItem['subTask'] ?? ''}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Status: $status',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatHistoryDate(historyItem['changedAt']),
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  String _formatHistoryDate(dynamic dateStr) {
    try {
      return DateFormat(
        'dd/MM/yy HH:mm',
      ).format(DateTime.parse(dateStr.toString()));
    } catch (_) {
      return '';
    }
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String label, {
    IconData? icon,
    int minLines = 1,
    int? maxLines = 1,
  }) {
    return TextFormField(
      controller: ctrl,
      minLines: minLines,
      maxLines: maxLines,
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
          lastDate: DateTime(2100),
        );
        if (date != null) {
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(DateTime.now()),
          );
          if (time != null) {
            final dateTime = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
            ctrl.text = DateFormat('yyyy-MM-dd HH:mm').format(dateTime);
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
                    ctrl.text.isEmpty ? 'Tap to select' : ctrl.text,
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

  Widget _searchableDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return GestureDetector(
      onTap: () => _showSearchableDialog(label, items, value, onChanged),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
                  color: value == null
                      ? AppColors.textMuted
                      : AppColors.textPrimary,
                  fontSize: 13,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.search, color: AppColors.textMuted, size: 18),
          ],
        ),
      ),
    );
  }

  void _showSearchableDialog(
    String label,
    List<String> items,
    String? currentValue,
    ValueChanged<String?> onChanged,
  ) {
    final searchController = TextEditingController();
    List<String> filteredItems = items;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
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
                  padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradient,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.search,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Select $label',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textSecond,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFEEEEEE)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.bgItem,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: searchController,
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
                          size: 18,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                      ),
                      onChanged: (query) {
                        setDialogState(() {
                          filteredItems = items
                              .where(
                                (item) => item.toLowerCase().contains(
                                  query.toLowerCase(),
                                ),
                              )
                              .toList();
                        });
                      },
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: filteredItems.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 40,
                                color: AppColors.textMuted,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No results found',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                          itemCount: filteredItems.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: Color(0xFFEEEEEE),
                          ),
                          itemBuilder: (context, index) {
                            final item = filteredItems[index];
                            final isSelected = item == currentValue;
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
                                Navigator.pop(context);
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
