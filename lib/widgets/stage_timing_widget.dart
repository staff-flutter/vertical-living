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
    if (oldWidget.projectId != widget.projectId ||
        oldWidget.stageName != widget.stageName) {
      _loadTimers();
    }
  }

  void refreshTimers() {
    _loadTimers();
  }

  Future<void> _loadTimers() async {
    setState(() => _loading = true);
    try {
      final response = await ApiService.getProjectTimers(
        projectId: widget.projectId,
      );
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
          final response =
              await SiteMeasurementService.updateSiteMeasurementDeadline(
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
      padding: EdgeInsets.all(responsive.getSpacing(16)),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A6CF7), Color(0xFF6A85F1)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔵 HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: responsive.getIconSize(16),
                    color: Colors.white,
                  ),
                  SizedBox(width: responsive.getSpacing(6)),
                  Text(
                    'Stage Timing',
                    style: TextStyle(
                      fontSize: responsive.getFontSize(13),
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),

              /// ✅ EDIT BUTTON
              if (widget.stageName == 'sitemeasurement' &&
                  widget.formId != null)
                GestureDetector(
                  onTap: _editDeadline,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getSpacing(10),
                      vertical: responsive.getSpacing(4),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.edit,
                          size: responsive.getIconSize(14),
                          color: Colors.white,
                        ),
                        SizedBox(width: responsive.getSpacing(4)),
                        Text(
                          "Edit",
                          style: TextStyle(
                            fontSize: responsive.getFontSize(11),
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

          SizedBox(height: responsive.getSpacing(14)),

          /// 🔄 LOADING
          if (_loading)
            Center(
              child: SizedBox(
                width: responsive.getIconSize(18),
                height: responsive.getIconSize(18),
                child: const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            )
          /// ✅ DATA EXISTS
          else if (stageTimer != null) ...[
            _buildTimingInfoNew(responsive, 'Started', stageTimer['startedAt']),
            if (stageTimer['completedAt'] != null)
              _buildTimingInfoNew(
                responsive,
                'Completed',
                stageTimer['completedAt'],
              ),

            SizedBox(height: responsive.getSpacing(12)),

            /// 🔥 DAYS + STATUS
            _buildStats(responsive, stageTimer),
          ]
          /// ⛔ NOT STARTED
          else if (widget.canStart) ...[
            _buildDeadlineRow(responsive),
            SizedBox(height: responsive.getSpacing(10)),

            ElevatedButton.icon(
              onPressed: _startTimer,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: Size(0, responsive.getSpacing(34)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(
                Icons.play_arrow,
                size: responsive.getIconSize(16),
                color: const Color(0xFF4A6CF7),
              ),
              label: Text(
                'Start Timer',
                style: TextStyle(
                  color: const Color(0xFF4A6CF7),
                  fontWeight: FontWeight.w600,
                  fontSize: responsive.getFontSize(12),
                ),
              ),
            ),
          ]
          /// ❌ BLOCKED
          else
            Text(
              'Complete previous stages first',
              style: TextStyle(
                fontSize: responsive.getFontSize(12),
                color: Colors.white.withOpacity(0.8),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimingInfoNew(
    ResponsiveHelper r,
    String label,
    String? dateTime,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.getSpacing(6)),
      child: Row(
        children: [
          Container(
            width: r.getSpacing(6),
            height: r.getSpacing(6),
            decoration: BoxDecoration(
              color: label == 'Started' ? Colors.white : Colors.greenAccent,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: r.getSpacing(8)),
          Text(
            '$label: ',
            style: TextStyle(
              fontSize: r.getFontSize(12),
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Text(
            ApiService.formatServerDateTime(dateTime!),
            style: TextStyle(
              fontSize: r.getFontSize(12),
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats(ResponsiveHelper r, Map stageTimer) {
    final startedAt = stageTimer['startedAt'] != null
        ? DateTime.parse(stageTimer['startedAt'])
        : null;
    final completedAt = stageTimer['completedAt'] != null
        ? DateTime.parse(stageTimer['completedAt'])
        : null;
    final deadline = stageTimer['deadLine'] != null
        ? DateTime.parse(stageTimer['deadLine'])
        : null;

    int daysTaken = 0;
    String status = "In Progress";

    if (startedAt != null && completedAt != null) {
      daysTaken = completedAt.difference(startedAt).inDays;
    }

    if (completedAt != null && deadline != null) {
      status = completedAt.isBefore(deadline) ? "Early" : "Late";
    }

    return Row(
      children: [
        Expanded(child: _infoBox("Days taken", "$daysTaken days", r)),
        SizedBox(width: r.getSpacing(10)),
        Expanded(child: _infoBox("Status", status, r)),
      ],
    );
  }

  Widget _infoBox(String title, String value, ResponsiveHelper r) {
    return Container(
      padding: EdgeInsets.all(r.getSpacing(10)),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: r.getFontSize(10),
            ),
          ),
          SizedBox(height: r.getSpacing(4)),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: r.getFontSize(12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeadlineRow(ResponsiveHelper r) {
    return Row(
      children: [
        Text(
          'Deadline: ${_getDeadlineText()}',
          style: TextStyle(
            fontSize: r.getFontSize(11),
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(width: r.getSpacing(8)),
        if (widget.stageName == 'sitemeasurement' && widget.formId != null)
          GestureDetector(
            onTap: _editDeadline,
            child: Icon(
              Icons.edit,
              size: r.getIconSize(14),
              color: Colors.white,
            ),
          ),
      ],
    );
  }
}
