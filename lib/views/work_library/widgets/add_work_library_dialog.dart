import 'package:flutter/material.dart';
import 'package:vertical_living/services/work_library_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class AddWorkLibraryDialog extends StatefulWidget {
  final String organizationId;

  const AddWorkLibraryDialog({Key? key, required this.organizationId})
      : super(key: key);

  @override
  _AddWorkLibraryDialogState createState() => _AddWorkLibraryDialogState();
}

class _AddWorkLibraryDialogState extends State<AddWorkLibraryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _workNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<Map<String, dynamic>> _tasks = [];
  bool _isCreating = false;

  @override
  void dispose() {
    _workNameController.dispose();
    _descriptionController.dispose();
    // Dispose all created controllers
    for (var task in _tasks) {
      task['taskController'].dispose();
      task['timeController'].dispose();
      for (var subtask in task['subtasks']) {
        subtask['subtaskController'].dispose();
      }
    }
    super.dispose();
  }

  void _addTask() {
    setState(() {
      _tasks.add({
        'title': '',
        'estimatedTimeInMinutes': 0,
        'subtasks': [],
        'taskController': TextEditingController(),
        'timeController': TextEditingController(text: '0'),
      });
    });
  }

  void _addSubtask(int taskIndex) {
    setState(() {
      _tasks[taskIndex]['subtasks'].add({
        'title': '',
        'subtaskController': TextEditingController(),
      });
    });
  }

  void _createWork() async {
    if (_isCreating) return;
    if (_formKey.currentState!.validate()) {
      setState(() => _isCreating = true);

      final apiTasks = _tasks.map((task) {
        return {
          'title': task['taskController'].text,
          'estimatedTimeInMinutes': int.tryParse(task['timeController'].text) ?? 0,
          'subtasks': (task['subtasks'] as List).map((subtask) {
            return {'title': subtask['subtaskController'].text};
          }).toList(),
        };
      }).toList();

      final result = await WorkLibraryService.createWork(
        organizationId: widget.organizationId,
        workName: _workNameController.text,
        description: _descriptionController.text,
        tasks: apiTasks,
      );

      setState(() => _isCreating = false);

      if (result['ok'] == true) {
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create: ${result['message']}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    return AlertDialog(
      title: const Text('Add New Work Library'),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: responsive.isMobile
              ? double.maxFinite
              : MediaQuery.of(context).size.width * 0.5,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderFields(responsive),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Tasks',
                      style: Theme.of(context).textTheme.titleMedium),
                  ElevatedButton.icon(
                    onPressed: _addTask,
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Task'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: _buildTasksList(responsive),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel')),
        ElevatedButton.icon(
          onPressed: _createWork,
          icon: _isCreating
              ? const SizedBox.shrink()
              : const Icon(Icons.add_circle),
          label:
              _isCreating ? const Text('Creating...') : const Text('Create Work'),
        ),
      ],
    );
  }

  Widget _buildHeaderFields(ResponsiveHelper responsive) {
    return responsive.isMobile
        ? Column(
            children: [
              TextFormField(
                controller: _workNameController,
                decoration: const InputDecoration(
                    labelText: 'Work Name', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Work Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                    labelText: 'Description', border: OutlineInputBorder()),
              ),
            ],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _workNameController,
                  decoration: const InputDecoration(
                      labelText: 'Work Name', border: OutlineInputBorder()),
                  validator: (v) => v!.isEmpty ? 'Work Name is required' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                      labelText: 'Description', border: OutlineInputBorder()),
                ),
              ),
            ],
          );
  }

  List<Widget> _buildTasksList(ResponsiveHelper responsive) {
    return List.generate(_tasks.length, (taskIndex) {
      final task = _tasks[taskIndex];

      return Card(
        elevation: 1,
        margin: const EdgeInsets.symmetric(vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.delete, size: 16),
                    label: const Text("Delete"),
                    onPressed: () => setState(() => _tasks.removeAt(taskIndex)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              responsive.isMobile ? Column(
                children: [
                  TextFormField(
                    controller: task['taskController'],
                    decoration: const InputDecoration(
                        labelText: 'Task Title',
                        border: OutlineInputBorder(),
                        hintText: 'e.g. Plywood installation'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: task['timeController'],
                    decoration: const InputDecoration(
                        labelText: 'Estimated (min)',
                        border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ) :
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: task['taskController'],
                      decoration: const InputDecoration(
                          labelText: 'Task Title',
                          border: OutlineInputBorder(),
                          hintText: 'e.g. Plywood installation'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: task['timeController'],
                      decoration: const InputDecoration(
                          labelText: 'Estimated (min)',
                          border: OutlineInputBorder()),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Subtasks',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              ..._buildSubtasksListForTask(taskIndex),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _addSubtask(taskIndex),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Subtask'),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  List<Widget> _buildSubtasksListForTask(int taskIndex) {
    final subtasks = _tasks[taskIndex]['subtasks'] as List;
    return List.generate(subtasks.length, (subtaskIndex) {
      final subtask = subtasks[subtaskIndex];
      return Padding(
        padding: const EdgeInsets.only(top: 8.0),
        child: Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: subtask['subtaskController'],
                decoration: const InputDecoration(
                  labelText: 'Subtask title',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ),
            IconButton(
              icon:
                  const Icon(Icons.delete_forever, color: Colors.red, size: 22),
              onPressed: () =>
                  setState(() => subtasks.removeAt(subtaskIndex)),
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
          ],
        ),
      );
    });
  }
}
