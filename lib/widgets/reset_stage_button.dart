import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class ResetStageButton extends StatelessWidget {
  final bool canAccess;
  final VoidCallback onPressed;
  final String buttonText;

  const ResetStageButton({
    Key? key,
    required this.canAccess,
    required this.onPressed,
    this.buttonText = 'Reset Stage',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return SizedBox(
      width: double.infinity,
      height: responsive.getButtonHeight(),
      child: ElevatedButton.icon(
        onPressed: !canAccess ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: !canAccess ? const Color(0xFFD1D5DB) : const Color(0xFFDC2626),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        icon: Icon(Icons.restart_alt, size: responsive.getIconSize(20)),
        label: Text(
          buttonText,
          style: TextStyle(fontSize: responsive.getFontSize(16), fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),
    );
  }
}