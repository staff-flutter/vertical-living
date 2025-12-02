// lib/views/staff_tasks_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/bloc/staff_tasks/staff_tasks_bloc.dart';
import 'package:vertical_living/bloc/staff_tasks/staff_tasks_event.dart';
import 'package:vertical_living/bloc/staff_tasks/staff_tasks_state.dart';
import 'package:vertical_living/models/task.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/widgets/task_details_dialog.dart';

import '../../services/staff/staff_tasks_service.dart';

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
    print('🚀 StaffTasksPage.build called');
    print('📋 Parameters:');
    print('  - Organization ID: "$organizationId"');
    print('  - User Role: "$userRole"');
    
    return BlocProvider(
      create: (context) {
        print('📋 Creating StaffTasksBloc and loading tasks...');
        return StaffTasksBloc()..add(LoadTasks(organizationId));
      },
      child: SafeArea(
        child: StaffTasksView(organizationId: organizationId, userRole: userRole),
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
  String selectedStatus = 'Select status';
  String selectedPriority = 'Select priority';
  String selectedDepartment = 'site';
  String selectedProject = 'All Projects';
  String selectedAssignee = 'All Assignees';
  bool isPending = false;
  bool isOverdue = false;
  bool isFiltersExpanded = false;
  DateTimeRange? dateRange;
  final TextEditingController _searchController = TextEditingController();
  final List<String> statusOptions = ['Select status', 'queued', 'in progress', 'paused', 'done'];
  final List<String> priorityOptions = ['Select priority', 'Low', 'Medium', 'High'];
  final List<String> departmentOptions = ['site', 'procurement', 'design', 'accounting'];
  List<String> projectOptions = ['All Projects'];
  List<String> assigneeOptions = ['All Assignees'];

  @override
  void initState() {
    super.initState();
    print('🚀 StaffTasksView.initState called');
    print('📋 Initial projectOptions: $projectOptions');
    print('📋 Initial assigneeOptions: $assigneeOptions');
    _searchController.addListener(_onFilterChanged);
    _loadDropdownData();
  }

  void _loadDropdownData() async {
    print('🚀 _loadDropdownData called');
    print('📋 Organization ID: "${widget.organizationId}"');
    print('📋 Current projectOptions before API call: $projectOptions');
    
    // Load projects
    print('📋 Loading projects...');
    try {
      final projectsResponse = await StaffTasksService.getProjects(
        organizationId: widget.organizationId,
      );
      
      print('📡 Projects API Response:');
      print('  - Success: ${projectsResponse.success}');
      print('  - Status Code: ${projectsResponse.statusCode}');
      print('  - Message: ${projectsResponse.message}');
      print('  - Raw Response Data Type: ${projectsResponse.data.runtimeType}');
      print('  - Raw Response Data: ${projectsResponse.data}');
      
      if (projectsResponse.success && projectsResponse.data != null) {
        print('📋 Processing successful response...');
        
        // Check if data has the expected structure
        if (projectsResponse.data is Map && projectsResponse.data.containsKey('data')) {
          final projects = projectsResponse.data['data'] as List;
          print('📋 Raw projects data: $projects');
          print('📋 Projects count: ${projects.length}');
          
          // Debug each project individually
          for (int i = 0; i < projects.length; i++) {
            print('📋 Project $i: ${projects[i]}');
            print('📋 Project $i type: ${projects[i].runtimeType}');
            if (projects[i] is Map) {
              print('📋 Project $i keys: ${projects[i].keys.toList()}');
            }
          }
          
          final projectNames = projects.map((p) {
            print('📋 Processing project: $p');
            if (p is Map && p.containsKey('projectName')) {
              final name = p['projectName'] as String;
              print('  - Extracted Project Name: "$name"');
              return name;
            } else {
              print('  - ⚠️ Project missing projectName key or not a Map: $p');
              return 'Unknown Project';
            }
          }).toList();
          
          print('📋 Extracted project names: $projectNames');
          
          setState(() {
            projectOptions = ['All Projects'] + projectNames;
          });
          print('✅ Updated projectOptions: $projectOptions');
        } else {
          print('❌ Response data structure unexpected: ${projectsResponse.data}');
        }
      } else {
        print('❌ Failed to load projects: ${projectsResponse.message}');
        print('❌ Response success: ${projectsResponse.success}');
        print('❌ Response data null: ${projectsResponse.data == null}');
      }
    } catch (e, stackTrace) {
      print('💥 Exception in _loadDropdownData (projects): $e');
      print('💥 Stack trace: $stackTrace');
    }

    // Load staff users
    print('📋 Loading staff users...');
    print('📋 Current assigneeOptions before API call: $assigneeOptions');
    
    try {
      final staffResponse = await StaffTasksService.getStaffUsers(
        organizationId: widget.organizationId,
      );
      
      print('📡 Staff API Response:');
      print('  - Success: ${staffResponse.success}');
      print('  - Status Code: ${staffResponse.statusCode}');
      print('  - Message: ${staffResponse.message}');
      print('  - Raw Response Data Type: ${staffResponse.data.runtimeType}');
      print('  - Raw Response Data: ${staffResponse.data}');
      
      if (staffResponse.success && staffResponse.data != null) {
        print('📋 Processing successful staff response...');
        
        if (staffResponse.data is Map && staffResponse.data.containsKey('data')) {
          final staff = staffResponse.data['data'] as List;
          print('📋 Raw staff data: $staff');
          print('📋 Staff count: ${staff.length}');
          
          final staffNames = staff.map((s) {
            print('📋 Processing staff: $s');
            if (s is Map && s.containsKey('staffName')) {
              final name = s['staffName'] as String;
              print('  - Extracted Staff Name: "$name"');
              return name;
            } else {
              print('  - ⚠️ Staff missing staffName key or not a Map: $s');
              return 'Unknown Staff';
            }
          }).toList();
          
          print('📋 Extracted staff names: $staffNames');
          
          setState(() {
            assigneeOptions = ['All Assignees'] + staffNames;
          });
          print('✅ Updated assigneeOptions: $assigneeOptions');
        } else {
          print('❌ Staff response data structure unexpected: ${staffResponse.data}');
        }
      } else {
        print('❌ Failed to load staff users: ${staffResponse.message}');
      }
    } catch (e, stackTrace) {
      print('💥 Exception in _loadDropdownData (staff): $e');
      print('💥 Stack trace: $stackTrace');
    }
    
    print('🏁 _loadDropdownData completed');
    print('🏁 Final projectOptions: $projectOptions');
    print('🏁 Final assigneeOptions: $assigneeOptions');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    context.read<StaffTasksBloc>().add(FilterTasks(
      searchQuery: _searchController.text,
      status: selectedStatus == 'Select status' ? null : selectedStatus,
      priority: selectedPriority == 'Select priority' ? null : selectedPriority,
      department: selectedDepartment,
      project: selectedProject == 'All Projects' ? null : selectedProject,
      pending: isPending,
      overdue: isOverdue,
      dateRange: dateRange,
    ));
  }

  void _onCheckboxChanged(bool? value, bool isPendingCheckbox) {
    setState(() {
      if (isPendingCheckbox) {
        isPending = value ?? false;
        if (isPending) {
          // Call pending tasks API when checkbox is checked
          context.read<StaffTasksBloc>().add(LoadPendingTasks(widget.organizationId));
        } else {
          // Load regular tasks when unchecked
          context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
        }
      } else {
        isOverdue = value ?? false;
      }
    });
    if (!isPendingCheckbox) {
      _onFilterChanged();
    }
  }

  void _onDateRangeSelected(DateTimeRange? range) {
    setState(() {
      dateRange = range;
    });
    _onFilterChanged();
  }

  void _showDateRangePicker() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: dateRange,
    );
    if (picked != null) {
      _onDateRangeSelected(picked);
    }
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
          selectedDepartment = value ?? 'site';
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

  void _deleteTask(String taskId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<StaffTasksBloc>().add(DeleteTask(taskId));
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Row(
          children: [
            const Icon(Icons.task_alt, color: Color(0xFF2563EB)),
            const SizedBox(width: 12),
            Text(
              'Tasks',
              style: TextStyle(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF2563EB)),
            onPressed: () {
              // Navigate to create task form
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<StaffTasksBloc, StaffTasksState>(
          listener: (context, state) {
            if (state is StaffTasksError) {
              ToastHelper.showError(state.message);
            } else if (state is TasksLoaded) {
              ToastHelper.showSuccess('Tasks updated');
            } else if (state is TaskDeleted) {
              ToastHelper.showSuccess('Task deleted successfully');
            }
          },
          builder: (context, state) {
            if (state is TasksLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getSpacing(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  _buildSearchBar(responsive),
                  const SizedBox(height: 20),
                  // Checkboxes
                  _buildCheckboxes(responsive),
                  const SizedBox(height: 20),
                  // Filters Section
                  _buildFiltersSection(responsive),
                  const SizedBox(height: 20),
                  // Data Table
                  _buildDataTable(responsive, state),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchBar(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          labelText: 'Get your tasks here',
          prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxes(ResponsiveHelper responsive) {
    return Container(
      padding: responsive.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Show pending checkbox only for staff users
          if (widget.userRole == 'staff') ...[
            Checkbox(
              value: isPending,
              onChanged: (value) => _onCheckboxChanged(value, true),
            ),
            Text('Pending Tasks', style: TextStyle(fontSize: responsive.getFontSize(14))),
            const Spacer(),
          ],
          Checkbox(
            value: isOverdue,
            onChanged: (value) => _onCheckboxChanged(value, false),
          ),
          Text('Overdue', style: TextStyle(fontSize: responsive.getFontSize(14))),
        ],
      ),
    );
  }

  Widget _buildFiltersSection(ResponsiveHelper responsive) {
    return Container(
      padding: responsive.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              setState(() {
                isFiltersExpanded = !isFiltersExpanded;
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F2937),
                  ),
                ),
                Icon(
                  isFiltersExpanded ? Icons.expand_less : Icons.expand_more,
                  color: const Color(0xFF1F2937),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [
                const SizedBox(height: 16),
                if (responsive.isSmallScreen)
                  Column(children: [
                    _buildStatusDropdown(responsive),
                    const SizedBox(height: 12),
                    _buildPriorityDropdown(responsive),
                    const SizedBox(height: 12),
                    _buildDateField(responsive),
                    const SizedBox(height: 12),
                    _buildDepartmentDropdown(responsive),
                    const SizedBox(height: 12),
                    _buildProjectDropdown(responsive),
                    const SizedBox(height: 12),
                    _buildAssigneeDropdown(responsive),
                  ])
                else
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _buildStatusDropdown(responsive),
                      _buildPriorityDropdown(responsive),
                      _buildDateField(responsive),
                      _buildDepartmentDropdown(responsive),
                      _buildProjectDropdown(responsive),
                      _buildAssigneeDropdown(responsive),
                    ],
                  ),
              ],
            ),
            crossFadeState: isFiltersExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 180,
      child: DropdownButtonFormField<String>(
        value: selectedStatus,
        decoration: InputDecoration(
          labelText: 'Status',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
        onChanged: (value) => _onDropdownChanged('status', value),
      ),
    );
  }

  Widget _buildPriorityDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 180,
      child: DropdownButtonFormField<String>(
        value: selectedPriority,
        decoration: InputDecoration(
          labelText: 'Priority',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: priorityOptions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
        onChanged: (value) => _onDropdownChanged('priority', value),
      ),
    );
  }

  Widget _buildDateField(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 180,
      child: TextFormField(
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'Date',
          suffixIcon: const Icon(Icons.calendar_today),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        controller: TextEditingController(
          text: dateRange != null ? '${DateFormat('dd/MM/yyyy').format(dateRange!.start)} - ${DateFormat('dd/MM/yyyy').format(dateRange!.end)}' : '',
        ),
        onTap: _showDateRangePicker,
      ),
    );
  }

  Widget _buildDepartmentDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 180,
      child: DropdownButtonFormField<String>(
        value: selectedDepartment,
        decoration: InputDecoration(
          labelText: 'Department',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: departmentOptions.map((d) => DropdownMenuItem(value: d, child: Text(d.capitalize()))).toList(),
        onChanged: (value) => _onDropdownChanged('department', value),
      ),
    );
  }

  Widget _buildProjectDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 180,
      child: DropdownButtonFormField<String>(
        value: selectedProject,
        decoration: InputDecoration(
          labelText: 'Project',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: projectOptions.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
        onChanged: (value) => _onDropdownChanged('project', value),
      ),
    );
  }

  Widget _buildAssigneeDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 180,
      child: DropdownButtonFormField<String>(
        value: selectedAssignee,
        decoration: InputDecoration(
          labelText: 'Assignee',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: assigneeOptions.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
        onChanged: (value) => _onDropdownChanged('assignee', value),
      ),
    );
  }

  Widget _buildDataTable(ResponsiveHelper responsive, StaffTasksState state) {
    List<Task> tasks = [];
    if (state is TasksLoaded) {
      tasks = state.tasks;
    }
    return Container(
      padding: responsive.getCardPadding(),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tasks (${tasks.length})', style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w700, color: const Color(0xFF1F2937))),
          const SizedBox(height: 16),
          if (tasks.isEmpty)
            Center(child: Padding(padding: EdgeInsets.all(responsive.getSpacing(32)), child: Text('No tasks found', style: TextStyle(fontSize: responsive.getFontSize(14), color: const Color(0xFF9CA3AF)))))
          else
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(
              columns: [
                DataColumn(label: Text('Task Name', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Description', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Priority', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Due Date', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Department', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Project', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Assigned To', style: TextStyle(fontWeight: FontWeight.w600))),
                DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.w600))),
              ],
              rows: tasks.map((task) => DataRow(cells: [
                DataCell(
                  InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => TaskDetailsDialog(
                          task: task,
                          projectId: task.id, // Using task ID as project ID for now
                          organizationId: widget.organizationId,
                        ),
                      );
                    },
                    child: Text(
                      task.title,
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                DataCell(Text(task.description, maxLines: 2, overflow: TextOverflow.ellipsis)),
                DataCell(_buildStatusChip(task.status)),
                DataCell(_buildPriorityChip(task.priority)),
                DataCell(Text(task.dueDate)),
                DataCell(Text(task.department.capitalize())),
                DataCell(Text(task.project)),
                DataCell(Text(task.assignedTo)),
                DataCell(Row(children: [IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () {}), IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () => _deleteTask(task.id))])),
              ])).toList(),
            )),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: _getStatusColor(status), borderRadius: BorderRadius.circular(12)),
      child: Text(status, style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Widget _buildPriorityChip(String priority) {
    Color color = Colors.grey;
    if (priority == 'High') color = Colors.red;
    else if (priority == 'Medium') color = Colors.orange;
    else if (priority == 'Low') color = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(priority, style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'queued': return Colors.grey;
      case 'in progress': return Colors.blue;
      case 'paused': return Colors.orange;
      case 'done': return Colors.green;
      default: return Colors.grey;
    }
  }
}

extension StringExtension on String {
  String capitalize() => "${this[0].toUpperCase()}${substring(1)}";
}
