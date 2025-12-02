import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:typed_data';


import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/project.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/core/api_service_auth.dart';
import 'package:vertical_living/services/core/ticket_service.dart';
import 'package:vertical_living/services/staff/employee_service.dart';
import 'package:vertical_living/widgets/universal_image_gallery.dart';
import 'package:vertical_living/widgets/project_detail_page_drawer.dart';
import 'package:vertical_living/widgets/ticket_filter_panel.dart';

class TicketOperationsPage extends StatefulWidget {
  final Project project;
  final Organization organization;
  final UserRole userRole;
  const TicketOperationsPage({
    Key? key,
    required this.project,
    required this.organization,
    required this.userRole,
  }) : super(key: key);

  @override
  _TicketOperationsPageState createState() => _TicketOperationsPageState();
}

class _TicketOperationsPageState extends State<TicketOperationsPage> {
  List<dynamic> allTickets = [];
  List<dynamic> tickets = [];
  bool isLoading = false;
  Map<String, dynamic> currentFilters = {};

  @override
  void initState() {
    super.initState();
    _fetchAllTicketsFirst();
  }

  Future<void> _fetchAllTicketsFirst() async {
    print('🎫 Testing: Fetching ALL tickets without filters first');
    final testResult = await TicketService.getAllDiscussions(
      organizationId: widget.organization.id,
      page: 1,
      limit: 50,
    );

    if (testResult.success && testResult.data != null) {
      final allDiscussions = testResult.data!['discussions'] as List? ?? [];
      print('🎫 Total tickets available: ${allDiscussions.length}');
      if (allDiscussions.isNotEmpty) {
        print('🎫 Sample ticket structure: ${allDiscussions.first}');
      }
    }

    _fetchTickets();
  }

