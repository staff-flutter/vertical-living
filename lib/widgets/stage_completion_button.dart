import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class StageCompletionButton extends StatelessWidget {
  final bool isCompleted;
  final bool isLoading;
  final bool canAccess;
  final VoidCallback? onPressed;
  final String completedText;
  final String incompleteText;

  const StageCompletionButton({
    Key? key,
    required this.isCompleted,
    required this.isLoading,
    required this.canAccess,
    required this.onPressed,
    this.completedText = 'Completed ✓',
    this.incompleteText = 'Mark Complete',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    if (isLoading) {
      return SizedBox(
        width: double.infinity,
        height: responsive.getButtonHeight(),
        child: ElevatedButton.icon(
          onPressed: null,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD1D5DB),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          icon: SizedBox(
            width: responsive.getIconSize(18),
            height: responsive.getIconSize(18),
            child: const CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          ),
          label: Text(
            'Loading...',
            style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: responsive.getButtonHeight(),
      child: ElevatedButton.icon(
        onPressed: !canAccess || isCompleted ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isCompleted
              ? const Color(0xFF059669)
              : !canAccess
                  ? const Color(0xFFD1D5DB)
                  : const Color(0xFF10B981),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        icon: Icon(
          isCompleted ? Icons.check_circle : Icons.check_circle_outline,
          size: responsive.getIconSize(20),
        ),
        label: Text(
          isCompleted ? completedText : incompleteText,
          style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),
    );
  }
}