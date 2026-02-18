
import 'package:flutter/material.dart';
import 'package:vertical_living/models/organization.dart';
import 'package:vertical_living/models/user_role.dart';
import 'package:vertical_living/services/orders/common_order_apis.dart';
import 'package:vertical_living/utils/responsive_helper.dart';
import 'package:vertical_living/utils/toast_helper.dart';
import 'package:vertical_living/views/orders/common_order_details_page.dart';

class CommonOrdersPage extends StatefulWidget {
  final Organization organization;
  final UserRole userRole;

  const CommonOrdersPage(
      {Key? key, required this.organization, required this.userRole})
      : super(key: key);

  @override
  _CommonOrdersPageState createState() => _CommonOrdersPageState();
}

class _CommonOrdersPageState extends State<CommonOrdersPage> {
  bool _isLoading = true;
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() => _isLoading = true);
    try {
      final response = await CommonOrderService.getAllDetails(widget.organization.id);
      if (response['ok']) {
        setState(() => _orders = response['data']);
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to load orders.');
      }
    } catch (e) {
      ToastHelper.showError('An error occurred while fetching orders.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = ResponsiveHelper(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.1),
        title: Text(
          'Common Projects',
          style: TextStyle(
            color: const Color(0xFF111827),
            fontWeight: FontWeight.w700,
            fontSize: r.getFontSize(20),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF374151)),
        actions: [

          Container(
            margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: ElevatedButton.icon(
              onPressed: () => _showCreateProjectDialog(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Project'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
              ),
            )
          : SafeArea(
              child: RefreshIndicator(
                onRefresh: _fetchOrders,
                color: const Color(0xFF3B82F6),
                child: _orders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.folder_open,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No common projects found',
                              style: TextStyle(
                                fontSize: r.getFontSize(16),
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create your first project to get started',
                              style: TextStyle(
                                fontSize: r.getFontSize(14),
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.all(r.getSpacing(16)),
                        itemCount: _orders.length,
                        itemBuilder: (context, index) {
                          return _buildProjectCard(r, _orders[index]);
                        },
                      ),
              ),
            ),
    );
  }

  Widget _buildProjectCard(ResponsiveHelper r, Map<String, dynamic> project) {
    return Container(
      margin: EdgeInsets.only(bottom: r.getSpacing(12)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(r.getSpacing(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.folder,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                ),
                SizedBox(width: r.getSpacing(12)),
                Expanded(
                  child: Text(
                    project['projectName'] ?? 'N/A',
                    style: TextStyle(
                      fontSize: r.getFontSize(18),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.getSpacing(12)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.inventory_2,
                    size: 16,
                    color: Color(0xFF6B7280),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${project['selectedUnits']?.length ?? 0} Units',
                    style: TextStyle(
                      fontSize: r.getFontSize(14),
                      color: const Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: r.getSpacing(16)),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showEditProjectDialog(project),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6B7280),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                SizedBox(width: r.getSpacing(8)),
                TextButton.icon(
                  onPressed: () => _confirmDeleteProject(project['_id']),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
                SizedBox(width: r.getSpacing(8)),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => CommonOrderDetailsPage(
                        organization: widget.organization,
                        userRole: widget.userRole,
                        projectId: project['_id'],
                      ),
                    ));
                  },
                  icon: const Icon(Icons.visibility, size: 16),
                  label: const Text('View'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3B82F6),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateProjectDialog() {
    final _projectNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Project'),
        content: TextField(
          controller: _projectNameController,
          decoration: const InputDecoration(hintText: 'Enter project name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_projectNameController.text.isNotEmpty) {
                Navigator.of(context).pop();
                await _createProject(_projectNameController.text);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Future<void> _createProject(String projectName) async {
    try {
      final response = await CommonOrderService.createCommonProject(
          widget.organization.id, projectName);
      if (response['ok']) {
        ToastHelper.showSuccess('Project created successfully.');
        _fetchOrders();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to create project.');
      }
    } catch (e) {
      ToastHelper.showError('An error occurred.');
    }
  }

  void _showEditProjectDialog(Map<String, dynamic> project) {
    final _projectNameController = TextEditingController(text: project['projectName']);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Project Name'),
        content: TextField(
          controller: _projectNameController,
          decoration: const InputDecoration(hintText: 'Enter new project name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_projectNameController.text.isNotEmpty) {
                Navigator.of(context).pop();
                await _editProject(project['_id'], _projectNameController.text);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _editProject(String projectId, String newName) async {
    try {
      final response = await CommonOrderService.editCommonProject(projectId, newName);
      if (response['ok']) {
        ToastHelper.showSuccess('Project updated successfully.');
        _fetchOrders();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to update project.');
      }
    } catch (e) {
      ToastHelper.showError('An error occurred.');
    }
  }

  void _confirmDeleteProject(String projectId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: const Text('Are you sure you want to delete this project?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteProject(projectId);
            },
            child: const Text('Delete'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProject(String projectId) async {
    try {
      final response = await CommonOrderService.deleteCommonProject(projectId);
      if (response['ok']) {
        ToastHelper.showSuccess('Project deleted successfully.');
        _fetchOrders();
      } else {
        ToastHelper.showError(response['message'] ?? 'Failed to delete project.');
      }
    } catch (e) {
      ToastHelper.showError('An error occurred.');
    }
  }

}
