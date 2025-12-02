import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';

class BackButtonWidget extends StatelessWidget {
  final VoidCallback? onPressed;
  final Color? color;
  
  const BackButtonWidget({
    Key? key,
    this.onPressed,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return IconButton(
      icon: Icon(
        Icons.arrow_back, 
        color: color ?? Colors.white,
        size: responsive.getIconSize(24),
      ),
      onPressed: onPressed ?? () => Navigator.pop(context),
      padding: EdgeInsets.all(responsive.getSpacing(8)),
      constraints: BoxConstraints(
        minWidth: responsive.getIconContainerSize(40),
        minHeight: responsive.getIconContainerSize(40),
      ),
    );
  }
}