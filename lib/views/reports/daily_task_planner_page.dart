import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class DailyTask {
  final String id;
  final String title;
  final String description;
  final String startTime;
  final String endTime;
  final String assignedTo;
  final String materials;
  final String status;
  final List<String> images;
  final DateTime? timerStarted;
  final Duration? elapsedTime;

  DailyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.assignedTo,
    required this.materials,
    required this.status,
    required this.images,
    this.timerStarted,
    this.elapsedTime,
  });
}

class DailyTaskPlannerPage extends StatefulWidget {
  final DateTime selectedDate;

  const DailyTaskPlannerPage({Key? key, required this.selectedDate})
    : super(key: key);

  @override
  State<DailyTaskPlannerPage> createState() => _DailyTaskPlannerPageState();
}

class _DailyTaskPlannerPageState extends State<DailyTaskPlannerPage>
    with TickerProviderStateMixin {
  List<DailyTask> tasks = [];
  Map<String, AnimationController> timerControllers = {};

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: const Color(0xFF374151)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Daily Task Planner',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: responsive.getFontSize(18),
                color: const Color(0xFF1F2937),
              ),
            ),
            Text(
              _formatDate(widget.selectedDate),
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                color: const Color(0xFF6B7280),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: responsive.getSpacing(8)),
            child: ElevatedButton.icon(
              onPressed: () => _showAddTaskDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getSpacing(16),
                  vertical: responsive.getSpacing(8),
                ),
              ),
              icon: Icon(
                Icons.add,
                size: responsive.getIconSize(18),
                color: Colors.white,
              ),
              label: Text(
                'Add Task',
                style: TextStyle(
                  fontSize: responsive.getFontSize(14),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(responsive.getSpacing(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDayOverview(responsive),
            SizedBox(height: responsive.getSpacing(16)),
            _buildTasksList(responsive),
          ],
        ),
      ),
    );
  }

  Widget _buildDayOverview(ResponsiveHelper responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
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
          Row(
            children: [
              Icon(
                Icons.today,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Text(
                'Day Overview',
                style: TextStyle(
                  fontSize: responsive.getFontSize(18),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),
          Row(
            children: [
              Expanded(
                child: _buildOverviewCard(
                  'Total Tasks',
                  '${tasks.length}',
                  Icons.assignment,
                  const Color(0xFF2563EB),
                  responsive,
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: _buildOverviewCard(
                  'Completed',
                  '${tasks.where((t) => t.status == 'completed').length}',
                  Icons.check_circle,
                  const Color(0xFF10B981),
                  responsive,
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: _buildOverviewCard(
                  'In Progress',
                  '${tasks.where((t) => t.status == 'in-progress').length}',
                  Icons.schedule,
                  const Color(0xFFF59E0B),
                  responsive,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    String title,
    String value,
    IconData icon,
    Color color,
    ResponsiveHelper responsive,
  ) {
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: responsive.getIconSize(24)),
          SizedBox(height: responsive.getSpacing(8)),
          Text(
            value,
            style: TextStyle(
              fontSize: responsive.getFontSize(20),
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: responsive.getFontSize(12),
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(ResponsiveHelper responsive) {
    if (tasks.isEmpty) {
      return _buildEmptyState(responsive);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tasks for Today',
          style: TextStyle(
            fontSize: responsive.getFontSize(18),
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F2937),
          ),
        ),
        SizedBox(height: responsive.getSpacing(12)),
        ...tasks.map((task) => _buildTaskCard(task, responsive)).toList(),
      ],
    );
  }

  Widget _buildTaskCard(DailyTask task, ResponsiveHelper responsive) {
    Color statusColor = _getStatusColor(task.status);

    return Container(
      margin: EdgeInsets.only(bottom: responsive.getSpacing(12)),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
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
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: responsive.getFontSize(16),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getSpacing(8),
                  vertical: responsive.getSpacing(4),
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  task.status.toUpperCase(),
                  style: TextStyle(
                    fontSize: responsive.getFontSize(10),
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          Text(
            task.description,
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: responsive.getSpacing(12)),
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: responsive.getIconSize(16),
                color: const Color(0xFF6B7280),
              ),
              SizedBox(width: responsive.getSpacing(4)),
              Text(
                '${task.startTime} - ${task.endTime}',
                style: TextStyle(
                  fontSize: responsive.getFontSize(12),
                  color: const Color(0xFF6B7280),
                ),
              ),
              SizedBox(width: responsive.getSpacing(16)),
              Icon(
                Icons.person,
                size: responsive.getIconSize(16),
                color: const Color(0xFF6B7280),
              ),
              SizedBox(width: responsive.getSpacing(4)),
              Text(
                task.assignedTo,
                style: TextStyle(
                  fontSize: responsive.getFontSize(12),
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          if (task.materials.isNotEmpty) ...[
            SizedBox(height: responsive.getSpacing(8)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.build,
                  size: responsive.getIconSize(16),
                  color: const Color(0xFF6B7280),
                ),
                SizedBox(width: responsive.getSpacing(4)),
                Expanded(
                  child: Text(
                    task.materials,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(12),
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
          ],
          SizedBox(height: responsive.getSpacing(12)),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _editTask(task),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: Icon(
                    Icons.edit,
                    size: responsive.getIconSize(16),
                    color: const Color(0xFF2563EB),
                  ),
                  label: Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(12),
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _updateTaskStatus(task),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statusColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: Icon(
                    _getStatusIcon(task.status),
                    size: responsive.getIconSize(16),
                    color: Colors.white,
                  ),
                  label: Text(
                    _getStatusAction(task.status),
                    style: TextStyle(
                      fontSize: responsive.getFontSize(12),
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ResponsiveHelper responsive) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(60)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.assignment_outlined,
              size: responsive.getIconSize(60),
              color: const Color(0xFFB3E5FC),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            Text(
              'No Tasks Scheduled',
              style: TextStyle(
                fontSize: responsive.getFontSize(16),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1F2937),
              ),
            ),
            SizedBox(height: responsive.getSpacing(8)),
            Text(
              'Add tasks to plan your work for today',
              style: TextStyle(
                fontSize: responsive.getFontSize(13),
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            ElevatedButton.icon(
              onPressed: () => _showAddTaskDialog(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: Icon(
                Icons.add,
                size: responsive.getIconSize(18),
                color: Colors.white,
              ),
              label: Text(
                'Add Your First Task',
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'in-progress':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF6B7280);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle;
      case 'in-progress':
        return Icons.pause_circle;
      default:
        return Icons.play_circle;
    }
  }

  String _getStatusAction(String status) {
    switch (status) {
      case 'completed':
        return 'Completed';
      case 'in-progress':
        return 'Pause';
      default:
        return 'Start';
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return "${months[date.month - 1]} ${date.day}, ${date.year}";
  }

  void _showAddTaskDialog() async {
    final newTask = await showDialog<DailyTask>(
      context: context,
      builder: (context) => AddTaskDialog(selectedDate: widget.selectedDate),
    );
    if (newTask != null) {
      setState(() => tasks.add(newTask));
    }
  }

  void _editTask(DailyTask task) {
    // Implement edit task functionality
  }

  void _updateTaskStatus(DailyTask task) {
    if (task.startTime.isEmpty || task.endTime.isEmpty) {
      ToastHelper.showError(
        'Please set start and end times before starting the timer',
      );
      return;
    }

    String newStatus;
    DateTime? timerStarted = task.timerStarted;
    Duration? elapsedTime = task.elapsedTime;

    switch (task.status) {
      case 'planned':
        newStatus = 'in-progress';
        timerStarted = DateTime.now();
        _startTimer(task.id);
        break;
      case 'in-progress':
        newStatus = 'completed';
        _stopTimer(task.id);
        break;
      default:
        newStatus = 'planned';
        timerStarted = null;
        elapsedTime = null;
    }

    setState(() {
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        tasks[index] = DailyTask(
          id: task.id,
          title: task.title,
          description: task.description,
          startTime: task.startTime,
          endTime: task.endTime,
          assignedTo: task.assignedTo,
          materials: task.materials,
          status: newStatus,
          images: task.images,
          timerStarted: timerStarted,
          elapsedTime: elapsedTime,
        );
      }
    });
  }

  void _startTimer(String taskId) {
    final controller = AnimationController(
      duration: const Duration(hours: 24),
      vsync: this,
    );
    timerControllers[taskId] = controller;
    controller.forward();
  }

  void _stopTimer(String taskId) {
    timerControllers[taskId]?.stop();
    timerControllers.remove(taskId);
  }

  @override
  void dispose() {
    for (var controller in timerControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}

class AddTaskDialog extends StatefulWidget {
  final DateTime selectedDate;

  const AddTaskDialog({Key? key, required this.selectedDate}) : super(key: key);

  @override
  _AddTaskDialogState createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController titleCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController startTimeCtrl = TextEditingController();
  final TextEditingController endTimeCtrl = TextEditingController();
  final TextEditingController assignedToCtrl = TextEditingController();
  final TextEditingController materialsCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.getSpacing(8),
        vertical: responsive.getSpacing(24),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.all(responsive.getSpacing(19)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Add Task",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: responsive.getFontSize(19),
                color: const Color(0xFF1F2937),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: InputDecoration(
                      labelText: "Task Title",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      fillColor: const Color(0xFFF9FAFB),
                      filled: true,
                    ),
                    validator: (value) =>
                        value?.isEmpty == true ? 'Title is required' : null,
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: "Description",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      fillColor: const Color(0xFFF9FAFB),
                      filled: true,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: startTimeCtrl,
                          decoration: InputDecoration(
                            labelText: "Start Time",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E7EB),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            fillColor: const Color(0xFFF9FAFB),
                            filled: true,
                            suffixIcon: const Icon(
                              Icons.access_time,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.getSpacing(10)),
                      Expanded(
                        child: TextFormField(
                          controller: endTimeCtrl,
                          decoration: InputDecoration(
                            labelText: "End Time",
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFFE5E7EB),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(
                                color: Color(0xFF2563EB),
                              ),
                            ),
                            fillColor: const Color(0xFFF9FAFB),
                            filled: true,
                            suffixIcon: const Icon(
                              Icons.access_time,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  TextFormField(
                    controller: assignedToCtrl,
                    decoration: InputDecoration(
                      labelText: "Assigned To",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      fillColor: const Color(0xFFF9FAFB),
                      filled: true,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(12)),
                  TextFormField(
                    controller: materialsCtrl,
                    decoration: InputDecoration(
                      labelText: "Materials Needed",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      fillColor: const Color(0xFFF9FAFB),
                      filled: true,
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(18)),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFE5E7EB)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: responsive.getSpacing(12),
                            ),
                          ),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(color: Color(0xFF6B7280)),
                          ),
                        ),
                      ),
                      SizedBox(width: responsive.getSpacing(10)),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveTask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: responsive.getSpacing(12),
                            ),
                          ),
                          child: const Text(
                            "Save",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(
        context,
        DailyTask(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: titleCtrl.text,
          description: descCtrl.text,
          startTime: startTimeCtrl.text,
          endTime: endTimeCtrl.text,
          assignedTo: assignedToCtrl.text,
          materials: materialsCtrl.text,
          status: 'planned',
          images: [],
          timerStarted: null,
          elapsedTime: null,
        ),
      );
    }
  }
}
