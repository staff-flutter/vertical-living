import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class StageErrorBox extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final VoidCallback? onActionPressed;
  final String? actionText;

  const StageErrorBox({
    Key? key,
    required this.title,
    required this.message,
    this.icon = Icons.warning,
    this.onActionPressed,
    this.actionText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Center(
      child: Container(
        margin: EdgeInsets.all(responsive.getSpacing(16)),
        padding: EdgeInsets.all(responsive.getSpacing(20)),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFCA5A5)),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: const Color(0xFFDC2626),
              size: responsive.getIconSize(32),
            ),
            SizedBox(width: responsive.getSpacing(16)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: responsive.getFontSize(14),
                      color: const Color(0xFF991B1B),
                      height: 1.4,
                    ),
                  ),
                  if (onActionPressed != null && actionText != null) ...[
                    SizedBox(height: responsive.getSpacing(12)),
                    SizedBox(
                      width: double.infinity,
                      height: responsive.getButtonHeight(),
                      child: ElevatedButton.icon(
                        onPressed: onActionPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: Icon(Icons.arrow_back, size: responsive.getIconSize(18)),
                        label: Text(
                          actionText!,
                          style: TextStyle(
                            fontSize: responsive.getFontSize(14),
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}