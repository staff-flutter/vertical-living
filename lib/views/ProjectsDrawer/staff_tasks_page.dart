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
import 'package:vertical_living/views/ProjectsDrawer/add_task_dialog.dart';
import 'package:vertical_living/views/ProjectsDrawer/view_edit_task_page.dart';
import 'package:vertical_living/services/staff/satff_tasks_all_apis.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';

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
      create: (context) {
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
  String selectedDepartment = 'Select Department';
  String selectedProject = 'All Projects';
  String selectedAssignee = 'All Assignees';
  bool isPending = false;
  bool isOverdue = false;
  bool isDependencies = false;
  bool isFiltersExpanded = false;
  DateTimeRange? dateRange;
  final TextEditingController _searchController = TextEditingController();
  final List<String> statusOptions = ['Select status', 'queued', 'in progress', 'paused', 'done'];
  final List<String> priorityOptions = ['Select priority', 'Low', 'Medium', 'High'];
  final List<String> departmentOptions = ['Select Department', 'site', 'procurement', 'design', 'accounting'];
  List<String> projectOptions = ['All Projects'];
  List<String> assigneeOptions = ['All Assignees'];
  List<String> workLibraryOptions = ['Select library'];

  @override
  void initState() {
    super.initState();

    _searchController.addListener(_onFilterChanged);
    _loadDropdownData();
    // Load tasks when page initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
    });
  }

  void _loadDropdownData() async {
    // Load projects using ApiService
    try {
      final projectsResponse = await ApiService().getProjects(widget.organizationId);
      if (projectsResponse.success && projectsResponse.data != null) {
        final projects = List<Map<String, dynamic>>.from(projectsResponse.data!);
        final projectNames = projects.map((p) => p['projectName']?.toString() ?? 'Unknown Project').toList();
        setState(() {
          projectOptions = ['All Projects'] + projectNames;
        });
      }
    } catch (e) {
      }

    // Load staff users using ApiService
    try {
      final staffResponse = await ApiService().getStaffsOfOrganization(orgId: widget.organizationId);
      if (staffResponse.success && staffResponse.data != null) {
        final staff = staffResponse.data!;
        final staffNames = staff.map((s) => s['staffName']?.toString() ?? 'Unknown Staff').toList();
        setState(() {
          assigneeOptions = ['All Assignees'] + staffNames;
        });
      }
    } catch (e) {
      }

    // Load work libraries using WorkLibraryApiService
    try {
      final workLibraryResponse = await WorkLibraryApiService.getAllWorkLibraries(widget.organizationId);
      if (workLibraryResponse.success && workLibraryResponse.data != null) {
        final responseData = workLibraryResponse.data;
        List<Map<String, dynamic>> libraries = [];

        // The actual work libraries are in responseData['data']
        if (responseData is Map && responseData!['data'] is List) {
          libraries = (responseData['data'] as List).cast<Map<String, dynamic>>();
        }

        final libraryNames = libraries.map((l) => l['workName']?.toString() ?? 'Unknown Library').toList();
        setState(() {
          workLibraryOptions = ['Select library'] + libraryNames;
        });
      }
    }
    catch (e) {
      }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    context.read<StaffTasksBloc>().add(FilterTasks(
          organizationId: widget.organizationId,
          searchQuery: _searchController.text,
          status: selectedStatus == 'Select status' ? '' : selectedStatus,
          priority: selectedPriority == 'Select priority' ? '' : selectedPriority,
          department: selectedDepartment == 'Select Department' ? '' : selectedDepartment,
          project: selectedProject == 'All Projects' ? '' : selectedProject,
          pending: isPending,
          overdue: isOverdue,
          dependencies: isDependencies,
          dateRange: dateRange,
        ));
  }

  void _onCheckboxChanged(bool? value, bool? isPendingCheckbox) {
    setState(() {
      if (isPendingCheckbox == true) {
        isPending = value ?? false;
        if (isPending) {
          // Call pending tasks API when checkbox is checked
          context.read<StaffTasksBloc>().add(LoadPendingTasks(widget.organizationId));
        } else {
          // Load regular tasks when unchecked
          context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
        }
      } else if (isPendingCheckbox == false) {
        isOverdue = value ?? false;
      } else {
        isDependencies = value ?? false;
      }
    });
    if (isPendingCheckbox != true) {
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

  void _deleteTask(String taskId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final result = await StaffTaskApiService.deleteMainTask(taskId);
              if (mounted) {
                if (result.success) {
                  ToastHelper.showSuccess('Task deleted successfully');
                  context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
                } else {
                  ToastHelper.showError(result.message);
                }
              }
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.task_alt_rounded, color: Color(0xFF2196F3), size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'Staff Tasks',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Task', style: TextStyle(fontWeight: FontWeight.w500)),
              onPressed: () async {
                final result = await showDialog(
                  context: context,
                  builder: (_) => AssignTasksScreen(
                    projects: projectOptions.where((p) => p != 'All Projects').toList(),
                    assignees: assigneeOptions.where((a) => a != 'All Assignees').toList(),
                    workLibraries: workLibraryOptions,
                    organizationId: widget.organizationId,
                  ),
                );
                // Refresh tasks when dialog closes
                if (result == true && mounted) {
                  context.read<StaffTasksBloc>().add(LoadTasks(widget.organizationId));
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2196F3),
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: const Color(0xFF2196F3).withOpacity(0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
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
                  // Task Cards
                  _buildTaskCards(responsive, state),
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search tasks by name, description, or assignee...',
            hintStyle: TextStyle(color: Colors.grey[500]),
            prefixIcon: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF2196F3).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.search_rounded, color: Color(0xFF2196F3), size: 20),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.grey[100],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxes(ResponsiveHelper responsive) {
    return Container(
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
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
          if (widget.userRole == 'staff')
            _buildCustomCheckbox(
              value: isPending,
              onChanged: (value) => _onCheckboxChanged(value, true),
              label: 'Pending Tasks',
              color: const Color(0xFFFF9800),
              icon: Icons.pending_actions_rounded,
            ),
          _buildCustomCheckbox(
            value: isOverdue,
            onChanged: (value) => _onCheckboxChanged(value, false),
            label: 'Overdue',
            color: const Color(0xFFF44336),
            icon: Icons.schedule_rounded,
          ),
          _buildCustomCheckbox(
            value: isDependencies,
            onChanged: (value) => _onCheckboxChanged(value, null),
            label: 'Dependencies',
            color: const Color(0xFF9C27B0),
            icon: Icons.account_tree_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomCheckbox({
    required bool value,
    required Function(bool?) onChanged,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: value ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: value ? color : Colors.grey[300]!,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              value ? Icons.check_circle_rounded : icon,
              color: value ? color : Colors.grey[600],
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: value ? color : Colors.grey[700],
                fontWeight: value ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersSection(ResponsiveHelper responsive) {
    return Container(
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
          InkWell(
            onTap: () {
              setState(() {
                isFiltersExpanded = !isFiltersExpanded;
              });
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2196F3).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.filter_list_rounded, color: Color(0xFF2196F3), size: 16),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Filters',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    isFiltersExpanded ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                    color: Colors.grey[600],
                    size: 20,
                  ),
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
      width: responsive.isSmallScreen ? double.infinity : 200,
      child: DropdownButtonFormField<String>(
        value: selectedStatus,
        decoration: InputDecoration(
          labelText: 'Status',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: statusOptions.map((s) => DropdownMenuItem(
          value: s,
          child: Text(s, overflow: TextOverflow.ellipsis),
        )).toList(),
        onChanged: (value) => _onDropdownChanged('status', value),
      ),
    );
  }

  Widget _buildPriorityDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 200,
      child: DropdownButtonFormField<String>(
        value: selectedPriority,
        decoration: InputDecoration(
          labelText: 'Priority',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: priorityOptions.map((p) => DropdownMenuItem(
          value: p,
          child: Text(p, overflow: TextOverflow.ellipsis),
        )).toList(),
        onChanged: (value) => _onDropdownChanged('priority', value),
      ),
    );
  }

  Widget _buildDateField(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 200,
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
      width: responsive.isSmallScreen ? double.infinity : 200,
      child: DropdownButtonFormField<String>(
        value: selectedDepartment,
        decoration: InputDecoration(
          labelText: 'Department',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: departmentOptions.map((d) => DropdownMenuItem(
          value: d,
          child: Text(
            d == 'Select Department' ? d : d.capitalize(),
            overflow: TextOverflow.ellipsis,
          ),
        )).toList(),
        onChanged: (value) => _onDropdownChanged('department', value),
      ),
    );
  }

  Widget _buildProjectDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 200,
      child: DropdownButtonFormField<String>(
        value: selectedProject,
        decoration: InputDecoration(
          labelText: 'Project',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: projectOptions.map((p) => DropdownMenuItem(
          value: p,
          child: Text(p, overflow: TextOverflow.ellipsis),
        )).toList(),
        onChanged: (value) => _onDropdownChanged('project', value),
      ),
    );
  }

  Widget _buildAssigneeDropdown(ResponsiveHelper responsive) {
    return SizedBox(
      width: responsive.isSmallScreen ? double.infinity : 200,
      child: DropdownButtonFormField<String>(
        value: selectedAssignee,
        decoration: InputDecoration(
          labelText: 'Assignee',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
        items: assigneeOptions.map((a) => DropdownMenuItem(
          value: a,
          child: Text(a, overflow: TextOverflow.ellipsis),
        )).toList(),
        onChanged: (value) => _onDropdownChanged('assignee', value),
      ),
    );
  }

  Widget _buildTaskCards(ResponsiveHelper responsive, StaffTasksState state) {
    List<Task> tasks = [];
    if (state is TasksLoaded) {
      tasks = state.tasks;
      }
    return Container(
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Icon(Icons.list_alt_rounded, color: Color(0xFF4CAF50), size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                'Tasks (${tasks.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (tasks.isEmpty)

            Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(Icons.task_outlined, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'No tasks found',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try adjusting your filters or create a new task',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                final task = tasks[index];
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
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        if (task.id.isEmpty) {
                          ToastHelper.showError('Task ID is empty');
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ViewEditTaskPage(
                              taskId: task.id,
                              organizationId: widget.organizationId,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    task.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black87,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    _buildStatusChip(task.status),
                                    const SizedBox(width: 8),
                                    IconButton(
                                      onPressed: () => _deleteTask(task.id),
                                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (task.description.isNotEmpty)
                               Text(
                                task.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                // if (task.assignedTo.isNotEmpty)
                                  _buildInfoChip(icon: Icons.person_outline, label: task.assignedTo , color: Colors.blue),
                                if (task.project.isNotEmpty)
                                  _buildInfoChip(icon: Icons.work_outline, label: task.project, color: Colors.green),
                                if (task.dueDate.isNotEmpty)
                                  _buildInfoChip(icon: Icons.schedule, label: _formatDate(task.dueDate), color: Colors.orange),
                                _buildPriorityChip(task.priority),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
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
    if (priority == 'high') color = Colors.red;
    if (priority == 'medium') color = Colors.orange;
    if (priority == 'low') color = Colors.green;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
      child: Text(priority, style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label, Color? color}) {
    if (label.isEmpty) label='UnAssigned';
    final chipColor = color ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: chipColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: chipColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMM dd').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'queued':
        return Colors.purple.shade300;
      case 'in progress':
        return Colors.blue;
      case 'paused':
        return Colors.orange;
      case 'done':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
