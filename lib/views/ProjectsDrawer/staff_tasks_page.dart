// // lib/views/staff_tasks_page.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/bloc/staff_tasks/staff_tasks_bloc.dart';
// import 'package:vertical_living/bloc/staff_tasks/staff_tasks_event.dart';
// import 'package:vertical_living/bloc/staff_tasks/staff_tasks_state.dart';
// import 'package:vertical_living/models/task.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/ProjectsDrawer/add_task_dialog.dart';
// import 'package:vertical_living/views/ProjectsDrawer/view_edit_task_page.dart';
// import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';

// class StaffTasksPage extends StatelessWidget {
//   final String organizationId;
//   final String userRole;

//   const StaffTasksPage({
//     Key? key,
//     required this.organizationId,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) {
//         return StaffTasksBloc()..add(LoadTasks(organizationId));
//       },
//       child: SafeArea(
//         child: StaffTasksView(organizationId: organizationId, userRole: userRole),
//       ),
//     );
//   }
// }

// class StaffTasksView extends StatefulWidget {
//   final String organizationId;
//   final String userRole;

//   const StaffTasksView({
//     Key? key,
//     required this.organizationId,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<StaffTasksView> createState() => _StaffTasksViewState();
// }

// class _StaffTasksViewState extends State<StaffTasksView> {
//   String selectedStatus = 'Select status';
//   String selectedPriority = 'Select priority';
//   String selectedDepartment = 'Select Department';
//   String selectedProject = 'All Projects';
//   String selectedAssignee = 'All Assignees';
//   bool isPending = false;
//   bool isOverdue = false;
//   bool isDependencies = false;
//   bool isFiltersExpanded = false;
//   DateTimeRange? dateRange;
//   final TextEditingController _searchController = TextEditingController();
//   final List<String> statusOptions = ['Select status', 'queued', 'in progress', 'paused', 'done'];
//   final List<String> priorityOptions = ['Select priority', 'Low', 'Medium', 'High'];
//   final List<String> departmentOptions = ['Select Department', 'site', 'procurement', 'design', 'accounting'];
//   List<String> projectOptions = ['All Projects'];
//   List<String> assigneeOptions = ['All Assignees'];
//   List<String> workLibraryOptions = ['Select library'];

//   @override
//   void initState() {
//     super.initState();

//     _searchController.addListener(_onFilterChanged);
//     _loadDropdownData();
//     // Load tasks when page initializes
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
//     });
//   }

//   void _loadDropdownData() async {
//     // Load projects using ApiService
//     try {
//       final projectsResponse = await ApiService().getProjects(widget.organizationId);
//       if (projectsResponse.success && projectsResponse.data != null) {
//         final projects = List<Map<String, dynamic>>.from(projectsResponse.data!);
//         final projectNames = projects.map((p) => p['projectName']?.toString() ?? 'Unknown Project').toList();
//         setState(() {
//           projectOptions = ['All Projects'] + projectNames;
//         });
//       }
//     } catch (e) {
//       }

//     // Load staff users using ApiService
//     try {
//       final staffResponse = await ApiService().getStaffsOfOrganization(orgId: widget.organizationId);
//       if (staffResponse.success && staffResponse.data != null) {
//         final staff = staffResponse.data!;
//         final staffNames = staff.map((s) => s['staffName']?.toString() ?? 'Unknown Staff').toList();
//         setState(() {
//           assigneeOptions = ['All Assignees'] + staffNames;
//         });
//       }
//     } catch (e) {
//       }

//     // Load work libraries using WorkLibraryApiService
//     try {
//       final workLibraryResponse = await WorkLibraryApiService.getAllWorkLibraries(widget.organizationId);
//       if (workLibraryResponse.success && workLibraryResponse.data != null) {
//         final responseData = workLibraryResponse.data;
//         List<Map<String, dynamic>> libraries = [];

//         // The actual work libraries are in responseData['data']
//         if (responseData is Map && responseData!['data'] is List) {
//           libraries = (responseData['data'] as List).cast<Map<String, dynamic>>();
//         }

