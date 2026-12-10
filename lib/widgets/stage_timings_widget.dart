import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class StageTimingsWidget extends StatelessWidget {
  final ResponsiveHelper responsive;
  final Map<String, dynamic>? timer;
  final Map<String, dynamic>? stageInfo;
  final String? formId;
  final VoidCallback? onDeadlineEdit;

  const StageTimingsWidget({
    Key? key,
    required this.responsive,
    this.timer,
    this.stageInfo,
    this.formId,
    this.onDeadlineEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Prioritize stage-specific timer over general timer
    final stageTimer = stageInfo?['timer'] as Map<String, dynamic>?;
    final deadline = stageTimer != null && stageTimer['deadLine'] != null;

    final String? startedAtStr =
        stageTimer?['startedAt'] as String? ?? timer?['startedAt'] as String?;
    final String? deadLineStr =
        timer?['deadLine'] as String? ??
        stageTimer?['deadLine'] as String? ??
        stageInfo?['deadLine'] as String?;
    final String? completedAtStr =
        stageTimer?['completedAt'] as String? ??
        timer?['completedAt'] as String? ??
        stageInfo?['completedAt'] as String?;

    final DateTime now = DateTime.now();
    final DateTime? startedAt = startedAtStr != null
        ? DateTime.tryParse(startedAtStr)
        : null;
    final DateTime? completedAt = completedAtStr != null
        ? DateTime.tryParse(completedAtStr)
        : null;
    final DateTime effectiveDeadline =
        (deadLineStr != null ? DateTime.tryParse(deadLineStr) : null) ??
        now.add(const Duration(days: 15));

    final Duration remaining = effectiveDeadline.difference(now);
    final String remainingText = remaining.isNegative
        ? 'Overdue'
        : '${remaining.inDays}d ${remaining.inHours % 24}h ${remaining.inMinutes % 60}m';

    String fmt(DateTime dt) => DateFormat('dd MMM yyyy, hh:mm a').format(dt);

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
                'Stage Timings',
                style: TextStyle(
                  fontSize: responsive.getFontSize(16),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.getSpacing(16)),

          _buildTimingItem(
            responsive,
            Icons.play_circle,
            'Started On',
            startedAt != null ? fmt(startedAt) : 'Not Started',
            0xFF3B82F6,
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(
            responsive,
            Icons.check_circle,
            'Completed On',
            completedAt != null ? fmt(completedAt) : 'In Progress',
            0xFF10B981,
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(
            responsive,
            Icons.calendar_today,
            'Deadline',
            fmt(effectiveDeadline),
            0xFFA855F7,
            showEditButton: formId != null,
            onEdit: onDeadlineEdit,
          ),
          SizedBox(height: responsive.getSpacing(12)),
          _buildTimingItem(
            responsive,
            Icons.access_time,
            'Remaining',
            remainingText,
            0xFFF59E0B,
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
    int colorValue, {
    bool showEditButton = false,
    VoidCallback? onEdit,
  }) {
    Color color = Color(colorValue);

    return Row(
      children: [
        Icon(icon, size: responsive.getIconSize(20), color: color),
        SizedBox(width: responsive.getSpacing(12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(12),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                  if (showEditButton) ...[
                    SizedBox(width: responsive.getSpacing(8)),
                    GestureDetector(
                      onTap: onEdit,
                      child: Icon(
                        Icons.edit,
                        size: responsive.getIconSize(14),
                        color: const Color(0xFF3B82F6),
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: responsive.getSpacing(2)),
              Text(
                value,
                style: TextStyle(
                  fontSize: responsive.getFontSize(13),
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
}