  Future<void> _fetchTickets() async {
    setState(() => isLoading = true);
    try {
      print('🎫 Fetching tickets with filters: $currentFilters');
      print('🎫 ProjectId filter: ${currentFilters['projectId']}');
      print('🎫 MyTickets filter: ${currentFilters['myTickets'] == true}');
      print('🎫 NotResponded filter: ${currentFilters['unresolvedTasks'] == true}');

      final result = await TicketService.getAllDiscussions(
        organizationId: widget.organization.id,
        page: 1,
        limit: 50,
        projectId: currentFilters['projectId'],
        myTickets: currentFilters['myTickets'] == true ? true : null,
        notResponded: currentFilters['unresolvedTasks'] == true ? true : null,
      );

      if (result.success && result.data != null) {
        final discussions = result.data!['discussions'] as List? ?? [];
        print('🎫 API returned ${discussions.length} discussions');
        print('🎫 Full API response data: ${result.data}');
        setState(() {
          allTickets = discussions;
          isLoading = false;
        });
        _applySearchFilter();
      } else {
        print('🎫 API call failed or no data: ${result.message}');
        setState(() {
          allTickets = [];
          tickets = [];
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        tickets = [];
        isLoading = false;
      });
    }
  }

  void _onFiltersChanged(Map<String, dynamic> filters) {
    final oldFilters = Map<String, dynamic>.from(currentFilters);
    setState(() {
      currentFilters = filters;
    });

    // Check if we need to refetch from API (non-search filters changed)
    final needsRefetch = oldFilters['projectId'] != filters['projectId'] ||
        oldFilters['myTickets'] != filters['myTickets'] ||
        oldFilters['unresolvedTasks'] != filters['unresolvedTasks'];

    if (needsRefetch) {
      _fetchTickets();
    } else {
      _applySearchFilter();
    }
  }

  void _applySearchFilter() {
    List<dynamic> filtered = List.from(allTickets);

    if (currentFilters['search'] != null && currentFilters['search'].toString().isNotEmpty) {
      final searchQuery = currentFilters['search'].toString().toLowerCase();
      filtered = filtered.where((ticket) {
        final discussion = ticket['discussion']?[0];
        final issue = discussion?['issue'];
        final issueText = issue?['issue']?.toString().toLowerCase() ?? '';
        return issueText.contains(searchQuery);
      }).toList();
    }

    setState(() {
      tickets = filtered;
    });
  }

  void _showCreateTicketDialog(String projectId, String organizationId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CreateTicketBottomSheet(
        projectId: projectId,
        organizationId: organizationId,
        onCreated: (data) {
          _fetchTickets();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showTicketDetails(dynamic ticket) {
    final issue = ticket['issue'];
    final issueText = issue is Map ? issue['issue'] ?? 'No description' : 'No description';
    final status = ticket['status'] ?? 'pending';
    final assignedTo = _getAssignedStaffName(ticket);
    final createdAt = _formatDate(ticket['createdAt']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.chat_bubble_outline, color: Colors.blue[700]),
            SizedBox(width: 8),
            Expanded(child: Text('Issue Details', style: TextStyle(fontSize: 18))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Assigned To:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(assignedTo),
            SizedBox(height: 16),
            Text('Issue:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(issueText),
            SizedBox(height: 16),
            Text('Status:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(status.toUpperCase(), style: TextStyle(color: _getStatusColor(status))),
            SizedBox(height: 16),
            Text('Created:', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text(createdAt),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'responded': return Colors.green;
      case 'in_progress': return Colors.blue;
      default: return Colors.orange;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'Unknown';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown';
    }
  }

  String _getAssignedStaffName(dynamic ticket) {
    final issue = ticket['issue'];

    if (issue is Map) {
      final selectStaff = issue['selectStaff'];

      // Check if staff is assigned
      if (selectStaff is Map && selectStaff['name'] != null) {
        return selectStaff['name'];
      }

      // If no staff assigned, show who raised the ticket
      final raisedBy = issue['raisedBy'];
      if (raisedBy is Map && raisedBy['name'] != null) {
        return raisedBy['name'];
      }
    }

    return 'Unassigned';
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ticket Operations'),
          backgroundColor: Colors.blue[800],
          elevation: 0,
        ),
        drawer: ProjectDetailPageDrawer(
          project: widget.project,
          organization: widget.organization,
          userRole: widget.userRole,
        ),
        body: Column(
          children: [
            TicketFilterPanel(
              organizationId: widget.organization.id,
              onFiltersChanged: _onFiltersChanged,
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tickets.isEmpty
                  ? _buildNoTicketsView(() => _showCreateTicketDialog(widget.project.id, widget.organization.id))
                  : _buildTicketsList(_showTicketDetails),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showCreateTicketDialog(widget.project.id, widget.organization.id),
          backgroundColor: Colors.blue[800],
          child: const Icon(Icons.add),
          tooltip: 'Create Ticket',
        ),
      ),
    );
  }

  Widget _buildNoTicketsView(VoidCallback onCreate) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isStaff = widget.userRole == UserRole.staff;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.description_outlined, size: screenWidth * 0.15, color: Colors.grey),
            SizedBox(height: screenHeight * 0.02),
            Text(
              isStaff ? 'No tickets assigned to you' : 'No tickets yet',
              style: TextStyle(fontSize: screenWidth * 0.045, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.01),
            Text(
              isStaff ? 'You will see tickets here when they are assigned to you' : 'Create your first ticket to get started',
              style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: screenHeight * 0.04),
            if (!isStaff)
              ElevatedButton.icon(
                onPressed: onCreate,
                icon: const Icon(Icons.add),
                label: const Text('Create Ticket'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.08,
                    vertical: screenHeight * 0.015,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ...existing code...

  Widget _buildTicketsList(Function(dynamic) onTap) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return ListView.builder(
      padding: EdgeInsets.all(screenWidth * 0.04),
      itemCount: tickets.length,
      itemBuilder: (context, index) {
        final ticket = tickets[index];
        final discussion = ticket['discussion']?[0];
        final issue = discussion?['issue'];
        final response = discussion?['response'];

        // Extract data from nested structure
        final issueText = issue?['issue'] ?? 'Untitled';
        final status = response != null ? 'responded' : (ticket['status'] ?? 'pending');
        final assignedStaff = issue?['selectStaff'];
        final raisedBy = issue?['raisedBy'];
        final attachments = issue?['files'] ?? [];
        final isMessageRequired = issue?['isMessageRequired'] ?? false;

        final assignedName = assignedStaff is Map ? assignedStaff['name'] ?? 'Unassigned' : 'Unassigned';
        final raisedName = raisedBy is Map ? raisedBy['name'] ?? 'Unknown' : 'Unknown';

        Color statusColor = Colors.orange;
        if (status == 'responded') statusColor = Colors.green;
        if (status == 'in_progress') statusColor = Colors.blue;

        return Card(
          margin: EdgeInsets.only(bottom: screenHeight * 0.01),
          elevation: 2,
          child: Padding(
            padding: EdgeInsets.all(screenWidth * 0.02),
            child: Row(
              children: [
                Expanded(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.1),
                      child: Icon(Icons.chat_bubble_outline, color: statusColor, size: screenWidth * 0.05),
                    ),
                    title: Text(
                      issueText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: screenWidth * 0.04, fontWeight: FontWeight.w500),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.person, size: screenWidth * 0.035, color: Colors.grey[600]),
                            SizedBox(width: 6),
                            Text(
                              'Assigned to $assignedName',
                              style: TextStyle(fontSize: screenWidth * 0.032, color: Colors.grey[700], fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.person_outline, size: screenWidth * 0.035, color: Colors.grey[600]),
                            SizedBox(width: 6),
                            Text(
                              'Raised by $raisedName',
                              style: TextStyle(fontSize: screenWidth * 0.032, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                status.toUpperCase(),
                                style: TextStyle(fontSize: screenWidth * 0.025, color: statusColor, fontWeight: FontWeight.bold),
                              ),
                            ),
                            if (attachments.isNotEmpty)
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  border: Border.all(color: Colors.blue[300]!),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.attachment, size: screenWidth * 0.03, color: Colors.blue[700]),
                                    SizedBox(width: 4),
                                    Text(
                                      '${attachments.length}',
                                      style: TextStyle(fontSize: screenWidth * 0.025, color: Colors.blue[700], fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        SizedBox(height: 6),
                        if (isMessageRequired)
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple[700],
                              border: Border.all(color: Colors.orange[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.message, size: screenWidth * 0.025, color: Colors.white),
                                SizedBox(width: 3),
                                Text(
                                  'Additional Message Required',
                                  style: TextStyle(fontSize: screenWidth * 0.022, color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(height: 6),
                        Text(
                          _formatDate(discussion?['createdAt']),
                          style: TextStyle(fontSize: screenWidth * 0.028, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    contentPadding: EdgeInsets.all(screenWidth * 0.04),
                    trailing: Icon(Icons.arrow_forward_ios, size: screenWidth * 0.04),
                    onTap: () {
                      if (status == 'responded' && response != null) {
                        final responseText = response['textResponse'] ?? 'No response provided';
                        _showResolvedTicketDialog(ticket, responseText);
                      } else {
                        _showTicketDetailsDialog(ticket, discussion, issue, attachments);
                      }
                    },
                  ),
                ),
                // Delete Button
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete') {
                      _showDeleteConfirmation(ticket);
                    }
                  },
                  itemBuilder: (BuildContext context) => [
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  icon: Icon(Icons.more_vert, color: Colors.grey[600]),
                  offset: Offset(0, 40),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(dynamic ticket) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.warning_amber, color: Colors.orange, size: 28),
            SizedBox(width: 12),
            Text('Delete Ticket', style: TextStyle(color: Colors.red[800], fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete this ticket? This action cannot be undone.',
          style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.blue[800], fontSize: screenWidth * 0.035)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _performDeleteTicket(ticket);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[700],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('Delete', style: TextStyle(color: Colors.white, fontSize: screenWidth * 0.035)),
          ),
        ],
      ),
    );
  }

  Future<void> _performDeleteTicket(dynamic ticket) async {
    print('🗑️ Deleting ticket: ${ticket['_id']}');

    try {
      final result = await TicketService.deleteMessage(
        organizationId: widget.organization.id,
        convoId: ticket['_id'],
      );

      if (result != null) {
        print('🗑️ Ticket deleted successfully');
        _fetchTickets();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ticket deleted successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        print('🗑️ Delete returned null');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete ticket'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('🗑️ Error deleting ticket: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting ticket: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

// ...existing code...

  void _showTicketDetailsDialog(dynamic ticket, dynamic discussion, dynamic issue, List<dynamic> attachments) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final assignedStaff = issue?['selectStaff'];
    final raisedBy = issue?['raisedBy'];
    final issueText = issue?['issue'] ?? 'No description';
    final responseType = issue?['responseType'] ?? 'text';
    final status = ticket['status'] ?? 'pending';

    final assignedName = assignedStaff is Map ? assignedStaff['name'] ?? 'Unassigned' : 'Unassigned';
    final assignedEmail = assignedStaff is Map ? assignedStaff['email'] ?? '' : '';
    final raisedName = raisedBy is Map ? raisedBy['name'] ?? 'Unknown' : 'Unknown';
    final raisedEmail = raisedBy is Map ? raisedBy['email'] ?? '' : '';

    final imageAttachments = attachments.where((f) => f['type'] == 'image').toList();
    final otherAttachments = attachments.where((f) => f['type'] != 'image').toList();

    Color statusColor = Colors.orange;
    if (status == 'responded') statusColor = Colors.green;
    if (status == 'in_progress') statusColor = Colors.blue;

    bool enableForwarding = false;
    final TextEditingController responseController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) => ListView(
            controller: scrollController,
            children: [
              // Header
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Ticket Details',
                            style: TextStyle(fontSize: screenWidth * 0.045, fontWeight: FontWeight.bold, color: Colors.blue[800]),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 4,
                                backgroundColor: statusColor,
                              ),
                              SizedBox(width: 6),
                              Text(
                                status.toUpperCase(),
                                style: TextStyle(fontSize: screenWidth * 0.028, color: statusColor, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      _formatDate(discussion?['createdAt']),
                      style: TextStyle(fontSize: screenWidth * 0.03, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Enable Forwarding Checkbox (only for staff)
              if (widget.userRole == UserRole.staff)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
                  child: StatefulBuilder(
                    builder: (context, setState) => CheckboxListTile(
                      title: Text(
                        'Enable Forwarding (only if staff is available)',
                        style: TextStyle(fontSize: screenWidth * 0.032, fontWeight: FontWeight.w500),
                      ),
                      value: enableForwarding,
                      onChanged: (bool? value) async{
                        if (value == true) {
                          final result = await TicketService().forwardIssue(
                            organizationId: widget.organization.id,
                            convoId: ticket['_id'],
                            forwardToStaff: assignedStaff?['_id'] ?? '',
                            forwardToStaffRole: 'staff',
                          );

                          if (result != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Issue forwarded successfully'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            _fetchTickets();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to forward issue'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                        setState(() {
                          enableForwarding = value ?? false;
                        });
                      },
                      activeColor: Colors.blue[700],
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                ),

              const Divider(),

              // Raised By Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.01),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RAISED BY',
                      style: TextStyle(fontSize: screenWidth * 0.028, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.purple[100],
                          child: Icon(Icons.person, color: Colors.purple[700]),
                        ),
                        SizedBox(width: screenWidth * 0.04),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              raisedName,
                              style: TextStyle(fontSize: screenWidth * 0.04, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              raisedEmail,
                              style: TextStyle(fontSize: screenWidth * 0.028, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Assigned To Section
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.01),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ASSIGNED TO',
                      style: TextStyle(fontSize: screenWidth * 0.028, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.blue[100],
                          child: Icon(Icons.person, color: Colors.blue[700]),
                        ),
                        SizedBox(width: screenWidth * 0.04),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              assignedName,
                              style: TextStyle(fontSize: screenWidth * 0.04, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              assignedEmail,
                              style: TextStyle(fontSize: screenWidth * 0.028, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Response Type
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.01),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RESPONSE TYPE',
                      style: TextStyle(fontSize: screenWidth * 0.028, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        border: Border.all(color: Colors.blue[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            responseType == 'text' ? Icons.text_fields :
                            responseType == 'dropdown' ? Icons.list :
                            Icons.attach_file,
                            size: screenWidth * 0.04,
                            color: Colors.blue[700],
                          ),
                          SizedBox(width: 8),
                          Text(
                            responseType == 'text' ? 'Text Response' :
                            responseType == 'dropdown' ? 'Dropdown Selection' :
                            'File Upload',
                            style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700], fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(),

              // Ticket Description
              Padding(
                padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.01),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: screenWidth * 0.04, color: Colors.blue[700]),
                        SizedBox(width: 8),
                        Text(
                          'Ticket Description',
                          style: TextStyle(fontSize: screenWidth * 0.035, fontWeight: FontWeight.bold, color: Colors.blue[700]),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Container(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        issueText,
                        style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.grey[800]),
                      ),
                    ),
                  ],
                ),
              ),

              // Staff Response Section (only for staff role)
              if (widget.userRole == UserRole.staff)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.01),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      SizedBox(height: screenHeight * 0.01),
                      Row(
                        children: [
                          Icon(Icons.task_alt, size: screenWidth * 0.04, color: Colors.green[700]),
                          SizedBox(width: 8),
                          Text(
                            'Mark as Completed',
                            style: TextStyle(fontSize: screenWidth * 0.035, fontWeight: FontWeight.bold, color: Colors.green[700]),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      CheckboxListTile(
                        title: Text(
                          'I have completed this task',
                          style: TextStyle(fontSize: screenWidth * 0.032),
                        ),
                        value: false,
                        onChanged: (bool? value) {
                          // TODO: Handle task completion
                        },
                        activeColor: Colors.green[700],
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    ],
                  ),
                ),

              const Divider(),

              // Attachments Section
              if (attachments.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04, vertical: screenHeight * 0.01),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.attachment, size: screenWidth * 0.04, color: Colors.blue[700]),
                          SizedBox(width: 8),
                          Text(
                            'Ticket Attachments',
                            style: TextStyle(fontSize: screenWidth * 0.035, fontWeight: FontWeight.bold, color: Colors.blue[700]),
                          ),
                          SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${attachments.length}',
                              style: TextStyle(fontSize: screenWidth * 0.028, color: Colors.blue[700], fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.02),

                      // Images
                      if (imageAttachments.isNotEmpty) ...[
                        Text(
                          'Images',
                          style: TextStyle(fontSize: screenWidth * 0.03, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: imageAttachments.length,
                          itemBuilder: (context, index) {
                            final image = imageAttachments[index];
                            return GestureDetector(
                              onTap: () => _showAttachmentGallery(imageAttachments, index),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    image['url'] ?? '',
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Container(
                                          color: Colors.grey[200],
                                          child: Icon(Icons.broken_image, color: Colors.grey[600]),
                                        ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],

                      if (otherAttachments.isNotEmpty) ...[
                        SizedBox(height: screenHeight * 0.02),
                        Text(
                          'Other Files',
                          style: TextStyle(fontSize: screenWidth * 0.03, fontWeight: FontWeight.bold, color: Colors.grey[700]),
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        ...otherAttachments.map((file) => Padding(
                          padding: EdgeInsets.only(bottom: screenHeight * 0.01),
                          child: ListTile(
                            leading: Icon(Icons.picture_as_pdf, color: Colors.red),
                            title: Text(file['originalName'] ?? 'Unknown', style: TextStyle(fontSize: screenWidth * 0.03)),
                            trailing: Icon(Icons.download, size: screenWidth * 0.04),
                            onTap: () => _downloadFile(file['url'] ?? ''),
                          ),
                        )).toList(),
                      ],
                    ],
                  ),
                ),

              // Provide Response Section (only for staff)
              if (widget.userRole == UserRole.staff) ...[
                Padding(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Container(
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      border: Border.all(color: Colors.blue[200]!),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: StatefulBuilder(
                      builder: (context, setState) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROVIDE YOUR RESPONSE',
                            style: TextStyle(
                              fontSize: screenWidth * 0.035,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          TextField(
                            controller: responseController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Type your detailed response here',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.blue[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.blue[600]!),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                if (responseController.text.trim().isNotEmpty) {
                                  final result = await TicketService().provideSolution(
                                    organizationId: widget.organization.id,
                                    convoId: ticket['_id'],
                                    responseContent: responseController.text.trim(),
                                  );

                                  if (result != null) {
                                    Navigator.pop(context);
                                    _fetchTickets();
                                    
                                    // Show non-editable ticket details dialog with response
                                    _showResolvedTicketDialog(ticket, responseController.text.trim());
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Failed to submit response'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[700],
                                padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Submit Response',
                                style: TextStyle(
                                  fontSize: screenWidth * 0.035,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              SizedBox(height: screenHeight * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  void _showAttachmentGallery(List<dynamic> attachments, int initialIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.black,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: SizedBox.expand(
          child: PageView.builder(
            controller: PageController(initialPage: initialIndex),
            itemCount: attachments.length,
            itemBuilder: (context, index) {
              final attachment = attachments[index];
              return InteractiveViewer(
                child: Image.network(
                  attachment['url'] ?? '',
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) =>
                      Center(child: Icon(Icons.broken_image, color: Colors.white)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _downloadFile(String url) {
    print('Download file: $url');
    // Implement file download logic
  }

  void _showResolvedTicketDialog(dynamic ticket, String responseText) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    final discussion = ticket['discussion']?[0];
    final issue = discussion?['issue'];
    final assignedStaff = issue?['selectStaff'];
    final raisedBy = issue?['raisedBy'];
    final issueText = issue?['issue'] ?? 'No description';
    final attachments = issue?['files'] ?? [];
    final response = discussion['response'];
    final responsededBy = response?['responsededBy'];
    
    final assignedName = assignedStaff is Map ? assignedStaff['name'] ?? 'Unassigned' : 'Unassigned';
    final assignedEmail = assignedStaff is Map ? assignedStaff['email'] ?? '' : '';
    final raisedName = raisedBy is Map ? raisedBy['name'] ?? 'Unknown' : 'Unknown';
    final raisedEmail = raisedBy is Map ? raisedBy['email'] ?? '' : '';
    final respondedByName = responsededBy is Map ? responsededBy['name'] ?? 'Unknown' : 'Unknown';
    final respondedByEmail = responsededBy is Map ? responsededBy['email'] ?? '' : '';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SafeArea(
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(screenWidth * 0.04)),
          contentPadding: EdgeInsets.all(screenWidth * 0.04),
          title: Row(
            children: [
              Container(
                padding: EdgeInsets.all(screenWidth * 0.02),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(screenWidth * 0.02),
                ),
                child: Icon(
                  Icons.check_circle, 
                  color: Colors.green[700], 
                  size: screenWidth * 0.06,
                ),
              ),
              SizedBox(width: screenWidth * 0.03),
              Expanded(
                child: Text(
                  'Ticket Resolved',
                  style: TextStyle(
                    fontSize: screenWidth * 0.045,
                    fontWeight: FontWeight.bold,
                    color: Colors.green[800],
                  ),
                ),
              ),
            ],
          ),
          content: Container(
            width: screenWidth * 0.85,
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.7,
              maxWidth: screenWidth * 0.9,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    border: Border.all(color: Colors.green[300]!),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 4,
                        backgroundColor: Colors.green[600],
                      ),
                      SizedBox(width: 8),
                      Text(
                        'RESOLVED',
                        style: TextStyle(
                          fontSize: screenWidth * 0.03,
                          color: Colors.green[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16),
                
                _buildDetailSection('Ticket Description', issueText, Icons.description),
                SizedBox(height: 12),
                
                _buildDetailSection('Raised By', '$raisedName\n$raisedEmail', Icons.person_outline),
                SizedBox(height: 12),
                
                _buildDetailSection('Assigned To', '$assignedName\n$assignedEmail', Icons.person),
                SizedBox(height: 12),
                
                _buildDetailSection('Staff Response', responseText, Icons.message),
                SizedBox(height: 12),

                _buildDetailSection('Resolved By', '$respondedByName\n$respondedByEmail', Icons.person),
                SizedBox(height: 12),

                _buildDetailSection('Resolved At', _formatDate(DateTime.now().toIso8601String()), Icons.schedule),
                
                if (attachments.isNotEmpty) ...[
                  SizedBox(height: 12),
                  _buildDetailSection('Attachments', '${attachments.length} file(s) attached', Icons.attachment),
                ],
              ],
            ),
          ),
        ),
          actions: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.04),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.06,
                    vertical: screenHeight * 0.015,
                  ),
                  backgroundColor: Colors.grey[100],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.02),
                  ),
                ),
                child: Text(
                  'Close',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ));

  }
  
  Widget _buildDetailSection(String title, String content, IconData icon) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey[200]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: screenWidth * 0.04, color: Colors.blue[700]),
              SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: screenWidth * 0.032,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[700],
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: screenWidth * 0.035,
              color: Colors.grey[800],
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class CreateTicketBottomSheet extends StatefulWidget {
  final String projectId;
  final String organizationId;
  final Function(Map<String, dynamic>?) onCreated;

  const CreateTicketBottomSheet({
    Key? key,
    required this.projectId,
    required this.organizationId,
    required this.onCreated,
  }) : super(key: key);

  @override
  _CreateTicketBottomSheetState createState() => _CreateTicketBottomSheetState();
}

class _CreateTicketBottomSheetState extends State<CreateTicketBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  String? selectStaff;
  String selectStaffRole = 'staff';
  String? selectedProjectId;
  String issue = '';
  String responseType = 'text';
  bool isMessageRequired = false;
  List<String> dropdownOptions = [];
  List<PlatformFile> uploadedFiles = [];
  List<Map<String, dynamic>> _staffMembers = [];
  List<Map<String, dynamic>> _projects = [];
  String _selectedStaffValue = 'Select Staff Member';
  String _selectedProjectValue = 'Select Project';
  bool _loadingStaff = true;
  bool _loadingProjects = true;
  final TextEditingController _issueController = TextEditingController();
  final TextEditingController _responseController = TextEditingController();
  final TextEditingController _dropdownOptionController = TextEditingController();
  // final TextEditingController _optionalMessageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedProjectId = widget.projectId; // Default to current project
    _loadStaffMembers();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final apiService = ApiService();
      final response = await apiService.getProjects(widget.organizationId);
      if (response.success && response.data != null) {
        setState(() {
          _projects = List<Map<String, dynamic>>.from(response.data!);
          _loadingProjects = false;
          // Set current project as selected
          final currentProject = _projects.firstWhere(
                (p) => p['_id'] == widget.projectId,
            orElse: () => {},
          );
          if (currentProject.isNotEmpty) {
            _selectedProjectValue = '${currentProject['_id']}_${currentProject['projectName']}';
          }
        });
      }
    } catch (e) {
      print('Error loading projects: $e');
      setState(() => _loadingProjects = false);
    }
  }

  Future<void> _loadStaffMembers() async {
    try {
      final response = await EmployeeService.getAllEmployees(
        organizationId: widget.organizationId,
        limit: 100,
      ).timeout(const Duration(seconds: 5));

      if (response.success && response.data != null) {
        final employees = response.data['data'] ?? [];
        setState(() {
          _staffMembers = List<Map<String, dynamic>>.from(employees);
          _loadingStaff = false;
        });
      } else {
        _setFallbackStaff();
      }
    } catch (e) {
      _setFallbackStaff();
    }
  }

  void _setFallbackStaff() {
    setState(() {
      _staffMembers = [
        {'_id': 'staff1', 'personalInfo': {'empName': 'Staff Member 1'}},
        {'_id': 'staff2', 'personalInfo': {'empName': 'Staff Member 2'}},
        {'_id': 'cto', 'personalInfo': {'empName': 'CTO'}},
        {'_id': 'owner', 'personalInfo': {'empName': 'Owner'}},
      ];
      _loadingStaff = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Container(
            padding: EdgeInsets.all(screenWidth * 0.04),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Form(
              key: _formKey,
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: screenWidth * 0.12,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.blue[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text('Create New Ticket',
                    style: TextStyle(
                      fontSize: screenWidth * 0.045,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  // Project Selection
                  _loadingProjects
                      ? const LinearProgressIndicator()
                      : DropdownButtonFormField<String>(
                    value: _selectedProjectValue,
                    decoration: InputDecoration(
                      labelText: 'Select Project',
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[800]!),
                      ),
                      labelStyle: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700]),
                    ),
                    items: [
                      const DropdownMenuItem<String>(value: 'Select Project', child: Text('Select Project')),
                      ..._projects.map<DropdownMenuItem<String>>((project) {
                        final projectName = project['projectName']?.toString() ?? 'Unknown Project';
                        final uniqueValue = '${project['_id']}_$projectName';
                        return DropdownMenuItem<String>(
                          value: uniqueValue,
                          child: Text(projectName, style: TextStyle(fontSize: screenWidth * 0.035)),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedProjectValue = value ?? 'Select Project';
                        if (value == 'Select Project') {
                          selectedProjectId = null;
                        } else {
                          selectedProjectId = value?.split('_').first;
                        }
                      });
                    },
                    validator: (value) => value == null || value == 'Select Project' ? 'Required' : null,
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  _loadingStaff
                      ? const LinearProgressIndicator()
                      : _staffMembers.isEmpty
                      ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text('No staff members found'),
                  )
                      : DropdownButtonFormField<String>(
                    value: _selectedStaffValue,
                    decoration: InputDecoration(
                      labelText: 'Select Staff Member',
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[800]!),
                      ),
                      labelStyle: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700]),
                    ),
                    items: [
                      const DropdownMenuItem<String>(value: 'Select Staff Member', child: Text('Select Staff Member')),
                      ..._staffMembers.map<DropdownMenuItem<String>>((staff) {
                        final staffName = staff['personalInfo']?['empName']?.toString() ??
                            staff['empName']?.toString() ??
                            'Unknown Staff';
                        final uniqueValue = '${staff['_id']}_$staffName';
                        return DropdownMenuItem<String>(
                          value: uniqueValue,
                          child: Text(staffName, style: TextStyle(fontSize: screenWidth * 0.035)),
                        );
                      }).toList(),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _selectedStaffValue = value ?? 'Select Staff Member';
                        if (value == 'Select Staff Member') {
                          selectStaff = null;
                        } else {
                          final staffRecordId = value?.split('_').first;
                          // Find the staff record
                          final selectedStaff = _staffMembers.firstWhere(
                                (staff) => staff['_id'] == staffRecordId,
                            orElse: () => {},
                          );

                          // Check if this staff has a linked user account
                          final employeeModel = selectedStaff['employeeModel'];
                          if (employeeModel != null && employeeModel is Map) {
                            // Use the user ID from employeeModel
                            selectStaff = employeeModel['_id']?.toString() ?? selectedStaff['empId']?.toString() ?? selectedStaff['_id']?.toString();
                          } else {
                            // Fallback to empId or _id
                            selectStaff = selectedStaff['empId']?.toString() ?? selectedStaff['_id']?.toString();
                          }

                          print('🔍 Staff selection debug:');
                          print('  - Employee _id: ${selectedStaff['_id']}');
                          print('  - Employee empId: ${selectedStaff['empId']}');
                          print('  - EmployeeModel: ${selectedStaff['employeeModel']}');
                          print('  - Selected staff ID: $selectStaff');
                        }
                      });
                    },
                    validator: (value) => value == null || value == 'Select Staff Member' ? 'Required' : null,
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  TextFormField(
                    controller: _issueController,
                    maxLines: screenHeight > 600 ? 3 : 2,
                    decoration: InputDecoration(
                      labelText: 'Ticket Description in detail',
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[800]!),
                      ),
                      labelStyle: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700]),
                    ),
                    style: TextStyle(fontSize: screenWidth * 0.035),
                    validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
                    onChanged: (value) => issue = value,
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  DropdownButtonFormField<String>(
                    value: responseType,
                    decoration: InputDecoration(
                      labelText: 'Response Method',
                      border: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue[800]!),
                      ),
                      prefixIcon: Icon(Icons.arrow_drop_down, color: Colors.blue[700]),
                      labelStyle: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700]),
                    ),
                    items: [
                      DropdownMenuItem(value: 'text', child: Row(children: [
                        Icon(Icons.text_fields, size: screenWidth * 0.05, color: Colors.blue[700]),
                        SizedBox(width: screenWidth * 0.02),
                        Text('Text Response', style: TextStyle(fontSize: screenWidth * 0.035))
                      ])),
                      DropdownMenuItem(value: 'dropdown', child: Row(children: [
                        Icon(Icons.list, size: screenWidth * 0.05, color: Colors.blue[700]),
                        SizedBox(width: screenWidth * 0.02),
                        Text('Dropdown Selection', style: TextStyle(fontSize: screenWidth * 0.035))
                      ])),
                      DropdownMenuItem(value: 'file', child: Row(children: [
                        Icon(Icons.attach_file, size: screenWidth * 0.05, color: Colors.blue[700]),
                        SizedBox(width: screenWidth * 0.02),
                        Text('File Upload (Image/PDF)', style: TextStyle(fontSize: screenWidth * 0.035))
                      ])),
                    ],
                    onChanged: (value) => setState(() => responseType = value ?? 'text'),
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  // Custom Dropdown Options Section
                  if (responseType == 'dropdown') ...[
                    Text('Dropdown Options',
                        style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700], fontWeight: FontWeight.w500)
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dropdownOptionController,
                            decoration: InputDecoration(
                              labelText: 'Add option',
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blue[300]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blue[800]!),
                              ),
                              labelStyle: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700]),
                            ),
                            style: TextStyle(fontSize: screenWidth * 0.035),
                          ),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final option = _dropdownOptionController.text.trim();
                            if (option.isNotEmpty && !dropdownOptions.contains(option)) {
                              setState(() {
                                dropdownOptions.add(option);
                                _dropdownOptionController.clear();
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[700],
                            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          ),
                          child: Text('Add', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    if (dropdownOptions.isNotEmpty) ...[
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue[300]!),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.blue[50],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Options (${dropdownOptions.length})',
                                style: TextStyle(fontSize: screenWidth * 0.032, fontWeight: FontWeight.bold, color: Colors.blue[800])
                            ),
                            SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: dropdownOptions.map((option) => Chip(
                                label: Text(option, style: TextStyle(fontSize: screenWidth * 0.03)),
                                deleteIcon: Icon(Icons.close, size: 16),
                                onDeleted: () {
                                  setState(() {
                                    dropdownOptions.remove(option);
                                  });
                                },
                                backgroundColor: Colors.white,
                                side: BorderSide(color: Colors.blue[300]!),
                              )).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                    SizedBox(height: screenHeight * 0.02),
                  ],

                  // if (responseType == 'text')
                  //   TextFormField(
                  //     controller: _responseController,
                  //     maxLines: screenHeight > 600 ? 3 : 2,
                  //     decoration: InputDecoration(
                  //       labelText: 'Text Response (Optional)',
                  //       border: OutlineInputBorder(
                  //         borderSide: BorderSide(color: Colors.blue[300]!),
                  //       ),
                  //       focusedBorder: OutlineInputBorder(
                  //         borderSide: BorderSide(color: Colors.blue[800]!),
                  //       ),
                  //       labelStyle: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700]),
                  //     ),
                  //     style: TextStyle(fontSize: screenWidth * 0.035),
                  //     onChanged: (value) => _optionalMessageController.text = value,
                  //   ),
                  SizedBox(height: screenHeight * 0.01),

                  // File Upload Section
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Upload Files (Image/PDF) (Optional)',
                          style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700], fontWeight: FontWeight.w500)
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      GestureDetector(
                        onTap: _pickFiles,
                        child: Container(
                          height: screenHeight * 0.1,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.blue[300]!),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.blue[50],
                          ),
                          child: Center(
                              child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.cloud_upload, size: screenWidth * 0.08, color: Colors.blue[700]),
                                    Text('Click to upload files', style: TextStyle(fontSize: screenWidth * 0.03, color: Colors.blue[700]))
                                  ]
                              )
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      if (uploadedFiles.isNotEmpty) ...[
                        Text('Uploaded Files (${uploadedFiles.length})',
                            style: TextStyle(fontSize: screenWidth * 0.035, fontWeight: FontWeight.bold, color: Colors.blue[800])
                        ),
                        SizedBox(height: screenHeight * 0.01),
                        _buildUploadedFilesPreview(),
                      ],
                    ],
                  ),
                  SizedBox(height: screenHeight * 0.02),

                  SwitchListTile(
                    title: Text('Require additional message with response',
                        style: TextStyle(fontSize: screenWidth * 0.035, color: Colors.blue[700])
                    ),
                    value: isMessageRequired,
                    activeColor: Colors.blue[800],
                    onChanged: (value) => setState(() => isMessageRequired = value),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  ElevatedButton(
                    onPressed: _submitTicket,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      minimumSize: Size(double.infinity, screenHeight * 0.06),
                    ),
                    child: Text('Create Ticket', style: TextStyle(fontSize: screenWidth * 0.04, color: Colors.white)),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildUploadedFilesPreview() {
    return Column(
      children: uploadedFiles.map((file) {
        final index = uploadedFiles.indexOf(file);
        final isImage = ['jpg', 'jpeg', 'png'].contains(file.extension?.toLowerCase());

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.blue[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                isImage ? Icons.image : Icons.picture_as_pdf,
                color: isImage ? Colors.blue[700] : Colors.red,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${(file.size / 1024).toStringAsFixed(1)} KB',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (isImage)
                IconButton(
                  icon: const Icon(Icons.visibility, color: Colors.blue),
                  onPressed: () => _showImageGallery(index),
                ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteFile(index),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null) {
      setState(() {
        uploadedFiles.addAll(result.files);
      });
    }
  }

  void _deleteFile(int index) {
    setState(() => uploadedFiles.removeAt(index));
  }

  void _showImageGallery(int initialIndex) {
    final imageFiles = uploadedFiles.where((f) =>
    ['jpg', 'jpeg', 'png'].contains(f.extension?.toLowerCase()) && f.path != null
    ).toList();

    if (imageFiles.isEmpty) return;

    final files = imageFiles.map((f) => File(f.path!)).toList();
    final actualIndex = imageFiles.indexWhere((f) => f == uploadedFiles[initialIndex]);

    showImageGallery(context, files, actualIndex >= 0 ? actualIndex : 0);
  }



  Future<void> _submitTicket() async {
    print('🎫 _submitTicket called');
    print('🎫 Form validation: ${_formKey.currentState?.validate()}');

    if (_formKey.currentState!.validate()) {
      print('🎫 Form is valid, proceeding with ticket creation');

      // Validate selectStaff ObjectId - use empId if available
      String staffToSend = selectStaff?.isNotEmpty == true ? selectStaff! : '';

      // Staff ID should already be correct from dropdown selection
      print('🔍 Final staff validation:');
      print('  - Staff to send: "$staffToSend"');
      print('  - Staff length: ${staffToSend.length}');
      print('  - Is valid ObjectId format: ${_isValidObjectId(staffToSend)}');
      print('🎫 Staff validation:');
      print('  - Raw selectStaff: "$selectStaff"');
      print('  - Staff to send: "$staffToSend"');
      print('  - Staff length: ${staffToSend.length}');
      print('  - Is valid ObjectId format: ${_isValidObjectId(staffToSend)}');



      print('🎫 Complete request data:');
      print('  - organizationId: "${widget.organizationId}" (${widget.organizationId.length} chars)');
      print('  - projectId: "${selectedProjectId ?? widget.projectId}" (${(selectedProjectId ?? widget.projectId).length} chars)');
      print('  - selectStaff: "$staffToSend"');
      print('  - selectStaffRole: "$selectStaffRole"');
      print('  - issue: "$issue" (${issue.length} chars)');
      print('  - responseType: "$responseType"');
      print('  - isMessageRequired: $isMessageRequired');

      List<File>? files = uploadedFiles
          .where((pf) => pf.path != null)
          .map((pf) => File(pf.path!))
          .toList();
      print('  - files count: ${files.length}');

      try {
        print('🎫 Calling TicketService.createTicket...');
        final result = await TicketService.createTicket(
          organizationId: widget.organizationId,
          projectId: selectedProjectId ?? widget.projectId,
          selectStaff: staffToSend,
          selectStaffRole: selectStaffRole,
          issue: issue,
          responseType: responseType,
          isMessageRequired: isMessageRequired,
          dropdownOptions: responseType == 'dropdown' ? dropdownOptions : null,
          files: files.isNotEmpty ? files : null,
        );

        print('🎫 TicketService response: ${result.success} - ${result.message}');

        if (result.success) {
          print('🎫 Ticket created successfully');
          widget.onCreated(result.data);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Ticket created successfully'))
            );
          }
        } else {
          print('🎫 Ticket creation failed: ${result.message}');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Failed to create ticket: ${result.message}'))
            );
          }
        }
      } catch (e) {
        print('🎫 Exception in _submitTicket: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error creating ticket: $e'))
          );
        }
      }
    } else {
      print('🎫 Form validation failed');
    }
  }

  bool _isValidObjectId(String id) {
    if (id.isEmpty) return false;
    return RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(id);
  }
}