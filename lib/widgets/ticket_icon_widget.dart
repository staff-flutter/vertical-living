import 'package:flutter/material.dart';
import 'package:vertical_living/services/core/ticket_service.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/views/tickets/tickets_operation.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';

class TicketIconWidget extends StatefulWidget {
  final String organizationId;
  final Organization organization;
  final UserRole userRole;
  final Project? project;

  const TicketIconWidget({
    super.key,
    required this.organizationId,
    required this.organization,
    required this.userRole,
    this.project,
  });

  @override
  State<TicketIconWidget> createState() => _TicketIconWidgetState();
}

class _TicketIconWidgetState extends State<TicketIconWidget> {
  int _unreadTicketCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadCount();
  }

  Future<void> _loadUnreadCount() async {
    try {
      final result = await TicketService.getUnreadCount(
        organizationId: widget.organizationId,
      );
      
      if (result.success && result.data != null) {
        final count = result.data!['count'] as int? ?? 0;
        if (mounted) {
          setState(() {
            _unreadTicketCount = count;
          });
        }
      }
    } catch (e) {
      // Handle error silently
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.getSpacing(20),
        vertical: responsive.getSpacing(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TicketOperationsPage(
                    project: widget.project ?? Project(
                      id: '',
                      name: 'General',
                      organizationId: widget.organizationId,
                      description: '',
                      tags: [],
                      startDate: DateTime.now(),
                      endDate: DateTime.now(),
                      dueDate: DateTime.now(),
                      // durationInDays: 0,
                      priority: 'medium',
                      status: 'Active',
                      durationDays:0, createdAt: DateTime.now(), updatedAt: DateTime.now(),
                      completionPercentage: 0,
                    ),
                    organization: widget.organization,
                    userRole: widget.userRole,
                  ),
                ),
              );
            },
            child: Stack(
              children: [
                Container(
                  padding: EdgeInsets.all(responsive.getSpacing(12)),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Icon(
                    Icons.airplane_ticket_sharp,
                    size: responsive.getIconSize(28),
                    color: Colors.blue[700],
                  ),
                ),
                if (_unreadTicketCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      child: Text(
                        _unreadTicketCount > 99 ? '99+' : _unreadTicketCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}