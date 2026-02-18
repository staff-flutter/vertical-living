import 'package:flutter/material.dart';
import 'package:vertical_living/services/work_library_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class WorkLibraryDetailsPage extends StatefulWidget {
  final String workId;
  final String userRole;
  final String organisationId;

  const WorkLibraryDetailsPage({
    Key? key,
    required this.workId,
    required this.userRole,
    required this.organisationId,
  }) : super(key: key);

  @override
  _WorkLibraryDetailsPageState createState() => _WorkLibraryDetailsPageState();
}

class _WorkLibraryDetailsPageState extends State<WorkLibraryDetailsPage> {
  Map<String, dynamic>? _originalWorkData;

  // Editing state
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  
  // Page-level controllers
  final _workNameController = TextEditingController();
  final _descriptionController = TextEditingController();

  // Data stores
  List<Map<String, dynamic>> _tasks = [];
  final List<String> _deletedTaskIds = [];
  final List<String> _deletedSubtaskIds = [];

  @override
  void initState() {
    super.initState();
    _fetchWorkDetails();
  }

  @override
  void dispose() {
    _workNameController.dispose();
    _descriptionController.dispose();
    _disposeTaskControllers(_tasks);
    super.dispose();
  }

  Future<void> _fetchWorkDetails() async {
    setState(() => _isLoading = true);
    final result = await WorkLibraryService.getSingleWork(widget.workId);
    if (mounted) {
      if (result['ok'] == true) {
        setState(() {
          _originalWorkData = result['data'];
          _initializeFormState(_originalWorkData!);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Failed to load details')),
        );
      }
    }
  }

  void _initializeFormState(Map<String, dynamic> data) {
    _workNameController.text = data['workName'] ?? '';
    _descriptionController.text = data['description'] ?? '';
    
    // Clear old controllers before creating new ones
    _disposeTaskControllers(_tasks);

    _tasks = (data['tasks'] as List<dynamic>? ?? []).map((task) {
      final taskMap = Map<String, dynamic>.from(task);
      taskMap['_taskController'] = TextEditingController(text: task['title']);
      taskMap['_timeController'] = TextEditingController(text: task['estimatedTimeInMinutes']?.toString() ?? '0');
      taskMap['subtasks'] = (task['subtasks'] as List<dynamic>? ?? [])
          .map((subtask) {
            final subtaskMap = Map<String, dynamic>.from(subtask);
            subtaskMap['_subtaskController'] = TextEditingController(text: subtask['title']);
            return subtaskMap;
          }).toList();
      return taskMap;
    }).toList();

    _deletedTaskIds.clear();
    _deletedSubtaskIds.clear();
  }

  void _disposeTaskControllers(List<Map<String, dynamic>> tasks) {
     for (var task in tasks) {
      (task['_taskController'] as TextEditingController?)?.dispose();
      (task['_timeController'] as TextEditingController?)?.dispose();
      final subtasks = task['subtasks'] as List<dynamic>?;
      if (subtasks != null) {
        for (var subtask in subtasks) {
           (subtask['_subtaskController'] as TextEditingController?)?.dispose();
        }
      }
    }
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
      // If cancelling edits, revert to original state
      if (!_isEditing && _originalWorkData != null) {
        _initializeFormState(_originalWorkData!);
      }
    });
  }

  void _addNewTask() {
    setState(() {
      _tasks.add({
        '_isNew': true,
        'subtasks': [],
        '_taskController': TextEditingController(),
        '_timeController': TextEditingController(text: '0'),
      });
    });
  }

  void _deleteTask(int index, Map<String, dynamic> task) {
    setState(() {
      // If it's not a new task, track its ID for deletion
      if (task['_id'] != null && task['_isNew'] != true) {
        _deletedTaskIds.add(task['_id']);
      }
      // Dispose controllers before removing
      (task['_taskController'] as TextEditingController?)?.dispose();
      (task['_timeController'] as TextEditingController?)?.dispose();
      for (var subtask in (task['subtasks'] as List<dynamic>)){
        (subtask['_subtaskController'] as TextEditingController?)?.dispose();
      }
      _tasks.removeAt(index);
    });
  }

  void _addNewSubtask(int taskIndex) {
    setState(() {
      final subtasks = _tasks[taskIndex]['subtasks'] as List<dynamic>;;
      subtasks.add({
        '_isNew': true,
        '_subtaskController': TextEditingController(),
      });
    });
  }

  void _deleteSubtask(int taskIndex, int subtaskIndex) {
    setState(() {
      final subtask = _tasks[taskIndex]['subtasks'][subtaskIndex];
      // If it's not a new subtask, track its ID for deletion
      if (subtask['_id'] != null && subtask['_isNew'] != true) {
        _deletedSubtaskIds.add(subtask['_id']);
        }
      (subtask['_subtaskController'] as TextEditingController?)?.dispose();
      _tasks[taskIndex]['subtasks'].removeAt(subtaskIndex);
    });
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;
    setState(() => _isSaving = true);

    // Build complete payload with all required fields
    final Map<String, dynamic> payload = {
      'workName': _workNameController.text,
      'description': _descriptionController.text,
      'tags': _originalWorkData?['tags'] ?? [],
      'addTasks': [],
      'deleteTaskIds': [],
      'updateTasks': [],
      'addSubtasks': [],
      'deleteSubtaskIds': [],
      'updateSubtasks': [],
    };

    // 1. New tasks
    final newTasks = _tasks.where((t) => t['_isNew'] == true).map((t) {
      return {
        'title': (t['_taskController'] as TextEditingController).text,
        'estimatedTimeInMinutes': int.tryParse((t['_timeController'] as TextEditingController).text) ?? 0,
        'subtasks': (t['subtasks'] as List).map((st) => {
          'title': (st['_subtaskController'] as TextEditingController).text,
          'estimatedTimeInMinutes': 0,
        }).toList(),
      };
    }).toList();
    payload['addTasks'] = newTasks;

    // 2. Deleted task IDs
    payload['deleteTaskIds'] = _deletedTaskIds;

    // 3. Process existing tasks
    final originalTaskMap = {for (var t in (_originalWorkData?['tasks'] as List? ?? [])) t['_id']: t};
    List<Map<String, dynamic>> updatedTasks = [];
    List<Map<String, dynamic>> addedSubtasks = [];
    List<Map<String, dynamic>> updatedSubtasks = [];

    for (final task in _tasks.where((t) => t['_id'] != null)) {
      final taskId = task['_id'];
      final originalTask = originalTaskMap[taskId];
      final taskController = task['_taskController'] as TextEditingController;
      final timeController = task['_timeController'] as TextEditingController;

      // Always include existing tasks in updateTasks
      updatedTasks.add({
        '_id': taskId,
        'title': taskController.text,
        'estimatedTimeInMinutes': int.tryParse(timeController.text) ?? 0,
      });

      // New subtasks for existing tasks
      final newSubtasks = (task['subtasks'] as List).where((st) => st['_isNew'] == true).map((st) => {
        'title': (st['_subtaskController'] as TextEditingController).text,
        'estimatedTimeInMinutes': 0,
      }).toList();
      if (newSubtasks.isNotEmpty) {
        addedSubtasks.add({'taskId': taskId, 'subtasks': newSubtasks});
      }

      // Updated existing subtasks (exclude deleted ones)
      for (final subtask in (task['subtasks'] as List).where((st) => st['_id'] != null && !_deletedSubtaskIds.contains(st['_id']))) {
        final subtaskController = subtask['_subtaskController'] as TextEditingController;
        updatedSubtasks.add({
          'taskId': taskId,
          'subtaskId': subtask['_id'],
          'title': subtaskController.text,
          'estimatedTimeInMinutes': 0,
        });
      }
    }

    payload['updateTasks'] = updatedTasks;
    payload['addSubtasks'] = addedSubtasks;
    // Convert deleted subtask IDs to the format expected by the API
    final deleteSubtaskIds = [];
    for (final subtaskId in _deletedSubtaskIds) {
      // Find the task that contains this subtask
      for (final originalTask in (_originalWorkData?['tasks'] as List? ?? [])) {
        final subtasks = originalTask['subtasks'] as List? ?? [];
        for (final subtask in subtasks) {
          if (subtask['_id'] == subtaskId) {
            deleteSubtaskIds.add({
              'taskId': originalTask['_id'],
              'subtaskId': subtaskId,
            });
            break;
          }
        }
      }
    }
    payload['deleteSubtaskIds'] = deleteSubtaskIds;
    payload['updateSubtasks'] = updatedSubtasks;

    final result = await WorkLibraryService.updateWork(widget.workId, payload: payload);
    if (mounted) {
      setState(() => _isSaving = false);
      if (result['ok'] == true) {
        setState(() => _isEditing = false);
        await _fetchWorkDetails();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Changes saved successfully!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: ${result['message']}')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final canEdit = ['owner', 'staff', 'cto'].contains(widget.userRole.toLowerCase());

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Workflow Details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF2563EB),
        foregroundColor: Colors.white,
        elevation: 2,
        leading: BackButton(onPressed: () => Navigator.pop(context, true), color: Colors.white),
        actions: [
          if (!_isLoading && canEdit)
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: ElevatedButton(
                onPressed: _toggleEditing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isEditing ? Colors.red[600] : Colors.white,
                  foregroundColor: _isEditing ? Colors.white : const Color(0xFF2563EB),
                  elevation: 0,
                ),
                child: Text(_isEditing ? 'Cancel' : 'Edit'),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _originalWorkData == null
              ? const Center(child: Text('Could not load work details.'))
              : Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(responsive.getSpacing(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeaderFields(responsive),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tasks',
                                style: TextStyle(
                                  fontSize: responsive.getFontSize(20),
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1F2937),
                                ),
                              ),
                              if (_isEditing)
                                ElevatedButton.icon(
                                  onPressed: _addNewTask,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text('Add Task'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF10B981),
                                    foregroundColor: Colors.white,
                                    elevation: 2,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildTasksList(responsive),
                        if (_isEditing)
                          Padding(
                            padding: const EdgeInsets.only(top: 24.0),
                            child: Center(
                              child: ElevatedButton.icon(
                                onPressed: _saveChanges,
                                icon: _isSaving ? const SizedBox.shrink() : const Icon(Icons.save),
                                label: _isSaving ? const Text('Saving...') : const Text('Save All Changes'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                            ),
                          )
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildHeaderFields(ResponsiveHelper responsive) {
    return responsive.isMobile
        ? Column(
            children: [
              _buildWorkNameField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildWorkNameField()),
              const SizedBox(width: 16),
              Expanded(child: _buildDescriptionField()),
            ],
          );
  }

  Widget _buildWorkNameField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: TextFormField(
        controller: _workNameController,
        enabled: _isEditing,
        style: const TextStyle(color: Color(0xFF1F2937), fontSize: 16),
        decoration: InputDecoration(
          labelText: 'Work Name',
          labelStyle: TextStyle(color: _isEditing ? const Color(0xFF2563EB) : Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
          ),
          filled: true,
          fillColor: _isEditing ? Colors.white : Colors.grey[50],
        ),
        validator: (val) =>
            val == null || val.isEmpty ? 'Work Name is required' : null,
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: TextFormField(
        controller: _descriptionController,
        enabled: _isEditing,
        maxLines: 3,
        style: const TextStyle(color: Color(0xFF1F2937), fontSize: 16),
        decoration: InputDecoration(
          labelText: 'Description',
          labelStyle: TextStyle(color: _isEditing ? const Color(0xFF2563EB) : Colors.grey[600]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
          ),
          filled: true,
          fillColor: _isEditing ? Colors.white : Colors.grey[50],
        ),
      ),
    );
  }

  Widget _buildTasksList(ResponsiveHelper responsive) {
    if (_tasks.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        margin: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
        ),
        child: Column(
          children: [
            Icon(Icons.task_alt, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No tasks yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a task to get started!',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _tasks.length,
      itemBuilder: (context, index) {
        return _buildTaskCard(_tasks[index], index, responsive);
      },
    );
  }

  Widget _buildTaskCard(
      Map<String, dynamic> task, int taskIndex, ResponsiveHelper responsive) {
        
    final taskTitleController = task['_taskController'] as TextEditingController;
    final estimatedTimeController = task['_timeController'] as TextEditingController;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Task ${taskIndex + 1}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                if (_isEditing)
                  ElevatedButton.icon(
                    onPressed: () => _deleteTask(taskIndex, task),
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text('Delete Task'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
              ],
            ),
            const Divider(height: 24),
            responsive.isMobile
                ? Column(
                    children: [
                      _buildTaskTitleField(taskTitleController, task),
                      const SizedBox(height: 16),
                      _buildEstimatedTimeField(estimatedTimeController, task),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildTaskTitleField(taskTitleController, task)),
                      const SizedBox(width: 16),
                      Expanded(
                          child: _buildEstimatedTimeField(
                              estimatedTimeController, task)),
                    ],
                  ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 const Text('Subtasks', style: TextStyle(fontWeight: FontWeight.w500)),
                 if (_isEditing)
                    TextButton.icon(
                      onPressed: () => _addNewSubtask(taskIndex),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Subtask'),
                    ),
              ],
            ),
            const SizedBox(height: 8),
            _buildSubtasksList(taskIndex, responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskTitleField(TextEditingController controller, Map<String, dynamic> task) {
     return TextFormField(
      controller: controller,
      enabled: _isEditing,
      decoration: const InputDecoration(
        labelText: 'Task Title',
        border: OutlineInputBorder(),
      ),
      validator: (val) => val == null || val.isEmpty ? 'Task title is required' : null,
    );
  }
  
  Widget _buildEstimatedTimeField(TextEditingController controller, Map<String, dynamic> task) {
    return TextFormField(
      controller: controller,
      enabled: _isEditing,
      decoration: const InputDecoration(
        labelText: 'Estimated Time (min)',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
    );
  }

  Widget _buildSubtasksList(int taskIndex, ResponsiveHelper responsive) {
    final subtasks = _tasks[taskIndex]['subtasks'] as List<dynamic>? ?? [];
    if (subtasks.isEmpty && !_isEditing) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Text("No subtasks for this task.", style: TextStyle(color: Colors.grey)),
      );
    }
    return Column(
      children: List.generate(subtasks.length, (subtaskIndex) {
        final subtask = subtasks[subtaskIndex];
        final subtaskTitleController = subtask['_subtaskController'] as TextEditingController;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: subtaskTitleController,
                  enabled: _isEditing,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                   validator: (val) => val == null || val.isEmpty ? 'Subtask cannot be empty' : null,
                ),
              ),
              if (_isEditing)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red, size: 22),
                  onPressed: () =>
                      _deleteSubtask(taskIndex, subtaskIndex),
                  padding: const EdgeInsets.all(4),
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
        );
      }),
    );
  }
}
