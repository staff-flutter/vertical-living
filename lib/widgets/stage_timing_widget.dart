import 'package:flutter/material.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/site_measurement_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class StageTimingWidget extends StatefulWidget {
  final String projectId;
  final String stageName;
  final bool isCompleted;
  final bool canStart;
  final String? formId;

  const StageTimingWidget({
    Key? key,
    required this.projectId,
    required this.stageName,
    required this.isCompleted,
    required this.canStart,
    this.formId,
  }) : super(key: key);

  @override
  State<StageTimingWidget> createState() => _StageTimingWidgetState();
}

class _StageTimingWidgetState extends State<StageTimingWidget> {
  Map<String, dynamic> _timers = {};
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadTimers();
  }

  @override
  void didUpdateWidget(StageTimingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.projectId != widget.projectId || oldWidget.stageName != widget.stageName) {
      _loadTimers();
    }
  }

  void refreshTimers() {
    _loadTimers();
  }

  Future<void> _loadTimers() async {
    setState(() => _loading = true);
    try {
      final response = await ApiService.getProjectTimers(projectId: widget.projectId);
      if (response.success && response.data != null && mounted) {
        final data = response.data;
        if (data is Map<String, dynamic>) {
          setState(() => _timers = data);
        }
      }
    } catch (e) {
      
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _startTimer() async {
    try {
      final response = await ApiService.startTimer(
        stageName: widget.stageName,
        projectId: widget.projectId,
      );
      if (response.success) {
        ToastHelper.showSuccess('Timer started successfully');
        await Future.delayed(Duration(milliseconds: 500));
        _loadTimers();
      } else {
        ToastHelper.showError(response.message);
      }
    } catch (e) {
      ToastHelper.showError('Failed to start timer');
    }
  }

  String _getDeadlineText() {
    final stageTimer = _timers[widget.stageName];
    DateTime deadline;
    
    if (stageTimer != null && stageTimer['deadLine'] != null) {
      deadline = DateTime.parse(stageTimer['deadLine']);
    } else {
      deadline = DateTime.now().add(const Duration(days: 7));
    }
    
    return ApiService.formatServerDateTime(deadline.toIso8601String());
  }

  Future<void> _editDeadline() async {
    if (widget.stageName != 'sitemeasurement' || widget.formId == null) {
      ToastHelper.showError('Deadline editing not available for this stage');
      return;
    }

    final stageTimer = _timers[widget.stageName];
    DateTime currentDeadline;
    
    if (stageTimer != null && stageTimer['deadLine'] != null) {
      currentDeadline = DateTime.parse(stageTimer['deadLine']);
    } else {
      currentDeadline = DateTime.now().add(const Duration(days: 7));
    }

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentDeadline,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      final selectedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(currentDeadline),
      );

      if (selectedTime != null) {
        final newDeadline = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        try {
          final response = await SiteMeasurementService.updateSiteMeasurementDeadline(
            projectId: widget.projectId,
            formId: widget.formId!,
            deadLine: newDeadline,
          );

          if (response.success) {
            ToastHelper.showSuccess('Deadline updated successfully');
            await _loadTimers();
          } else {
            ToastHelper.showError(response.message);
          }
        } catch (e) {
          ToastHelper.showError('Failed to update deadline');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final stageTimer = _timers[widget.stageName];
    
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: responsive.getIconSize(16),
                color: const Color(0xFF64748B),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              Text(
                'Stage Timing',
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF334155),
                ),
              ),
              SizedBox(width: responsive.getSpacing(8)),
              GestureDetector(
                onTap: _loadTimers,
                child: Icon(
                  Icons.refresh,
                  size: responsive.getIconSize(16),
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(8)),
          
          if (_loading)
            SizedBox(
              height: responsive.getSpacing(20),
              child: Center(
                child: SizedBox(
                  width: responsive.getIconSize(16),
                  height: responsive.getIconSize(16),
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (stageTimer != null) ...[
            _buildTimingInfo(responsive, 'Started', stageTimer['startedAt']),
            if (stageTimer['completedAt'] != null)
              _buildTimingInfo(responsive, 'Completed', stageTimer['completedAt']),
          ] else if (widget.isCompleted)
            Text(
              'Stage completed',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: const Color(0xFF10B981),
                fontWeight: FontWeight.w500,
              ),
            )
          else if (widget.canStart)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Deadline: ${_getDeadlineText()}',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(11),
                        color: const Color(0xFFDC2626),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (widget.stageName == 'sitemeasurement' && widget.formId != null) ...[
                      SizedBox(width: responsive.getSpacing(8)),
                      GestureDetector(
                        onTap: _editDeadline,
                        child: Icon(
                          Icons.edit,
                          size: responsive.getIconSize(14),
                          color: const Color(0xFF3B82F6),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: responsive.getSpacing(8)),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _startTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          minimumSize: Size(0, responsive.getSpacing(32)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        icon: Icon(Icons.play_arrow, size: responsive.getIconSize(16)),
                        label: Text(
                          'Start Timer',
                          style: TextStyle(
                            fontSize: responsive.getFontSize(12),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Deadline: ${_getDeadlineText()}',
                      style: TextStyle(
                        fontSize: responsive.getFontSize(11),
                        color: const Color(0xFFDC2626),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (widget.stageName == 'sitemeasurement' && widget.formId != null) ...[
                      SizedBox(width: responsive.getSpacing(8)),
                      GestureDetector(
                        onTap: _editDeadline,
                        child: Icon(
                          Icons.edit,
                          size: responsive.getIconSize(14),
                          color: const Color(0xFF3B82F6),
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: responsive.getSpacing(4)),
                Text(
                  'Complete previous stages first',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF64748B),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTimingInfo(ResponsiveHelper responsive, String label, String? dateTime) {
    return Padding(
      padding: EdgeInsets.only(bottom: responsive.getSpacing(4)),
      child: Row(
        children: [
          Container(
            width: responsive.getSpacing(6),
            height: responsive.getSpacing(6),
            decoration: BoxDecoration(
              color: label == 'Started' ? const Color(0xFF3B82F6) : const Color(0xFF10B981),
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: responsive.getSpacing(8)),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: responsive.getFontSize(12),
              fontWeight: FontWeight.w500,
              color: const Color(0xFF475569),
            ),
          ),
          Text(
            ApiService.formatServerDateTime(dateTime!),
            style: TextStyle(
              fontSize: responsive.getFontSize(12),
              color: const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}