//         final libraryNames = libraries.map((l) => l['workName']?.toString() ?? 'Unknown Library').toList();
//         setState(() {
//           workLibraryOptions = ['Select library'] + libraryNames;
//         });
//       }
//     }
//     catch (e) {
//       }
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onFilterChanged() {
//     context.read<StaffTasksBloc>().add(FilterTasks(
//           organizationId: widget.organizationId,
//           searchQuery: _searchController.text,
//           status: selectedStatus == 'Select status' ? '' : selectedStatus,
//           priority: selectedPriority == 'Select priority' ? '' : selectedPriority,
//           department: selectedDepartment == 'Select Department' ? '' : selectedDepartment,
//           project: selectedProject == 'All Projects' ? '' : selectedProject,
//           pending: isPending,
//           overdue: isOverdue,
//           dependencies: isDependencies,
//           dateRange: dateRange,
//         ));
//   }

//   void _onCheckboxChanged(bool? value, bool? isPendingCheckbox) {
//     setState(() {
//       if (isPendingCheckbox == true) {
//         isPending = value ?? false;
//         if (isPending) {
//           // Call pending tasks API when checkbox is checked
//           context.read<StaffTasksBloc>().add(LoadPendingTasks(widget.organizationId));
//         } else {
//           // Load regular tasks when unchecked
//           context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
//         }
//       } else if (isPendingCheckbox == false) {
//         isOverdue = value ?? false;
//       } else {
//         isDependencies = value ?? false;
//       }
//     });
//     if (isPendingCheckbox != true) {
//       _onFilterChanged();
//     }
//   }

//   void _onDateRangeSelected(DateTimeRange? range) {
//     setState(() {
//       dateRange = range;
//     });
//     _onFilterChanged();
//   }

//   void _showDateRangePicker() async {
//     final picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       initialDateRange: dateRange,
//     );
//     if (picked != null) {
//       _onDateRangeSelected(picked);
//     }
//   }

//   void _onDropdownChanged(String type, String? value) {
//     setState(() {
//       switch (type) {
//         case 'status':
//           selectedStatus = value ?? 'Select status';
//           break;
//         case 'priority':
//           selectedPriority = value ?? 'Select priority';
//           break;
//         case 'department':
//           selectedDepartment = value ?? 'Select Department';
//           break;
//         case 'project':
//           selectedProject = value ?? 'All Projects';
//           break;
//         case 'assignee':
//           selectedAssignee = value ?? 'All Assignees';
//           break;
//       }
//     });
//     _onFilterChanged();
//   }

//   void _deleteTask(String taskId) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => AlertDialog(
//         title: const Text('Delete Task'),
//         content: const Text('Are you sure you want to delete this task?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(dialogContext),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(dialogContext);
//               final result = await StaffTaskApiService.deleteMainTask(taskId);
//               if (mounted) {
//                 if (result.success) {
//                   ToastHelper.showSuccess('Task deleted successfully');
//                   context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
//                 } else {
//                   ToastHelper.showError(result.message);
//                 }
//               }
//             },
//             child: const Text('Delete', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         elevation: 0,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black87,
//         title: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF2196F3).withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(Icons.task_alt_rounded, color: Color(0xFF2196F3), size: 20),
//             ),
//             const SizedBox(width: 12),
//             const Text(
//               'Staff Tasks',
//               style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
//             ),
//           ],
//         ),
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 16.0),
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.add_rounded, size: 18),
//               label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.w500)),
//               onPressed: () async {
//                 final result = await showDialog(
//                   context: context,
//                   builder: (_) => AssignTasksScreen(
//                     projects: projectOptions.where((p) => p != 'All Projects').toList(),
//                     assignees: assigneeOptions.where((a) => a != 'All Assignees').toList(),
//                     workLibraries: workLibraryOptions,
//                     organizationId: widget.organizationId,
//                   ),
//                 );
//                 // Refresh tasks when dialog closes
//                 if (result == true && mounted) {
//                   context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
//                 }
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2196F3),
//                 foregroundColor: Colors.white,
//                 elevation: 2,
//                 shadowColor: const Color(0xFF2196F3).withOpacity(0.3),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               ),
//             ),
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: BlocConsumer<StaffTasksBloc, StaffTasksState>(
//           listener: (context, state) {
//             if (state is StaffTasksError) {
//               ToastHelper.showError(state.message);
//             } else if (state is TasksLoaded) {
//               ToastHelper.showSuccess('Tasks updated');
//             } else if (state is TaskDeleted) {
//               ToastHelper.showSuccess('Task deleted successfully');
//             }
//           },
//           builder: (context, state) {
//             if (state is TasksLoading) {
//               return const Center(child: CircularProgressIndicator());
//             }
//             return SingleChildScrollView(
//               padding: EdgeInsets.all(responsive.getSpacing(16)),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Search Bar
//                   _buildSearchBar(responsive),
//                   const SizedBox(height: 20),
//                   // Checkboxes
//                   _buildCheckboxes(responsive),
//                   const SizedBox(height: 20),
//                   // Filters Section
//                   _buildFiltersSection(responsive),
//                   const SizedBox(height: 20),
//                   // Task Cards
//                   _buildTaskCards(responsive, state),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildSearchBar(ResponsiveHelper responsive) {
//     return Container(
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
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: TextField(
//           controller: _searchController,
//           decoration: InputDecoration(
//             hintText: 'Search tasks by name, description, or assignee...',
//             hintStyle: TextStyle(color: Colors.grey[500]),
//             prefixIcon: Container(
//               margin: const EdgeInsets.all(8),
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: const Color(0xFF2196F3).withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(Icons.search_rounded, color: Color(0xFF2196F3), size: 20),
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             filled: true,
//             fillColor: Colors.grey[100],
//             contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCheckboxes(ResponsiveHelper responsive) {
//     return Container(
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
//       child: Wrap(
//         spacing: 16,
//         runSpacing: 8,
//         children: [
//           if (widget.userRole == 'staff')
//             _buildCustomCheckbox(
//               value: isPending,
//               onChanged: (value) => _onCheckboxChanged(value, true),
//               label: 'Pending Tasks',
//               color: const Color(0xFFFF9800),
//               icon: Icons.pending_actions_rounded,
//             ),
//           _buildCustomCheckbox(
//             value: isOverdue,
//             onChanged: (value) => _onCheckboxChanged(value, false),
//             label: 'Overdue',
//             color: const Color(0xFFF44336),
//             icon: Icons.schedule_rounded,
//           ),
//           _buildCustomCheckbox(
//             value: isDependencies,
//             onChanged: (value) => _onCheckboxChanged(value, null),
//             label: 'Dependencies',
//             color: const Color(0xFF9C27B0),
//             icon: Icons.account_tree_rounded,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomCheckbox({
//     required bool value,
//     required Function(bool?) onChanged,
//     required String label,
//     required Color color,
//     required IconData icon,
//   }) {
//     return InkWell(
//       onTap: () => onChanged(!value),
//       borderRadius: BorderRadius.circular(8),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: value ? color.withOpacity(0.1) : Colors.transparent,
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(
//             color: value ? color : Colors.grey[300]!,
//             width: 1.5,
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               value ? Icons.check_circle_rounded : icon,
//               color: value ? color : Colors.grey[600],
//               size: 20,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 color: value ? color : Colors.grey[700],
//                 fontWeight: value ? FontWeight.w600 : FontWeight.w500,
//                 fontSize: 14,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFiltersSection(ResponsiveHelper responsive) {
//     return Container(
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
//           InkWell(
//             onTap: () {
//               setState(() {
//                 isFiltersExpanded = !isFiltersExpanded;
//               });
//             },
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(6),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF2196F3).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       child: const Icon(Icons.filter_list_rounded, color: Color(0xFF2196F3), size: 16),
//                     ),
//                     const SizedBox(width: 8),
//                     const Text(
//                       'Filters',
//                       style: TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black87,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[100],
//                     borderRadius: BorderRadius.circular(6),
//                   ),
//                   child: Icon(
//                     isFiltersExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
//                     color: Colors.grey[600],
//                     size: 20,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           AnimatedCrossFade(
//             firstChild: const SizedBox.shrink(),
//             secondChild: Column(
//               children: [
//                 const SizedBox(height: 16),
//                 if (responsive.isSmallScreen)
//                   Column(children: [
//                     _buildStatusDropdown(responsive),
//                     const SizedBox(height: 12),
//                     _buildPriorityDropdown(responsive),
//                     const SizedBox(height: 12),
//                     _buildDateField(responsive),
//                     const SizedBox(height: 12),
//                     _buildDepartmentDropdown(responsive),
//                     const SizedBox(height: 12),
//                     _buildProjectDropdown(responsive),
//                     const SizedBox(height: 12),
//                     _buildAssigneeDropdown(responsive),
//                   ])
//                 else
//                   Wrap(
//                     spacing: 16,
//                     runSpacing: 16,
//                     children: [
//                       _buildStatusDropdown(responsive),
//                       _buildPriorityDropdown(responsive),
//                       _buildDateField(responsive),
//                       _buildDepartmentDropdown(responsive),
//                       _buildProjectDropdown(responsive),
//                       _buildAssigneeDropdown(responsive),
//                     ],
//                   ),
//               ],
//             ),
//             crossFadeState: isFiltersExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
//             duration: const Duration(milliseconds: 300),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusDropdown(ResponsiveHelper responsive) {
//     return SizedBox(
//       width: responsive.isSmallScreen ? double.infinity : 200,
//       child: DropdownButtonFormField<String>(
//         value: selectedStatus,
//         decoration: InputDecoration(
//           labelText: 'Status',
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         items: statusOptions.map((s) => DropdownMenuItem(
//           value: s,
//           child: Text(s, overflow: TextOverflow.ellipsis),
//         )).toList(),
//         onChanged: (value) => _onDropdownChanged('status', value),
//       ),
//     );
//   }

//   Widget _buildPriorityDropdown(ResponsiveHelper responsive) {
//     return SizedBox(
//       width: responsive.isSmallScreen ? double.infinity : 200,
//       child: DropdownButtonFormField<String>(
//         value: selectedPriority,
//         decoration: InputDecoration(
//           labelText: 'Priority',
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         items: priorityOptions.map((p) => DropdownMenuItem(
//           value: p,
//           child: Text(p, overflow: TextOverflow.ellipsis),
//         )).toList(),
//         onChanged: (value) => _onDropdownChanged('priority', value),
//       ),
//     );
//   }

//   Widget _buildDateField(ResponsiveHelper responsive) {
//     return SizedBox(
//       width: responsive.isSmallScreen ? double.infinity : 200,
//       child: TextFormField(
//         readOnly: true,
//         decoration: InputDecoration(
//           labelText: 'Date',
//           suffixIcon: const Icon(Icons.calendar_today),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         controller: TextEditingController(
//           text: dateRange != null ? '${DateFormat('dd/MM/yyyy').format(dateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(dateRange!.end)}' : '',
//         ),
//         onTap: _showDateRangePicker,
//       ),
//     );
//   }

//   Widget _buildDepartmentDropdown(ResponsiveHelper responsive) {
//     return SizedBox(
//       width: responsive.isSmallScreen ? double.infinity : 200,
//       child: DropdownButtonFormField<String>(
//         value: selectedDepartment,
//         decoration: InputDecoration(
//           labelText: 'Department',
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         items: departmentOptions.map((d) => DropdownMenuItem(
//           value: d,
//           child: Text(
//             d == 'Select Department' ? d : d.capitalize(),
//             overflow: TextOverflow.ellipsis,
//           ),
//         )).toList(),
//         onChanged: (value) => _onDropdownChanged('department', value),
//       ),
//     );
//   }

//   Widget _buildProjectDropdown(ResponsiveHelper responsive) {
//     return SizedBox(
//       width: responsive.isSmallScreen ? double.infinity : 200,
//       child: DropdownButtonFormField<String>(
//         value: selectedProject,
//         decoration: InputDecoration(
//           labelText: 'Project',
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         items: projectOptions.map((p) => DropdownMenuItem(
//           value: p,
//           child: Text(p, overflow: TextOverflow.ellipsis),
//         )).toList(),
//         onChanged: (value) => _onDropdownChanged('project', value),
//       ),
//     );
//   }

//   Widget _buildAssigneeDropdown(ResponsiveHelper responsive) {
//     return SizedBox(
//       width: responsive.isSmallScreen ? double.infinity : 200,
//       child: DropdownButtonFormField<String>(
//         value: selectedAssignee,
//         decoration: InputDecoration(
//           labelText: 'Assignee',
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//         items: assigneeOptions.map((a) => DropdownMenuItem(
//           value: a,
//           child: Text(a, overflow: TextOverflow.ellipsis),
//         )).toList(),
//         onChanged: (value) => _onDropdownChanged('assignee', value),
//       ),
//     );
//   }

//   Widget _buildTaskCards(ResponsiveHelper responsive, StaffTasksState state) {
//     List<Task> tasks = [];
//     if (state is TasksLoaded) {
//       tasks = state.tasks;
//       }
//     return Container(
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
//           Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF4CAF50).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//                 child: const Icon(Icons.list_alt_rounded, color: Color(0xFF4CAF50), size: 16),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Tasks (${tasks.length})',
//                 style: const TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black87,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 20),
//           if (tasks.isEmpty)

//             Center(
//               child: Padding(
//                 padding: const EdgeInsets.all(40),
//                 child: Column(
//                   children: [
//                     Icon(Icons.task_outlined, size: 64, color: Colors.grey[400]),
//                     const SizedBox(height: 16),
//                     Text(
//                       'No tasks found',
//                       style: TextStyle(
//                         fontSize: 18,
//                         color: Colors.grey[600],
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Try adjusting your filters or create a new task',
//                       style: TextStyle(
//                         fontSize: 14,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           else
//             ListView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: tasks.length,
//               itemBuilder: (context, index) {
//                 final task = tasks[index];
//                 return Container(
//                   margin: const EdgeInsets.only(bottom: 16),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                       colors: [Colors.white, Colors.blue.shade50],
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.08),
//                         blurRadius: 12,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Material(
//                     color: Colors.transparent,
//                     child: InkWell(
//                       borderRadius: BorderRadius.circular(16),
//                       onTap: () {
//                         if (task.id.isEmpty) {
//                           ToastHelper.showError('Task ID is empty');
//                           return;
//                         }
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => ViewEditTaskPage(
//                               taskId: task.id,
//                               organizationId: widget.organizationId,
//                             ),
//                           ),
//                         );
//                       },
//                       child: Padding(
//                         padding: const EdgeInsets.all(20.0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     task.title,
//                                     style: const TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.black87,
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 12),
//                                 Row(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     _buildStatusChip(task.status),
//                                     const SizedBox(width: 8),
//                                     IconButton(
//                                       onPressed: () => _deleteTask(task.id),
//                                       icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
//                                       padding: EdgeInsets.zero,
//                                       constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             if (task.description.isNotEmpty)
//                                Text(
//                                 task.description,
//                                 maxLines: 2,
//                                 overflow: TextOverflow.ellipsis,
//                                 style: TextStyle(
//                                   color: Colors.grey.shade700,
//                                   fontSize: 14,
//                                   height: 1.4,
//                                 ),
//                               ),
//                             const SizedBox(height: 16),
//                             Wrap(
//                               spacing: 8,
//                               runSpacing: 8,
//                               children: [
//                                 // if (task.assignedTo.isNotEmpty)
//                                   _buildInfoChip(icon: Icons.person_outline, label: task.assignedTo , color: Colors.blue),
//                                 if (task.project.isNotEmpty)
//                                   _buildInfoChip(icon: Icons.work_outline, label: task.project, color: Colors.green),
//                                 if (task.dueDate.isNotEmpty)
//                                   _buildInfoChip(icon: Icons.schedule, label: _formatDate(task.dueDate), color: Colors.orange),
//                                 _buildPriorityChip(task.priority),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusChip(String status) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(color: _getStatusColor(status), borderRadius: BorderRadius.circular(12)),
//       child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 12)),
//     );
//   }

//   Widget _buildPriorityChip(String priority) {
//     Color color = Colors.grey;
//     if (priority == 'high') color = Colors.red;
//     if (priority == 'medium') color = Colors.orange;
//     if (priority == 'low') color = Colors.green;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
//       child: Text(priority, style: const TextStyle(color: Colors.white, fontSize: 12)),
//     );
//   }

//   Widget _buildInfoChip({required IconData icon, required String label, Color? color}) {
//     if (label.isEmpty) label='UnAssigned';
//     final chipColor = color ?? Colors.grey;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: chipColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: chipColor.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: chipColor),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 12,
//               color: chipColor,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(String dateStr) {
//     try {
//       final date = DateTime.parse(dateStr);
//       return DateFormat('MMM dd').format(date);
//     } catch (e) {
//       return dateStr;
//     }
//   }

//   Color _getStatusColor(String status) {
//     switch (status) {
//       case 'queued':
//         return Colors.purple.shade300;
//       case 'in progress':
//         return Colors.blue;
//       case 'paused':
//         return Colors.orange;
//       case 'done':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }
// }

// extension StringExtension on String {
//   String capitalize() {
//     if (isEmpty) return this;
//     return "${this[0].toUpperCase()}${substring(1)}";
//   }
// }
// lib/views/staff_tasks_page.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:vertical_living/bloc/staff_tasks/staff_tasks_bloc.dart';
// import 'package:vertical_living/bloc/staff_tasks/staff_tasks_event.dart';
// import 'package:vertical_living/bloc/staff_tasks/staff_tasks_state.dart';
// import 'package:vertical_living/models/task.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';
// import 'package:vertical_living/utils/toast_helper.dart';
// import 'package:vertical_living/views/ProjectsDrawer/add_task_dialog.dart';
// import 'package:vertical_living/views/ProjectsDrawer/view_edit_task_page.dart';
// import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
// import 'package:vertical_living/services/core/api_service_auth.dart';
// import 'package:vertical_living/theme/app_colors.dart';

// class StaffTasksPage extends StatelessWidget {
//   final String organizationId;
//   final String userRole;

//   const StaffTasksPage({
//     Key? key,
//     required this.organizationId,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) {
//         return StaffTasksBloc()..add(LoadTasks(organizationId));
//       },
//       child: SafeArea(
//         child: StaffTasksView(
//           organizationId: organizationId,
//           userRole: userRole,
//         ),
//       ),
//     );
//   }
// }

// class StaffTasksView extends StatefulWidget {
//   final String organizationId;
//   final String userRole;

//   const StaffTasksView({
//     Key? key,
//     required this.organizationId,
//     required this.userRole,
//   }) : super(key: key);

//   @override
//   State<StaffTasksView> createState() => _StaffTasksViewState();
// }

// class _StaffTasksViewState extends State<StaffTasksView> {
//   String selectedStatus = 'Select status';
//   String selectedPriority = 'Select priority';
//   String selectedDepartment = 'Select Department';
//   String selectedProject = 'All Projects';
//   String selectedAssignee = 'All Assignees';
//   bool isPending = false;
//   bool isOverdue = false;
//   bool isDependencies = false;
//   bool isFiltersExpanded = true;
//   DateTimeRange? dateRange;
//   final TextEditingController _searchController = TextEditingController();
//   final List<String> statusOptions = [
//     'Select status',
//     'queued',
//     'in progress',
//     'paused',
//     'done',
//   ];
//   final List<String> priorityOptions = [
//     'Select priority',
//     'Low',
//     'Medium',
//     'High',
//   ];
//   final List<String> departmentOptions = [
//     'Select Department',
//     'site',
//     'procurement',
//     'design',
//     'accounting',
//   ];
//   List<String> projectOptions = ['All Projects'];
//   List<String> assigneeOptions = ['All Assignees'];
//   List<String> workLibraryOptions = ['Select library'];

//   @override
//   void initState() {
//     super.initState();
//     _searchController.addListener(_onFilterChanged);
//     _loadDropdownData();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
//     });
//   }

//   void _loadDropdownData() async {
//     try {
//       final projectsResponse = await ApiService().getProjects(
//         widget.organizationId,
//       );
//       if (projectsResponse.success && projectsResponse.data != null) {
//         final projects = List<Map<String, dynamic>>.from(
//           projectsResponse.data!,
//         );
//         final projectNames = projects
//             .map((p) => p['projectName']?.toString() ?? 'Unknown Project')
//             .toList();
//         setState(() {
//           projectOptions = ['All Projects'] + projectNames;
//         });
//       }
//     } catch (e) {}

//     try {
//       final staffResponse = await ApiService().getStaffsOfOrganization(
//         orgId: widget.organizationId,
//       );
//       if (staffResponse.success && staffResponse.data != null) {
//         final staff = staffResponse.data!;
//         final staffNames = staff
//             .map((s) => s['staffName']?.toString() ?? 'Unknown Staff')
//             .toList();
//         setState(() {
//           assigneeOptions = ['All Assignees'] + staffNames;
//         });
//       }
//     } catch (e) {}

//     try {
//       final workLibraryResponse =
//           await WorkLibraryApiService.getAllWorkLibraries(
//             widget.organizationId,
//           );
//       if (workLibraryResponse.success && workLibraryResponse.data != null) {
//         final responseData = workLibraryResponse.data;
//         List<Map<String, dynamic>> libraries = [];
//         if (responseData is Map && responseData!['data'] is List) {
//           libraries = (responseData['data'] as List)
//               .cast<Map<String, dynamic>>();
//         }
//         final libraryNames = libraries
//             .map((l) => l['workName']?.toString() ?? 'Unknown Library')
//             .toList();
//         setState(() {
//           workLibraryOptions = ['Select library'] + libraryNames;
//         });
//       }
//     } catch (e) {}
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   void _onFilterChanged() {
//     context.read<StaffTasksBloc>().add(
//       FilterTasks(
//         organizationId: widget.organizationId,
//         searchQuery: _searchController.text,
//         status: selectedStatus == 'Select status' ? '' : selectedStatus,
//         priority: selectedPriority == 'Select priority' ? '' : selectedPriority,
//         department: selectedDepartment == 'Select Department'
//             ? ''
//             : selectedDepartment,
//         project: selectedProject == 'All Projects' ? '' : selectedProject,
//         pending: isPending,
//         overdue: isOverdue,
//         dependencies: isDependencies,
//         dateRange: dateRange,
//       ),
//     );
//   }

//   void _onCheckboxChanged(bool? value, bool? isPendingCheckbox) {
//     setState(() {
//       if (isPendingCheckbox == true) {
//         isPending = value ?? false;
//         if (isPending) {
//           context.read<StaffTasksBloc>().add(
//             LoadPendingTasks(widget.organizationId),
//           );
//         } else {
//           context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
//         }
//       } else if (isPendingCheckbox == false) {
//         isOverdue = value ?? false;
//       } else {
//         isDependencies = value ?? false;
//       }
//     });
//     if (isPendingCheckbox != true) {
//       _onFilterChanged();
//     }
//   }

//   void _onDateRangeSelected(DateTimeRange? range) {
//     setState(() {
//       dateRange = range;
//     });
//     _onFilterChanged();
//   }

//   void _showDateRangePicker() async {
//     final picked = await showDateRangePicker(
//       context: context,
//       firstDate: DateTime(2020),
//       lastDate: DateTime(2030),
//       initialDateRange: dateRange,
//     );
//     if (picked != null) {
//       _onDateRangeSelected(picked);
//     }
//   }

//   void _onDropdownChanged(String type, String? value) {
//     setState(() {
//       switch (type) {
//         case 'status':
//           selectedStatus = value ?? 'Select status';
//           break;
//         case 'priority':
//           selectedPriority = value ?? 'Select priority';
//           break;
//         case 'department':
//           selectedDepartment = value ?? 'Select Department';
//           break;
//         case 'project':
//           selectedProject = value ?? 'All Projects';
//           break;
//         case 'assignee':
//           selectedAssignee = value ?? 'All Assignees';
//           break;
//       }
//     });
//     _onFilterChanged();
//   }

//   void _deleteTask(String taskId) {
//     showDialog(
//       context: context,
//       builder: (dialogContext) => Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
//         child: Container(
//           decoration: BoxDecoration(
//             color: AppColors.bgCard,
//             borderRadius: BorderRadius.circular(20),
//           ),
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(
//                   Icons.delete_outline,
//                   color: Colors.red,
//                   size: 26,
//                 ),
//               ),
//               const SizedBox(height: 14),
//               const Text(
//                 'Delete Task',
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.textPrimary,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               const Text(
//                 'Are you sure you want to delete this task?',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Poppins',
//                   fontSize: 13,
//                   color: AppColors.textSecond,
//                 ),
//               ),
//               const SizedBox(height: 24),
//               Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () => Navigator.pop(dialogContext),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(
//                           color: AppColors.borderColor.withOpacity(0.3),
//                         ),
//                       ),
//                       child: const Text(
//                         'Cancel',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: AppColors.textSecond,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () async {
//                         Navigator.pop(dialogContext);
//                         final result = await StaffTaskApiService.deleteMainTask(
//                           taskId,
//                         );
//                         if (mounted) {
//                           if (result.success) {
//                             ToastHelper.showSuccess(
//                               'Task deleted successfully',
//                             );
//                             context.read<StaffTasksBloc>().add(
//                               LoadTasks(widget.organizationId),
//                             );
//                           } else {
//                             ToastHelper.showError(result.message);
//                           }
//                         }
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         padding: const EdgeInsets.symmetric(vertical: 13),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Delete',
//                         style: TextStyle(
//                           fontFamily: 'Poppins',
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.bgItem,
//       appBar: _buildAppBar(),
//       body: SafeArea(
//         child: BlocConsumer<StaffTasksBloc, StaffTasksState>(
//           listener: (context, state) {
//             if (state is StaffTasksError) {
//               ToastHelper.showError(state.message);
//             } else if (state is TaskDeleted) {
//               ToastHelper.showSuccess('Task deleted successfully');
//             }
//           },
//           builder: (context, state) {
//             if (state is TasksLoading) {
//               return const Center(
//                 child: CircularProgressIndicator(color: AppColors.accentBlue),
//               );
//             }
//             return RefreshIndicator(
//               color: AppColors.accentBlue,
//               onRefresh: () async {
//                 context.read<StaffTasksBloc>().add(
//                   LoadTasks(widget.organizationId),
//                 );
//               },
//               child: ListView(
//                 padding: const EdgeInsets.all(16),
//                 children: [
//                   _buildSearchBar(),
//                   const SizedBox(height: 12),
//                   _buildCheckboxes(),
//                   const SizedBox(height: 12),
//                   _buildFiltersSection(),
//                   const SizedBox(height: 12),
//                   _buildTaskCards(state),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   AppBar _buildAppBar() {
//     return AppBar(
//       backgroundColor: AppColors.bgItem,
//       elevation: 0,
//       titleSpacing: 0,
//       title: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Text(
//             'Staff Tasks',
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 17,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textPrimary,
//             ),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 width: 6,
//                 height: 6,
//                 decoration: const BoxDecoration(
//                   gradient: AppColors.gradient,
//                   shape: BoxShape.circle,
//                 ),
//               ),
//               const SizedBox(width: 5),
//               ShaderMask(
//                 shaderCallback: (b) => AppColors.gradient.createShader(b),
//                 child: const Text(
//                   'Manage and track all tasks',
//                   style: TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 10,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//       actions: [
//         Padding(
//           padding: const EdgeInsets.only(right: 12),
//           child: GestureDetector(
//             onTap: () async {
//               final result = await showDialog(
//                 context: context,
//                 builder: (_) => AssignTasksScreen(
//                   projects: projectOptions
//                       .where((p) => p != 'All Projects')
//                       .toList(),
//                   assignees: assigneeOptions
//                       .where((a) => a != 'All Assignees')
//                       .toList(),
//                   workLibraries: workLibraryOptions,
//                   organizationId: widget.organizationId,
//                 ),
//               );
//               if (result == true && mounted) {
//                 context.read<StaffTasksBloc>().add(
//                   LoadTasks(widget.organizationId),
//                 );
//               }
//             },
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: AppColors.gradient,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.accentBlue.withOpacity(0.3),
//                     blurRadius: 8,
//                     offset: const Offset(0, 3),
//                   ),
//                 ],
//               ),
//               child: const Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.add, color: Colors.white, size: 16),
//                   SizedBox(width: 4),
//                   Text(
//                     'Add Task',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 12,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSearchBar() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextField(
//         controller: _searchController,
//         style: const TextStyle(
//           fontFamily: 'Poppins',
//           fontSize: 13,
//           color: AppColors.textPrimary,
//         ),
//         decoration: InputDecoration(
//           hintText: 'Search tasks by name, assignee...',
//           hintStyle: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 13,
//             color: AppColors.textMuted,
//           ),
//           prefixIcon: Padding(
//             padding: const EdgeInsets.all(12),
//             child: ShaderMask(
//               shaderCallback: (b) => AppColors.gradient.createShader(b),
//               child: const Icon(
//                 Icons.search_rounded,
//                 color: Colors.white,
//                 size: 20,
//               ),
//             ),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(16),
//             borderSide: BorderSide.none,
//           ),
//           filled: true,
//           fillColor: Colors.white,
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 16,
//             vertical: 14,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCheckboxes() {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Wrap(
//         spacing: 10,
//         runSpacing: 8,
//         children: [
//           if (widget.userRole == 'staff')
//             _buildCustomCheckbox(
//               value: isPending,
//               onChanged: (value) => _onCheckboxChanged(value, true),
//               label: 'Pending',
//               color: const Color(0xFFF59E0B),
//               icon: Icons.pending_actions_rounded,
//             ),
//           _buildCustomCheckbox(
//             value: isOverdue,
//             onChanged: (value) => _onCheckboxChanged(value, false),
//             label: 'Overdue',
//             color: const Color(0xFFEF4444),
//             icon: Icons.schedule_rounded,
//           ),
//           _buildCustomCheckbox(
//             value: isDependencies,
//             onChanged: (value) => _onCheckboxChanged(value, null),
//             label: 'Dependencies',
//             color: const Color(0xFF8B5CF6),
//             icon: Icons.account_tree_rounded,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCustomCheckbox({
//     required bool value,
//     required Function(bool?) onChanged,
//     required String label,
//     required Color color,
//     required IconData icon,
//   }) {
//     return GestureDetector(
//       onTap: () => onChanged(!value),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: BoxDecoration(
//           color: value ? color.withOpacity(0.1) : AppColors.bgItem,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: value ? color : AppColors.borderColor.withOpacity(0.3),
//             width: 1.5,
//           ),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               value ? Icons.check_circle_rounded : icon,
//               color: value ? color : AppColors.textMuted,
//               size: 16,
//             ),
//             const SizedBox(width: 6),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: 'Poppins',
//                 color: value ? color : AppColors.textSecond,
//                 fontWeight: value ? FontWeight.w600 : FontWeight.w500,
//                 fontSize: 12,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFiltersSection() {
//     final hasActiveFilters =
//         selectedStatus != 'Select status' ||
//         selectedPriority != 'Select priority' ||
//         selectedDepartment != 'Select Department' ||
//         selectedProject != 'All Projects' ||
//         selectedAssignee != 'All Assignees' ||
//         dateRange != null;

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           InkWell(
//             borderRadius: BorderRadius.circular(16),
//             onTap: () => setState(() => isFiltersExpanded = !isFiltersExpanded),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
//               child: Row(
//                 children: [
//                   Container(
//                     width: 32,
//                     height: 32,
//                     decoration: BoxDecoration(
//                       gradient: AppColors.gradient,
//                       borderRadius: BorderRadius.circular(9),
//                     ),
//                     child: const Icon(
//                       Icons.filter_list,
//                       color: Colors.white,
//                       size: 16,
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   const Text(
//                     'Filters',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const Spacer(),
//                   if (hasActiveFilters)
//                     GestureDetector(
//                       onTap: _clearFilters,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.red.withOpacity(0.08),
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: const Text(
//                           'Clear',
//                           style: TextStyle(
//                             fontFamily: 'Poppins',
//                             fontSize: 11,
//                             color: Colors.red,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   const SizedBox(width: 8),
//                   Icon(
//                     isFiltersExpanded
//                         ? Icons.keyboard_arrow_up_rounded
//                         : Icons.keyboard_arrow_down_rounded,
//                     color: AppColors.textSecond,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           if (isFiltersExpanded) ...[
//             const Divider(height: 1, color: Color(0xFFEEEEEE)),
//             Padding(
//               padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
//               child: Column(
//                 children: [
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildFilterDropdown(
//                           'Status',
//                           selectedStatus,
//                           statusOptions,
//                           (v) => _onDropdownChanged('status', v),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _buildFilterDropdown(
//                           'Priority',
//                           selectedPriority,
//                           priorityOptions,
//                           (v) => _onDropdownChanged('priority', v),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildFilterDropdown(
//                           'Department',
//                           selectedDepartment,
//                           departmentOptions,
//                           (v) => _onDropdownChanged('department', v),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(
//                         child: _buildFilterDropdown(
//                           'Project',
//                           selectedProject,
//                           projectOptions,
//                           (v) => _onDropdownChanged('project', v),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: _buildFilterDropdown(
//                           'Assignee',
//                           selectedAssignee,
//                           assigneeOptions,
//                           (v) => _onDropdownChanged('assignee', v),
//                         ),
//                       ),
//                       const SizedBox(width: 10),
//                       Expanded(child: _buildDateRangeField()),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   void _clearFilters() {
//     setState(() {
//       selectedStatus = 'Select status';
//       selectedPriority = 'Select priority';
//       selectedDepartment = 'Select Department';
//       selectedProject = 'All Projects';
//       selectedAssignee = 'All Assignees';
//       dateRange = null;
//     });
//     _onFilterChanged();
//   }

//   Widget _buildFilterDropdown(
//     String label,
//     String value,
//     List<String> options,
//     ValueChanged<String?> onChanged,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: const TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 11,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textMuted,
//             letterSpacing: 0.3,
//           ),
//         ),
//         const SizedBox(height: 5),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 10),
//           decoration: BoxDecoration(
//             color: AppColors.bgItem,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//           ),
//           child: DropdownButtonHideUnderline(
//             child: DropdownButton<String>(
//               value: value,
//               isExpanded: true,
//               dropdownColor: AppColors.bgCard,
//               icon: const Icon(
//                 Icons.keyboard_arrow_down_rounded,
//                 color: AppColors.textSecond,
//                 size: 18,
//               ),
//               style: const TextStyle(
//                 fontFamily: 'Poppins',
//                 fontSize: 12,
//                 color: AppColors.textPrimary,
//               ),
//               items: options
//                   .map(
//                     (o) => DropdownMenuItem(
//                       value: o,
//                       child: Text(
//                         o,
//                         overflow: TextOverflow.ellipsis,
//                         style: const TextStyle(
//                           fontFamily: 'Poppins',
//                           fontSize: 12,
//                         ),
//                       ),
//                     ),
//                   )
//                   .toList(),
//               onChanged: onChanged,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildDateRangeField() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Date Range',
//           style: TextStyle(
//             fontFamily: 'Poppins',
//             fontSize: 11,
//             fontWeight: FontWeight.w600,
//             color: AppColors.textMuted,
//             letterSpacing: 0.3,
//           ),
//         ),
//         const SizedBox(height: 5),
//         GestureDetector(
//           onTap: _showDateRangePicker,
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
//             decoration: BoxDecoration(
//               color: AppColors.bgItem,
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
//             ),
//             child: Row(
//               children: [
//                 ShaderMask(
//                   shaderCallback: (b) => AppColors.gradient.createShader(b),
//                   child: const Icon(
//                     Icons.calendar_today_outlined,
//                     size: 15,
//                     color: Colors.white,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Text(
//                     dateRange != null
//                         ? '${DateFormat('dd/MM').format(dateRange!.start)} - ${DateFormat('dd/MM').format(dateRange!.end)}'
//                         : 'Select range',
//                     style: TextStyle(
//                       fontFamily: 'Poppins',
//                       fontSize: 12,
//                       color: dateRange != null
//                           ? AppColors.textPrimary
//                           : AppColors.textMuted,
//                     ),
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildTaskCards(StaffTasksState state) {
//     List<Task> tasks = [];
//     if (state is TasksLoaded) {
//       tasks = state.tasks;
//     }

//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
//             child: Row(
//               children: [
//                 Container(
//                   width: 32,
//                   height: 32,
//                   decoration: BoxDecoration(
//                     gradient: AppColors.gradient,
//                     borderRadius: BorderRadius.circular(9),
//                   ),
//                   child: const Icon(
//                     Icons.list_alt_rounded,
//                     color: Colors.white,
//                     size: 16,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Text(
//                   'Tasks (${tasks.length})',
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.textPrimary,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const Divider(height: 1, color: Color(0xFFEEEEEE)),
//           if (tasks.isEmpty)
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 48),
//               child: Center(
//                 child: Column(
//                   children: [
//                     ShaderMask(
//                       shaderCallback: (b) => AppColors.gradient.createShader(b),
//                       child: const Icon(
//                         Icons.task_outlined,
//                         size: 52,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 14),
//                     const Text(
//                       'No tasks found',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     const Text(
//                       'Try adjusting filters or create a new task',
//                       style: TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 12,
//                         color: AppColors.textMuted,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           else
//             ListView.separated(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: tasks.length,
//               separatorBuilder: (_, __) =>
//                   const Divider(height: 1, color: Color(0xFFEEEEEE)),
//               itemBuilder: (context, index) {
//                 final task = tasks[index];
//                 return _buildTaskCard(task);
//               },
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTaskCard(Task task) {
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: () {
//           if (task.id.isEmpty) {
//             ToastHelper.showError('Task ID is empty');
//             return;
//           }
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => ViewEditTaskPage(
//                 taskId: task.id,
//                 organizationId: widget.organizationId,
//               ),
//             ),
//           );
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Top row: title + status + delete
//               Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       task.title,
//                       style: const TextStyle(
//                         fontFamily: 'Poppins',
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.textPrimary,
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   _buildStatusChip(task.status),
//                   const SizedBox(width: 4),
//                   GestureDetector(
//                     onTap: () => _deleteTask(task.id),
//                     child: Container(
//                       width: 28,
//                       height: 28,
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.08),
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                       child: const Icon(
//                         Icons.delete_outline,
//                         color: Colors.red,
//                         size: 15,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               if (task.description.isNotEmpty) ...[
//                 const SizedBox(height: 6),
//                 Text(
//                   task.description,
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                   style: const TextStyle(
//                     fontFamily: 'Poppins',
//                     color: AppColors.textSecond,
//                     fontSize: 12,
//                     height: 1.4,
//                   ),
//                 ),
//               ],
//               const SizedBox(height: 10),
//               Wrap(
//                 spacing: 6,
//                 runSpacing: 6,
//                 children: [
//                   _buildInfoChip(
//                     icon: Icons.person_outline,
//                     label: task.assignedTo.isEmpty
//                         ? 'Unassigned'
//                         : task.assignedTo,
//                     color: AppColors.accentBlue,
//                   ),
//                   if (task.project.isNotEmpty)
//                     _buildInfoChip(
//                       icon: Icons.work_outline,
//                       label: task.project,
//                       color: const Color(0xFF10B981),
//                     ),
//                   if (task.dueDate.isNotEmpty)
//                     _buildInfoChip(
//                       icon: Icons.schedule,
//                       label: _formatDate(task.dueDate),
//                       color: const Color(0xFFF59E0B),
//                     ),
//                   _buildPriorityChip(task.priority),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStatusChip(String status) {
//     Color color;
//     switch (status) {
//       case 'queued':
//         color = const Color(0xFF8B5CF6);
//         break;
//       case 'in progress':
//         color = AppColors.accentBlue;
//         break;
//       case 'paused':
//         color = const Color(0xFFF59E0B);
//         break;
//       case 'done':
//         color = const Color(0xFF10B981);
//         break;
//       default:
//         color = AppColors.textSecond;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Text(
//         status,
//         style: TextStyle(
//           fontFamily: 'Poppins',
//           color: color,
//           fontSize: 10,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   Widget _buildPriorityChip(String priority) {
//     Color color;
//     switch (priority.toLowerCase()) {
//       case 'high':
//         color = const Color(0xFFEF4444);
//         break;
//       case 'medium':
//         color = const Color(0xFFF59E0B);
//         break;
//       case 'low':
//         color = const Color(0xFF10B981);
//         break;
//       default:
//         color = AppColors.textSecond;
//     }
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.flag_outlined, size: 11, color: color),
//           const SizedBox(width: 3),
//           Text(
//             priority,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 10,
//               color: color,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoChip({
//     required IconData icon,
//     required String label,
//     Color? color,
//   }) {
//     final chipColor = color ?? AppColors.textSecond;
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: chipColor.withOpacity(0.08),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: chipColor.withOpacity(0.2)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 11, color: chipColor),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontFamily: 'Poppins',
//               fontSize: 10,
//               color: chipColor,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatDate(String dateStr) {
//     try {
//       final date = DateTime.parse(dateStr);
//       return DateFormat('MMM dd').format(date);
//     } catch (e) {
//       return dateStr;
//     }
//   }
// }

// extension StringExtension on String {
//   String capitalize() {
//     if (isEmpty) return this;
//     return "${this[0].toUpperCase()}${substring(1)}";
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/bloc/staff_tasks/staff_tasks_bloc.dart';
import 'package:vertical_living/bloc/staff_tasks/staff_tasks_event.dart';
import 'package:vertical_living/bloc/staff_tasks/staff_tasks_state.dart';
import 'package:vertical_living/models/task.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/ProjectsDrawer/add_task_dialog.dart';
import 'package:vertical_living/views/ProjectsDrawer/view_edit_task_page.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/theme/app_colors.dart';

class StaffTasksPage extends StatelessWidget {
  final String organizationId;
  final String userRole;

  const StaffTasksPage({
    Key? key,
    required this.organizationId,
    required this.userRole,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StaffTasksBloc()..add(LoadTasks(organizationId)),
      child: SafeArea(
        child: StaffTasksView(
          organizationId: organizationId,
          userRole: userRole,
        ),
      ),
    );
  }
}

class StaffTasksView extends StatefulWidget {
  final String organizationId;
  final String userRole;

  const StaffTasksView({
    Key? key,
    required this.organizationId,
    required this.userRole,
  }) : super(key: key);

  @override
  State<StaffTasksView> createState() => _StaffTasksViewState();
}

class _StaffTasksViewState extends State<StaffTasksView> {
  // ── Filter state ───────────────────────────────────────────────────────────
  String selectedStatus = 'Select status';
  String selectedPriority = 'Select priority';
  String selectedDepartment = 'Select Department';
  String selectedProject = 'All Projects';
  String selectedAssignee = 'All Assignees';
  bool isPending = false;
  bool isOverdue = false;
  bool isDependencies = false;
  bool isFiltersExpanded = true;
  DateTimeRange? dateRange;
  final _searchCtrl = TextEditingController();

  final List<String> statusOptions = [
    'Select status',
    'queued',
    'in progress',
    'paused',
    'done',
  ];
  final List<String> priorityOptions = [
    'Select priority',
    'Low',
    'Medium',
    'High',
  ];
  final List<String> departmentOptions = [
    'Select Department',
    'site',
    'procurement',
    'design',
    'accounting',
  ];
  List<String> projectOptions = ['All Projects'];
  List<String> assigneeOptions = ['All Assignees'];
  List<String> workLibraryOptions = ['Select library'];

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onFilterChanged);
    _loadDropdownData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ── Data loaders ───────────────────────────────────────────────────────────

  void _loadDropdownData() async {
    try {
      final r = await ApiService().getProjects(widget.organizationId);
      if (r.success && r.data != null) {
        setState(() {
          projectOptions =
              ['All Projects'] +
              r.data!
                  .map((p) => p['projectName']?.toString() ?? 'Unknown')
                  .toList();
        });
      }
    } catch (_) {}

    try {
      final r = await ApiService().getStaffsOfOrganization(
        orgId: widget.organizationId,
      );
      if (r.success && r.data != null) {
        setState(() {
          assigneeOptions =
              ['All Assignees'] +
              r.data!
                  .map((s) => s['staffName']?.toString() ?? 'Unknown')
                  .toList();
        });
      }
    } catch (_) {}

    try {
      final r = await WorkLibraryApiService.getAllWorkLibraries(
        widget.organizationId,
      );
      if (r.success && r.data != null) {
        final raw = r.data;
        List<Map<String, dynamic>> libs = [];
        if (raw is Map && raw?['data'] is List) {
          libs = (raw?['data'] as List).cast();
        }
        setState(() {
          workLibraryOptions =
              ['Select library'] +
              libs.map((l) => l['workName']?.toString() ?? 'Unknown').toList();
        });
      }
    } catch (_) {}
  }

  // ── Filter helpers ─────────────────────────────────────────────────────────

  void _onFilterChanged() {
    context.read<StaffTasksBloc>().add(
      FilterTasks(
        organizationId: widget.organizationId,
        searchQuery: _searchCtrl.text,
        status: selectedStatus == 'Select status' ? '' : selectedStatus,
        priority: selectedPriority == 'Select priority' ? '' : selectedPriority,
        department: selectedDepartment == 'Select Department'
            ? ''
            : selectedDepartment,
        project: selectedProject == 'All Projects' ? '' : selectedProject,
        pending: isPending,
        overdue: isOverdue,
        dependencies: isDependencies,
        dateRange: dateRange,
      ),
    );
  }

  void _onCheckboxChanged(bool? value, bool? isPendingCb) {
    setState(() {
      if (isPendingCb == true) {
        isPending = value ?? false;
        if (isPending) {
          context.read<StaffTasksBloc>().add(
            LoadPendingTasks(widget.organizationId),
          );
        } else {
          context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
        }
      } else if (isPendingCb == false) {
        isOverdue = value ?? false;
      } else {
        isDependencies = value ?? false;
      }
    });
    if (isPendingCb != true) _onFilterChanged();
  }

  void _onDropdownChanged(String type, String? value) {
    setState(() {
      switch (type) {
        case 'status':
          selectedStatus = value ?? 'Select status';
          break;
        case 'priority':
          selectedPriority = value ?? 'Select priority';
          break;
        case 'department':
          selectedDepartment = value ?? 'Select Department';
          break;
        case 'project':
          selectedProject = value ?? 'All Projects';
          break;
        case 'assignee':
          selectedAssignee = value ?? 'All Assignees';
          break;
      }
    });
    _onFilterChanged();
  }

  void _clearFilters() {
    setState(() {
      selectedStatus = 'Select status';
      selectedPriority = 'Select priority';
      selectedDepartment = 'Select Department';
      selectedProject = 'All Projects';
      selectedAssignee = 'All Assignees';
      dateRange = null;
    });
    _onFilterChanged();
  }

  bool get _hasActiveFilters =>
      selectedStatus != 'Select status' ||
      selectedPriority != 'Select priority' ||
      selectedDepartment != 'Select Department' ||
      selectedProject != 'All Projects' ||
      selectedAssignee != 'All Assignees' ||
      dateRange != null;

  void _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: dateRange,
      builder: (ctx, child) => Theme(
        data: ThemeData.light().copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.accentBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => dateRange = picked);
      _onFilterChanged();
    }
  }

  void _deleteTask(String taskId) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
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
                  color: AppColors.accentBlue.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: AppColors.accentBlue,
                  size: 26,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Delete Task',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Are you sure you want to delete this task?',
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
                      onPressed: () => Navigator.pop(ctx),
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
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          final result =
                              await StaffTaskApiService.deleteMainTask(taskId);
                          if (mounted) {
                            if (result.success) {
                              ToastHelper.showSuccess(
                                'Task deleted successfully',
                              );
                              context.read<StaffTasksBloc>().add(
                                LoadTasks(widget.organizationId),
                              );
                            } else {
                              ToastHelper.showError(result.message);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgItem,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: BlocConsumer<StaffTasksBloc, StaffTasksState>(
          listener: (ctx, state) {
            if (state is StaffTasksError)
              ToastHelper.showError(state.message);
            else if (state is TaskDeleted)
              ToastHelper.showSuccess('Task deleted');
          },
          builder: (ctx, state) {
            if (state is TasksLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accentBlue),
              );
            }
            return RefreshIndicator(
              color: AppColors.accentBlue,
              onRefresh: () async => ctx.read<StaffTasksBloc>().add(
                LoadTasks(widget.organizationId),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 12),
                  _buildQuickToggles(),
                  const SizedBox(height: 12),
                  _buildFiltersCard(),
                  const SizedBox(height: 12),
                  _buildTasksCard(state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  AppBar _buildAppBar() => AppBar(
    backgroundColor: AppColors.bgItem,
    elevation: 0,
    titleSpacing: 0,
    title: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Staff Tasks',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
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
                'Manage and track all tasks',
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
      Padding(
        padding: const EdgeInsets.only(right: 12),
        child: GestureDetector(
          onTap: () async {
            final result = await showDialog(
              context: context,
              builder: (_) => AssignTasksScreen(
                projects: projectOptions
                    .where((p) => p != 'All Projects')
                    .toList(),
                assignees: assigneeOptions
                    .where((a) => a != 'All Assignees')
                    .toList(),
                workLibraries: workLibraryOptions,
                organizationId: widget.organizationId,
              ),
            );
            if (result == true && mounted) {
              context.read<StaffTasksBloc>().add(
                LoadTasks(widget.organizationId),
              );
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                Icon(Icons.add, color: Colors.white, size: 16),
                SizedBox(width: 4),
                Text(
                  'Add Task',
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

  // ── Search Bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() => Container(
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
    child: TextField(
      controller: _searchCtrl,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search tasks by name, assignee...',
        hintStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 13,
          color: AppColors.textMuted,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.all(12),
          child: ShaderMask(
            shaderCallback: (b) => AppColors.gradient.createShader(b),
            child: const Icon(
              Icons.search_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    ),
  );

  // ── Quick Toggles ──────────────────────────────────────────────────────────

  Widget _buildQuickToggles() => Container(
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
    child: Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        if (widget.userRole == 'staff')
          _toggleChip(
            value: isPending,
            onTap: () => _onCheckboxChanged(!isPending, true),
            label: 'Pending',
            icon: Icons.pending_actions_rounded,
          ),
        _toggleChip(
          value: isOverdue,
          onTap: () => _onCheckboxChanged(!isOverdue, false),
          label: 'Overdue',
          icon: Icons.schedule_rounded,
        ),
        _toggleChip(
          value: isDependencies,
          onTap: () => _onCheckboxChanged(!isDependencies, null),
          label: 'Dependencies',
          icon: Icons.account_tree_rounded,
        ),
      ],
    ),
  );

  Widget _toggleChip({
    required bool value,
    required VoidCallback onTap,
    required String label,
    required IconData icon,
  }) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: value ? AppColors.gradient : null,
        color: value ? null : AppColors.bgItem,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: value
              ? Colors.transparent
              : AppColors.borderColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: value
            ? [
                BoxShadow(
                  color: AppColors.accentBlue.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            value ? Icons.check_circle_rounded : icon,
            color: value ? Colors.white : AppColors.textMuted,
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Poppins',
              color: value ? Colors.white : AppColors.textSecond,
              fontWeight: value ? FontWeight.w600 : FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    ),
  );

  // ── Filters Card ───────────────────────────────────────────────────────────

  Widget _buildFiltersCard() => Container(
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
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => isFiltersExpanded = !isFiltersExpanded),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                    Icons.filter_list,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Filters',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_hasActiveFilters) ...[
                  GestureDetector(
                    onTap: _clearFilters,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          color: AppColors.accentBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(
                  isFiltersExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.textSecond,
                ),
              ],
            ),
          ),
        ),
        if (isFiltersExpanded) ...[
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _dropdownField(
                        'Status',
                        selectedStatus,
                        statusOptions,
                        (v) => _onDropdownChanged('status', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dropdownField(
                        'Priority',
                        selectedPriority,
                        priorityOptions,
                        (v) => _onDropdownChanged('priority', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _dropdownField(
                        'Department',
                        selectedDepartment,
                        departmentOptions,
                        (v) => _onDropdownChanged('department', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dropdownField(
                        'Project',
                        selectedProject,
                        projectOptions,
                        (v) => _onDropdownChanged('project', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _dropdownField(
                        'Assignee',
                        selectedAssignee,
                        assigneeOptions,
                        (v) => _onDropdownChanged('assignee', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _dateRangeField()),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );

  Widget _dropdownField(
    String label,
    String value,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) => Column(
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
            items: options
                .map(
                  (o) => DropdownMenuItem(
                    value: o,
                    child: Text(
                      o,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );

  Widget _dateRangeField() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Date Range',
        style: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.textMuted,
          letterSpacing: 0.3,
        ),
      ),
      const SizedBox(height: 5),
      GestureDetector(
        onTap: _showDateRangePicker,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
          decoration: BoxDecoration(
            color: dateRange != null
                ? AppColors.accentBlue.withOpacity(0.05)
                : AppColors.bgItem,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: dateRange != null
                  ? AppColors.accentBlue.withOpacity(0.3)
                  : AppColors.borderColor.withOpacity(0.2),
            ),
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
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  dateRange != null
                      ? '${DateFormat('dd/MM').format(dateRange!.start)} – ${DateFormat('dd/MM').format(dateRange!.end)}'
                      : 'Select range',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: dateRange != null
                        ? AppColors.textPrimary
                        : AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  // ── Tasks Card ─────────────────────────────────────────────────────────────

  Widget _buildTasksCard(StaffTasksState state) {
    final tasks = state is TasksLoaded ? state.tasks : <Task>[];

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
                    Icons.list_alt_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Tasks (${tasks.length})',
                  style: const TextStyle(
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

          // Empty
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  children: [
                    ShaderMask(
                      shaderCallback: (b) => AppColors.gradient.createShader(b),
                      child: const Icon(
                        Icons.task_outlined,
                        size: 52,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'No tasks found',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Adjust filters or create a new task',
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
              itemCount: tasks.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: Color(0xFFEEEEEE)),
              itemBuilder: (_, i) => _taskCard(tasks[i]),
            ),
        ],
      ),
    );
  }

  // ── Single Task Card ───────────────────────────────────────────────────────

  Widget _taskCard(Task task) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: () {
        if (task.id.isEmpty) {
          ToastHelper.showError('Task ID is empty');
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ViewEditTaskPage(
              taskId: task.id,
              organizationId: widget.organizationId,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                // Status chip — theme only
                _statusChip(task.status),
                const SizedBox(width: 6),
                // Delete
                GestureDetector(
                  onTap: () => _deleteTask(task.id),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      color: AppColors.accentBlue,
                      size: 15,
                    ),
                  ),
                ),
              ],
            ),

            // Description
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                task.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: AppColors.textSecond,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],

            const SizedBox(height: 10),

            // Info chips — theme only
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _infoChip(
                  Icons.person_outline,
                  task.assignedTo.isEmpty ? 'Unassigned' : task.assignedTo,
                ),
                if (task.project.isNotEmpty)
                  _infoChip(Icons.work_outline, task.project),
                if (task.dueDate.isNotEmpty)
                  _infoChip(Icons.schedule, _fmtDate(task.dueDate)),
                _priorityChip(task.priority),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  // ── Chip helpers — AppColors ONLY ──────────────────────────────────────────

  Widget _statusChip(String status) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.accentBlue.withOpacity(0.08),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.accentBlue.withOpacity(0.2)),
    ),
    child: Text(
      status,
      style: const TextStyle(
        fontFamily: 'Poppins',
        color: AppColors.accentBlue,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _priorityChip(String priority) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.flag_outlined, size: 11, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(
          priority,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: AppColors.textSecond,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );

  Widget _infoChip(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.bgItem,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            color: AppColors.textSecond,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );

  String _fmtDate(String s) {
    try {
      return DateFormat('MMM dd').format(DateTime.parse(s));
    } catch (_) {
      return s;
    }
  }
}

extension _StrExt on String {
  String capitalize() =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
