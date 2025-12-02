import 'package:flutter/material.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';

class DeadlineCard extends StatefulWidget {
  final DateTime? deadline;
  final String stageName;
  final VoidCallback? onDeadlineSet;

  const DeadlineCard({
    Key? key,
    this.deadline,
    required this.stageName,
    this.onDeadlineSet,
  }) : super(key: key);

  @override
  State<DeadlineCard> createState() => _DeadlineCardState();
}

class _DeadlineCardState extends State<DeadlineCard> {
  DateTime? _currentDeadline;

  @override
  void initState() {
    super.initState();
    _currentDeadline = widget.deadline;
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    
    return Container(
      padding: EdgeInsets.all(responsive.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2563EB)),
      ),
      child: Row(
        children: [
          Icon(Icons.timer, color: const Color(0xFF2563EB), size: responsive.getIconSize(20)),
          SizedBox(width: responsive.getSpacing(8)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${widget.stageName} Deadline',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(12),
                    color: const Color(0xFF6B7280),
                  ),
                ),
                Text(
                  _currentDeadline != null
                      ? '${_currentDeadline!.day}/${_currentDeadline!.month}/${_currentDeadline!.year}'
                      : 'Not set',
                  style: TextStyle(
                    fontSize: responsive.getFontSize(14),
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit, size: responsive.getIconSize(18)),
            onPressed: _setDeadline,
          ),
        ],
      ),
    );
  }

  Future<void> _setDeadline() async {
    try {
      final picked = await showDatePicker(
        context: context,
        initialDate: _currentDeadline ?? DateTime.now().add(const Duration(days: 7)),
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 365)),
      );
      
      if (picked != null) {
        setState(() {
          _currentDeadline = picked;
        });
        
        ToastHelper.showSuccess('Deadline set successfully');
        
        if (widget.onDeadlineSet != null) {
          widget.onDeadlineSet!();
        }
      }
    } catch (e) {
      ToastHelper.showError('Failed to set deadline. Please try again.');
    }
  }
}