// import 'package:flutter/material.dart';
// import 'package:vertical_living/services/work_library_service.dart';
// import 'package:vertical_living/utils/responsive_helper.dart';

// class AddWorkLibraryDialog extends StatefulWidget {
//   final String organizationId;

//   const AddWorkLibraryDialog({Key? key, required this.organizationId})
//       : super(key: key);

//   @override
//   _AddWorkLibraryDialogState createState() => _AddWorkLibraryDialogState();
// }

// class _AddWorkLibraryDialogState extends State<AddWorkLibraryDialog> {
//   final _formKey = GlobalKey<FormState>();
//   final _workNameController = TextEditingController();
//   final _descriptionController = TextEditingController();
//   final List<Map<String, dynamic>> _tasks = [];
//   bool _isCreating = false;

//   @override
//   void dispose() {
//     _workNameController.dispose();
//     _descriptionController.dispose();
//     // Dispose all created controllers
//     for (var task in _tasks) {
//       task['taskController'].dispose();
//       task['timeController'].dispose();
//       for (var subtask in task['subtasks']) {
//         subtask['subtaskController'].dispose();
//       }
//     }
//     super.dispose();
//   }

//   void _addTask() {
//     setState(() {
//       _tasks.add({
//         'title': '',
//         'estimatedTimeInMinutes': 0,
//         'subtasks': [],
//         'taskController': TextEditingController(),
//         'timeController': TextEditingController(text: '0'),
//       });
//     });
//   }

//   void _addSubtask(int taskIndex) {
//     setState(() {
//       _tasks[taskIndex]['subtasks'].add({
//         'title': '',
//         'subtaskController': TextEditingController(),
//       });
//     });
//   }

//   void _createWork() async {
//     if (_isCreating) return;
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isCreating = true);

//       final apiTasks = _tasks.map((task) {
//         return {
//           'title': task['taskController'].text,
//           'estimatedTimeInMinutes': int.tryParse(task['timeController'].text) ?? 0,
//           'subtasks': (task['subtasks'] as List).map((subtask) {
//             return {'title': subtask['subtaskController'].text};
//           }).toList(),
//         };
//       }).toList();

//       final result = await WorkLibraryService.createWork(
//         organizationId: widget.organizationId,
//         workName: _workNameController.text,
//         description: _descriptionController.text,
//         tasks: apiTasks,
//       );

//       setState(() => _isCreating = false);

//       if (result['ok'] == true) {
//         Navigator.of(context).pop(true);
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to create: ${result['message']}')),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final responsive = ResponsiveHelper(context);
//     return AlertDialog(
//       title: const Text('Add New Work Library'),
//       contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
//       content: Form(
//         key: _formKey,
//         child: SizedBox(
//           width: responsive.isMobile
//               ? double.maxFinite
//               : MediaQuery.of(context).size.width * 0.5,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildHeaderFields(responsive),
//               const SizedBox(height: 24),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text('Tasks',
//                       style: Theme.of(context).textTheme.titleMedium),
//                   ElevatedButton.icon(
//                     onPressed: _addTask,
//                     icon: const Icon(Icons.add, size: 16),
//                     label: const Text('Add Task'),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Flexible(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: _buildTasksList(responsive),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//       actions: [
//         TextButton(
//             onPressed: () => Navigator.of(context).pop(),
//             child: const Text('Cancel')),
//         ElevatedButton.icon(
//           onPressed: _createWork,
//           icon: _isCreating
//               ? const SizedBox.shrink()
//               : const Icon(Icons.add_circle),
//           label:
//               _isCreating ? const Text('Creating...') : const Text('Create Work'),
//         ),
//       ],
//     );
//   }

//   Widget _buildHeaderFields(ResponsiveHelper responsive) {
//     return responsive.isMobile
//         ? Column(
//             children: [
//               TextFormField(
//                 controller: _workNameController,
//                 decoration: const InputDecoration(
//                     labelText: 'Work Name', border: OutlineInputBorder()),
//                 validator: (v) => v!.isEmpty ? 'Work Name is required' : null,
//               ),
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _descriptionController,
//                 decoration: const InputDecoration(
//                     labelText: 'Description', border: OutlineInputBorder()),
//               ),
//             ],
//           )
//         : Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: TextFormField(
//                   controller: _workNameController,
//                   decoration: const InputDecoration(
//                       labelText: 'Work Name', border: OutlineInputBorder()),
//                   validator: (v) => v!.isEmpty ? 'Work Name is required' : null,
//                 ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: TextFormField(
//                   controller: _descriptionController,
//                   decoration: const InputDecoration(
//                       labelText: 'Description', border: OutlineInputBorder()),
//                 ),
//               ),
//             ],
//           );
//   }

//   List<Widget> _buildTasksList(ResponsiveHelper responsive) {
//     return List.generate(_tasks.length, (taskIndex) {
//       final task = _tasks[taskIndex];

