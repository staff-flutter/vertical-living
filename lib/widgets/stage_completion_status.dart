import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class StageCompletionStatus extends StatelessWidget {
  final Map<String, dynamic>? stageData;
  final VoidCallback onMarkComplete;
  final String completedText;
  final String incompleteText;

  const StageCompletionStatus({
    Key? key,
    required this.stageData,
    required this.onMarkComplete,
    this.completedText = 'Completed',
    this.incompleteText = 'Mark as Complete',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final timer = stageData?['timer'] as Map<String, dynamic>?;
    final completedAt = timer?['completedAt'];
    final isCompleted = completedAt != null;

    if (isCompleted) {
      return Container(
        width: double.infinity,
        height: responsive.getButtonHeight(),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: responsive.getIconSize(18)),
            SizedBox(width: responsive.getSpacing(8)),
            Text(
              completedText,
              style: TextStyle(
                fontSize: responsive.getFontSize(14),
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    } else {
      return SizedBox(
        width: double.infinity,
        height: responsive.getButtonHeight(),
        child: ElevatedButton.icon(
          onPressed: onMarkComplete,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          icon: Icon(Icons.check_circle_outline, size: responsive.getIconSize(18)),
          label: Text(
            incompleteText,
            style: TextStyle(
              fontSize: responsive.getFontSize(14),
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      );
    }
  }
}