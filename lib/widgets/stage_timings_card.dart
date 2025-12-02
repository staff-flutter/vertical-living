import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/services/stage/stage_timer_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class StageTimingsCard extends StatefulWidget {
  final String stageName;
  final String projectId;
  final DateTime? startedAt;
  final DateTime? deadline;
  final DateTime? completedAt;
  final Function(DateTime)? onDeadlineUpdate;

  const StageTimingsCard({
    Key? key,
    required this.stageName,
    required this.projectId,
    this.startedAt,
    this.deadline,
    this.completedAt,
    this.onDeadlineUpdate,
  }) : super(key: key);

  @override
  State<StageTimingsCard> createState() => _StageTimingsCardState();
}

class _StageTimingsCardState extends State<StageTimingsCard> {
  late DateTime _startDate;
  late DateTime _deadline;
  bool _timerStarted = false;
  bool _isStartingTimer = false;

  @override
  void initState() {
    super.initState();
    _startDate = widget.startedAt ?? DateTime.now();
    _deadline = widget.deadline ?? DateTime.now().add(const Duration(days: 7));
    _timerStarted = widget.startedAt != null;

    // Debug print timing data
    print('=== ${widget.stageName} Timing Data ===');
    print('Started At: ${widget.startedAt}');
    print('Deadline: ${widget.deadline}');
    print('Completed At: ${widget.completedAt}');
    print('Project ID: ${widget.projectId}');
  }

  String get _formattedRemainingTime {
    if (widget.completedAt != null) return 'Completed';

    final now = DateTime.now();
    final difference = _deadline.difference(now);

    if (difference.isNegative) {
      return 'Overdue by ${difference.abs().inDays} days';
    }

    if (difference.inDays > 0) {
      return '${difference.inDays} days left';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours left';
    } else {
      return '${difference.inMinutes} minutes left';
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2563EB), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.schedule,
                color: const Color(0xFF2563EB),
                size: responsive.getIconSize(24),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Text(
                '${widget.stageName} Timings',
                style: TextStyle(
                  fontSize: responsive.getFontSize(16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(12)),

          // Started On
          _buildTimingItem(
            responsive,
            Icons.play_circle,
            'Started On',
            _timerStarted
                ? DateFormat('dd MMM yyyy, hh:mm a').format(_startDate)
                : 'Not Started',
            0xFF3B82F6,
          ),
          SizedBox(height: responsive.getSpacing(10)),

          // Completed On
          _buildTimingItem(
            responsive,
            Icons.check_circle,
            'Completed On',
            widget.completedAt != null
                ? DateFormat('dd MMM yyyy, hh:mm a').format(widget.completedAt!)
                : 'In Progress',
            0xFF10B981,
          ),
          SizedBox(height: responsive.getSpacing(10)),

          // Deadline
          Row(
            children: [
              Expanded(
                child: _buildTimingItem(
                  responsive,
                  Icons.calendar_today,
                  'Deadline',
                  DateFormat('dd MMM yyyy, hh:mm a').format(_deadline),
                  0xFFA855F7,
                ),
              ),
              GestureDetector(
                onTap: () => _showDatePicker(),
                child: Icon(
                  Icons.edit,
                  size: responsive.getIconSize(18),
                  color: const Color(0xFF2563EB),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(10)),

          // Remaining Time
          Row(
            children: [
              Expanded(
                child: _buildTimingItem(
                  responsive,
                  Icons.access_time,
                  'Remaining',
                  _formattedRemainingTime,
                  0xFFF59E0B,
                ),
              ),
              if (!_timerStarted)
                GestureDetector(
                  onTap: _isStartingTimer ? null : _startTimer,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(8),
                      vertical: responsive.getSpacing(4),
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _isStartingTimer
                        ? SizedBox(
                      width: responsive.getIconSize(16),
                      height: responsive.getIconSize(16),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                        : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.play_arrow,
                          size: responsive.getIconSize(16),
                          color: Colors.white,
                        ),
                        SizedBox(width: responsive.getSpacing(4)),
                        Text(
                          'Start',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(12),
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimingItem(
      ResponsiveHelper responsive,
      IconData icon,
      String label,
      String value,
      int colorValue,
      ) {
    Color color = Color(colorValue);
    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: responsive.getFontSize(12),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937),
                ),
              ),
              SizedBox(height: responsive.getSpacing(2)),
              Text(
                value,
                style: TextStyle(
                  fontSize: responsive.getFontSize(12),
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _startTimer() async {
    setState(() {
      _isStartingTimer = true;
    });

    try {
      final response = await StageTimerService.startStageTimer(
        projectId: widget.projectId,
        stageName: widget.stageName,
      );

      if (response.success) {
        setState(() {
          _startDate = DateTime.now();
          _timerStarted = true;
        });
        ToastHelper.showSuccess('Timer started successfully');
      } else {
        ToastHelper.showError('Failed to start timer: ${response.message}');
      }
    } catch (e) {
      ToastHelper.showError('Error starting timer: $e');
    } finally {
      setState(() {
        _isStartingTimer = false;
      });
    }
  }

  Future<void> _showDatePicker() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (pickedDate != null) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_deadline),
      );

      if (pickedTime != null) {
        final newDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        setState(() {
          _deadline = newDateTime;
        });

        // Call the callback if provided
        if (widget.onDeadlineUpdate != null) {
          widget.onDeadlineUpdate!(newDateTime);
        } else {
          ToastHelper.showSuccess('Deadline updated');
        }
      }
    }
  }
}