//       return Card(
//         elevation: 1,
//         margin: const EdgeInsets.symmetric(vertical: 8),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//           side: BorderSide(color: Colors.grey.shade300),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(12.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   ElevatedButton.icon(
//                     icon: const Icon(Icons.delete, size: 16),
//                     label: const Text("Delete"),
//                     onPressed: () => setState(() => _tasks.removeAt(taskIndex)),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red.shade700,
//                       foregroundColor: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               responsive.isMobile ? Column(
//                 children: [
//                   TextFormField(
//                     controller: task['taskController'],
//                     decoration: const InputDecoration(
//                         labelText: 'Task Title',
//                         border: OutlineInputBorder(),
//                         hintText: 'e.g. Plywood installation'),
//                     validator: (v) => v!.isEmpty ? 'Required' : null,
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: task['timeController'],
//                     decoration: const InputDecoration(
//                         labelText: 'Estimated (min)',
//                         border: OutlineInputBorder()),
//                     keyboardType: TextInputType.number,
//                   ),
//                 ],
//               ) :
//               Row(
//                 children: [
//                   Expanded(
//                     child: TextFormField(
//                       controller: task['taskController'],
//                       decoration: const InputDecoration(
//                           labelText: 'Task Title',
//                           border: OutlineInputBorder(),
//                           hintText: 'e.g. Plywood installation'),
//                       validator: (v) => v!.isEmpty ? 'Required' : null,
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: TextFormField(
//                       controller: task['timeController'],
//                       decoration: const InputDecoration(
//                           labelText: 'Estimated (min)',
//                           border: OutlineInputBorder()),
//                       keyboardType: TextInputType.number,
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               const Text('Subtasks',
//                   style: TextStyle(fontWeight: FontWeight.w500)),
//               ..._buildSubtasksListForTask(taskIndex),
//               Align(
//                 alignment: Alignment.centerRight,
//                 child: TextButton.icon(
//                   onPressed: () => _addSubtask(taskIndex),
//                   icon: const Icon(Icons.add, size: 16),
//                   label: const Text('Add Subtask'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     });
//   }

//   List<Widget> _buildSubtasksListForTask(int taskIndex) {
//     final subtasks = _tasks[taskIndex]['subtasks'] as List;
//     return List.generate(subtasks.length, (subtaskIndex) {
//       final subtask = subtasks[subtaskIndex];
//       return Padding(
//         padding: const EdgeInsets.only(top: 8.0),
//         child: Row(
//           children: [
//             Expanded(
//               child: TextFormField(
//                 controller: subtask['subtaskController'],
//                 decoration: const InputDecoration(
//                   labelText: 'Subtask title',
//                   border: OutlineInputBorder(),
//                   isDense: true,
//                 ),
//                 validator: (v) => v!.isEmpty ? 'Required' : null,
//               ),
//             ),
//             IconButton(
//               icon:
//                   const Icon(Icons.delete_forever, color: Colors.red, size: 22),
//               onPressed: () =>
//                   setState(() => subtasks.removeAt(subtaskIndex)),
//               padding: const EdgeInsets.all(4),
//               constraints: const BoxConstraints(),
//             ),
//           ],
//         ),
//       );
//     });
//   }
// }
import 'package:flutter/material.dart';
import 'package:vertical_living/services/work_library_service.dart';
import 'package:vertical_living/theme/app_colors.dart';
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
          'estimatedTimeInMinutes':
              int.tryParse(task['timeController'].text) ?? 0,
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
          SnackBar(
            content: Text(
              'Failed to create: ${result['message']}',
              style: const TextStyle(fontFamily: 'Poppins'),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.isMobile ? 16 : 48,
        vertical: 24,
      ),
      child: Container(
        width: responsive.isMobile
            ? double.maxFinite
            : MediaQuery.of(context).size.width * 0.55,
        constraints: BoxConstraints(maxHeight: screenHeight * 0.88),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Header ──────────────────────────────────────────────
            _buildHeader(),

            // ── Scrollable body ──────────────────────────────────────
            Flexible(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      _buildInfoCard(responsive),
                      const SizedBox(height: 16),
                      _buildTasksSection(responsive),
                    ],
                  ),
                ),
              ),
            ),

            // ── Footer actions ────────────────────────────────────────
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Header
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.library_add_outlined,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Work Library',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  'Define work with tasks and subtasks',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: AppColors.bgItem,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 15,
                color: AppColors.textSecond,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Work name + description card
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildInfoCard(ResponsiveHelper responsive) {
    return _sectionCard(
      icon: Icons.assignment_outlined,
      title: 'Work Details',
      child: responsive.isMobile
          ? Column(
              children: [
                _styledField(
                  controller: _workNameController,
                  label: 'Work Name',
                  hint: 'e.g. Plywood Installation',
                  icon: Icons.work_outline,
                  validator: (v) => v!.isEmpty ? 'Work Name is required' : null,
                ),
                const SizedBox(height: 12),
                _styledField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Brief description of the work...',
                  icon: Icons.notes_outlined,
                  maxLines: 2,
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _styledField(
                    controller: _workNameController,
                    label: 'Work Name',
                    hint: 'e.g. Plywood Installation',
                    icon: Icons.work_outline,
                    validator: (v) =>
                        v!.isEmpty ? 'Work Name is required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _styledField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Brief description...',
                    icon: Icons.notes_outlined,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Tasks section
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildTasksSection(ResponsiveHelper responsive) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header row
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.checklist_outlined,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Tasks',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            if (_tasks.isNotEmpty) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentBlue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_tasks.length}',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentBlue,
                  ),
                ),
              ),
            ],
            const Spacer(),
            GestureDetector(
              onTap: _addTask,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentBlue.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Add Task',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (_tasks.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: AppColors.bgItem,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.playlist_add_outlined,
                  size: 28,
                  color: AppColors.textMuted.withOpacity(0.5),
                ),
                const SizedBox(height: 6),
                const Text(
                  'No tasks added yet',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          )
        else
          ..._buildTaskCards(responsive),
      ],
    );
  }

  List<Widget> _buildTaskCards(ResponsiveHelper responsive) {
    return List.generate(_tasks.length, (taskIndex) {
      final task = _tasks[taskIndex];
      final subtasks = task['subtasks'] as List;

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderColor.withOpacity(0.15)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Task card header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.accentBlue.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${taskIndex + 1}',
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentBlue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Task',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => setState(() => _tasks.removeAt(taskIndex)),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        size: 14,
                        color: Colors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),

            // Task fields
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  responsive.isMobile
                      ? Column(
                          children: [
                            _styledField(
                              controller: task['taskController'],
                              label: 'Task Title',
                              hint: 'e.g. Plywood installation',
                              icon: Icons.task_outlined,
                              validator: (v) => v!.isEmpty ? 'Required' : null,
                            ),
                            const SizedBox(height: 12),
                            _styledField(
                              controller: task['timeController'],
                              label: 'Estimated Time (min)',
                              hint: '0',
                              icon: Icons.timer_outlined,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: _styledField(
                                controller: task['taskController'],
                                label: 'Task Title',
                                hint: 'e.g. Plywood installation',
                                icon: Icons.task_outlined,
                                validator: (v) =>
                                    v!.isEmpty ? 'Required' : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: _styledField(
                                controller: task['timeController'],
                                label: 'Estimated Time (min)',
                                hint: '0',
                                icon: Icons.timer_outlined,
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),

                  const SizedBox(height: 14),

                  // Subtasks label row
                  Row(
                    children: [
                      const Text(
                        'SUBTASKS',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                      if (subtasks.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentBlue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${subtasks.length}',
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentBlue,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Subtask rows
                  ..._buildSubtaskRows(taskIndex),

                  // Add subtask button
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => _addSubtask(taskIndex),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentBlue.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.accentBlue.withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add,
                            size: 13,
                            color: AppColors.accentBlue,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Add Subtask',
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
            ),
          ],
        ),
      );
    });
  }

  List<Widget> _buildSubtaskRows(int taskIndex) {
    final subtasks = _tasks[taskIndex]['subtasks'] as List;
    if (subtasks.isEmpty) {
      return [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: Text(
              'No subtasks yet',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ),
        ),
      ];
    }

    return List.generate(subtasks.length, (subtaskIndex) {
      final subtask = subtasks[subtaskIndex];
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Indent indicator
            Container(
              width: 2,
              height: 36,
              margin: const EdgeInsets.only(right: 10),
              decoration: BoxDecoration(
                color: AppColors.accentBlue.withOpacity(0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.bgItem,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.borderColor.withOpacity(0.2),
                  ),
                ),
                child: TextFormField(
                  controller: subtask['subtaskController'],
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                  decoration: const InputDecoration(
                    hintText: 'Subtask title...',
                    hintStyle: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    isDense: true,
                  ),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => setState(() => subtasks.removeAt(subtaskIndex)),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 13, color: Colors.red),
              ),
            ),
          ],
        ),
      );
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Footer
  // ─────────────────────────────────────────────────────────────────────────
  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: AppColors.borderColor.withOpacity(0.3)),
              ),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecond,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _isCreating ? null : _createWork,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  gradient: _isCreating ? null : AppColors.gradient,
                  color: _isCreating ? AppColors.borderColor : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: _isCreating
                      ? []
                      : [
                          BoxShadow(
                            color: AppColors.accentBlue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Center(
                  child: _isCreating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              color: Colors.white,
                              size: 16,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Create Work',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Shared helpers
  // ─────────────────────────────────────────────────────────────────────────
  Widget _sectionCard({
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFEEEEEE)),
          Padding(padding: const EdgeInsets.all(14), child: child),
        ],
      ),
    );
  }

  Widget _styledField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            color: AppColors.bgItem,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.borderColor.withOpacity(0.2)),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 13,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textMuted,
              ),
              prefixIcon: Icon(icon, size: 15, color: AppColors.textMuted),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              isDense: true,
              errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 10),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
